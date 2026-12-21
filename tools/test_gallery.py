"""Exercise the gallery's real Lua with public setup decks and private seat views."""
import copy
import json
import tempfile
import unittest
from pathlib import Path

from expansion import (ABILITIES, EFFECTS, GALLERY_GUID, GALLERY_OUTPUT, ROOT, VERSION, assemble,
                       load_source, plain, script_files, top, verify)
from gallery import SETS, compile_catalog, packed, trim_deck
from test_runoff import LuaRuntime


def additions():
    return [(p, json.loads(p.read_bytes())) for p in (ROOT / "additions").glob("*.json")]


def fixture(table, count=11, enabled=False):
    """Two test albums share one optional artifact. No fixtures go into the build."""
    trim_deck(table, EFFECTS, {"a0af64"})
    cfg = json.loads((SETS / "catalog.json").read_bytes())
    # The temporary directory contains just the two fixture sets. Keep the
    # built-in Dekko group and its dependencies, independent of later creators.
    dekko = next(group for group in cfg["sets"] if group["id"] == "dekko")
    cfg["sets"] = [dekko]
    used = set(dekko.get("artifacts", []))
    for row in dekko["cards"]:
        for version in [row, *row.get("versions", [])]:
            used.update(version.get("uses", []))
    cfg["pieces"] = {k: v for k, v in cfg["pieces"].items() if k in used}
    cfg["pieces"]["test"] = dict(name="Fixture", kind="Artifact", guid="c8cc00",
                                 sheet=9091, description="A test.", face_url="https://assets.invalid/p.png")
    with tempfile.TemporaryDirectory() as tmp:
        path = Path(tmp) / "abilities"
        path.mkdir()
        for key, indices in (("first", range(1, count+1)), ("second", [0])):
            group = dict(id=key, name=key.title(), enabled=enabled, cards=[])
            cfg["sets"].append(group)
            for i in indices:
                slug = f"test_{i}"
                spec = dict(name=f"Sample {i}", sheet=9100+i, guid=f"caf0{i:02x}", description="Test",
                            face_url="https://assets.invalid/fixture.png")
                (path / f"{slug}.json").write_text(packed(spec), encoding="utf-8")
                group["cards"].append(dict(id=slug, uses=["test"]))
        data = compile_catalog(table, cfg, additions(), path.parent)
    return packed(data)


class GalleryBuild(unittest.TestCase):
    def test_public_changelog_preserves_the_original_notebook(self):
        original = load_source()["TabStates"]
        pages = assemble(gallery=True)["TabStates"]
        self.assertEqual({key: pages[key] for key in original}, original)
        self.assertEqual(len(pages), len(original) + 1)
        change, = [page for page in pages.values() if page["title"] == "Changelog"]
        self.assertEqual(change["color"], "Grey")
        self.assertTrue(change["body"].startswith(f"[b]{VERSION}"))
        self.assertIn("[b]roundcheck[/b]", change["body"])
        self.assertNotIn("**", change["body"])

    def test_empty_setup_without_a_turn_or_deal(self):
        table = assemble(gallery=True)
        state = json.loads(table["LuaScriptState"])
        self.assertEqual(state["p"], [])
        self.assertFalse(state.get("s"))
        self.assertFalse(table["Turns"]["Enable"])
        self.assertEqual(table["Turns"]["TurnOrder"], [])
        self.assertEqual(table["Turns"]["TurnColor"], "")
        self.assertFalse(top(table, "a0ae63")["LuaScript"])

    def test_host_copy_is_standalone_and_undealt(self):
        table = assemble(gallery=True)
        self.assertTrue(table.pop("ProjectURL"))
        host = assemble(host=True)
        self.assertEqual(host, table)
        self.assertNotIn("file://", json.dumps(host).lower())
        self.assertIn("roundcheck", host["LuaScript"])
        self.assertEqual("", top(host, "fb5ce2")["LuaScriptState"])
        self.assertEqual([], json.loads(host["LuaScriptState"])["p"])
        self.assertEqual("", host["Turns"]["TurnColor"])

    def test_isolated_variant(self):
        base = assemble(multiplayer=True)
        table = assemble(gallery=True)
        self.assertEqual(table["SaveName"], f"Secret Hitler Expansion {VERSION}")
        trim_deck(base, EFFECTS, {"a0af64"})
        self.assertEqual(table, json.loads(GALLERY_OUTPUT.read_bytes()))
        self.assertNotIn(GALLERY_GUID, script_files()[1])
        self.assertNotIn(GALLERY_GUID, script_files(practice=True)[1])
        self.assertIn(GALLERY_GUID, script_files(gallery=True)[1])
        self.assertEqual(len(base["ObjectStates"])+2, len(table["ObjectStates"]))
        for key in ("LuaScript", "XmlUI", "TabStates"):
            self.assertEqual(base[key], table[key])
        players = top(table, "03b376")["Transform"]
        edge = players["posZ"] + players["scaleZ"]
        panel = top(table, GALLERY_GUID)
        for node in base["ObjectStates"]:
            new = top(table, node["GUID"])
            if node["GUID"] == ABILITIES:
                self.assertEqual(new["ContainedObjects"], node["ContainedObjects"][:60])
                self.assertEqual(new["DeckIDs"], node["DeckIDs"][:60])
            elif node["GUID"] == "b525aa":
                self.assertEqual(new, node | {"Nickname": "60"})
            elif node.get("GMNotes") == "Ability reference":
                # Ten tiles fit above the slim controls without covering either note board.
                expected = copy.deepcopy(node)
                slot = int(node["GUID"][-1]) - 1
                expected["Transform"].update(posX=-83.15 + 5.84*(slot % 5),
                                             posZ=edge-3.9-8.2*(slot // 5),
                                             scaleX=3.9, scaleZ=3.9)
                self.assertEqual(new, expected)
                self.assertGreater(new["Transform"]["posZ"]-4, panel["Transform"]["posZ"]+2.85)
            else:
                self.assertEqual(node, new)
        self.assertAlmostEqual(panel["Transform"]["posZ"], edge-3.9-2*8.2)
        self.assertTrue(panel["Locked"])
        self.assertFalse(panel["Hands"] or panel["Snap"])
        self.assertNotIn("file://", packed(panel).lower())
        data = json.loads(panel["LuaScriptState"])
        catalog = json.loads((SETS / "catalog.json").read_bytes())
        self.assertEqual([(s["id"], s["name"]) for s in data["sets"]],
                         [(s["id"], s["name"]) for s in catalog["sets"]])
        self.assertTrue(all(not s["enabled"] for s in data["sets"]))
        self.assertEqual(data["previews"]["shown"], {s["id"]: s["id"] == "dekko" for s in data["sets"]})
        for card, entry in zip(top(base, ABILITIES)["ContainedObjects"][60:],
                               data["sets"][0]["cards"][:9], strict=True):
            self.assertEqual(json.loads(entry["raw"]), card)
            self.assertEqual(entry["text"], plain(card["Description"]))
            self.assertEqual(entry["art"], top(table, entry["ref"])["CustomImage"]["ImageURL"])
            for version in [entry, *entry.get("versions", [])]:
                printed = json.loads(version["raw"])
                for state in (printed, printed["States"]["2"]):
                    sheet = str(state["CardID"] // 100)
                    self.assertEqual(state["CustomDeck"][sheet]["FaceURL"], version["art"], version["id"])
        self.assertEqual(len(data["pieces"]["artifacts"]["entries"]), 10)
        self.assertEqual(data["sets"][0]["cards"][1]["uses"], ["artifacts"])
        self.assertEqual(top(table, EFFECTS), top(base, EFFECTS))

    def test_approved_dependency_is_unique_and_disabled_sets_start_out(self):
        for enabled, counts in ((True, (72, 68)), (False, (60, 67))):
            table = assemble(multiplayer=True)
            fixture(table, enabled=enabled)
            verify(table)
            self.assertEqual(tuple(len(top(table, k)["DeckIDs"]) for k in (ABILITIES, EFFECTS)), counts)

    def test_revised_card_wording_and_puppeteer_target(self):
        table = assemble(gallery=True)
        data = json.loads(top(table, GALLERY_GUID)["LuaScriptState"])
        text = {c["id"]: c["text"] for c in data["sets"][0]["cards"]}
        self.assertIn("place a vote card face down, then reveal at the same time.", text["conspirator"])
        self.assertIn("Both Yes — Each draws two random abilities", text["conspirator"])
        self.assertIn("One No — The No player steals an ability from the Yes player", text["conspirator"])
        self.assertIn("or draws three cards from the ability deck and keeps one as a free ability.",
                      text["conspirator"])
        self.assertTrue(text["conspirator"].endswith("Both No — Neither gets anything."))
        self.assertTrue(text["wager"].startswith("[You cannot be in this government.] Publicly bet"))
        self.assertIn("keep them. You may play one of those as a free ability.", text["wager"])
        self.assertIn("gain the Unpopular effect at the start of the next round", text["wager"])
        self.assertEqual(text["runoff"], "[Right after a failed election,] Target a different eligible "
                         "Chancellor and have the table vote again.")
        self.assertEqual(text["oracle"], "[When there are four or more policies in the policy deck,] "
                         "look at the first and fourth policy tiles of the policy deck. You may swap them.")
        self.assertEqual(text["pactmaker"], "You and target player, place a random artifact on each other.")
        self.assertIn("Place the policy tile you would discard face down on Smuggler", text["smuggler"])
        self.assertIn("[Before voting], you may place it face down on top of the policy deck.", text["smuggler"])
        self.assertEqual("Target another player. They gain the Blackmailed effect.", text["blackmailer"])
        row = data["sets"][0]["cards"][3]
        self.assertEqual(["blackmailed"], row["uses"])
        marker = data["pieces"]["blackmailed"]
        effect = marker["entries"][0]["text"]
        self.assertEqual(effect.splitlines()[0],
                         "Each round the Blackmailer privately demands an upvote or a downvote.")
        self.assertEqual(effect, json.loads(marker["raw"])["Description"])
        self.assertIn("You remain Blackmailed.", effect)
        self.assertTrue(effect.endswith("After three rounds have ended, remove this effect."))
        self.assertEqual("One vote", row["versions"][0]["label"])
        self.assertIn("Privately name upvote or downvote.", row["versions"][0]["text"])
        self.assertNotIn("uses", row["versions"][0])
        self.assertIn("puppet", {p.stem: spec for p, spec in additions()}["runoff"]["symbols"])
        self.assertEqual(text["benefactor"], "[Right after another player reveals an ability,] "
                         "Equip a random enchantment to their ability.")

    def test_disabled_creator_cannot_reuse_player_copy_ids(self):
        for guid, sheet in (("e50001", 9171), ("e50002", 9171), ("caf220", 15481), ("caf220", 15482)):
            with self.subTest(guid=guid, sheet=sheet):
                cfg = json.loads((SETS / "catalog.json").read_bytes())
                cfg["pieces"]["collision"] = dict(name="Collision", kind="Artifact", guid=guid,
                    sheet=sheet, description="Test", face_url="https://assets.invalid/test.png")
                cfg["sets"][0]["artifacts"].append("collision")
                table = assemble(multiplayer=True)
                trim_deck(table, EFFECTS, {"a0af64"})
                with self.assertRaisesRegex(ValueError, "Player card ID conflict"):
                    compile_catalog(table, cfg, additions())

    def test_reject_bad_registrations(self):
        for invalid in ("path", "duplicate", "missing", "link", "joke", "invalid", "repeat"):
            cfg = json.loads((SETS / "catalog.json").read_bytes())
            group = cfg["sets"][0]
            if invalid == "path":
                group["cards"].append({"id": "../leak"})
            elif invalid == "duplicate":
                cfg["sets"].append(copy.deepcopy(group))
            elif invalid == "missing":
                group["cards"].pop(0)
            elif invalid == "link":
                group["cards"][0]["uses"] = ["unknown"]
            elif invalid == "joke":
                cfg["pieces"]["unpopular"]["core"] = "Mark of Shame"
            elif invalid == "invalid":
                group["name"] = "<broken>"
            else:
                group["cards"].append(group["cards"][0])
            with self.subTest(invalid=invalid), self.assertRaises(ValueError):
                table = assemble(multiplayer=True)
                trim_deck(table, EFFECTS, {"a0af64"})
                compile_catalog(table, cfg, additions())


MOCK = r"""
local function noop() end
local tableObjects = {}
local sourceData = {}
local makeTile, temporary
temporary=0
local zone = {eea120='a0f25c',['374a16']='c66a7a'}
function install(raw)
    local d = JSON.decode(raw)
    local guid = d.GUID
    local o = {tag=d.Name, id=guid}
    o.getGUID=function() return guid end
    o.getName=function() return d.Nickname end
    o.getJSON=function() return raw end
    o.getData=function() return objectData(raw) end
    o.getPosition=function() return {z=d.Transform.posZ} end
    o.getScale=function() return {z=d.Transform.scaleZ} end
    o.getQuantity=function() return #d.ContainedObjects end
    o.getObjects=function()
        local list = {}
        for i,c in ipairs(d.ContainedObjects) do
            list[i]={guid=c.GUID,name=c.Nickname}
        end
        return list
    end
    o.destruct=function() tableObjects[guid]=nil end
    o.setVar=function(name,v) o[name]=v end
    tableObjects[guid]=o
    return o
end
function spawnObjectData(params)
    assert(params.sound==false)
    local d=params.data
    if failNext and d.GUID==failNext then
        failNext=nil
        error('simulated failure')
    end
    for _,card in ipairs(d.ContainedObjects) do
        local sheet=math.floor(card.CardID/100)
        assert(card.CustomDeck[sheet] and d.CustomDeck[sheet])
        if card.States then assert(card.States[1] or card.States[2]) end
    end
    return install(JSON.encode(d))
end
function spawnObjectJSON(params)
    assert(params.sound==false)
    local data=JSON.decode(params.json)
    if data.GMNotes=='Community preview' then
        temporary=temporary+1
        local tile=makeTile(string.format('ef%04x',temporary),data.GMNotes)
        tile.text,tile.name,tile.mesh=data.Description,data.Nickname,data.CustomImage
        tile.pos={data.Transform.posX,data.Transform.posY,data.Transform.posZ}
        return tile
    end
    return install(params.json)
end
function getObjectFromGUID(guid)
    if zone[guid] then
        return {getObjects=function() return moved and {} or {tableObjects[zone[guid]]} end}
    end
    return tableObjects[guid]
end
function getObjects()
    local list={}
    for _,o in pairs(tableObjects) do list[#list+1]=o end
    return list
end
makeTile=function(guid,notes)
    local buttons={}
    local function add(b) b.index=0; buttons[1]=b end
    local tile = {tag='Tile',getGMNotes=function() return notes end,
        getGUID=function() return guid end, getButtons=function() return buttons end,
        setColorTint=noop, createButton=add, addContextMenuItem=noop}
    tile.editButton=function(b) tile.edits=(tile.edits or 0)+1; add(b) end
    tile.setScale=function(v) tile.scale=v end
    tile.setPosition=function(v) tile.pos=v end
    tile.setInvisibleTo=function(colors) tile.hidden=#colors>0 end
    tile.removeButton=function(i) table.remove(buttons,i+1) end
    tile.destruct=function() tableObjects[guid]=nil end
    tile.addContextMenuItem=function(_,callback) tile.read=callback end
    tile.getCustomObject=function() return {} end
    tile.setCustomObject=function(mesh) tile.mesh=mesh end
    tile.setDescription=function(d) tile.text=d end
    tile.reload=function() buttons={} end
    tableObjects[guid]=tile
    return tile
end
for i=1,10 do makeTile('a0ae'..(60+i),'Ability reference') end
local seats = {}
local world = {}
local function identity(color,host,admin)
    return {color=color,host=host,admin=admin,steam_id=color,seated=true,
            broadcast=function(message) notice=message end,
            showOptionsDialog=function(text,opts,default,fn)
                grey={text=text,options=opts,callback=fn}
            end}
end
Player={White=identity('White',true,true),Red=identity('Red',false,false),Blue=identity('Blue',false,true)}
Player.getColors=function() return {'White','Red','Blue','Grey','Black'} end
observer=identity('Grey',false,false)
Global={call=noop,getVar=function(k) return k=='started' and started end,
        getTable=function(k) return k=='players' and (players or {}) or {} end}
tableObjects.f6877f={getVar=function() return drafting end,getTable=function() return drafters end}
Wait={frames=function(fn) fn() end,time=function(fn) tick=fn end}
function addContextMenuItem(name,fn) openMenu=fn end
function log(err) error(err) end
local panelPosition={x=-71.47,y=1.13,z=43.85}
self={
 getPosition=function() return panelPosition end,
 setPosition=function(p) panelPosition={x=p[1],y=p[2],z=p[3]} end,
 UI={loading=false,setXml=noop,setValue=function(id,v) world[id]=v end,
     setAttribute=function(id,k,v) world[id..'.'..k]=v end},
 VisualUI={
     setDocument=function(doc,opt)
         if type(doc)=='string' then doc=JSON.decode(doc) end
         document=doc
         assert(#doc.nodes.root.children < 1024 and not doc.nodes.root.props.visible)
         assert(opt.space=='screen-fit')
         seats={}
     end,
     edit=function(batch,opt)
         assert(#batch<=128 and #batch>0 and opt.player_color and opt.player_color~='Grey')
         edits=(edits or 0)+#batch
         local v=seats[opt.player_color] or {}
         for _,op in ipairs(batch) do
             assert(document.nodes[op.id])
             if op.op=='classes' then
                 assert(document.namedStyles[op.value[1]].component==document.nodes[op.id].component)
                 v[op.id..'.classes']=op.value[1]
             else
                 assert(op.op=='property' or op.op=='style')
                 v[op.id..'.'..op.name]=op.value
             end
         end
         local count=0
         for _ in pairs(v) do count=count+1 end
         assert(count<=1024,'Visual UI color override limit')
         seats[opt.player_color]=v
     end,
     scrollTo=function(id,x,y,opt)
         assert(document.nodes[id].component=='tts.scroll' and x==0 and y>=0)
         seats[opt.player_color][id..'.offset']=y
     end,
     hide=function(id,opt) seats[opt.player_color][id..'.visible']=false end
 }
}
function open(color) galleryOpen(Player[color]) end
function press(color,id) albumAction(Player[color],{id=id}) end
function tile(color,i) galleryCard(tableObjects['a0ae'..(60+i)],color) end
function view(color,key)
    if not seats[color] then return end
    if seats[color][key]~=nil then return seats[color][key] end
    local id,name=key:match('^([^.]+)%.(.+)$')
    local node=document.nodes[id]
    if not node then return end
    if node.props and node.props[name]~=nil then return node.props[name] end
    if node.style and node.style[name]~=nil then return node.style[name] end
    local class=seats[color][id..'.classes'] or (node.classes and node.classes[1])
    if class then
        local style=document.namedStyles[class].style
        if name=='visible' and style.display=='none' then return false end
        if style[name]~=nil then return style[name] end
    end
    if name=='visible' or name=='enabled' then return true end
end
function label(key) return world[key] end
function quantity(guid) return tableObjects[guid].getQuantity() end
function deck(guid) return tableObjects[guid].getJSON() end
function alter(guid)
    local d=JSON.decode(deck(guid))
    d.ContainedObjects[1].Nickname='Different'
    install(JSON.encode(d))
end
"""


def native(value, mapping=False):
    """Sheet and state maps stay dictionaries even if their only key is 1."""
    if not hasattr(value, "items"):
        return value
    data = {k: native(v, k in ("CustomDeck", "States")) for k, v in value.items()}
    if not mapping and data and all(isinstance(k, int) for k in data) and min(data) == 1 and max(data) == len(data):
        return [data[k] for k in range(1, len(data)+1)]
    return data


def object_keys(data):
    """getData uses numeric sheet and state IDs, unlike JSON.decode."""
    for key in ("CustomDeck", "States"):
        if key in data:
            data[key] = {int(k): v for k, v in data[key].items()}
    return data


@unittest.skipUnless(LuaRuntime, "Install the local Lua test runtime")
class GalleryRuntime(unittest.TestCase):
    def setUp(self):
        self.game = assemble(gallery=True)
        self.panel = top(self.game, GALLERY_GUID)
        self.boot(self.panel["LuaScriptState"])

    def boot(self, raw, decks=None, started=False):
        self.lua = vm = LuaRuntime(unpack_returned_tuples=True)
        self.g = g = vm.globals()
        g.JSON = vm.table_from({"encode": lambda d: packed(native(d)),
                               "decode": lambda s: vm.table_from(json.loads(s), recursive=True)})
        g.objectData = lambda s: vm.table_from(json.loads(s, object_hook=object_keys), recursive=True)
        vm.execute(MOCK)
        g.started = started
        if not started:
            g.install(packed(top(self.game, "03b376")))
        for guid in (ABILITIES, EFFECTS):
            g.install(decks[guid] if decks else packed(top(self.game, guid)))
        vm.execute(self.panel["LuaScript"])
        g.onLoad(raw)

    def totals(self, abilities=60, effects=67):
        self.assertEqual((self.g.quantity(ABILITIES), self.g.quantity(EFFECTS)), (abilities, effects))

    def check_original_cards(self, guid):
        # Compare the complete fixed-deck portion, including every Play state and back.
        live = json.loads(self.g.deck(guid))
        old = top(assemble(multiplayer=True), guid)
        n = len(old["DeckIDs"])
        self.assertEqual(live["ContainedObjects"][:n], old["ContainedObjects"])
        self.assertEqual(live["DeckIDs"][:n], old["DeckIDs"])
        self.assertEqual({k: live["CustomDeck"][k] for k in old["CustomDeck"]}, old["CustomDeck"])

    def test_default_off_and_one_click_opt_in(self):
        g = self.g
        g.open("White")
        self.totals()
        self.assertEqual(g.label("toggle.text"), "Set OFF")
        self.assertEqual(g.view("White", "all.label"), "All  14")
        self.assertEqual(g.view("White", "abilities.label"), "Abilities  10")
        self.assertFalse(g.view("White", "cardTitle.visible"))
        self.assertTrue(g.view("White", "slot10.visible"))
        self.assertFalse(g.view("White", "slot11.visible"))
        g.press("White", "all")
        for i in range(1, 13):
            self.assertFalse(g.view("White", f"pick{i}.visible"))
        g.press("White", "setSwitch")
        for i in range(1, 13):
            self.assertEqual(g.view("White", f"pick{i}.label"), "IN")
        self.totals(70, 72)
        self.check_original_cards(ABILITIES)
        g.galleryToggle(g.Player.White)
        self.totals()
        self.assertEqual(json.loads(g.deck(ABILITIES)), top(self.game, ABILITIES))
        self.assertFalse(json.loads(g.onSave())["sets"][0]["enabled"])

    def test_privacy_and_access_control(self):
        g = self.g
        g.open("White")
        self.assertIsNone(g.view("Red", "root.visible"))
        g.open("Red")
        g.press("White", "face1")
        g.press("Red", "face7")
        self.assertEqual(g.view("White", "cardTitle.text"), "Oracle")
        self.assertEqual(g.view("Red", "cardTitle.text"), "Wager")
        self.assertFalse(g.view("Red", "include.enabled"))
        g.press("Red", "include")
        g.press("Red", "setSwitch")
        g.galleryToggle(g.Player.Red)
        g.tile("Red", 2)
        self.totals()
        self.assertEqual(g.view("Red", "cardTitle.text"), "Pactmaker")
        g.open("Blue")
        g.press("Blue", "setSwitch")
        self.totals(70, 72)
        g.press("Blue", "pick7")
        self.totals(69, 72)
        g.press("Red", "returnGrid")
        self.assertEqual(g.view("Red", "pick7.label"), "OUT")
        self.assertEqual(g.view("White", "cardTitle.text"), "Oracle")
        g.Player.Blue.admin = False
        g.press("Blue", "pick7")
        g.tick()
        self.totals(69, 72)
        self.assertFalse(g.view("Blue", "include.enabled"))
        g.press("Red", "face2")
        g.Player.Red.admin = True
        g.tick()
        self.assertTrue(g.view("Red", "include.enabled"))
        g.press("Red", "restoreSet")
        self.totals(70, 72)

    def test_cards_keep_play_state_and_deck_back(self):
        g = self.g
        g.galleryToggle(g.Player.White)
        full = json.loads(g.deck(ABILITIES))
        g.tile("White", 2)
        self.totals(69, 72)
        g.galleryToggle(g.Player.White)
        self.totals(60)
        self.assertEqual(g.label("toggle.text"), "Set OFF")
        self.assertEqual(json.loads(g.deck(ABILITIES))["ContainedObjects"],
                         top(self.game, ABILITIES)["ContainedObjects"][:60])
        g.galleryToggle(g.Player.White)
        self.totals(69, 72)
        g.tile("White", 2)
        self.totals(70, 72)
        self.assertEqual(json.loads(g.deck(ABILITIES)), full)
        self.check_original_cards(EFFECTS)

    def test_preview_does_not_change_the_deck_and_only_editors_can_apply_it(self):
        g = self.g
        for color in ("White", "Red", "Blue"):
            g.open(color)
            self.assertFalse(g.view(color, "version.visible"))
            g.press(color, "face4")
            self.assertIn("Three rounds", g.view(color, "family.text"))
        g.press("White", "setSwitch")
        g.press("White", "links")
        self.assertEqual(g.view("White", "cardTitle.text"), "Blackmailed")
        effect = json.loads(g.onSave())["pieces"]["blackmailed"]
        self.assertEqual(g.view("White", "zoom.backgroundImage"), effect["entries"][0]["art"])
        g.press("White", "links")
        g.press("Red", "version")
        self.assertIn("One vote", g.view("Red", "family.text"))
        g.press("Red", "include")
        self.totals(70, 72)
        self.assertFalse(g.view("Red", "include.enabled"))
        self.assertIn("Three rounds", g.view("Blue", "family.text"))
        g.press("Blue", "version")
        self.assertIn("Use v1", g.view("Blue", "include.label"))
        self.assertFalse(g.view("Blue", "links.visible"))
        g.press("Blue", "include")
        self.totals(70, 71)
        self.assertEqual(g.galleryVersion(self.lua.table_from({"id": "blackmailer"})), "blackmailer-one-vote")
        self.assertEqual(g.view("White", "cardTitle.text"), "Blackmailer")
        self.assertIn("One vote", g.view("White", "family.text"))
        legacy = json.loads(g.deck(ABILITIES))["ContainedObjects"][63]
        self.assertIn("downvote", legacy["Description"])
        self.assertEqual(legacy["CustomDeck"], legacy["States"]["2"]["CustomDeck"])
        self.assertEqual(legacy["Description"], legacy["States"]["2"]["Description"])
        self.assertEqual(legacy["GUID"], "a0ac64")
        tile = g.getObjectFromGUID("a0ae64")
        self.assertEqual(tile.text, legacy["Description"])
        self.assertEqual(tile.mesh.image, legacy["CustomDeck"]["1370"]["FaceURL"])
        self.assertEqual(tile.mesh.image, tile.mesh.image_bottom)
        self.boot(g.onSave(), {key: g.deck(key) for key in (ABILITIES, EFFECTS)})
        g = self.g
        g.open("White")
        g.press("White", "face4")
        self.assertIn("One vote", g.view("White", "family.text"))
        g.press("White", "version")
        g.press("White", "include")
        self.totals(70, 72)
        self.check_original_cards(ABILITIES)
        self.check_original_cards(EFFECTS)
        g.started = True
        g.press("White", "version")
        g.press("White", "include")
        self.totals(70, 72)

    def test_changing_version_never_adds_an_excluded_card_or_corrupts_a_deck(self):
        g = self.g
        g.open("White")
        g.press("White", "face4")
        g.press("White", "version")
        g.press("White", "include")
        self.totals()
        g.press("White", "setSwitch")
        self.totals(70, 71)
        saved = g.onSave()
        g.press("White", "version")
        g.failNext = EFFECTS
        g.press("White", "include")
        self.assertEqual(json.loads(saved), json.loads(g.onSave()))
        self.totals(70, 71)
        self.assertIn("downvote", json.loads(g.deck(ABILITIES))["ContainedObjects"][63]["Description"])
        g.press("White", "include")
        self.totals(70, 72)
        g.press("White", "returnGrid")
        g.press("White", "pick4")
        self.totals(69, 71)

    def test_handoff_disconnect_and_grey_reader(self):
        g = self.g
        g.open("White")
        g.open("Blue")
        g.onPlayerTurn(g.Player.Blue, g.Player.White)
        self.assertTrue(g.view("White", "root.visible"))
        g.Player.Blue.steam_id = "White"
        g.onPlayerTurn(g.Player.Blue, g.Player.White)
        self.assertFalse(g.view("White", "root.visible"))
        g.onPlayerDisconnect(g.Player.Blue)
        self.assertFalse(g.view("Blue", "root.visible"))
        g.galleryOpen(g.observer)
        self.assertIn("Oracle", g.grey.text)
        def choose(prefix):
            i, = [i for i, label in g.grey.options.items() if label.startswith(prefix)]
            g.grey.callback("", i)
        choose("Pactmaker")
        self.assertIn("Pactmaker", g.grey.text)
        self.assertIn("Related  /  Artifacts", list(g.grey.options.values()))
        choose("Wager")
        self.assertIn("Wager", g.grey.text)
        choose("Related  /  Unpopular")
        self.assertIn("Unpopular", g.grey.text)
        self.assertIsNone(g.view("Grey", "root.visible"))

    def test_restore_exclusions_but_not_open_books(self):
        g = self.g
        g.open("White")
        g.press("White", "setSwitch")
        g.press("White", "pick6")
        g.press("White", "face7")
        self.assertTrue(g.view("White", "zoom.visible"))
        self.assertGreater(g.view("White", "zoom.height"), 600)
        saved = g.onSave()
        self.assertNotIn("owner", json.loads(saved))
        self.boot(saved, {key: g.deck(key) for key in (ABILITIES, EFFECTS)})
        g = self.g
        self.assertIsNone(g.view("White", "root.visible"))
        g.open("White")
        self.assertEqual(g.view("White", "pick6.label"), "OUT")
        self.totals(69, 72)
        g.press("White", "restoreSet")
        self.totals(70, 72)

    def test_set_and_card_pages_share_a_dependency(self):
        self.boot(fixture(assemble(multiplayer=True), count=16))
        g = self.g
        g.open("White")
        g.open("Red")
        g.press("White", "tab2")
        g.press("White", "layout2")
        g.press("Red", "layout2")
        g.press("White", "face15")
        self.assertEqual(g.view("White", "cardTitle.text"), "Sample 15")
        self.assertTrue(g.view("White", "slot3.visible"))
        g.press("White", "face16")
        self.assertEqual(g.view("White", "cardTitle.text"), "Sample 16")
        self.assertEqual(g.view("Red", "cardTitle.text"), "Oracle")
        g.press("White", "setSwitch")
        self.totals(76, 68)
        g.press("White", "tab3")
        g.press("White", "setSwitch")
        self.totals(77, 68)
        g.press("White", "tab2")
        g.press("White", "setSwitch")
        self.totals(61, 68)
        g.press("White", "tab3")
        g.press("White", "pick1")
        self.totals()
        g.press("White", "tab2")
        g.press("White", "pick3")
        self.totals(61, 68)
        self.assertEqual(g.view("White", "indexTitle.text"), "First   /   16 cards")
        g.press("White", "layout1")
        self.assertEqual(g.view("White", "pick3.label"), "IN")

    def test_linked_core_cards_are_read_only(self):
        g = self.g
        g.open("White")
        g.press("White", "layout2")
        g.press("White", "face2")
        self.assertEqual(g.view("White", "cardTitle.text"), "Pactmaker")
        g.press("White", "links")
        self.assertEqual(g.view("White", "folio.text"), "12 designs")
        g.press("White", "print80")
        self.assertEqual(g.view("White", "cardTitle.text"), "Cursed Crown")
        self.assertFalse(g.view("White", "include.visible"))
        self.assertTrue(g.view("White", "zoomClip.visible"))
        g.press("White", "include")
        g.press("White", "tab1")
        g.press("White", "face7")
        g.press("White", "links")
        self.assertEqual(g.view("White", "cardTitle.text"), "Unpopular")
        g.press("White", "tab1")
        g.press("White", "face9")
        g.press("White", "links")
        self.assertEqual(g.view("White", "folio.text"), "5 designs")
        g.press("White", "print79")
        self.assertEqual(g.view("White", "cardTitle.text"), "Vigorous")
        self.totals()

    def test_failure_or_manual_changes_cannot_replace_a_deck(self):
        self.boot(fixture(assemble(multiplayer=True)))
        g = self.g
        g.open("White")
        g.press("White", "tab2")
        g.failNext = EFFECTS
        g.press("White", "setSwitch")
        self.totals()
        self.assertEqual(json.loads(g.deck(ABILITIES)), top(self.game, ABILITIES))
        self.assertEqual(json.loads(g.deck(EFFECTS)), top(self.game, EFFECTS))
        self.assertEqual(g.view("White", "setSwitch.label"), "Set OFF")
        self.assertEqual(g.view("White", "all.label"), "All  11")
        g.moved = True
        g.galleryToggle(g.Player.White)
        self.totals()
        g.moved = False
        g.alter(ABILITIES)
        g.tile("White", 1)
        self.totals()
        self.assertEqual(json.loads(g.deck(ABILITIES))["ContainedObjects"][0]["Nickname"], "Different")

    def test_lock_at_start_or_draft_even_before_first_tick(self):
        for values in ("players={1,2,3,4,5}", "drafters={'Red','Blue'}", "drafting=true", "started=true"):
            with self.subTest(state=values):
                self.boot(self.panel["LuaScriptState"])
                g = self.g
                g.open("White")
                self.lua.execute(values)
                g.press("White", "include")
                g.galleryToggle(g.Player.White)
                g.tick()
                g.tile("White", 3)
                self.totals()
                self.assertEqual(g.view("White", "cardTitle.text"), "Runoff")
                self.assertFalse(g.view("White", "include.enabled"))
                self.assertEqual(g.label("toggle.text"), "Locked")

    def test_tribute_recovery(self):
        self.assertTrue(self.g.getObjectFromGUID("03b376").playersEnabled)
        self.boot(self.panel["LuaScriptState"], started=True)
        tile = json.loads(self.g.deck("03b376"))
        self.assertFalse(tile["LuaScript"])
        self.assertEqual(tile["CustomImage"], top(self.game, "03b376")["CustomImage"])


if __name__ == "__main__":
    unittest.main()
