"""Test the shared Play and tool paths against TTS-shaped Lua objects."""
import unittest

from test_runoff import LuaRuntime, ROOT, TABLE


# Run the actual Global script against TTS-shaped APIs. Only the three new
# physical cards and the player/deck APIs used by them are simulated here.
FIXTURE = """
private,public,button,dialog,layout,placed,order = {},{},{},{},{},{},{}
function broadcastToAll(s) table.insert(public,s) end
function smartBroadcastToColor(s,color) private[color] = s end
function getObjects() return {oracle,pact,runoffCard} end
function getPlayerPosRotVectors(color)
    local x=({White=0,Brown=25,Red=50,Orange=75,Yellow=100,Green=125})[color]
    return {pos={x=x,z=30},vForward={x=0,z=-1},vRight={x=1,z=0},rot={y=180}}
end
for _,color in ipairs(players) do
    local p=Player[color]
    p.steam_id='test-'..color
    p.seated,p.color,p.host=true,color,color=='White'
    p.broadcast=function(s) private[color]=s end
    p.print=p.broadcast
    p.showOptionsDialog=function(msg,choices,default,cb)
        dialog[color]={msg=msg,choices=choices,reply=cb}
    end
end
UI={
   setAttribute=function(id,key,v) layout[id..'.'..key]=v end,
   setValue=function(id,v) layout[id]=v end
}
function enablePictures()
    UI.getAttribute=function(id,key)
        if id=='shxOracle' and key=='id' then return id end
        return layout[id..'.'..key]
    end
end
function register(guid,title)
    local o={tag='Card',zones={},menu={},getGUID=function() return guid end}
    o.getName=function() return '[-]'..(title or 'Tile')..'[-]' end
    o.getStateId=function() return o.state or (title and 2 or -1) end
    o.getPosition=function() return {x=-60,z=-60} end
    o.getGMNotes=function() return 'Ability' end
    o.getZones=function() return o.zones end
    o.addContextMenuItem=function(label,action) o.menu[label]=action end
    o.createButton=function(v)
        assert(not button[guid] and v.click_function=='shxCardClick')
        button[guid]=v.label
    end
    o.getButtons=function()
        if button[guid] then return {{click_function='shxCardClick',index=0}} end
    end
    o.removeButton=function(i) assert(i==0) button[guid]=nil end
    o.isDestroyed=function() return o.destroyed or false end
    objects[guid]=o
    return o
end
oracle,pact,runoffCard=register('a0ad61','Oracle'),register('a0ad62','Pactmaker'),register('a0ad63','Runoff')
register('a0ae61')
ref=register('a0ae62')
register('a0ae63')
function Vector() return 0 end
function deck(items)
    local d={is_face_down=true}
    d.getQuantity=function() return #items end
    d.getPosition=function() return 0 end
    d.getRotation=function() return {0,180,180} end
    d.getGUID=function() return 'aaaaaa' end
    d.getObjects=function()
        local rows={}
        for i,c in ipairs(items) do
            rows[i]={description=c.description,guid=c.guid,index=i-1,name=c.name}
        end
        return rows
    end
    d.takeObject=function(args)
        local c=table.remove(items,args.index+1)
        if not c then return nil end
        c.at,c.down=args.position,args.rotation[3]==180
        table.insert(placed,c)
        if #items==1 then d.remainder=items[1] end
        return c
    end
    d.putObject=function(item,n) table.insert(items,n+1,item) end
    d.isDestroyed=function() return #items<2 end
    return d
end
function resetEffects(names)
    effects={}
    for _,name in ipairs(names) do
        local item={name='[6A5ACD]'..name..'[-]',guid='6dce28',description='Private rules'}
        item.getName=function() return item.name end
        item.setPosition=function(v) item.at=v end
        item.setRotation=function(v) item.down=v[3]==180 end
        table.insert(effects,item)
    end
    effectsDeck=deck(effects)
end
resetEffects({'Mark of Shame','Artifact: Cursed Crown','Artifact: Obsolete','Artifact: Ring of Power','Deadly Drink 1'})
function resetPolicy(n)
    order={}
    for i=1,n do table.insert(order,{guid='id'..i,description=i==1 and LIBERALPOLICY_STRING or FASCISTPOLICY_STRING}) end
    policyDeck=deck(order)
end
resetPolicy(17)
function getDeckFromZoneByGUID(id)
    if id==DRAW_ZONE_GUID then return policyDeck end
    if id==EFFECTSPILE_ZONE_GUID then return effectsDeck end
end
function tick() Time.time=Time.time+0.25 fire(0.25) end
function tool(name,who) shxToolAbility({name=name,helper=who or 'White'}) end
function play(card,color) shxCardClick(card,color or 'White') end
function shared()
    views,Turns={},{turn_color='White'}
    for _,color in ipairs(players) do
        local who = color
        Player[who].steam_id = 'shared-account'
        Player[who].showInfoDialog = function(msg) views[who]=msg end
        Player[who].print = function() error('Hotseat chat is shared') end
    end
end
setupAbilityPlays(nil)
tick()
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class AbilityTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute((ROOT / "tts/Global/global.lua").read_text(encoding="utf-8"))
        self.vm.execute(TABLE + FIXTURE)

    def test_only_public_second_states_get_a_button(self):
        self.vm.execute("""
            tick()
            assert(button.a0ad61=='Play' and button.a0ad62=='Play' and button.a0ad63=='Play')
            for _,zone in ipairs({'HandTrigger','FogOfWarTrigger'}) do
                oracle.zones={{name=zone}} tick() play(oracle)
                assert(not button.a0ad61 and not dialog.White)
            end
            oracle.zones={{tag='Fog',name='private'}} tick() play(oracle)
            assert(not button.a0ad61 and not dialog.White)
            oracle.zones={} oracle.is_face_down=true tick() play(oracle)
            assert(not button.a0ad61 and not dialog.White)
            oracle.is_face_down=false oracle.held_by_color='Red' tick() play(oracle)
            assert(not button.a0ad61 and not dialog.White)
            oracle.held_by_color=nil oracle.state=1 tick() play(oracle)
            assert(not button.a0ad61 and not dialog.White and #public==0)
            oracle.state=2 onObjectStateChange(oracle) tick()
            assert(button.a0ad61=='Play')
        """)

    def test_copies_and_unrelated_states(self):
        self.vm.execute("""
            local copy=register('abc123','Oracle')
            local core=register('def123','Mimic')
            local other=register('aaa111','Oracle')
            other.getGMNotes=function() return 'Other' end
            onObjectSpawn(copy) onObjectSpawn(core) onObjectSpawn(other) tick() tick()
            assert(button.abc123=='Play' and not button.def123 and not button.aaa111)
            play(copy,'Brown')
            assert(dialog.Brown.msg:find('Liberal') and public[1]=='Brown played Oracle.')
            copy.destroyed=true tick() play(copy,'Red') assert(not dialog.Red)
        """)

    def test_grey_extra_seat_is_mapped_before_play(self):
        self.vm.execute("""
            Player.Grey={steam_id='extra'}
            Player.getSpectators=function() return {Player.Grey} end
            Player.Grey.showOptionsDialog=Player.Green.showOptionsDialog
            table.insert(players,'Tan')
            greyPlayerSteamIds={Tan='extra'}
            play(oracle,'Grey')
            assert(public[1]=='Tan played Oracle.' and dialog.Green)
            greyPlayerSteamIds={} play(oracle,'Grey') assert(#public==1)
        """)

    def test_oracle_swaps_once_per_click_and_can_be_replayed(self):
        for size in (4,5,17):
            with self.subTest(size=size):
                self.setUp()
                self.vm.execute(f"resetPolicy({size})")
                self.vm.execute("""
                    play(oracle)
                    assert(dialog.White.msg:find('1: Liberal') and dialog.White.msg:find('4: Fascist'))
                    assert(not dialog.Red and not next(layout))
                    dialog.White.reply('Swap first and fourth')
                    dialog.White.reply('Swap first and fourth')
                    for i,tile in ipairs(order) do
                        assert(tile.guid=='id'..(i==1 and 4 or i==4 and 1 or i))
                    end
                    play(oracle,'Red') dialog.Red.reply('Keep order')
                    assert(order[1].guid=='id4' and #placed==2)
                    play(oracle) dialog.White.reply('Swap first and fourth')
                    assert(order[1].guid=='id1' and #placed==4)
                    assert(#public==3 and public[1]=='White played Oracle.' and public[2]=='Red played Oracle.')
                    assert(not table.concat(public):find('Liberal') and not table.concat(public):find('Swap'))
                    assert(button.a0ad61=='Play' and not savedAbilityPlays().used)
                """)
                self.assertEqual(self.vm.eval("#order"), size)

    def test_oracle_timing_short_deck_and_dismissal(self):
        self.vm.execute("""
            resetPolicy(3) play(oracle) assert(not dialog.White)
            resetPolicy(4) votePassed,blockDraw,disableVote=true,true,true
            allPolicyCardsKnown=function() return false end
            play(oracle) assert(dialog.White) dialog.White.reply(nil)
            assert(#placed==0 and order[1].guid=='id1')
            play(oracle,'Red') assert(dialog.Red)
        """)

    def test_deck_changes_and_old_replies_cannot_swap(self):
        self.vm.execute("""
            play(oracle)
            local old=dialog.White.reply
            reload() tick() old('Swap first and fourth')
            assert(order[1].guid=='id1')
            play(oracle) old=dialog.White.reply
            play(oracle) old('Swap first and fourth')
            assert(#placed==0)
            order[2],order[3]=order[3],order[2]
            dialog.White.reply('Swap first and fourth')
            assert(private.White=='Deck changed. No swap.' and order[1].guid=='id1' and #placed==0)
        """)

    def test_oracle_tool_routes_secrets_to_the_player(self):
        self.vm.execute("""
            enablePictures()
            oracle.destroyed=true tick()
            tool('Oracle') dialog.White.reply('Red')
            assert(layout['shxOracle.visibility']=='Red' and layout['shxOracle.active']=='true')
            assert(layout.shxOracleName1=='Liberal Policy' and layout.shxOracleName4=='Fascist Policy')
            assert(layout['shxOracle1.uvRect']=='0 0.5 0.25 0.5' and layout['shxOracle4.uvRect']=='0.25 0.5 0.25 0.5')
            assert(not next(private) and not dialog.White.msg:find('Liberal') and not dialog.Red)
            shxOracleChoose(Player.White,nil,'shxOracleSwap')
            assert(order[1].guid=='id1' and layout['shxOracle.active']=='true')
            shxOracleChoose(Player.Red,nil,'shxOracleSwap')
            shxOracleChoose(Player.Red,nil,'shxOracleSwap')
            assert(order[1].guid=='id4' and public[1]=='Red played Oracle.')
            assert(#placed==2 and layout['shxOracle.active']=='false' and layout.shxOracleName1=='')
            tool('Oracle') dialog.White.reply('Red')
            Player.Red.steam_id='replacement' shxCheckOracleSeat()
            shxOracleChoose(Player.Red,nil,'shxOracleSwap')
            assert(order[1].guid=='id4' and layout['shxOracle.active']=='false')
        """)

    def test_oracle_after_draw_and_grey_face_clear_on_changed_order(self):
        self.vm.execute("""
            enablePictures()
            votePassed,disableVote,blockDraw=true,true,true
            allPolicyCardsKnown=function() return false end
            for _,n in ipairs({4,5,14}) do
                resetPolicy(n) order[4].description=GREYPOLICY_STRING
                play(oracle)
                assert(layout['shxOracle4.uvRect']=='0.75 0.5 0.25 0.5' and layout.shxOracleName4=='Grey Policy')
                shxOracleChoose(Player.White,nil,'shxOracleKeep')
                assert(order[1].guid=='id1' and not next(placed))
                play(oracle)
                order[2],order[3]=order[3],order[2]
                shxOracleChoose(Player.White,nil,'shxOracleSwap')
                assert(not next(placed) and private.White=='Deck changed. No swap.')
                assert(layout['shxOracle.active']=='false' and layout['shxOracle.visibility']==' ')
                play(oracle) table.remove(order,1) tick()
                assert(layout['shxOracle.active']=='false')
            end
            resetPolicy(4) policyDeck.held_by_color='Green' play(oracle)
            policyDeck.held_by_color=nil policyDeck.is_face_down=false play(oracle)
            policyDeck.is_face_down=true order[2].description='Ability' play(oracle)
            assert(layout['shxOracle.active']=='false' and #public==9)
        """)

    def test_oracle_hidden_on_handoff_and_cleared_on_reload(self):
        self.vm.execute("""
            enablePictures() shared()
            tool('Oracle') dialog.White.reply('Red')
            assert(not layout['shxOracle.active'] and not dialog.Red and not next(views))
            Turns.turn_color='Red' tick()
            assert(layout['shxOracle.active']=='true' and layout.shxOracleOwner=='Private to Red')
            assert(not layout['shxOracle.visibility']:find('Grey') and #savedAbilityPlays().receipts==0)
            Turns.turn_color='White' onPlayerTurn(Player.White)
            assert(layout['shxOracle.active']=='false' and layout.shxOracleName4=='')
            shxOracleChoose(Player.White,nil,'shxOracleSwap') tick()
            assert(#placed==0 and layout['shxOracle.active']=='false')
            Turns.turn_color='Red' tick()
            shxOracleChoose(Player.White,nil,'shxOracleSwap') -- Hotseat HUD can report its original user
            assert(#placed==2 and order[1].guid=='id4' and order[4].guid=='id1')
            play(oracle,'Red') reload() tick()
            shxOracleChoose(Player.Red,nil,'shxOracleSwap')
            assert(layout['shxOracle.active']=='false' and #placed==2)
        """)

    def test_pactmaker_ownership_privacy_and_recall(self):
        self.vm.execute("""
            allPolicyCardsKnown=function() return false end
            play(pact) assert(not inTable(dialog.White.choices,'White'))
            dialog.White.reply('Red') dialog.White.reply('Red')
            assert(#placed==2 and #effects==3 and placed[1].name~=placed[2].name)
            assert(placed[1].down and placed[2].down and placed[1].at[1]==56 and placed[2].at[1]==6)
            assert(private.White==placed[1].name:match('Artifact: (.-)%[')..' on Red')
            assert(private.Red==placed[2].name:match('Artifact: (.-)%[')..' on White')
            assert(not private.Brown and #public==1 and public[1]=='White played Pactmaker on Red.')
            assert(effects[1].name:find('Shame') and effects[2].name:find('Obsolete') and effects[3].name:find('Drink'))
            local first=private.White
            reload() private.White=nil
            ref.menu['My draws']('White') assert(private.White==first)
            Player.White.steam_id='different'
            ref.menu['My draws']('White') assert(private.White=='No draws.')
        """)

    def test_pactmaker_tool_keeps_results_from_the_helper(self):
        self.vm.execute("""
            ref.menu['Play as...']('Brown') assert(not dialog.Brown)
            ref.menu['Play as...']('White') dialog.White.reply('Red')
            assert(not inTable(dialog.White.choices,'Red'))
            dialog.White.reply('Brown')
            assert(not private.White and private.Red:find('on Brown') and private.Brown:find('on Red'))
            assert(public[1]=='Red played Pactmaker on Brown.')
            resetEffects({'Artifact: Amulet of Warding','Artifact: Last Horcrux','Deadly Drink 1'})
            effects[1].description='You gain the Aegis effect for three rounds.'
            play(pact) dialog.White.reply('Red')
            assert(#savedAbilityPlays().receipts==4)
            local receipt = private.White .. private.Red
            assert(receipt:find('Amulet of Warding') and not receipt:find('rounds') and not receipt:find('reveal'))
        """)

    def test_hotseat_results_stay_at_their_seats_after_reload(self):
        self.vm.execute("""
            shared()
            play(pact) dialog.White.reply('Red')
            assert(views.White:find('on Red') and not views.Red)
            tool('Draws','Red') assert(not views.Red)
            tool('Oracle') dialog.White.reply('Red')
            assert(not views.White:find('Liberal') and not views.Red)
            reload() tick()
            Turns.turn_color='Red'
            ref.menu['My draws']('Red')
            assert(views.Red:find('on White') and not views.Red:find('on Red') and not views.Red:find('Liberal'))
            assert(not views.White:find('on White') and not views.White:find('%[6A5ACD%]'))
            Turns.turn_color='Brown'
            tool('Draws','Brown')
            assert(not views.Brown and private.Brown=='No draws.')
        """)

    def test_pactmaker_short_pile_departure_and_last_pair(self):
        self.vm.execute("""
            resetEffects({'Artifact: Last Horcrux','Artifact: Obsolete','Aegis'})
            play(pact) dialog.White.reply('Red')
            assert(#placed==0 and not next(public))
            resetEffects({'Artifact: Last Horcrux','Artifact: Dagger of Compulsion'})
            play(pact) Player.Red.seated=false dialog.White.reply('Red') assert(#placed==0)
            Player.Red.seated=true play(pact) dialog.White.reply('Red')
            assert(#placed==1 and effectsDeck.remainder.down and #savedAbilityPlays().receipts==2)
        """)

    def test_runoff_after_advancement_and_helper_replay(self):
        self.vm.execute("""
            vote('JJNNNN') fire(5)
            assert(not next(layout) and not dialog.White and tracker==1)
            play(runoffCard)
            assert(dialog.White.msg=='Runoff  •  Target Chancellor')
            assert(not inTable(dialog.White.choices,'White') and not inTable(dialog.White.choices,'Brown'))
            dialog.White.reply('Green')
            assert(getChan()=='Green' and getPres()=='White' and tracker==0)
            tool('Runoff') dialog.White.reply('Red') dialog.White.reply('Orange')
            assert(getChan()=='Orange' and tracker==0 and public[#public]=='Red played Runoff. Chancellor: Orange.')
            vote('JJNNNN') fire(5) fire(10)
            assert(tracker==1 and rounds==1 and not runoffRevoting())
        """)

    def test_runoff_right_click_is_private_and_read_only(self):
        self.vm.execute("""
            previous('Red','Orange')
            vote('NNNNJJ')
            local before=#public
            shxCardClick(runoffCard,'Red',true)
            assert(private.Red=='Runoff  •  Yellow, Green')
            assert(not next(dialog) and tracker==0 and runoffPending())
            fire(5)
            tool('Eligible')
            assert(private.White==private.Red and not next(dialog))
            assert(tracker==1 and rounds==1 and getPres()=='Yellow' and not runoffRevoting())
            assert(#public==before)
        """)

    def test_tool_can_move_only_chancellor_and_show_history(self):
        self.vm.execute("""
            options.voteHistory=true
            tool('History') assert(private.White=='No votes yet.')
            vote('JJNNNN') fire(5)
            tool('History') assert(private.White:find('Vote fails'))
            tool('Place') dialog.White.reply('Red')
            assert(getChan()=='Red' and getPres()=='Yellow' and tracker==1 and not runoffRevoting())
        """)

    def test_note_board_refreshes_in_place_without_installing_scripts(self):
        self.vm.globals().source = (ROOT / "tts/Global/global.lua").read_text(encoding="utf-8")
        generated = self.vm.execute("""
            Global.getLuaScript = function() return source end
            return newNoteTakerLuaScript('White','true','false','false','false','false','true')
        """)
        self.assertNotIn("setLuaScript", generated)
        self.vm.execute(generated)
        self.vm.execute("""
            local seen,cleared,owner=0,0,'White'
            local board={
                getVar=function() return owner end,
                setVar=function(k,v) assert(k=='playerNoteTaker') owner=v end,
                clearButtons=function() cleared=cleared+1 end
            }
            menu=function(o) assert(o==board) seen=seen+1 end
            setupBoard=function(o) assert(o==board and owner=='Red') seen=seen+1 end
            menuButton(board,'White') setupPlayer(board,'Red')
            assert(seen==2 and cleared==1)
        """)


if __name__ == "__main__":
    unittest.main()
