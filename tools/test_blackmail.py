"""Replay the two Blackmailer prints against the same voting and handoff code."""
import unittest

from test_abilities import FIXTURE
from test_intrigue import INTRIGUE
from test_runoff import LuaRuntime, ROOT, TABLE


BLACKMAIL = """
function active(n) return savedAbilityPlays().blackmails[n or 1] end
function history() return savedAbilityPlays().blackmailLog end
function confirm(color,n)
    local d=assert(dialog[color])
    dialog[color]=nil
    d.reply(d.choices[n],n)
end
function marker(id)
    local o=cardObject(id,'Blackmailed','Effect')
    o.getButtons=function() if o.counter then return {o.counter} end end
    o.createButton=function(spec)
        assert(spec.click_function=='shxBlackmailedClick' and not o.counter)
        spec.index=0 o.counter=spec
    end
    o.removeButton=function(i) assert(i==0) o.counter=nil end
    o.editButton=function(spec) assert(spec.index==0) o.counter=spec end
    o.destruct=function() objects[id]=nil end
    o.getJSON=function() return {Nickname=o.name,GUID=id,CardID=137100} end
    return o
end
function makeMarker()
    table.insert(effects,marker('a0af64'))
    objects.a0af64=nil
end
makeMarker()
local takeMarker=effectsDeck.takeObject
effectsDeck.takeObject=function(params)
    local o=takeMarker(params)
    objects[o.guid]=o
    o.setPosition(params.position) o.setRotation(params.rotation)
    return o
end
local putMarker=effectsDeck.putObject
effectsDeck.putObject=function(o,n)
    onObjectEnterContainer(effectsDeck,o)
    objects[o.guid]=nil
    putMarker(o,n)
end
copies=0
local spawnBallot=spawnObjectJSON
function spawnObjectJSON(args)
    if args.json.GMNotes=='Conspirator ballot' then return spawnBallot(args) end
    assert(args.json.Nickname=='Blackmailed' and not args.json.GUID)
    copies=copies+1
    local o=marker('copy'..copies)
    o.setPosition(args.position) o.setRotation(args.rotation)
    return o
end
edition='blackmailer'
objects.a0af10={call=function(fn,args)
    if fn=='galleryVersion' then assert(args.id=='blackmailer') return edition end
    assert(fn=='galleryPiece' and args.id=='blackmailed')
    return {Nickname='Blackmailed',GUID='a0af64',CardID=137100}
end}
function demand(actor,target,vote)
    actor,target=actor or 'White',target or 'Red'
    play(black,actor)
    answer(actor,target)
    answer(actor,vote or 'Upvote')
    tick()
end
function hasText(color,text) return private[color] and private[color]:find(text) end
function noPublicDemand()
    assert(not table.concat(public):find('Upvote') and not table.concat(public):find('Downvote'))
end
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class BlackmailTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute((ROOT / "tts/Global/global.lua").read_text(encoding="utf-8"))
        self.vm.execute(TABLE + FIXTURE + INTRIGUE + BLACKMAIL)

    def test_three_rounds_no_hand_checks_no_hold_no_forced_transfer(self):
        self.vm.execute("""
            playerStatus.Brown,playerStatus.Green=5,6
            playerStatus.Orange=4
            Player.Yellow.seated=false
            local hand=Player.Red.getHandObjects
            Player.Red.getHandObjects=function() error('Unexpected hand read') end
            play(black)
            assert(table.concat(dialog.White.choices,',')=='Red,Orange')
            answer('White','Red')
            assert(table.concat(dialog.White.choices,',')=='Upvote,Downvote')
            answer('White','Upvote') tick()
            assert(not pending() and not dialog.Red and hasText('Red','Upvote') and not private.White)
            local m=objects.a0af64
            assert(m.counter.label=='1 / 3' and not m.is_face_down and #effects==5)
            assert(not m.counter.tooltip:find('Upvote'))
            Player.Red.getHandObjects=hand
            playerStatus.Brown,playerStatus.Green,playerStatus.Orange=1,1,1
            Player.Yellow.seated=true
            vote('JJNNNN')
            assert(runoffPending() and not shxBlackmailDue() and not dialog.Red and not pending())
            assert(objects.ARed.owner=='Red' and objects.BRed.owner=='Red' and next(savedAbilityPlays().free)==nil)
            fire(5) tick()
            assert(m.counter.label=='2 / 3' and dialog.White and not active().demand)
            answer('White','Downvote')
            assert(hasText('Red','Downvote'))
            vote('JJJJNN') assert(votePassed and not dialog.Red)
            movePlacards('Orange',true) tick()
            assert(m.counter.label=='3 / 3' and dialog.White)
            answer('White','Upvote')
            vote('JJJJNN') movePlacards('Yellow',true) tick()
            assert(not active() and #effects==6 and not objects.a0af64 and not dialog.White)
            assert(#history()==3 and history()[1].vote==-1 and history()[2].vote==1)
            assert(objects.ARed.owner=='Red' and objects.BRed.owner=='Red')
            noPublicDemand()
        """)

    def test_helper_can_nominate_but_only_caster_is_prompted_and_target_informed(self):
        self.vm.execute("""
            tool('Blackmailer','Green') answer('Green','White') answer('Green','Red')
            assert(not dialog.Green and dialog.White and not private.Green)
            answer('White','Downvote') tick()
            assert(hasText('Red','Downvote') and not dialog.Red and not private.Green)
            assert(not private.Orange and not private.White)
            private.Red=nil tool('Reply','Red') assert(hasText('Red','Downvote'))
            private.Red=nil play(black) answer('White','Red')
            assert(hasText('Red','Downvote') and not dialog.White and not active(2))
            assert(#effects==5 and active().round==1)
            noPublicDemand()
        """)

    def test_reveal_picker_is_scoped_permission_checked_and_shows_only_completed_results(self):
        self.vm.execute("""
            demand() tool('Reveal Blackmails')
            assert(not dialog.White and hasText('White','No completed'))
            vote('JJNNNN') fire(5) answer('White','Downvote')
            tool('Reveal Blackmails','Brown')
            assert(not dialog.Brown and hasText('Brown','promoted'))
            Player.Green.admin=true
            tool('Reveal Blackmails','Green')
            assert(#dialog.Green.choices==1 and not dialog.Green.choices[1]:find('Upvote'))
            Player.Green.admin=false confirm('Green',1) noPublicDemand()
            vote('JJJJJN') reload()
            assert(#history()==2 and not shxBlackmailDue())
            tool('Reveal Blackmails')
            assert(#dialog.White.choices==2)
            confirm('White',2)
            assert(public[#public]:find('White.*Red.*Demand: Upvote.*Vote: Downvote'))
            assert(not public[#public]:find('Trader'))
            Player.Green.admin=true
            tool('Reveal Blackmails','Green') confirm('Green',1)
            assert(public[#public]:find('Demand: Downvote.*Vote: Upvote'))
        """)

    def test_hotseat_on_handoff_reload_and_early_removal(self):
        self.vm.execute("""
            shared() Player.Red.host=true demand('White','Red','Downvote')
            assert(not layout.shxDemand and not private.Red and not dialog.Red)
            reload() changeSeat('Green')
            assert(not private.Green and not dialog.Green and not layout.shxDemand)
            changeSeat('Red')
            assert(layout.shxDemand:find('Downvote') and not private.Red)
            assert(layout['shxDemand.visibility']:find('Host') and not layout['shxDemand.visibility']:find('Grey'))
            Player.Red.host=false
            vote('JJJJJN') movePlacards('Orange',true) tick()
            assert(layout['shxDemand.active']=='false' and not dialog.White)
            changeSeat('White')
            assert(dialog.White and not dialog.Red)
            answer('White','Upvote') changeSeat('Red')
            assert(layout.shxDemand:find('Upvote'))
            shxBlackmailedClick(objects.a0af64,'Red',true) assert(active())
            changeSeat('White') shxBlackmailedClick(objects.a0af64,'White',true)
            assert(not active() and #effects==6)
            shxNextGovernment() changeSeat('White') assert(not dialog.White)
            noPublicDemand()
        """)

    def test_player_replacement_cannot_receive_or_set_another_seats_instruction(self):
        self.vm.execute("""
            play(black) answer('White','Red')
            Player.Red.steam_id='stranger' answer('White','Upvote') tick()
            assert(not active().demand and not private.Red)
            tool('Reply','Red') assert(not hasText('Red','Upvote'))
            Player.Red.steam_id='test-Red' tick()
            assert(dialog.White) answer('White','Downvote')
            assert(hasText('Red','Downvote'))
            private.Red=nil Player.Red.steam_id='stranger'
            shxBlackmailedClick(objects.a0af64,'Red',false)
            vote('JJNNNN') assert(not private.Red and #history()==0)
        """)

    def test_cancelled_prompt_reopens_and_late_callback_cannot_send_after_removal(self):
        self.vm.execute("""
            play(black,'Green') answer('Green','Red')
            dialog.Green=nil tick() assert(not dialog.Green)
            tool('Reply','Green') local stale=dialog.Green.reply
            tool('End Blackmail','Orange') assert(not dialog.Orange)
            tool('End Blackmail','White') confirm('White',1)
            stale('Upvote') tick()
            assert(not active() and not private.Red and #effects==6)
            demand() effectsDeck.putObject(objects.a0af64,0) tick()
            assert(not active() and #effects==6)
            demand() objects.a0af64.destruct() tick() assert(not active())
        """)

    def test_stale_target_and_reveal_menus_cannot_act_on_a_new_game(self):
        self.vm.execute("""
            play(black)
            local target=dialog.White.reply
            dialog.White=nil
            reload()
            target('Red')
            assert(not active() and not dialog.White and #effects==6)
            demand() vote('JJJJJN')
            tool('Reveal Blackmails')
            local reveal=dialog.White.reply
            dialog.White=nil
            setupAbilityPlays()
            reveal(nil,1)
            assert(not active() and #history()==0)
            noPublicDemand()
        """)

    def test_handing_the_presidency_on_after_a_pass_advances_once(self):
        self.vm.execute("""
            demand() vote('JJJJJN')
            assert(votePassed and active().round==1)
            shxPresidentMoved('White')
            assert(active().round==1)
            shxPresidentMoved('Orange')
            shxPresidentMoved('Yellow')
            assert(active().round==2 and dialog.White and #history()==1)
            answer('White','Downvote')
            assert(hasText('Red','Downvote'))
            noPublicDemand()
        """)

    def test_runoff_never_consumes_an_extra_round_or_allows_a_new_demand(self):
        for late in (False, True):
            for final in (False, True):
                with self.subTest(late=late, final=final):
                    self.setUp()
                    self.vm.execute("""
                        demand()
                        if %s then
                            shxNextGovernment() answer('White','Upvote')
                            shxNextGovernment() answer('White','Upvote')
                        end
                        local round=active().round
                        vote('JJNNNN')
                        if %s then fire(5) reload() end
                        assert(runoffResolve('Green')) tick()
                        assert(active().round==round and active().demand=='Upvote' and active().voted)
                        assert(#history()==1 and objects.a0af64)
                        vote('JJJJNN')
                        assert(#history()==2 and history()[2].revote and history()[2].round==round)
                        movePlacards('Brown',true) tick()
                        if round==3 then assert(not active() and #effects==6)
                        else assert(active().round==2 and dialog.White) end
                        noPublicDemand()
                    """ % (str(final).lower(), str(late).lower()))

    def test_early_manual_tracker_move_and_runoff_count_once(self):
        self.vm.execute("""
            demand() vote('JJNNNN')
            tracker=1 fire(5)
            assert(active().round==2 and tracker==1)
            local stale=dialog.White.reply
            assert(runoffResolve('Green'))
            stale('Downvote')
            assert(active().round==1 and active().demand=='Upvote' and tracker==1)
            vote('JJNNNN') fire(5)
            assert(active().round==2 and history()[2].round==1 and history()[2].revote)
        """)

    def test_two_hotseat_demands_from_one_caster_queue_privately(self):
        self.vm.execute("""
            shared() demand('White','Red') demand('White','Brown','Downvote')
            shxNextGovernment()
            assert(dialog.White.msg:find('Red') and not dialog.Brown)
            answer('White','Downvote')
            assert(dialog.White.msg:find('Brown') and not dialog.Red)
            answer('White','Upvote')
            changeSeat('Red') assert(layout.shxDemand:find('Downvote') and not layout.shxDemand:find('Upvote'))
            changeSeat('Brown') assert(layout.shxDemand:find('Upvote') and not layout.shxDemand:find('Downvote'))
            noPublicDemand()
        """)

    def test_mimic_independent_markers_and_no_duplicate_for_an_existing_pair(self):
        self.vm.execute("""
            demand() demand('Brown','Red','Downvote')
            assert(active(2).copy and active(2).marker=='copy1' and #effects==5)
            assert(hasText('Red','White demands Upvote') and hasText('Red','Brown demands Downvote'))
            shxBlackmailedClick(objects.copy1,'Brown',true)
            assert(not objects.copy1 and active() and not active(2))
            play(black) answer('White','Red') assert(not active(2) and not dialog.White)
            shxNextGovernment() assert(dialog.White and not dialog.Brown)
            topdeck=true shxNextGovernment() assert(active().round==2)
            noPublicDemand()
        """)

    def test_legacy_selection_and_payment_even_if_the_helper_is_not_the_caster(self):
        self.vm.execute("""
            edition='blackmailer-one-vote'
            tool('Blackmailer','Green') answer('Green','White') answer('Green','Red')
            answer('White','Upvote') vote('JJNNNN')
            assert(not active() and pending().stage=='pay' and dialog.Red and shxBlackmailDue())
            assert(#effects==6 and #history()==1)
            answer('Red',2)
            assert(not shxBlackmailDue() and savedAbilityPlays().free.BRed=='White')
            assert(runoffPending() and not dialog.Green)
            noPublicDemand()
        """)

    def test_empty_hand_and_no_payment_deadlock_in_either_print(self):
        self.vm.execute("""
            clearHand('Red') demand()
            vote('JJNNNN') fire(5)
            assert(not dialog.Red and active().round==2)
            shxBlackmailedClick(objects.a0af64,'White',true)
            edition='blackmailer-one-vote'
            demand() vote('JJNNNN')
            assert(runoffPending() and not shxBlackmailDue() and not dialog.Red)
        """)

    def test_fixed_deck_manual_vote_and_independent_private_choice(self):
        self.vm.execute("""
            objects.a0af10=nil
            objects.a0ae64.description='Target another player. They gain the [40E0D0]Blackmailed [FFFFFF]effect.'
            options.scriptedVoting=false
            demand() assert(active() and not pending())
            play(conspire) answer('White','Red')
            answer('White','No') answer('Red','No')
            assert(not pending() and active())
            shxNextGovernment()
            assert(active().round==2 and #history()==1 and not history()[1].vote)
            noPublicDemand()
        """)
