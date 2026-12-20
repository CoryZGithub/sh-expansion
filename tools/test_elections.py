"""Replay ten-seat elections, including out-of-order TTS physics callbacks."""
import unittest

from expansion import PRACTICE_GUID, script_files
from test_runoff import LuaRuntime, ROOT, TABLE


TEN_SEATS = """
forcePres = nil
_G.objects = objects
players = MAIN_PLAYABLE_COLORS
for _,p in ipairs(players) do
    local ja,nein = 'J'..p,'N'..p
    jaCardGuids[p],neinCardGuids[p] = ja,nein
    objects[ja],objects[nein] = card(),card()
    for _,guid in ipairs({ja,nein}) do
        local c = objects[guid]
        c.guid,c.tag,c.getGUID = guid,'Card',function() return guid end
    end
    Player[p] = {
        host=true,steam_id='local',broadcast=noop,
        getPlayerHand=function() return {pos_x=0,pos_y=0,pos_z=0} end,
        getHandObjects=function() return {objects[ja],objects[nein]} end
    }
end
function place(ballots)
    for i,p in ipairs(players) do
        local c = objects[ballots:sub(i,i)..p]
        if c then c.out,c.is_face_down = true,true end
    end
end
-- A rescheduled check belongs to the next tick, even if the delay is unchanged.
local serial,pending = 0,{}
function Wait.time(f,delay)
    serial=serial+1
    pending[serial]={f=f,delay=delay}
    return serial
end
function Wait.stop(id) pending[id]=nil end
function tick(delay)
    for id=1,serial do
        local t=pending[id]
        if t and t.delay==delay then pending[id]=nil t.f() end
    end
end
function ballot(id) return objects[id] end
function checkRound(admin)
    local result
    local function receive(s) assert(not result) result=s end
    assert(onChat('RoundCheck',{admin=admin,print=receive})==false)
    return assert(result)
end
"""


POLICIES = """
options.security=false
options.liberalCards,options.fascistCards,options.greyCards=5,12,0
local marker=objects[ELECTION_TRACKER_GUID]
marker.setRotationSmooth=noop
marker.setPositionSmooth=function(v)
    assert(v==electionTrackerOrgPos)
    tracker=0
end
displayBannerCard,testReadyToLock=noop,noop
function startLuaCoroutine(_,name) return _G[name]() end
function zone(id,contents)
    objects[id]={guid=id,getObjects=function() return contents end}
    return objects[id]
end
function tile(id,kind)
    return {tag='Card',guid=id,description=kind,getDescription=function() return kind end}
end
function pile(id,contents)
    return {tag='Deck',guid=id,getObjects=function() return contents end}
end
local draw={}
function government(side,grey)
    -- Ten people voted. The President drew three and two discards merged.
    vote('JJJJJJNNNN')
    assert(votePassed)
    lastPres,lastChan,blockDraw=getPres(),getChan(),true
    tracker=1
    previous('Pink','Teal')
    local liberal=side=='Liberal'
    track=liberal and liberal_zone_guids or fascist_zone_guids
    for _,id in ipairs(track) do zone(id,{}) end
    local kind=liberal and LIBERALPOLICY_STRING or FASCISTPOLICY_STRING
    if grey then options.greyCards=1 kind=GREYPOLICY_STRING end
    enacted=tile('enacted',kind)
    unused=tile('unused',NOTUSED_STRING)
    for i=1,5-(kind==LIBERALPOLICY_STRING and 1 or 0) do
        table.insert(draw,tile('L'..i,LIBERALPOLICY_STRING))
    end
    for i=1,10-(kind==FASCISTPOLICY_STRING and 1 or 0) do
        table.insert(draw,tile('F'..i,FASCISTPOLICY_STRING))
    end
    discards={tile('d1',FASCISTPOLICY_STRING),tile('d2',FASCISTPOLICY_STRING)}
    discard=pile('discard',discards)
    zone(DRAW_ZONE_GUID,{pile('draw',draw)})
    zone(DISCARD_ZONE_GUID,{discard})
end
function verifyRound()
    assert(tracker==0 and rounds==1 and deals==20)
    assert(getPres()=='Brown' and getChan()=='Brown')
    assert(objects[PREV_PRESIDENT_GUID].seat=='White')
    assert(objects[PREV_CHANCELOR_GUID].seat=='Brown')
    assert(not disableVote and not votePassed and not blockDraw)
end
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class ElectionTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute((ROOT / "tts/Global/global.lua").read_text(encoding="utf-8"))
        self.vm.execute(TABLE + TEN_SEATS)

    def test_missed_last_drop_and_duplicate_callbacks(self):
        self.vm.execute("""
            place('JJJJJNNNN-')
            onObjectLeaveZone({type='Hand'},ballot('JWhite'))
            tick(1)
            assert(voteNotes:find('Waiting on.+Pink') and not disableVote)
            ballot('NPink').out=true -- no callback
            tick(1)
            assert(runoffPending() and tracker==0 and not voteWaitId)
            onObjectDrop('Pink',ballot('NPink'))
            onObjectRotate(ballot('NPink'))
            tick(1) tick(5) tick(5)
            assert(tracker==1 and rounds==1 and deals==20)
            assert(getPres()=='Brown' and getChan()=='Brown')
        """)

    def test_public_vote_distance_and_draw_button_are_preserved(self):
        self.vm.execute("""
            place('JJJJJJNNNN')
            local chosen,unused = ballot('JWhite'),ballot('NWhite')
            -- A ballot right on the boundary is still private.
            chosen.getPosition=function() return {x=8,y=0,z=0} end
            startVoteCheck()
            assert(not votePassed and votes.White==0)
            -- The other card is far from center but still in a wide hand.
            unused.out=true unused.is_face_down=false
            unused.getZones=function() return {{type='Hand'}} end
            chosen.getPosition=function() return {x=12,y=0,z=0} end
            lastPres,lastChan='Green','Pink'
            tick(1)
            assert(votePassed and votes.White==1 and not unused.is_face_down)
            assert(lastPres=='Green' and lastChan=='Pink')
            function getDeckFromZoneByGUID(id)
                assert(id==DRAW_ZONE_GUID)
                return {getObjects=function() return {1,2,3,4} end,
                    deal=function(n,who) assert(n==3 and who=='White') end}
            end
            drawThree(nil,'White')
            assert(lastPres=='White' and lastChan=='Brown' and blockDraw)
        """)

    def test_roundcheck_is_private_and_does_not_tally_or_schedule(self):
        self.vm.execute("""
            broadcastToAll,setNotes=function() error('broadcast') end,function() error('notes') end
            place('JJJJJJNNNN')
            local answer=checkRound(true)
            assert(answer:find('10/10') and not answer:find('Ja') and not answer:find('Nein'))
            assert(not disableVote and not votePassed and not voteWaitId and not policyWaitId)
            assert(ballot('JWhite').is_face_down and tracker==0 and rounds==0)
            assert(not checkRound(false):find('President'))
            ballot('NPink').held_by_color='Pink'
            assert(checkRound(true):find('Pink held'))
            assert(not voteWaitId and not policyWaitId)
        """)

    def test_report_explains_a_manual_change(self):
        self.vm.execute("""
            vote('JJJJJNNNNN')
            assert(checkRound(true):find('five seconds'))
            objects[CHANCELOR_GUID].seat='Green'
            tick(5)
            assert(checkRound(true):find('Chancellor moved'))
            assert(rounds==0 and tracker==0 and deals==20 and getPres()=='White')
        """)

    def test_status_change_finishes_vote_and_skips_ineligible_seats(self):
        self.vm.execute("""
            place('J-NNNNNNNN')
            onObjectDrop('White',ballot('JWhite')) tick(1)
            assert(not runoffPending())
            playerStatus.Brown=5
            playerStatus.Red=3
            playerStatus.Orange=4
            refreshStatusButtons()
            tick(1) tick(5)
            assert(getPres()=='Orange' and getChan()=='Orange' and tracker==1)
        """)

    def test_incomplete_and_withdrawn_vote(self):
        self.vm.execute("""
            place('JJJJJJNNNN')
            local pink=ballot('NPink')
            pink.held_by_color='Pink'
            onObjectDrop('Pink',pink) tick(1)
            assert(not votePassed and voteWaitId)
            pink.held_by_color=nil pink.is_face_down=false
            onObjectRotate(pink) tick(1)
            assert(not votePassed and voteWaitId)
            pink.is_face_down=true ballot('JPink').out=true
            tick(1)
            assert(not votePassed and voteWaitId)
            returnVoteCardsToHand() tick(1)
            assert(not voteWaitId and not disableVote and tracker==0)
            place('JJJJJJNNNN')
            onObjectRotate(pink) tick(1)
            assert(votePassed and not voteWaitId)
        """)

    def test_empty_and_manual_votes_cannot_advance(self):
        self.vm.execute("""
            for _,p in ipairs(players) do playerStatus[p]=5 end
            assert(not nextPres('Pink'))
            createVoteWait() tick(1) tick(5)
            assert(not voteWaitId and not disableVote and tracker==0 and rounds==0)
            for _,p in ipairs(players) do playerStatus[p]=1 end
            options.scriptedVoting=false
            place('NNNNNNNNNN')
            onObjectDrop('White',ballot('NWhite')) startVoteCheck() tick(1) tick(5)
            assert(not voteWaitId and not disableVote and tracker==0 and rounds==0)
        """)

    def test_successor_dies_during_special_election(self):
        self.vm.execute("""
            forcePres='White'
            playerStatus.White=6
            options.expansionOptionStatus=2
            movePlacards('Yellow',false)
            assert(getPres()=='Pink' and getChan()=='Pink' and not forcePres)
            options.expansionOptionStatus=0
            assert(nextPres('Pink')=='Brown')
        """)

    def test_covered_marker_does_not_hide_the_next_policy(self):
        self.vm.execute(POLICIES + """
            government('Liberal')
            local first=table.remove(draw,1)
            lastLiberalPlayed=1
            zone(track[1],{first,unused})
            local z=zone(track[2],{enacted})
            onObjectEnterScriptingZone(z,enacted) tick(1)
            assert(lastLiberalPlayed==2)
            verifyRound()
            zone(track[1],{unused,first})
            onObjectDrop('Brown',enacted) tick(1)
            assert(#getPolicyCardStatus(false).liberalNotUsedList==0)
            verifyRound()
        """)

    def test_late_discard_merge_after_face_up_policy(self):
        self.vm.execute(POLICIES + """
            government('Fascist')
            zone(track[1],{unused})
            zone(track[2],{enacted})
            zone(DISCARD_ZONE_GUID,discards)
            onObjectDrop('Brown',enacted) tick(1)
            assert(lastFascistPlayed==0 and tracker==1 and rounds==0)
            local answer=checkRound(true)
            assert(answer:find('17/17') and answer:find('Discards need to merge'))
            assert(not answer:find('Fascist') and not answer:find('Liberal') and not policyWaitId)
            zone(DISCARD_ZONE_GUID,{discard})
            onObjectEnterContainer(discard,discards[2]) tick(1)
            assert(lastFascistPlayed==2)
            verifyRound()
        """)

    def test_topdeck_resets_tracker_without_a_second_advance(self):
        self.vm.execute(POLICIES + """
            government('Liberal')
            objects[PREV_PRESIDENT_GUID],objects[PREV_CHANCELOR_GUID]=nil,nil
            topdeck,tracker=true,3
            zone(track[1],{unused})
            zone(track[2],{enacted})
            assert(checkRound(true):find('Topdeck'))
            onObjectDrop('White',enacted) tick(1)
            assert(tracker==0 and lastLiberalPlayed==2 and not topdeck)
            assert(rounds==0 and getPres()=='White' and getChan()=='Brown')
        """)

    def load_practice(self):
        self.vm.execute("""
            objects.a0ae69={}
            unpack=table.unpack
            function getSeatedPlayers() return players end
            Player.getPlayers=getSeatedPlayers
            Turns={turn_color='White'}
            function Global.getTable(k) return _G[k] end
            function Global.call(name,v) return _G[name](v) end
            function forceObjectToPlayer(o,color)
                if o.tag=='Card' then o.out,o.is_face_down=true,true else o.seat=color end
            end
        """)
        self.vm.execute(script_files(practice=True)[1][PRACTICE_GUID].read_text(encoding="utf-8"))

    def test_practice_waits_for_ten_local_seats_without_a_setup_deadline(self):
        self.load_practice()
        self.vm.execute("""
            local ready
            function Global.getVar(k) return _G[k] end
            function Wait.condition(start,check,deadline)
                assert(not deadline)
                ready=check
            end
            local all=players
            players={'White'}
            onLoad('')
            assert(not ready())
            Time.time=90
            players=all
            Player.Pink.host=false
            assert(not ready())
            Player.Pink.host=true
            assert(ready())
        """)

    def test_practice_majority_uses_eligible_voters(self):
        self.load_practice()
        self.vm.execute("""
            shPracticeFail(nil,'White') tick(1) tick(5) tick(1.5)
            assert(tracker==1 and getPres()=='Brown' and not votePassed)
            playerStatus.Pink=5
            shPracticePass(nil,'White') tick(1)
            local n=0
            for _,v in pairs(votes) do if v==1 then n=n+1 end end
            assert(votePassed and votes.Pink==0 and n==5)
        """)

    def test_practice_is_local_only_and_casts_six_yes_votes(self):
        self.load_practice()
        self.vm.execute("""
            Player.Red.host=false
            shPracticePass(nil,'White') tick(1)
            assert(not votePassed and not voteWaitId)
            Player.Red.host=true
            shPracticePass(nil,'White') tick(1)
            local n=0
            for _,v in pairs(votes) do if v==1 then n=n+1 end end
            assert(votePassed and n==6)
        """)

    def test_revealing_grey_keeps_previous_progress_while_face_down(self):
        self.vm.execute(POLICIES + """
            government('Liberal',true)
            zone(track[1],{unused})
            zone(track[2],{table.remove(draw,1)})
            lastLiberalPlayed=2
            enacted.is_face_down=true
            zone(track[3],{enacted})
            onObjectDrop('Brown',enacted) tick(1)
            assert(lastLiberalPlayed==2 and rounds==0 and tracker==1)
            enacted.is_face_down=false
            onObjectRotate(enacted) tick(1)
            assert(lastLiberalPlayed==3)
            verifyRound()
        """)


if __name__ == "__main__":
    unittest.main()
