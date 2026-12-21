"""Check the separate solo save and play its button callbacks in memory."""
import json
import unittest
import xml.etree.ElementTree as ET

from expansion import assemble
from gallery import packed
from sandbox.build import build
from test_gallery import native
from test_runoff import LuaRuntime


SCENE = """
local objects,seq={},0
local function noop() end
local function player(color,host)
    return {color=color,steam_id='test-'..color,seated=true,host=host,lookAt=noop,broadcast=noop}
end
Global=_G
Player={White=player('White',true),Brown=player('Brown',false),getPlayers=function() return online end}
online={Player.White}
Wait={time=function(f) tick=f end}
function Vector() return 0 end
layout={}
UI={setValue=function(id,value) layout[id]=value end,
    setAttribute=function(id,key,v) layout[id..'.'..key]=v end,
    getAttribute=function(id,key) if key=='id' then return id else return layout[id..'.'..key] end end}
function getObjectsWithTag(tag)
    assert(tag=='SHX Solo Sandbox')
    local list={}
    for _,o in pairs(objects) do list[#list+1]=o end
    return list
end
function count() return #getObjectsWithTag('SHX Solo Sandbox') end
function spawnObjectJSON(args)
    local data=JSON.decode(args.json)
    assert(not data.GUID and not data.States and not data.LuaScript and data.Locked)
    assert(data.Tags[1]=='SHX Solo Sandbox')
    seq=seq+1
    local id='test'..seq
    local o={guid=id,description=data.Description,name=data.Nickname}
    o.getGUID=function() return id end
    o.destruct=function() objects[id]=nil end
    o.isDestroyed=function() return objects[id]==nil end
    o.setRotation=function(r) o.is_face_down=r[3]==180 end
    o.setPosition,o.setLock=noop,noop
    o.setRotation(args.rotation)
    o.positionToWorld=function(p) return p end
    o.editButton=function(b) o.label=b.label end
    o.createButton=function(b) current=o o.label=b.label end
    objects[id]=o
    if data.Name=='Deck' then
        local cards={}
        for i,c in ipairs(data.ContainedObjects) do
            cards[i]={guid=assert(c.GUID),description=c.Description}
        end
        o.getObjects=function()
            local rows={}
            for i,c in ipairs(cards) do rows[i]={guid=c.guid,index=i-1,description=c.description} end
            return rows
        end
        o.getPosition=function() return 0 end
        o.getRotation=function() return {0,180,180} end
        o.getQuantity=function() return #cards end
        o.takeObject=function(spec) return table.remove(cards,spec.index+1) end
        o.putObject=function(c,i) objects[c.guid]=nil table.insert(cards,i+1,c) end
        trial=o
    end
    return o
end
function press(id) shxSandboxAction(Player.White,'','solo'..id) end
function play() shxCardClick(current,'White') end
function choose(i)
    assert(layout['shxSoloChoices.active']=='true' and layout['soloPick'..i..'.active']=='true')
    press('Pick'..i)
end
function selectCard(name)
    press(name)
    assert(current.name==name and current.label=='Play')
    play()
end
"""


class SoloBuild(unittest.TestCase):
    def test_separate_save_has_no_link_or_game_scripts(self):
        board, solo = assemble(gallery=True), build()
        self.assertNotIn("Solo Sandbox", packed(board))
        self.assertNotIn("ProjectURL", solo)
        self.assertNotIn("WebRequest", solo["LuaScript"])
        self.assertNotIn("setupStart", solo["LuaScript"])
        self.assertEqual({o["Name"] for o in solo["ObjectStates"]}, {"HandTrigger"})
        ui = ET.fromstring("<UI>" + solo["XmlUI"] + "</UI>")
        panel = ui.find(".//Panel[@id='shxSandbox']")
        self.assertEqual(panel.get("active"), "false")
        self.assertEqual(panel.get("visibility"), " ")
        prints = json.loads(solo["LuaScriptState"])["prints"]
        self.assertEqual([b.text for b in panel.findall("Button")], list(prints) + ["Reset", "Exit"])


@unittest.skipUnless(LuaRuntime, "Install the local Lua test runtime")
class SoloSandbox(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.table = build()

    def setUp(self):
        self.vm = vm = LuaRuntime(unpack_returned_tuples=True)
        vm.execute(SCENE)
        g = vm.globals()
        g.JSON = vm.table_from({"encode": lambda d: packed(native(d)),
                                "decode": lambda raw: vm.table_from(json.loads(raw), recursive=True)})
        vm.execute(self.table["LuaScript"])
        g.onLoad(self.table["LuaScriptState"])

    def test_no_guest_connection_or_shared_game(self):
        self.vm.execute("""
        startSolo(Player.Brown)
        online[2]=Player.Brown startSolo(Player.White)
        assert(count()==0)
        online[2]=nil startSolo(Player.White)
        assert(count()==2)
        play()
        online[2]=Player.Brown tick()
        assert(count()==0 and layout['shxSandbox.active']=='false' and layout['shxOracle.active']=='false')
        """)

    def test_oracle_switch_and_exit(self):
        self.vm.execute("""
        startSolo(Player.White)
        local before=trial.getObjects()
        play()
        assert(layout['shxOracle.visibility']=='White' and layout.shxOracleName1=='Liberal Policy')
        shxOracleChoose(Player.Brown,'','shxOracleSwap')
        assert(trial.getObjects()[1].guid==before[1].guid)
        shxOracleChoose(Player.White,'','shxOracleSwap')
        for i,item in ipairs(trial.getObjects()) do
            assert(item.guid==before[i==1 and 4 or i==4 and 1 or i].guid)
        end
        play()
        assert(layout.shxOracleName1=='Fascist Policy')
        press('Reset')
        assert(layout['shxOracle.active']=='false' and count()==2)
        assert(trial.getObjects()[1].description=='Liberal Policy')
        press('Exit')
        assert(count()==0 and layout['soloHome.active']=='true')
        """)
        self.assertEqual(json.loads(self.vm.globals().onSave()), json.loads(self.table["LuaScriptState"]))

    def test_scenarios(self):
        self.vm.execute("""
        startSolo(Player.White)
        selectCard('Pactmaker')
        assert(count()==3 and current.label=='Reveal')
        play()
        for _,o in ipairs(getObjectsWithTag('SHX Solo Sandbox')) do assert(not o.is_face_down) end
        selectCard('Runoff') choose(2) choose(2)
        assert(layout.soloHint:find('once'))
        selectCard('Blackmailer')
        for i=1,3 do
            assert(layout.soloPrompt:find('Round '..i))
            choose(1) choose(2)
            if i<3 then play() end
        end
        assert(layout['shxSoloChoices.active']=='false' and count()==2)
        selectCard('Conspirator') choose(2) choose(1) play()
        assert(layout['soloPick2.text']=='Draw three')
        choose(2) choose(3)
        assert(layout['shxSoloChoices.active']=='false')
        selectCard('Conspirator') choose(1) choose(1) play() choose(1) choose(2)
        assert(count()==5)
        selectCard('Wager') choose(2) choose(2) choose(1)
        assert(count()==3)
        selectCard('Smuggler') choose(1)
        assert(current.label=='Release')
        play()
        assert(trial.getObjects()[1].description=='Fascist Policy')
        play()
        assert(layout.shxOracleName1=='Fascist Policy')
        selectCard('Scavenger') choose(2)
        assert(layout.soloHint:find('free ability'))
        selectCard('Benefactor')
        assert(count()==3 and layout.soloHint:find('Equipped'))
        press('Exit')
        assert(count()==0)
        """)
