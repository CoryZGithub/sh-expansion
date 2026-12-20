"""Exercise the real Global election path with public ballots and a deterministic clock."""
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / ".local" / "luatest"))
try:
    from lupa.lua52 import LuaRuntime
except ImportError:
    LuaRuntime = None


TABLE = """
started = true
Time = {time = 0}
players = {'White', 'Brown', 'Red', 'Orange', 'Yellow', 'Green'}
options.autoNotate = true
forcePres = 'Yellow'
local objects = {}
function getObjectFromGUID(guid) return objects[guid] end
function noop() end
function yes() return true end
Global = _G
Player = {}
broadcastToAll, smartBroadcastToColor, setNotes, refreshNotes, alwaysInit = noop, noop, noop, noop, noop
function stringColorToHex() return 'FFFFFF' end
function stringColorToRGB() return {1, 1, 1} end
allPolicyCardsKnown = yes
local function snapshot(v)
    if type(v) ~= 'table' then return v end
    local copy = {}
    for k,item in pairs(v) do copy[k] = snapshot(item) end
    return copy
end
JSON = {encode = snapshot, decode = snapshot}
noteTakerNotes, noteTakerCurrLine = {defaultLine()}, 1
local timers = {}
Wait = {
    time = function(f, delay)
        timers[delay] = timers[delay] or {}
        table.insert(timers[delay], f)
    end,
    frames = noop,
    stop = noop
}
function fire(t) for _, f in ipairs(timers[t] or {}) do f() end end
function reload()
    local snapshot = onSave()
    timers = {}
    disableVote, blockDraw, votePassed = false, false, false
    onLoad(snapshot)
end

objects.a0ae63 = {}
function removeRunoff() objects.a0ae63 = nil end
objects[PRESIDENT_GUID] = {seat = 'White', setVar = noop, getPositionSmooth = function() return nextSeat end}
objects[CHANCELOR_GUID] = {seat = 'Brown'}
function previous(p, c)
    objects[PREV_PRESIDENT_GUID] = {seat = p}
    objects[PREV_CHANCELOR_GUID] = {seat = c}
end
function closestPlayer(object) return object and object.seat end
function giveObjectToPlayer(object, seat)
    if object == objects[PRESIDENT_GUID] then nextSeat = nil end
    object.seat = seat
end
function getPlayerPosRotVectors(seat) return {pos = seat} end
tracker, rounds, deals, resets = 0, 0, 0, 0
objects[ELECTION_TRACKER_GUID] = {
    getPosition = function() return {x = tracker * electionTrackerMoveX,y=1,z=-9} end,
    getPositionSmooth = function() return motion end,
    setPositionSmooth = function(v) tracker=v[1]/electionTrackerMoveX motion=nil end,
    translate = function(delta) tracker=tracker+delta[1]/electionTrackerMoveX end
}
objects.timer={tag='Counter',Counter={
    getValue=function() return 12-rounds end,
    increment=function() rounds=rounds-1 end
}}
function expansionCounters(snapshot)
    if snapshot then snapshot.timer=12-rounds end
    rounds=rounds+1
end
function startLuaCoroutine(_, name)
    assert(name == 'waitReturnVoteCardsCoroutine')
    resets = resets + 1
end
function card()
    local c = {is_face_down = true}
    c.flip = function() c.is_face_down = not c.is_face_down end
    c.getPosition = function() return {x = c.out and 12 or 0, y = 0, z = 0} end
    c.deal = function() deals = deals + 1 c.out = false end
    return c
end
for _, p in ipairs(players) do
    Player[p] = {getPlayerHand = function() return {pos_x=0, pos_y=0, pos_z=0} end}
    jaCardGuids[p], neinCardGuids[p] = 'J' .. p, 'N' .. p
    objects['J' .. p], objects['N' .. p] = card(), card()
end
function vote(ballots)
    for i, p in ipairs(players) do
        local c = objects[ballots:sub(i,i) .. p]
        c.out, c.is_face_down = true, true
    end
    startVoteCheck()
end
function targets() return table.concat(runoffTargets(), ',') end
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class RunoffTests(unittest.TestCase):
    @staticmethod
    def new_table():
        vm = LuaRuntime()
        vm.execute((ROOT / "tts/Global/global.lua").read_text(encoding="utf-8"))
        vm.execute(TABLE)
        return vm

    def setUp(self):
        self.vm = self.new_table()

    def test_ballots_return_normally_without_a_runoff_deadline(self):
        self.vm.execute("""
            assert(runoffBeforeVoting())
            vote('JJJNNN')
            assert(runoffPending() and tracker==0 and rounds==0)
            drawThree(nil,'White') topdeckCard(nil,'White')
            assert(not blockDraw and not topdeck)
            fire(5) fire(5) fire(10)
            assert(deals==12 and tracker==1 and rounds==1 and resets==0)
            assert(getPres()=='Yellow' and not forcePres and runoffBeforeVoting())
            assert(targets()=='Red,Orange,Yellow,Green')
        """)

    def test_late_runoff_restores_ticket_tracker_counters_and_succession(self):
        self.vm.execute("""
            vote('JJNNNN') fire(5) reload() Time.time=360
            assert(runoffResolve('Green') and getPres()=='White' and getChan()=='Green')
            assert(rounds==0 and tracker==0 and deals==12 and forcePres=='Yellow')
            assert(noteTakerNotes[1].result:find('Runoff'))
            assert(runoffResolve('Red') and getChan()=='Red')
            assert(rounds==0 and tracker==0 and deals==12 and runoffRevoting())
            vote('JJNNNN') fire(5)
            assert(rounds==1 and tracker==1 and getPres()=='Yellow')
        """)

    def test_previous_placards_and_living_players_still_limit_eligibility(self):
        self.vm.execute("""
            previous('Red','Orange')
            vote('NNNNJN')
            assert(targets()=='Yellow,Green')
            -- With only five living players the last president may run.
            playerStatus.Green=5
            assert(targets()=='Red,Yellow')
            assert(not runoffResolve('White') and not runoffResolve('Brown'))
            assert(not runoffResolve('Orange'))
            fire(5)
            tracker=0 rounds=7
            getObjectFromGUID(PRESIDENT_GUID).seat='White'
            assert(runoffResolve('Red') and tracker==0 and rounds==7)
        """)

    def test_manual_correction_preserves_shortlist_and_never_moves_tracker(self):
        self.vm.execute("""
            vote('JJNNNN')
            tracker=1
            getObjectFromGUID(PRESIDENT_GUID).seat='Orange'
            fire(5) reload() fire(5)
            assert(targets()=='Red,Orange,Yellow,Green' and not runoffPending())
            assert(runoffResolve('Green') and getChan()=='Green')
            assert(getPres()=='Orange' and tracker==1 and rounds==0)
        """)

    def test_runoff_replaces_in_flight_motions(self):
        self.vm.execute("""
            vote('JJNNNN') fire(5)
            getObjectFromGUID(PRESIDENT_GUID).seat='White'
            nextSeat='Yellow'
            tracker=0.35 motion={x=electionTrackerMoveX,y=1,z=-9}
            assert(runoffResolve('Green'))
            assert(not motion and tracker==0 and not nextSeat)
            assert(getPres()=='White' and getChan()=='Green' and rounds==0)
        """)

    def test_manual_tracker_target_is_preserved_during_motion(self):
        self.vm.execute("""
            vote('JJNNNN') fire(5)
            motion={x=electionTrackerMoveX*2,y=1,z=-9}
            assert(runoffResolve('Green') and motion.x==electionTrackerMoveX*2)
        """)

    def test_an_upvoter_can_replace_the_nominee_only_after_a_failure(self):
        self.vm.execute("""
            vote('NNNJJJ')
            assert(targets()=='Red,Orange,Yellow,Green' and runoffResolve('Yellow'))
            assert(getPres()=='White' and getChan()=='Yellow' and not runoffResolve('Yellow'))
        """)
        self.new_table().execute("""
            vote('NNJJJJ')
            assert(votePassed and targets()=='' and not runoffResolve('Green'))
        """)

    def test_early_revote_and_pass_ignore_stale_timers(self):
        self.vm.execute("""
            vote('JJNNNN')
            assert(runoffResolve('Orange') and getPres()=='White' and deals==12)
            assert(runoffBeforeVoting() and runoffRevoting())
            vote('JJJJNN')
            fire(5) fire(10)
            assert(votePassed and disableVote and not runoffBeforeVoting())
            assert(rounds==0 and tracker==0 and deals==12 and forcePres=='Yellow')
            assert(voteNotebook:find('Vote fails') and voteNotebook:find('Vote passes'))
            assert(voteNotebook:find('Brown') and lastVote:find('Orange'))
            assert(noteTakerNotes[1].result:find('Runoff'))
            reload() assert(votePassed and not runoffRevoting())
        """)

    def test_second_failure_cannot_chain_across_a_save(self):
        self.vm.execute("""
            vote('JJNNNN') reload() assert(runoffResolve('Green'))
            reload() assert(runoffRevoting() and not disableVote)
            vote('NNNNNN') assert(targets()=='' and not runoffResolve('Red'))
            reload() fire(5) fire(5)
            assert(not disableVote and deals==24 and not runoffPending())
            assert(rounds==1 and tracker==1 and getPres()=='Yellow')
            assert(noteTakerNotes[2].color2=='Green' and noteTakerNotes[2].result:find('Downvoted'))
            assert(targets()=='' and not runoffResolve('Red'))
        """)

    def test_decider_can_turn_either_tie_into_a_pass(self):
        for prepare in ("", "assert(runoffResolve('Orange')) vote('JJJNNN')"):
            with self.subTest(prepare=prepare):
                self.new_table().execute(f"""
                    vote('JJJNNN')
                    {prepare}
                    votePassed, blockDraw=true,false
                    fire(5) fire(10)
                    assert(votePassed and disableVote and not blockDraw and not runoffPending())
                    assert(tracker==0 and rounds==0 and getPres()=='White' and not runoffResolve('Red'))
                """)

    def test_manual_tracker_is_never_changed(self):
        self.vm.execute("""
            options.autoNotate=false
            vote('NNNNNN') fire(5)
            assert(deals==12 and tracker==0 and rounds==1)
            tracker=1
            assert(runoffResolve('Red') and tracker==1 and rounds==0)
        """)

    def test_dont_advance_on_top_of_a_manual_change(self):
        for change in ("tracker=1", "votePassed=true", "getObjectFromGUID(CHANCELOR_GUID).seat='Red'"):
            with self.subTest(change=change):
                self.new_table().execute(f"""
                    vote('JJJNNN')
                    {change}
                    fire(5)
                    assert(rounds==0 and tracker<=1 and not runoffPending())
                """)

    def test_original_table_keeps_its_normal_election_path(self):
        self.vm.execute("""
            removeRunoff() vote('JJNNNN')
            assert(not runoffPending() and not runoffResolve('Red'))
            assert(tracker==1 and rounds==1 and resets==1)
        """)


if __name__ == "__main__":
    unittest.main()
