"""Exercise the gallery's real Lua with public setup decks and private seat views."""
import copy
import json
import tempfile
import unittest
from pathlib import Path

from expansion import (ABILITIES, EFFECTS, GALLERY_GUID, GALLERY_OUTPUT, ROOT, assemble,
                       plain, script_files, top, verify)
from gallery import GALLERY_Z, SETS, compile_catalog, packed
from test_runoff import LuaRuntime


def additions():
    return [(p, json.loads(p.read_bytes())) for p in (ROOT / "additions").glob("*.json")]


def fixture(table, count=11, enabled=False):
    """Two test albums share one optional artifact. No fixtures go into the build."""
    cfg = json.loads((SETS / "catalog.json").read_bytes())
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
    def test_empty_setup_without_a_turn_or_deal(self):
        table = assemble(gallery=True)
        state = json.loads(table["LuaScriptState"])
        self.assertEqual(state["p"], [])
        self.assertFalse(state.get("s"))
        self.assertFalse(table["Turns"]["Enable"])
        self.assertEqual(table["Turns"]["TurnOrder"], [])
        self.assertEqual(table["Turns"]["TurnColor"], "")
        self.assertFalse(top(table, "a0ae63")["LuaScript"])

    def test_isolated_variant(self):
        base = assemble(multiplayer=True)
        table = assemble(gallery=True)
        self.assertEqual(table["SaveName"], "Secret Hitler Expansion v5")
        self.assertEqual(table, json.loads(GALLERY_OUTPUT.read_bytes()))
        self.assertNotIn(GALLERY_GUID, script_files()[1])
        self.assertNotIn(GALLERY_GUID, script_files(practice=True)[1])
        self.assertIn(GALLERY_GUID, script_files(gallery=True)[1])
        self.assertEqual(len(base["ObjectStates"])+1, len(table["ObjectStates"]))
        for key in ("LuaScript", "XmlUI", "TabStates"):
            self.assertEqual(base[key], table[key])
        for node in base["ObjectStates"]:
            new = top(table, node["GUID"])
            if node["GUID"] == ABILITIES:
                self.assertEqual(new["ContainedObjects"], node["ContainedObjects"][:60])
                self.assertEqual(new["DeckIDs"], node["DeckIDs"][:60])
            elif node["GUID"] == "b525aa":
                self.assertEqual(new, node | {"Nickname": "60"})
            elif node.get("GMNotes") == "Ability reference":
                # Only the row location changes. Leave room for the note boards.
                expected = copy.deepcopy(node)
                expected["Transform"]["posZ"] = new["Transform"]["posZ"]
                self.assertEqual(new, expected)
                self.assertGreater(new["Transform"]["posZ"]-4, 40)
            else:
                self.assertEqual(node, new)
        panel = top(table, GALLERY_GUID)
        self.assertEqual(panel["Transform"]["posZ"], GALLERY_Z)
        self.assertTrue(panel["Locked"])
        self.assertFalse(panel["Hands"] or panel["Snap"])
        self.assertNotIn("file://", packed(panel).lower())
        data = json.loads(panel["LuaScriptState"])
        self.assertEqual([s["name"] for s in data["sets"]], ["Dekko"])
        self.assertFalse(data["sets"][0]["enabled"])
        for card, entry in zip(top(base, ABILITIES)["ContainedObjects"][60:],
                               data["sets"][0]["cards"], strict=True):
            self.assertEqual(json.loads(entry["raw"]), card)
            self.assertEqual(entry["text"], plain(card["Description"]))
            self.assertEqual(entry["art"], top(table, entry["ref"])["CustomImage"]["ImageURL"])
        self.assertEqual(data["pieces"]["artifacts"]["entries"][2]["text"],
                         "[Reveal anytime.] You gain the Aegis effect.")

    def test_approved_dependency_is_unique_and_disabled_sets_start_out(self):
        for enabled, counts in ((True, (72, 68)), (False, (60, 67))):
            table = assemble(multiplayer=True)
            fixture(table, enabled=enabled)
            verify(table)
            self.assertEqual(tuple(len(top(table, k)["DeckIDs"]) for k in (ABILITIES, EFFECTS)), counts)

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
                compile_catalog(assemble(multiplayer=True), cfg, additions())


MOCK = r"""
local function noop() end
local tableObjects = {}
local sourceData = {}
local zone = {eea120='a0f25c',['374a16']='c66a7a'}
function install(raw)
    local d = JSON.decode(raw)
    local guid = d.GUID
    local o = {tag=d.Name, id=guid}
    o.getGUID=function() return guid end
    o.getJSON=function() return raw end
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
function spawnObjectJSON(params)
    assert(params.sound==false)
    if failNext and JSON.decode(params.json).GUID==failNext then
        failNext=nil
        error('simulated failure')
    end
    return install(params.json)
end
function getObjectFromGUID(guid)
    if zone[guid] then
        return {getObjects=function() return moved and {} or {tableObjects[zone[guid]]} end}
    end
    return tableObjects[guid]
end
for i=1,9 do
    local buttons={}
    local guid='a0ae6'..i
    local function add(b) b.index=0; buttons[1]=b end
    tableObjects[guid]={getGUID=function() return guid end, getButtons=function() return buttons end,
        setColorTint=noop, createButton=add, editButton=add, addContextMenuItem=noop}
end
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
observer=identity('Grey',false,false)
Global={getVar=function(k) return k=='started' and started end,
        getTable=function(k) return k=='players' and (players or {}) or {} end}
tableObjects.f6877f={getVar=function() return drafting end,getTable=function() return drafters end}
Wait={frames=function(fn) fn() end,time=function(fn) tick=fn end}
function addContextMenuItem(name,fn) openMenu=fn end
function log(err) error(err) end
self={
 UI={loading=false,setXml=noop,setValue=function(id,v) world[id]=v end,
     setAttribute=function(id,k,v) world[id..'.'..k]=v end},
 VisualUI={
     setDocument=function(doc,opt)
         document=doc
         assert(#doc.nodes.root.children < 1024 and not doc.nodes.root.props.visible)
         assert(opt.space=='screen-fit')
         seats={}
     end,
     edit=function(batch,opt)
         assert(#batch<=128 and #batch>0 and opt.player_color and opt.player_color~='Grey')
         local v=seats[opt.player_color] or {}
         for _,op in ipairs(batch) do
             assert(document.nodes[op.id] and (op.op=='property' or op.op=='style'))
             v[op.id..'.'..op.name]=op.value
         end
         seats[opt.player_color]=v
     end,
     hide=function(id,opt) seats[opt.player_color][id..'.visible']=false end
 }
}
function open(color) galleryOpen(Player[color]) end
function press(color,id) albumAction(Player[color],{id=id}) end
function tile(color,i) galleryCard(tableObjects['a0ae6'..i],color) end
function view(color,key) return seats[color] and seats[color][key] end
function label(key) return world[key] end
function quantity(guid) return tableObjects[guid].getQuantity() end
function deck(guid) return tableObjects[guid].getJSON() end
function alter(guid)
    local d=JSON.decode(deck(guid))
    d.ContainedObjects[1].Nickname='Different'
    install(JSON.encode(d))
end
"""


def native(value):
    """Convert Lua's dense arrays without losing the sheet keys in CustomDeck."""
    if not hasattr(value, "items"):
        return value
    data = {k: native(v) for k, v in value.items()}
    if data and all(isinstance(k, int) for k in data) and min(data) == 1 and max(data) == len(data):
        return [data[k] for k in range(1, len(data)+1)]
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

    def test_default_off_and_one_click_opt_in(self):
        g = self.g
        g.open("White")
        self.totals()
        self.assertEqual(g.label("toggle.text"), "Set OFF")
        self.assertEqual(g.view("White", "indexTitle.text"), "0 of 9 selected")
        for i in range(1, 10):
            self.assertEqual(g.view("White", f"pick{i}.label"), "OUT")
        g.press("White", "setSwitch")
        self.totals(69)
        self.assertEqual(json.loads(g.deck(ABILITIES)), top(assemble(multiplayer=True), ABILITIES))
        g.galleryToggle(g.Player.White)
        self.totals()
        self.assertEqual(json.loads(g.deck(ABILITIES)), top(self.game, ABILITIES))
        self.assertFalse(json.loads(g.onSave())["sets"][0]["enabled"])

    def test_privacy_and_access_control(self):
        g = self.g
        g.open("White")
        self.assertIsNone(g.view("Red", "root.visible"))
        g.open("Red")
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
        self.totals(69)
        g.press("Blue", "pick7")
        self.totals(68)
        self.assertEqual(g.view("Red", "pick7.label"), "OUT")
        self.assertEqual(g.view("White", "cardTitle.text"), "Oracle")
        g.Player.Blue.admin = False
        g.press("Blue", "pick7")
        g.tick()
        self.totals(68)
        self.assertFalse(g.view("Blue", "include.enabled"))
        g.Player.Red.admin = True
        g.tick()
        self.assertTrue(g.view("Red", "include.enabled"))
        g.press("Red", "restoreSet")
        self.totals(69)

    def test_cards_keep_play_state_and_deck_back(self):
        g = self.g
        g.galleryToggle(g.Player.White)
        full = json.loads(g.deck(ABILITIES))
        g.tile("White", 2)
        self.totals(68)
        g.galleryToggle(g.Player.White)
        self.totals(60)
        self.assertEqual(g.label("toggle.text"), "Set OFF")
        self.assertEqual(json.loads(g.deck(ABILITIES))["ContainedObjects"],
                         top(self.game, ABILITIES)["ContainedObjects"][:60])
        g.galleryToggle(g.Player.White)
        self.totals(68)
        g.tile("White", 2)
        self.totals(69)
        self.assertEqual(json.loads(g.deck(ABILITIES)), full)
        self.assertEqual(json.loads(g.deck(EFFECTS)), top(self.game, EFFECTS))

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
        g.grey.callback("", 7)
        self.assertIn("Wager", g.grey.text)
        self.assertIsNone(g.view("Grey", "root.visible"))

    def test_restore_exclusions_but_not_open_books(self):
        g = self.g
        g.open("White")
        g.press("White", "setSwitch")
        g.press("White", "pick6")
        g.press("White", "face7")
        g.press("White", "zoom")
        self.assertTrue(g.view("White", "large.visible"))
        saved = g.onSave()
        self.assertNotIn("owner", json.loads(saved))
        self.boot(saved, {key: g.deck(key) for key in (ABILITIES, EFFECTS)})
        g = self.g
        self.assertIsNone(g.view("White", "root.visible"))
        g.open("White")
        self.assertEqual(g.view("White", "pick6.label"), "OUT")
        self.totals(68)
        g.press("White", "restoreSet")
        self.totals(69)

    def test_set_and_card_pages_share_a_dependency(self):
        self.boot(fixture(assemble(multiplayer=True)))
        g = self.g
        g.open("White")
        g.open("Red")
        g.press("White", "tab2")
        g.press("White", "nextPage")
        self.assertEqual(g.view("White", "cardTitle.text"), "Sample 10")
        self.assertFalse(g.view("White", "face3.visible"))
        g.press("White", "face2")
        self.assertEqual(g.view("White", "cardTitle.text"), "Sample 11")
        self.assertEqual(g.view("Red", "cardTitle.text"), "Oracle")
        g.press("White", "setSwitch")
        self.totals(71, 68)
        g.press("White", "tab3")
        g.press("White", "setSwitch")
        self.totals(72, 68)
        g.press("White", "tab2")
        g.press("White", "setSwitch")
        self.totals(61, 68)
        g.press("White", "tab3")
        g.press("White", "pick1")
        self.totals()
        g.press("White", "tab2")
        g.press("White", "pick3")
        self.totals(61, 68)
        self.assertEqual(g.view("White", "indexTitle.text"), "1 of 11 selected")

    def test_linked_effect_pages_use_printed_rules(self):
        g = self.g
        g.open("White")
        g.press("White", "face2")
        g.press("White", "links")
        g.press("White", "nextLink")
        g.press("White", "nextLink")
        self.assertEqual(g.view("White", "rules.text"), "[Reveal anytime.] You gain the Aegis effect.")
        g.press("White", "links")
        g.press("White", "face9")
        g.press("White", "links")
        g.press("White", "prevLink")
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
        self.assertEqual(g.view("White", "indexTitle.text"), "0 of 11 selected")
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
