"""Exercise the card and helper paths with physical, per-seat TTS fixtures."""
import unittest

from test_abilities import FIXTURE
from test_intrigue import INTRIGUE
from test_runoff import LuaRuntime, ROOT, TABLE

V4 = """
wager=cardObject('a0ad67','Wager')
scavenger=cardObject('a0ad68','Scavenger')
benefactor=cardObject('a0ad69','Benefactor')
for i=7,9 do
    local ref=cardObject('a0ae6'..i,'Reference','Tile')
    ref.tag='Tile' ref.setLock(true)
end
board={oracle,pact,runoffCard,black,conspire,smuggle,wager,scavenger,benefactor}
function getObjects() return board end
for i,v in ipairs(board) do
    v.highlightOn=noop
    v.guid=v.getGUID()
    v.pos={x=-30+i*5,y=1,z=-20}
    v.getPosition=function() return v.pos end
    v.getRotation=function() return {y=180} end
    v.positionToWorld=function(t) return {x=v.pos.x+t[1]*1.5,y=1+t[2],z=v.pos.z-t[3]*1.5} end
end
function scrollPile(names)
    effects={}
    for i,name in ipairs(names) do
        local o=cardObject('scr'..i,name,'Effect')
        o.highlightOn=noop
        table.insert(effects,o)
    end
    effectsDeck=deck(effects)
    effectsDeck.getJSON=function() return {ContainedObjects={{Nickname='Unpopular',CardID=133506,GUID='e5ff79'}}} end
    local oldTake=effectsDeck.takeObject
    effectsDeck.takeObject=function(args)
        local c=oldTake(args) c.setRotation(args.rotation) c.setPosition(args.position)
        table.insert(board,c)
        return c
    end
end
scrollPile({'Enchantment: Indomitable','Enchantment: Clever','Enchantment: Experienced',
    'Enchantment: Vigorous','Enchantment: Vengeful','Mark of Shame','Unpopular','Refreshing Drink','Other'})
for _,o in ipairs(abilityRows) do
    o.is_face_down=true
    o.deal=function(n,c) assert(n==1) o.owner=c o.zones={{tag='Hand'}} end
end
objects[ABILITIESPILE_ZONE_GUID]={getObjects=function()
    if #abilityRows==1 and not abilityRows[1].owner then return {abilityRows[1]} end
    return {abilityDeck}
end}
local prior=getDeckFromZoneByGUID
function getDeckFromZoneByGUID(id)
    if id==ABILITIESPILE_ZONE_GUID and #abilityRows<2 then return nil end
    return prior(id)
end
copies=0
function spawnObjectJSON(opts)
    local data=JSON.decode(opts.json)
    assert(data.CardID==133506 and not data.GUID and data.GMNotes=='Wager penalty')
    copies=copies+1
    local marker=cardObject('new'..copies,'Unpopular',data.GMNotes)
    marker.setPosition(opts.position) marker.setRotation(opts.rotation)
    marker.destruct=function() objects[marker.guid]=nil end
    table.insert(board,marker)
    return marker
end
function placeBet(side,color)
    local who=color or 'Red'
    play(wager,who) answer(who,side or 'Liberal')
    assert(#savedAbilityPlays().wagers>=1)
end
function countFree(owner)
    local n=0
    for id,who in pairs(savedAbilityPlays().free) do
        if who==owner then n=n+1 assert(objects[id].is_face_down) end
    end
    return n
end
function totalHand(color)
    local n=0
    for _,o in ipairs(Player[color].getHandObjects()) do
        if o.getGMNotes()=='Ability' then n=n+1 end
    end
    return n
end
function deadNow(color) playerStatus[color]=5 tick() end
function scrollChoice(name)
    for _,label in ipairs(dialog.White.choices) do
        if label:find('•  '..name..'$') then return label end
    end
end
function enact(side)
    vote('JJJJNN')
    assert(votePassed)
    shxPolicyPlaced(side)
end
setupAbilityPlays(nil)
tick()
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class NewCardTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute((ROOT / "tts/Global/global.lua").read_text(encoding="utf-8"))
        self.vm.execute(TABLE + FIXTURE + INTRIGUE + V4)

    def test_face_down_declarations_are_silent_and_state_two_is_optional(self):
        self.vm.execute("""
            for _,o in ipairs({wager,scavenger,benefactor}) do
                assert(button[o.guid]=='Play')
                o.is_face_down=true tick() play(o) assert(not button[o.guid])
                o.is_face_down=false o.state=1 tick() play(o)
                assert(not button[o.guid] and not dialog.White and #public==0)
            end
            tool('Wager','Green') answer('Green','Red') answer('Green','Fascist')
            assert(public[1]=='Red wagered Fascist.' and not dialog.Red)
        """)

    def test_outsider_only_and_recheck_the_ticket(self):
        self.vm.execute("""
            play(wager,'White') play(wager,'Brown')
            assert(not dialog.White and not dialog.Brown)
            play(wager,'Red')
            objects[CHANCELOR_GUID].seat='Red'
            answer('Red',1)
            assert(#savedAbilityPlays().wagers==0)
            votePassed=true play(wager,'Green') assert(dialog.Green)
            play(wager,'Red') assert(not dialog.Red)
        """)

    def test_late_bets_before_and_after_the_draw_pay_once(self):
        for timing in ("vote('JJJJNN')", "vote('JJJJNN') shxWagerDraw() dealPolicy() reload()"):
            with self.subTest(timing=timing):
                self.setUp()
                self.vm.execute(f"""
                    {timing}
                    allPolicyCardsKnown=function() return false end
                    placeBet('Liberal','Green')
                    assert(savedAbilityPlays().wagers[1].voted)
                    play(wager,'White') play(wager,'Brown')
                    assert(not dialog.White and not dialog.Brown)
                    shxPolicyPlaced('Liberal') answer('Green',1)
                    assert(countFree('Green')==1 and totalHand('Green')==3)
                    play(wager,'Red') assert(not dialog.Red)
                    reload() play(wager,'Red') assert(not dialog.Red)
                    shxNextGovernment() placeBet('Liberal','Red')
                """)

    def test_bet_prompt_stays_open_on_same_ticket_but_closes_on_result(self):
        self.vm.execute("""
            play(wager,'Green') vote('JJJJNN') shxWagerDraw()
            answer('Green','Liberal') assert(#savedAbilityPlays().wagers==1)
            play(wager,'Red') shxPolicyPlaced('Fascist') answer('Red','Fascist')
            assert(not pending() and #savedAbilityPlays().wagers==0)
            assert(savedAbilityPlays().nextUnpopular.Green=='White')
            shxNextGovernment() returnVoteCardsToHand() play(wager,'Red') votePassed=false disableVote=false
            vote('JJNNNN') answer('Red','Fascist') play(wager,'Red')
            assert(not dialog.Red and #savedAbilityPlays().wagers==0)
            assert(runoffResolve('Orange')) placeBet('Fascist','Red')
        """)

    def test_late_veto_detection_before_and_after_a_reload(self):
        self.vm.execute("""
            local piles={discardList={1,2},liberalPlayedList={},liberalNotUsedList={},
                fascistPlayedList={},fascistNotUsedList={}}
            getPolicyCardStatus=function() return piles end
            vote('JJJJNN') shxWagerDraw()
            piles.discardList={1,2,3} reload() placeBet()
            piles.discardList={1,2,3,4} shxCheckDiscard(piles)
            assert(#savedAbilityPlays().wagers==1 and not wager.is_face_down)
            play(wager,'Green') piles.discardList[5]=5 answer('Green','Fascist')
            assert(#savedAbilityPlays().wagers==1)
            shxCheckDiscard(piles)
            assert(countFree('Red')==1 and #savedAbilityPlays().wagers==0)
            tool('Wager','Green') answer('Green','Red') assert(not dialog.Green)
        """)

    def test_bets_close_on_physical_policy_even_before_processing(self):
        self.vm.execute("""
            vote('JJJJNN') shxWagerDraw() dealPolicy()
            play(wager,'Red') singleDiscard=true
            answer('Red','Fascist')
            play(wager,'Green')
            assert(not dialog.Green and #savedAbilityPlays().wagers==0)
            singleDiscard=false topdeck=true
            play(wager,'Red') assert(not dialog.Red)
        """)

    def test_winner_chooses_free_card_and_receives_the_other_normally(self):
        for k in (1, 2):
            with self.subTest(free=k):
                self.setUp()
                self.vm.execute(f"""
                    placeBet() enact('Liberal')
                    assert(#dialog.Red.choices==2 and not dialog.White)
                    assert(dialog.Red.msg=='You won your wager. Pick a free card.')
                    local items=pending().prizes.Red.items
                    local free,normal=items[{k}].guid,items[{3-k}].guid
                    local late=dialog.Red.reply
                    answer('Red',{k}) late('1  •  Fake')
                    assert(not pending() and countFree('Red')==1 and #abilityRows==10)
                    assert(savedAbilityPlays().free[free]=='Red' and objects[normal].owner=='Red')
                    assert(not savedAbilityPlays().free[normal] and totalHand('Red')==3)
                    assert(not table.concat(public):find('Option'))
                """)

    def test_failed_election_returns_wager_free_and_never_pays_topdeck(self):
        self.vm.execute("""
            placeBet('Fascist') vote('JNNNNN')
            assert(runoffPending() and not wager.is_face_down)
            fire(5)
            assert(wager.is_face_down and savedAbilityPlays().free[wager.guid]=='Red')
            assert(#savedAbilityPlays().wagers==0 and countFree('Red')==1)
            topdeck=true shxPolicyPlaced('Fascist')
            assert(#abilityRows==12 and not pending() and countFree('Red')==1)
        """)

    def test_helper_returns_a_unique_public_plain_wager_and_leaves_hidden_cards_alone(self):
        self.vm.execute("""
            wager.state=1 tick()
            tool('Wager','Green') answer('Green','Red') answer('Green','Liberal')
            vote('JJJJNN')
            shxPresidentMoved('White') assert(#savedAbilityPlays().wagers==1)
            shxPresidentMoved('Orange')
            assert(wager.is_face_down and countFree('Red')==1)
            shxNoPolicy() assert(#savedAbilityPlays().receipts==1)
        """)
        self.setUp()
        self.vm.execute("""
            wager.zones={{tag='Hand'}}
            tool('Wager','Green') answer('Green','Red') answer('Green','Liberal')
            tool('No policy')
            assert(not wager.is_face_down and countFree('Red')==0)
        """)

    def test_copied_wager_never_moves_the_first_bettors_card_twice(self):
        self.vm.execute("""
            placeBet('Liberal','Red') placeBet('Fascist','Green')
            assert(#savedAbilityPlays().wagers==2)
            vote('JJNNNN') fire(5)
            assert(countFree('Red')==1 and countFree('Green')==0)
            assert(#savedAbilityPlays().receipts==1 and #savedAbilityPlays().wagers==0)
        """)

    def test_two_winners_receive_independent_pairs_and_no_second_draw_on_a_retry(self):
        self.vm.execute("""
            placeBet('Liberal','Red') placeBet('Liberal','Green') enact('Liberal')
            local red=dialog.Red
            for _,opt in ipairs(red.choices) do
                for _,other in ipairs(dialog.Green.choices) do
                    assert(opt:sub(8)~=other:sub(8))
                end
            end
            answer('Green',1) answer('Red',2) red.reply(red.choices[1])
            assert(#abilityRows==8 and not pending())
            assert(totalHand('Red')==3 and totalHand('Green')==3)
            assert(countFree('Red')==1 and countFree('Green')==1)
        """)

    def test_blackmailer_settles_before_a_failed_wager_is_returned(self):
        self.vm.execute("""
            placeBet('Liberal') play(black) answer('White','Red') answer('White','Upvote')
            vote('JJNNNN') fire(5)
            assert(shxBlackmailDue() and not wager.is_face_down and not runoffPending())
            answer('Red',1) fire(5)
            assert(countFree('White')==1 and countFree('Red')==1 and wager.is_face_down)
        """)

    def test_manual_voting_and_failed_vote_topdeck(self):
        self.vm.execute("""
            options.scriptedVoting=false
            placeBet('Liberal') shxWagerDraw() shxPolicyPlaced('Liberal')
            assert(#dialog.Red.choices==2) answer('Red',2)
            assert(totalHand('Red')==3 and countFree('Red')==1)
        """)
        self.setUp()
        self.vm.execute("""
            placeBet('Liberal') topdeck=true shxPolicyPlaced('Liberal')
            assert(countFree('Red')==1 and #abilityRows==12 and not pending())
        """)

    def test_runoff_returns_wager_and_decider_saves_it(self):
        self.vm.execute("""
            placeBet() vote('JJNNNN')
            assert(runoffResolve('Orange'))
            assert(#savedAbilityPlays().wagers==0 and countFree('Red')==1)
            vote('JJJJJN') shxPolicyPlaced('Liberal') assert(not pending())
        """)
        self.setUp()
        self.vm.execute("""
            placeBet() vote('JJJNNN') votePassed=true fire(5)
            shxPolicyPlaced('Liberal')
            assert(#dialog.Red.choices==2 and not wager.is_face_down)
        """)

    def test_manual_cancellation_and_all_three_discards_restore_the_card_once(self):
        for action in ("shxCardClick(wager,'Red',true)", "tool('No policy','Green')",
                       "shxWagerDraw() shxCheckDiscard({discardList={1,2,3},liberalPlayedList={},liberalNotUsedList={},fascistPlayedList={},fascistNotUsedList={}})"):
            with self.subTest(action=action):
                self.setUp()
                self.vm.execute(f"""
                    placeBet() vote('JJJJNN') {action}
                    shxNoPolicy()
                    assert(#savedAbilityPlays().wagers==0 and countFree('Red')==1)
                    assert(#savedAbilityPlays().receipts==1 and wager.is_face_down)
                """)

    def test_loss_waits_for_the_next_round_across_save_and_repeated_handoffs(self):
        self.vm.execute("""
            placeBet('Fascist') enact('Liberal')
            assert(copies==0 and not shxUnpopular('Red'))
            assert(not table.concat(public):find('gained Unpopular'))
            reload()
            assert(copies==0 and not shxUnpopular('Red'))
            shxPresidentMoved('White')
            assert(not shxUnpopular('Red'))
            shxNextGovernment()
            assert(copies==1 and shxUnpopular('Red') and objects.new1)
            assert(public[#public]=='Red gained Unpopular from Wager.')
            reload() shxNextGovernment()
            assert(copies==1 and shxUnpopular('Red'))
            shxPolicyPlaced('Liberal')
            assert(shxUnpopular('Red'))
            shxNextGovernment()
            assert(not shxUnpopular('Red') and not objects.new1)
        """)

    def test_two_losing_bettors_activate_once_on_manual_president_change(self):
        self.vm.execute("""
            placeBet('Fascist','Red') placeBet('Fascist','Green') enact('Liberal')
            assert(not shxUnpopular('Red') and not shxUnpopular('Green') and copies==0)
            shxPresidentMoved('Orange')
            assert(shxUnpopular('Red') and shxUnpopular('Green') and copies==2)
            shxPresidentMoved('Orange') shxNextGovernment()
            assert(copies==2 and not next(savedAbilityPlays().nextUnpopular))
            assert(savedAbilityPlays().unpopular.Red.guid~=savedAbilityPlays().unpopular.Green.guid)
        """)

    def test_denouncer_original_survives_unpopular_expiry(self):
        for first in (True, False):
            with self.subTest(denouncer=first):
                self.setUp()
                if first:
                    self.vm.execute("""
                        orig=cardObject('e5ff79','Unpopular','Effect')
                        orig.getJSON=function() return {Nickname='Unpopular',CardID=133506,GUID='e5ff79'} end
                    """)
                self.vm.execute("""
                    placeBet('Fascist') enact('Liberal') shxNextGovernment()
                    assert(copies==1 and shxUnpopular('Red') and objects.new1 and not objects.new1.is_face_down)
                    shxNextGovernment() reload()
                    assert(shxUnpopular('Red'))
                    topdeck=true shxPolicyPlaced('Fascist')
                    assert(shxUnpopular('Red'))
                    shxNextGovernment() assert(not shxUnpopular('Red') and not objects.new1)
                    assert(not orig or objects.e5ff79==orig)
                """)

    def test_hotseat_helper_sees_no_prize_and_reload_preserves_both_options(self):
        self.vm.execute("""
            shared() tick()
            tool('Wager') answer('White','Red') answer('White','Liberal')
            enact('Liberal')
            assert(not dialog.White and not dialog.Red)
            changeSeat('Red')
            local options=table.concat(dialog.Red.choices)
            assert(#dialog.Red.choices==2)
            assert(dialog.Red.msg=='You won your wager. Pick a free card.')
            dialog.Red=nil reload() tool('Reply','Red')
            assert(dialog.Red.msg=='You won your wager. Pick a free card.')
            assert(table.concat(dialog.Red.choices)==options)
            answer('Red',1)
            assert(countFree('Red')==1 and totalHand('Red')==3 and not pending())
        """)

    def test_moved_card_or_replaced_seat_cannot_claim_the_prize(self):
        self.vm.execute("""
            placeBet() enact('Liberal')
            local other=pending().prizes.Red.items[2].guid
            for i,c in ipairs(abilityRows) do if c.guid==other then table.remove(abilityRows,i) break end end
            answer('Red',1)
            assert(countFree('Red')==0 and totalHand('Red')==2)
            tool('Reply','Red') assert(#dialog.Red.choices==2)
            Player.Red.steam_id='replacement' answer('Red',1)
            assert(#abilityRows==11 and countFree('Red')==0)
        """)

    def test_wager_can_use_the_last_two_cards(self):
        self.vm.execute("""
            Wait.frames=function(fn,n) assert(n==6) collapsed=fn end
            while #abilityRows>2 do table.remove(abilityRows) end
            placeBet() enact('Liberal') answer('Red',2)
            assert(pending().prizes.Red.owed and countFree('Red')==1 and totalHand('Red')==2)
            collapsed() collapsed()
            assert(countFree('Red')==1 and totalHand('Red')==3 and not pending())
        """)

    def test_last_card_retry_cannot_take_from_someones_hand_or_give_two_free(self):
        self.vm.execute("""
            Wait.frames=function(fn,n) collapsed=fn end
            while #abilityRows>2 do table.remove(abilityRows) end
            placeBet() enact('Liberal') answer('Red',1)
            local last=abilityRows[1]
            last.owner='Green' collapsed() tool('Reply','Red')
            assert(last.owner=='Green' and countFree('Red')==1 and pending())
            last.owner=nil last.is_face_down=false tool('Reply','Red')
            assert(not last.owner and pending())
            last.is_face_down=true reload() tool('Reply','Red')
            assert(last.owner=='Red' and countFree('Red')==1 and not pending())
        """)

    def test_scavenger_uses_only_actual_death_and_rechecks_before_transfer(self):
        self.vm.execute("""
            play(scavenger) assert(not dialog.White)
            playerStatus.Red=3 playerStatus.Brown=4 playerStatus.Green=7
            deadNow('White') play(scavenger) assert(not dialog.White)
            deadNow('Orange') play(scavenger)
            assert(#dialog.White.choices==1)
            answer('White','Orange') assert(#dialog.White.choices==2 and not dialog.Orange)
            playerStatus.Orange=1 answer('White',1)
            assert(not pending() and countFree('White')==0 and totalHand('Orange')==2)
        """)

    def test_scavenger_after_last_will_never_falls_back_to_drawing(self):
        self.vm.execute("""
            deadNow('Brown') clearHand('Brown')
            play(scavenger) answer('White','Brown')
            assert(not pending() and not dialog.White and #abilityRows==12)
            assert(countFree('White')==0 and #placed==0)
        """)

    def test_scavenger_secrets_stay_with_owner_and_fresh_death_may_be_copied(self):
        self.vm.execute("""
            shared() tick() deadNow('Brown')
            tool('Scavenger') answer('White','Red') answer('White','Brown')
            assert(not dialog.White and not dialog.Red and not dialog.Brown)
            changeSeat('Red') assert(#dialog.Red.choices==2)
            answer('Red',2)
            assert(countFree('Red')==1 and totalHand('Brown')==1)
            changeSeat('White') play(scavenger) answer('White','Brown')
            assert(#dialog.White.choices==1)
            answer('White',1)
            assert(totalHand('Brown')==0 and countFree('White')==1)
            assert(not table.concat(public):find('Mimic') and not table.concat(public):find('Trader'))
            shxEndElection() tick()
            play(scavenger) assert(not dialog.White)
        """)

    def test_scavenger_cannot_take_a_card_which_moved(self):
        self.vm.execute("""
            deadNow('Red') play(scavenger) answer('White','Red')
            objects.ARed.owner='Brown' answer('White',1)
            assert(countFree('White')==0)
            tool('Reply','White') assert(#dialog.White.choices==1)
            reload() tool('Reply','White') answer('White',1)
            assert(countFree('White')==1 and objects.ARed.owner=='Brown')
        """)

    def test_benefactor_excludes_own_hand_after_a_state_change_and_helper_flip(self):
        self.vm.execute("""
            local hand={type='Hand',getValue=function() return 'White' end}
            onObjectLeaveZone(hand,oracle)
            local alternate=cardObject('altone','Oracle')
            onObjectStateChange(alternate,oracle.guid)
            alternate.is_face_down=true
            Player.Action={FlipOver=42}
            onPlayerAction(Player.Brown,42,{alternate})
            alternate.is_face_down=false
            board[1]=alternate
            reload() tick()
            play(benefactor)
            assert(not scrollChoice('Oracle') and scrollChoice('Wager'))
            assert(dialog.White.msg:find("Another player's ability"))
            onObjectEnterContainer(abilityDeck,alternate)
            assert(not savedAbilityPlays().playedBy.altone)
        """)

    def test_benefactor_checks_the_actor_not_the_page_two_helper(self):
        self.vm.execute("""
            onObjectLeaveZone({tag='Hand',getValue=function() return 'Brown' end},oracle)
            onObjectLeaveZone({tag='Hand',getValue=function() return 'White' end},wager)
            tool('Benefactor') answer('White','Brown')
            assert(not scrollChoice('Oracle') and scrollChoice('Wager'))
            answer('White',scrollChoice('Wager'))
            assert(savedAbilityPlays().enchants[wager.guid] and #effects==8)
        """)

    def test_benefactor_rechecks_player_at_equip_and_remembers_free_draws(self):
        self.vm.execute("""
            play(benefactor)
            local choose=scrollChoice('Oracle')
            onObjectLeaveZone({tag='Hand',getValue=function() return 'White' end},oracle)
            answer('White',choose)
            assert(#effects==9 and not next(savedAbilityPlays().enchants))
            placeBet('Liberal','Red') enact('Liberal')
            local id=pending().prizes.Red.items[1].guid
            answer('Red',1)
            local free=objects[id]
            table.insert(board,free)
            free.is_face_down=false tick()
            assert(not savedAbilityPlays().free[id])
            tool('Benefactor') answer('White','Red')
            assert(not scrollChoice(free.name))
            play(benefactor)
            assert(scrollChoice(free.name))
        """)

    def test_benefactor_respects_manual_flip_and_target_reassignment(self):
        self.vm.execute("""
            Player.Action={FlipOver=42}
            oracle.is_face_down=true
            onPlayerAction(Player.White,42,{oracle})
            oracle.is_face_down=false
            play(benefactor)
            assert(not scrollChoice('Oracle'))
            onObjectLeaveZone({tag='Hand',getValue=function() return 'Brown' end},oracle)
            play(benefactor)
            assert(scrollChoice('Oracle'))
        """)

    def test_benefactor_only_allows_revealed_public_targets(self):
        self.vm.execute("""
            wager.is_face_down=true conspire.zones={{tag='Hand'}} smuggle.held_by_color='Blue'
            pact.zones={{tag='Fog'}} oracle.state=1
            play(benefactor)
            assert(not scrollChoice('Wager') and not scrollChoice('Conspirator'))
            assert(not scrollChoice('Smuggler') and not scrollChoice('Pactmaker'))
            assert(not scrollChoice('Benefactor') and scrollChoice('Oracle'))
            oracle.is_face_down=true answer('White',scrollChoice('Oracle'))
            assert(#effects==9 and not next(savedAbilityPlays().enchants))
        """)

    def test_benefactor_equips_available_indomitable_once(self):
        self.vm.execute("""
            scrollPile({'Enchantment: Indomitable','Mark of Shame','Artifact: Ring of Power','Enchantment: Old'})
            play(benefactor) answer('White',scrollChoice('Oracle'))
            assert(#effects==3 and savedAbilityPlays().enchants[oracle.guid]=='scr1')
            assert(objects.scr1.down==false and public[1]:find('Indomitable'))
            reload() play(benefactor)
            assert(not scrollChoice('Oracle'))
            answer('White',scrollChoice('Wager'))
            assert(#effects==3 and public[#public]:find('No enchantments left'))
        """)

    def test_benefactor_rechecks_manual_enchantment_and_simultaneous_choices(self):
        self.vm.execute("""
            play(benefactor)
            local manual=cardObject('manual','Enchantment: Clever','Effect')
            manual.pos=oracle.pos table.insert(board,manual)
            answer('White',scrollChoice('Oracle'))
            assert(#effects==9)
            play(benefactor) assert(not scrollChoice('Oracle'))
            play(benefactor,'Brown')
            local choice=scrollChoice('Wager')
            answer('White',choice) answer('Brown',choice)
            assert(#effects==8 and savedAbilityPlays().enchants[wager.guid])
        """)

    def test_benefactor_follows_the_state_change_of_the_target(self):
        self.vm.execute("""
            tool('Benefactor') answer('White','Brown') answer('White',scrollChoice('Wager'))
            local ref=savedAbilityPlays().enchants[wager.guid]
            local alt=cardObject('newid','Wager')
            onObjectStateChange(alt,wager.guid)
            assert(savedAbilityPlays().enchants.newid==ref and not savedAbilityPlays().enchants[wager.guid])
            assert(public[1]:find('Brown'))
        """)


if __name__ == "__main__":
    unittest.main()
