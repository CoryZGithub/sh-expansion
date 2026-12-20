"""Interaction tests for the shared Global actions, using the TTS-shaped table."""
import unittest

from test_abilities import FIXTURE
from test_runoff import LuaRuntime, ROOT, TABLE


# Use the same live paths as the State 2 buttons and the Expansion Tool.
# The additional fixtures model private hands and GUIDs in the two real decks.
INTRIGUE = """
_G.objects=objects
function cardObject(id,name,kind)
    local o=register(id,name)
    o.guid,o.name,o.description=id,name,kind or ''
    o.getGMNotes=function() return kind or 'Ability' end
    o.getDescription=function() return o.description end
    o.getLock=function() return o.locked or false end
    o.setLock=function(v) o.locked=v end
    o.getRotation=function() return {y=180} end
    o.tooltip,o.hide_when_face_down,o.interactable=true,true,true
    o.getPosition=function() return o.pos or {x=-47,y=1,z=-30} end
    o.positionToWorld=function(v) return {x=-47,y=1,z=-30-v[3]} end
    o.setRotation=function(v) o.is_face_down=v[3]==180 end
    o.setPosition=function(v) o.pos={x=v[1],y=v[2],z=v[3]} o.owner=nil end
    o.getButtons=function()
        if button[id] then return {{click_function='shxCardClick',index=0,label=button[id]}} end
    end
    return o
end
function inHand(color,id,name,kind)
    local o=cardObject(id,name,kind)
    o.owner=color
    return o
end
for _,color in ipairs(players) do
    local who=color
    Player[who].getHandObjects=function()
        local rows={}
        for _,v in pairs(objects) do if v.owner==who then table.insert(rows,v) end end
        table.sort(rows,function(a,b) return a.guid<b.guid end)
        return rows
    end
    for _,label in ipairs({'Ja','Nein'}) do
        local c=inHand(who,label:sub(1,1)..who,label,'Ballot')
        c.getJSON=function()
            return {GUID=c.guid,CardID=label=='Ja' and 100 or 101,LuaScript='election',Description=label}
        end
        c.getPosition=function() return {x=c.out and 12 or 0,y=0,z=0} end
        c.flip=function() c.is_face_down=not c.is_face_down end
        c.deal=function()
            deals=deals+1 c.out=false c.owner=who
        end
    end
    inHand(who,'X'..who,'Role','Role')
    inHand(who,'A'..who,'Mimic')
    inHand(who,'B'..who,'Trader')
end
black=cardObject('a0ad64','Blackmailer')
conspire=cardObject('a0ad65','Conspirator')
smuggle=cardObject('a0ad66','Smuggler')
for i=4,6 do
    local ref=cardObject('a0ae6'..i,'Reference','Tile')
    ref.tag='Tile' ref.setLock(true)
end
pairCopies=0
function getObjects()
    local all={oracle,pact,runoffCard,black,conspire,smuggle}
    for i=1,pairCopies do table.insert(all,objects['pair'..i]) end
    return all
end
function spawnObjectJSON(args)
    local data=args.json
    assert(data.GMNotes=='Conspirator ballot' and not data.GUID and data.LuaScript=='')
    assert(data.Description=='' and data.Locked and not data.Tooltip and data.HideWhenFaceDown)
    assert(args.rotation[3]==180 and data.Nickname=='Conspirator')
    pairCopies=pairCopies+1
    local guid='pair'..pairCopies
    local copy=cardObject(guid,data.Nickname,data.GMNotes)
    copy.cardID=data.CardID
    copy.setPosition(args.position) copy.setRotation(args.rotation)
    copy.destruct=function() objects[guid]=nil end
    return copy
end
abilityRows={}
for i=1,12 do table.insert(abilityRows,cardObject('k'..i,'Option'..i)) end
abilityDeck=deck(abilityRows)
local baseObjects=abilityDeck.getObjects
abilityDeck.getObjects=function()
    local rows=baseObjects()
    for i,v in ipairs(rows) do v.gm_notes='Ability' end
    return rows
end
local take=abilityDeck.takeObject
abilityDeck.takeObject=function(args)
    local obj=take(args)
    obj.setRotation(args.rotation) obj.setPosition(args.position)
    return obj
end
local priorDeck=getDeckFromZoneByGUID
function getDeckFromZoneByGUID(id)
    if id==ABILITIESPILE_ZONE_GUID then return abilityDeck end
    return priorDeck(id)
end
local positions=getPlayerPosRotVectors
function getPlayerPosRotVectors(color)
    local v=positions(color)
    v.vUp={x=0,y=1,z=0} v.rot.x,v.rot.z=0,0
    return v
end
votesStarted=0
function createVoteWait() votesStarted=votesStarted+1 end
options.scriptedVoting=true
function answer(color,value)
    local d=assert(dialog[color],color..' has no private question')
    dialog[color]=nil
    if type(value)=='number' then value=d.choices[value] end
    assert(inTable(d.choices,value),tostring(value))
    d.reply(value)
end
function pending() return savedAbilityPlays().pending[1] end
function changeSeat(color)
    Turns.turn_color=color
    tick() fire(0.7) timers[0.7]=nil
end
function clearHand(color)
    for _,o in ipairs(Player[color].getHandObjects()) do
        if o.getGMNotes()=='Ability' then o.owner=nil end
    end
end
function dealPolicy()
    local first,second,third=table.remove(order,1),table.remove(order,1),table.remove(order,1)
    t1=inHand('White',first.guid,'Policy',first.description)
    t2=inHand('White',second.guid,'Policy',second.description)
    t3=inHand('White',third.guid,'Policy',third.description)
    votePassed,disableVote,blockDraw=true,true,true
end
policyDeck.tag,policyDeck.guid='Deck','aaaaaa'
objects.aaaaaa=policyDeck
shuffles=0
policyDeck.shuffle=function() shuffles=shuffles+1 end
objects[DRAW_ZONE_GUID]={getObjects=function() return {policyDeck} end}
objects[DISCARD_ZONE_GUID]={getObjects=function() return singleDiscard and {t2} or {} end}
objects[fascist_zone_guids[1]]={getObjects=function() return singleDiscard and {t3} or {} end}
function nextRound()
    singleDiscard=true
    t2.owner,t3.owner=nil,nil
    votePassed,disableVote,blockDraw=false,false,false
    shxEndElection()
end
function stash()
    dealPolicy() play(smuggle) answer('White',1) tick()
    assert(savedAbilityPlays().stash.guid==t1.guid)
end
setupAbilityPlays(nil)
tick()
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class IntrigueTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute((ROOT / "tts/Global/global.lua").read_text(encoding="utf-8"))
        self.vm.execute("realKnown=allPolicyCardsKnown\n" + TABLE + FIXTURE + INTRIGUE)

    def test_second_states_and_mimic_share_the_same_actions(self):
        self.vm.execute("""
            assert(button.a0ad64=='Play' and button.a0ad65=='Play' and button.a0ad66=='Play')
            black.is_face_down=true conspire.state=1 smuggle.zones={{tag='Hand'}}
            tick()
            assert(not button.a0ad64 and not button.a0ad65 and not button.a0ad66)
            local copy=cardObject('dupe','Blackmailer')
            onObjectSpawn(copy) tick()
            assert(button.dupe=='Play')
            play(copy) answer('White','Brown') answer('White','Upvote')
            assert(private.Brown:find('Upvote') and not dialog.Brown)
        """)

    def test_blackmailer_excludes_nonvoters_but_allows_empty_hands(self):
        self.vm.execute("""
            clearHand('Brown') playerStatus.Red=4 playerStatus.Green=5
            objects.JYellow.owner=nil playerStatus.Orange=3
            play(black)
            assert(#dialog.White.choices==2 and dialog.White.choices[1]=='Brown' and dialog.White.choices[2]=='Orange')
            votePassed=true answer('White','Orange')
            assert(not pending() and not dialog.White)
            play(black) assert(not dialog.White and #public==0)
        """)

    def test_blackmailer_discloses_nothing_to_helper_before_or_after_the_vote(self):
        self.vm.execute("""
            tool('Blackmailer','Green') answer('Green','White') answer('Green','Brown')
            assert(not dialog.Brown and not dialog.Green)
            answer('White','Downvote')
            assert(#public==1 and public[1]=='White played Blackmailer on Brown.')
            assert(private.Brown:find('Downvote') and not private.Green and not dialog.Brown)
            assert(objects.JBrown.owner and objects.NBrown.owner and votesStarted==0)
            vote('JJJJNN')
            assert(not objects.JBrown.is_face_down and shxBlackmailDue() and not votePassed)
            assert(not dialog.Green and not dialog.White and not private.Green)
            assert(#dialog.Brown.choices==2 and dialog.Brown.choices[2]:find('Trader'))
            assert(not table.concat(public):find('Downvote') and not table.concat(public):find('Trader'))
            answer('Brown',2)
            assert(not pending() and not objects.BBrown.owner and objects.BBrown.is_face_down)
            assert(objects.ABrown.owner=='Brown' and savedAbilityPlays().free.BBrown=='White')
            assert(private.White:find('Trader') and not private.Green and not table.concat(public):find('Trader'))
            assert(votePassed and not shxBlackmailDue() and #abilityRows==12)
        """)

    def test_both_matching_ballots_skip_payment_without_moving_ballots(self):
        for demand, ballot in [('Upvote', 'JJJNNN'), ('Downvote', 'JNJJJJ')]:
            with self.subTest(demand=demand):
                self.setUp()
                self.vm.execute(f"""
                    play(black) answer('White','Brown') answer('White','{demand}')
                    assert(not dialog.Brown and pending().stage=='waiting' and not shxBlackmailDue())
                    assert(not objects.NBrown.out and not objects.JBrown.out and votesStarted==0)
                    vote('{ballot}')
                    assert(not pending() and not dialog.Brown and not shxBlackmailDue())
                    assert(objects.ABrown.owner=='Brown' and objects.BBrown.owner=='Brown')
                    assert(#savedAbilityPlays().receipts==0 and (votePassed or runoffPending()))
                """)

    def test_incomplete_vote_does_not_prompt_and_only_the_final_ballot_counts(self):
        self.vm.execute("""
            play(black) answer('White','Brown') answer('White','Upvote')
            objects.NBrown.out,objects.NBrown.is_face_down=true,true
            startVoteCheck()
            assert(pending().stage=='waiting' and not dialog.Brown and voteNotebook=='')
            objects.NBrown.out=false
            vote('JJJJNN')
            assert(votePassed and not pending() and not dialog.Brown)
        """)

    def test_payment_precedes_runoff_and_the_revote_never_charges_twice(self):
        self.vm.execute("""
            play(black) answer('White','Red') answer('White','Upvote')
            vote('JJNNNN')
            assert(not objects.NRed.is_face_down and dialog.Red and shxBlackmailDue())
            assert(not runoffPending() and not runoffBeforeVoting() and not runoffResolve('Red'))
            assert(targets()=='' and voteNotebook=='' and deals==0 and tracker==0)
            play(runoffCard,'White') tool('Runoff','Green')
            assert(not dialog.White and not dialog.Green)
            startVoteCheck() fire(5) fire(5)
            assert(shxBlackmailDue() and deals==0 and rounds==0 and tracker==0)
            answer('Red',1)
            assert(not shxBlackmailDue() and runoffPending() and voteNotebook:find('Vote fails'))
            assert(runoffResolve('Red') and runoffRevoting() and deals==12)
            vote('JJNNNN') fire(5)
            assert(not pending() and not dialog.Red and not shxBlackmailDue())
            assert(#savedAbilityPlays().receipts==1 and deals==24 and tracker==1)
        """)

    def test_decider_can_change_hands_before_a_tied_election_resolves(self):
        self.vm.execute("""
            clearHand('Brown')
            inHand('Brown','decide','Decider')
            play(black) answer('White','Brown') answer('White','Downvote')
            vote('JJJNNN')
            assert(shxBlackmailDue() and #dialog.Brown.choices==1 and dialog.Brown.choices[1]:find('Decider'))
            assert(not votePassed and not runoffPending() and tracker==0)
            answer('Brown',1)
            assert(savedAbilityPlays().free.decide=='White' and objects.decide.is_face_down)
            assert(runoffPending() and tracker==0)
            votePassed=true fire(5)
            assert(tracker==0 and getPres()=='White' and not runoffPending())
        """)

    def test_unanimous_vote_is_held_until_payment_then_released_once(self):
        for demand, ballot in [('Upvote', 'NNNNNN'), ('Downvote', 'JJJJJJ')]:
            with self.subTest(ballot=ballot):
                self.setUp()
                self.vm.execute(f"""
                    play(black) answer('White','Red') answer('White','{demand}')
                    vote('{ballot}')
                    local late=dialog.Red.reply
                    assert(shxBlackmailDue() and not votePassed and not runoffPending())
                    drawThree(nil,'White') topdeckCard(nil,'White') drawCards(3,'White')
                    assert(not topdeck and not blockDraw and not lastPres)
                    tool('Clear','Red') assert(shxBlackmailDue())
                    dialog.Red=nil tool('Reply','Red') answer('Red',2)
                    local result=voteNotebook
                    late('1  •  Mimic') startVoteCheck()
                    assert(voteNotebook==result and (votePassed or runoffPending()))
                    assert(#savedAbilityPlays().receipts==1 and not shxBlackmailDue())
                """)

    def test_moved_free_ability_only_appears_in_the_current_hand(self):
        self.vm.execute("""
            play(black) answer('White','Brown') answer('White','Upvote')
            vote('JNNNNN') answer('Brown',1) fire(5)
            local gift=objects.ABrown
            assert(savedAbilityPlays().free[gift.guid]=='White')
            gift.owner='Red' gift.zones={{tag='Hand'}} tick()
            assert(not savedAbilityPlays().free[gift.guid])
            clearHand('White')
            play(black,'Green')
            assert(inTable(dialog.Green.choices,'White'))
            answer('Green','Red') answer('Green','Downvote')
            vote('JJJNNN')
            assert(#dialog.Red.choices==3)
        """)

    def test_unavailable_target_nonvote_and_changed_seat_never_get_charged(self):
        self.vm.execute("""
            play(black) answer('White','Red') answer('White','Upvote')
            shxEndElection()
            assert(not pending() and votesStarted==0)
            play(black) answer('White','Red') answer('White','Upvote')
            playerStatus.Red=4
            vote('JJNNNN') fire(5)
            assert(not pending() and not dialog.Red and not shxBlackmailDue())
            playerStatus.Red=1
            play(black) answer('White','Red') answer('White','Upvote')
            Player.White.steam_id='different'
            vote('JJNNNN')
            assert(not pending() and not dialog.Red and not shxBlackmailDue())
        """)

    def test_hotseat_private_demand_and_payment_survive_reload_and_handoffs(self):
        self.vm.execute("""
            shared()
            play(black) answer('White','Red') answer('White','Downvote')
            assert(not dialog.Red and not dialog.White and not layout.shxDemand)
            tool('Reply','Red') assert(not layout.shxDemand)
            reload() changeSeat('Red')
            assert(layout.shxDemand:find('Downvote') and layout['shxDemand.visibility']:find('Red'))
            assert(layout['shxDemand.visibility']:find('White') and not layout['shxDemand.visibility']:find('Grey'))
            assert(not dialog.Red and not private.Red and not table.concat(public):find('Downvote'))
            onPlayerTurn(Player.White)
            assert(layout.shxDemand=='' and layout['shxDemand.active']=='false')
            changeSeat('White')
            assert(layout.shxDemand=='' and layout['shxDemand.active']=='false')
            vote('JJJNNN')
            assert(not dialog.Red and not dialog.White and shxBlackmailDue())
            reload() fire(5)
            assert(not runoffPending() and shxBlackmailDue() and not runoffResolve('Red'))
            changeSeat('Red')
            assert(dialog.Red and not dialog.White)
            dialog.Red=nil tool('Reply','Red')
            answer('Red',1)
            assert(not pending() and not shxBlackmailDue() and runoffPending())
            tool('Draws','Red') assert(not views.Red)
            changeSeat('White') tool('Draws','White')
            assert(views.White:find('Mimic') and not views.Red)
        """)

    def test_multiple_demands_settle_in_play_order_before_the_same_result(self):
        self.vm.execute("""
            play(black) answer('White','Brown') answer('White','Downvote')
            play(black,'Green') answer('Green','Red') answer('Green','Upvote')
            vote('JJNNNN')
            assert(dialog.Brown and not dialog.Red)
            tool('Reply','Red') assert(not dialog.Red)
            answer('Brown',1)
            assert(dialog.Red and not runoffPending() and shxBlackmailDue())
            answer('Red',2)
            assert(not shxBlackmailDue() and runoffPending())
            assert(savedAbilityPlays().free.ABrown=='White' and savedAbilityPlays().free.BRed=='Green')
        """)

    def test_cancel_before_reveal_and_acknowledge_a_physical_transfer_after_reveal(self):
        self.vm.execute("""
            play(black) answer('White','Brown') answer('White','Downvote')
            tool('Clear','Brown') assert(pending())
            tool('Clear','White') assert(not pending())
            play(black) answer('White','Brown') answer('White','Upvote')
            vote('JNNNNN')
            local late=dialog.Brown.reply
            tool('Clear','White')
            late('1  •  Mimic')
            assert(not pending() and not shxBlackmailDue() and runoffPending())
            assert(objects.ABrown.owner=='Brown' and #savedAbilityPlays().receipts==0)
        """)

    def test_card_moved_while_paying_requires_a_fresh_choice(self):
        self.vm.execute("""
            play(black) answer('White','Brown') answer('White','Upvote')
            vote('JNNNNN')
            objects.ABrown.owner='Orange'
            answer('Brown',1)
            assert(shxBlackmailDue() and #savedAbilityPlays().receipts==0)
            tool('Reply','Brown') answer('Brown',1)
            assert(savedAbilityPlays().free.BBrown=='White' and not pending())
        """)

    def test_manual_voting_never_forces_a_ballot_or_exposes_a_demand(self):
        self.vm.execute("""
            options.scriptedVoting=false
            play(black) answer('White','Red') answer('White','Downvote')
            assert(not dialog.Red and private.Red:find('Downvote') and votesStarted==0)
            assert(not table.concat(public):find('Downvote') and objects.NRed.owner=='Red')
            shxEndElection()
            assert(not pending() and not shxBlackmailDue())
        """)

    def test_both_yes_distinct_private_offers_and_real_cards(self):
        self.vm.execute("""
            play(conspire) answer('White','Brown')
            assert(dialog.White and dialog.Brown)
            answer('Brown','Yes') assert(#public==1 and not public[1]:find('Yes'))
            assert(objects.pair1.is_face_down and not objects.pair1.interactable and not objects.pair2)
            answer('White','Yes')
            assert(not objects.pair1.is_face_down and not objects.pair2.is_face_down)
            assert(objects.JWhite.owner=='White' and objects.JBrown.owner=='Brown' and votesStarted==0)
            fire(4) assert(not objects.pair1 and not objects.pair2)
            assert(#public==2 and public[2]:find('White.*Yes.*Brown.*Yes'))
            assert(#dialog.White.choices==2 and #dialog.Brown.choices==2)
            local ids={}
            for _,prize in pairs(pending().prizes) do
                for _,item in ipairs(prize.items) do assert(not ids[item.guid]) ids[item.guid]=true end
            end
            local white,brown=pending().prizes.White.items[1],pending().prizes.Brown.items[2]
            local stale=dialog.White.reply
            answer('White',1) stale(dialog.Brown.choices[1])
            assert(#abilityRows==11 and pending())
            answer('Brown',2)
            assert(#abilityRows==10 and not pending() and #placed==2)
            assert(savedAbilityPlays().free[white.guid]=='White' and savedAbilityPlays().free[brown.guid]=='Brown')
            assert(objects[white.guid].is_face_down and objects[brown.guid].is_face_down)
            assert(not table.concat(public):find('Option'))
        """)

    def test_yes_voters_can_split_the_last_four_and_retry_with_two_choices(self):
        self.vm.execute("""
            while #abilityRows>4 do table.remove(abilityRows) end
            play(conspire) answer('White','Brown')
            answer('White','Yes') answer('Brown','Yes')
            assert(#dialog.White.choices==2 and #dialog.Brown.choices==2)
            local picks=table.concat(dialog.Brown.choices)
            dialog.Brown=nil tool('Reply','Brown')
            assert(table.concat(dialog.Brown.choices)==picks)
            answer('Brown',1) answer('White',2)
            assert(not pending() and #abilityRows==2 and #placed==2)
        """)

    def test_hotseat_commitments_and_rewards_survive_a_save(self):
        self.vm.execute("""
            shared()
            play(conspire) answer('White','Brown')
            assert(dialog.White and not dialog.Brown)
            answer('White','Yes') assert(#public==1 and not dialog.Brown)
            reload() tool('Reply','White') assert(not dialog.White)
            changeSeat('Brown') assert(not dialog.Brown.msg:find('Yes'))
            answer('Brown','Yes')
            assert(dialog.Brown and not dialog.White)
            local keep=pending().prizes.White.items[1].guid
            assert(#dialog.Brown.choices==2)
            answer('Brown',2) reload() changeSeat('White')
            assert(#dialog.White.choices==2)
            assert(pending().prizes.White.items[1].guid==keep)
            answer('White',1) assert(not pending() and #placed==2 and #public==2)
        """)

    def test_steal_in_either_order_and_no_reward_for_two_no_votes(self):
        self.vm.execute("""
            play(conspire) answer('White','Red')
            answer('White','Yes') answer('Red','No')
            assert(not pending().prizes.Red.items and not pending().prizes.Red.from and not dialog.White)
            answer('Red','Steal an ability')
            assert(not dialog.White and dialog.Red.msg:find('Take from White'))
            answer('Red',1)
            assert(not pending() and savedAbilityPlays().free.AWhite=='Red')
            play(conspire) answer('White','Red')
            answer('Red','Yes') answer('White','No')
            answer('White','Steal an ability')
            assert(#dialog.White.choices==3 and dialog.White.msg:find('Take from Red'))
            answer('White',3)
            assert(savedAbilityPlays().free.AWhite=='White')
            play(conspire) answer('White','Brown')
            answer('White','No') answer('Brown','No')
            assert(not pending() and not dialog.White and not dialog.Brown)
            assert(#abilityRows==12 and #savedAbilityPlays().receipts==2)
        """)

    def test_empty_yes_hand_falls_back_to_a_draw(self):
        self.vm.execute("""
            clearHand('Red')
            play(conspire) answer('White','Red') answer('White','No') answer('Red','Yes')
            assert(dialog.White.msg:find('Keep one free') and #dialog.White.choices==3)
            answer('White',3)
            assert(#abilityRows==11 and not pending() and #savedAbilityPlays().receipts==1)
        """)

    def test_lone_no_can_draw_with_a_full_yes_hand_and_cannot_preview_both(self):
        for no,yes in (("White","Brown"), ("Brown","White")):
            with self.subTest(no=no):
                self.setUp()
                self.vm.execute(f"""
                    local no,yes='{no}','{yes}'
                    dealPolicy() allPolicyCardsKnown=function() return false end
                    play(conspire) answer('White','Brown')
                    assert(table.concat(dialog.White.choices,',')=='Yes,No')
                    answer(yes,'Yes') answer(no,'No')
                    assert(objects.pair1.cardID==100 and objects.pair2.cardID==101)
                    assert(table.concat(dialog[no].choices,',')=='Steal an ability,Draw three')
                    assert(not dialog[yes] and not pending().prizes[no].items)
                    reload() shxReply(no)
                    local stale=dialog[no].reply
                    answer(no,'Draw three')
                    local choices=table.concat(dialog[no].choices)
                    assert(#dialog[no].choices==3 and not choices:find('Mimic') and not choices:find('Trader'))
                    stale('Steal an ability')
                    assert(not pending().prizes[no].from)
                    reload() shxReply(no) assert(table.concat(dialog[no].choices)==choices)
                    local selected=pending().prizes[no].items[2].guid
                    answer(no,2)
                    assert(not pending() and #abilityRows==11 and savedAbilityPlays().free[selected]==no)
                    assert(objects['A'..yes].owner==yes and objects['B'..yes].owner==yes)
                    assert(not objects.pair1 and not objects.pair2 and voteNotebook=='' and tracker==0)
                """)

    def test_short_draw_retries_without_revealing_steal_options(self):
        self.vm.execute("""
            while #abilityRows>2 do table.remove(abilityRows) end
            play(conspire) answer('White','Red') answer('White','No') answer('Red','Yes')
            answer('White','Draw three')
            assert(not dialog.White and pending().prizes.White.choose=='Red' and not pending().prizes.White.items)
            shxReply('White') answer('White','Steal an ability')
            local picks=table.concat(dialog.White.choices)
            assert(picks:find('Mimic') and not picks:find('Draw three'))
            shxReply('White') assert(table.concat(dialog.White.choices)==picks)
            answer('White',1) assert(not pending() and #abilityRows==2)
        """)

    def test_cancel_and_restore_conspirator_without_exposing_the_first_vote(self):
        self.vm.execute("""
            play(conspire) answer('White','Brown') answer('Brown','No')
            assert(objects.pair1.is_face_down)
            shxReply('White',true) assert(not pending() and not objects.pair1)
            play(conspire) answer('White','Brown') answer('White','No')
            pending().answers.White='Betray'
            reload() shxReply('Brown')
            assert(pending().answers.White=='No' and objects.pair2.is_face_down)
            answer('Brown','No') assert(not pending() and not objects.pair2.is_face_down)
            assert(not objects.pair3.is_face_down and #abilityRows==12 and #placed==0)
            fire(4) assert(not objects.pair2 and not objects.pair3)
        """)

    def test_removed_choice_never_grants_a_different_card(self):
        self.vm.execute("""
            clearHand('Brown')
            play(conspire) answer('White','Brown') answer('White','No') answer('Brown','Yes')
            local id=pending().prizes.White.items[1].guid
            for i,v in ipairs(abilityRows) do if v.guid==id then table.remove(abilityRows,i) break end end
            answer('White',1)
            assert(pending() and #placed==0)
            tool('Reply') answer('White',1) assert(not pending() and #placed==1 and placed[1].guid~=id)
        """)

    def test_smuggler_stays_secret_and_releases_exactly_one_tile(self):
        self.vm.execute("""
            stash()
            assert(t1.is_face_down and t1.locked and not t1.interactable and not t1.tooltip)
            assert(smuggle.locked and button.a0ad66=='Release' and #order==14)
            assert(not t1.owner and t2.owner=='White' and t3.owner=='White')
            play(smuggle) assert(savedAbilityPlays().stash and #order==14)
            nextRound()
            play(smuggle,'Red') assert(savedAbilityPlays().stash and #order==14)
            play(smuggle) tick()
            assert(not savedAbilityPlays().stash and button.a0ad66=='Play')
            assert(#order==15 and order[1]==t1 and order[2].guid=='id4' and shuffles==0)
            assert(t1.interactable and t1.tooltip and not t1.locked and not smuggle.locked)
            assert(#public==2 and not table.concat(public):find('Liberal'))
            tool('Release') assert(#order==15)
        """)

    def test_normal_government_with_one_discard_and_one_stash_counts_all_17(self):
        self.vm.execute("""
            options.liberalCards,options.fascistCards,options.greyCards=1,16,0
            allPolicyCardsKnown=realKnown
            assert(allPolicyCardsKnown()) stash() assert(not allPolicyCardsKnown())
            nextRound()
            local c=getPolicyCardStatus(false)
            assert(#c.drawList==14 and #c.discardList==1 and #c.fascistPlayedList==1)
            assert(#c.liberalList==1 and #c.fascistList==16 and allPolicyCardsKnown())
            tool('Release','Green')
            assert(allPolicyCardsKnown() and #order==15)
        """)

    def test_smuggler_checks_owner_hand_and_selection_again_at_commit(self):
        self.vm.execute("""
            play(smuggle) assert(not dialog.White)
            dealPolicy() play(smuggle,'Brown') assert(not dialog.Brown)
            play(smuggle) t1.owner=nil answer('White',1)
            assert(not pending() and not savedAbilityPlays().stash and #public==0)
            t1.owner='White' play(smuggle) shxEndElection() answer('White',1)
            assert(not savedAbilityPlays().stash and #public==0)
        """)

    def test_page_two_can_use_smuggler_in_state_one(self):
        self.vm.execute("""
            dealPolicy() smuggle.state=1 tick()
            assert(not button.a0ad66)
            tool('Smuggler','Red') answer('Red','White') answer('White',1)
            assert(savedAbilityPlays().stash.anchor==smuggle.guid and smuggle.locked)
            nextRound() tool('Release','Red')
            assert(not smuggle.locked and order[1]==t1)
        """)

    def test_smuggler_reference_is_available_when_the_original_is_in_the_deck(self):
        self.vm.execute("""
            dealPolicy() smuggle.is_face_down=true
            tool('Smuggler','Brown') answer('Brown','White')
            assert(not dialog.Brown and dialog.White.msg:find('Stash'))
            answer('White',2)
            assert(savedAbilityPlays().stash.anchor=='a0ae66' and objects.a0ae66.locked)
            nextRound() tool('Release','Brown')
            assert(order[1]==t2 and objects.a0ae66.locked and not savedAbilityPlays().stash)
        """)

    def test_smuggler_restores_hidden_state_on_load_then_recycles_once_on_death(self):
        self.vm.execute("""
            stash() nextRound()
            t1.interactable,t1.locked,t1.tooltip=true,false,true
            reload() tick()
            assert(t1.locked and not t1.interactable and not t1.tooltip)
            playerStatus.White=4 tick() assert(savedAbilityPlays().stash)
            playerStatus.White=5 tick() tick()
            assert(not savedAbilityPlays().stash and shuffles==1 and #order==15)
            assert(not smuggle.locked and button.a0ad66=='Play')
        """)

    def test_deck_shuffle_returns_the_stash_but_unrelated_decks_do_not(self):
        self.vm.execute("""
            stash()
            onObjectRandomize({tag='Deck',getGUID=function() return 'bbbbbb' end})
            tick() assert(savedAbilityPlays().stash)
            onObjectRandomize(policyDeck) tick() tick()
            assert(shuffles==1 and #order==15 and not savedAbilityPlays().stash)
        """)

    def test_scripted_shuffle_adds_the_tile_before_the_existing_shuffle(self):
        self.vm.execute("""
            stash() shxBeforeShuffle('aaaaaa')
            assert(not savedAbilityPlays().stash and order[1]==t1 and shuffles==0)
            policyDeck.shuffle() onObjectRandomize(policyDeck) tick()
            assert(shuffles==1 and #order==15)
        """)

    def test_reset_retries_when_the_deck_is_busy_without_revealing_or_duplicating(self):
        self.vm.execute("""
            stash() nextRound()
            policyDeck.held_by_color='Brown' tool('Recycle','Red') tick()
            assert(savedAbilityPlays().stash and t1.locked and shuffles==0)
            policyDeck.held_by_color=nil tick() tick() tool('Recycle')
            assert(not savedAbilityPlays().stash and shuffles==1 and #order==15)
        """)


if __name__ == "__main__":
    unittest.main()
