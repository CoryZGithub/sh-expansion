"""Run the actual SHStats object with in-memory TTS controls and HTTP replies."""
import unittest

from expansion import PUBLIC_STATS_ONLY, SCOREBOARD, script_files
from test_runoff import LuaRuntime


TABLE = r"""
local function noop() end
self = {
  getName = function() return 'Secret Hitler Scoreboard' end,
  getGMNotes = function() return notes end,
  setDescription = function(v) description = v end,
  clearButtons = function() buttons = {} end,
  createButton = function(b) table.insert(buttons,b) end,
  createInput = noop, clearInputs = noop, setLock = noop, setPositionSmooth = noop
}
function getAllObjects() return {self} end
function stringColorToRGB(color) return color end
function broadcastToAll(text) lastMessage = text end
function label(text)
  for _,b in ipairs(buttons) do if b.label == text then return true end end
  return false
end
function click(name, color)
  for _,b in ipairs(buttons) do
    if b.click_function == name then return _G[name](self, color or 'White') end
  end
  error('No button for ' .. name)
end

MOD_NAME = 'Secret Hitler: CE'
Global = {getVar = function(k) return _G[k] end, getTable = function(k) return _G[k] end}
function seat(n, hotseat)
  players, roles, connected, Player = {}, {}, {}, {}
  for i=1,n do
    local color = COLORS[i]
    local p = {host = i == 1, admin = i == 1, promoted = i == 2, print = noop,
               steam_id = 'fixture' .. (hotseat and 1 or i), steam_name = 'A & B+#' .. i}
    players[i], connected[i], Player[color] = color, p, p
    roles[color] = i==1 and 'hitler' or i==2 and 'fascist' or 'liberal'
  end
  Player.getPlayers = function() return connected end
end
function getSeatedPlayers() return players end
Wait = {time = function(f, delay) timer = f end}
Timer = {destroy = noop, create = function(opts) changed = _G[opts.function_name] end}
JSON = {
  decode = function(data) assert(type(data) == 'table') return data end,
  encode = function(data) return data end
}
gets, posts = {}, {}
WebRequest = {
  get = function(url, cb) table.insert(gets, {url=url, cb=cb}) end,
  post = function(url, form, cb) table.insert(posts, {url=url, form=form, cb=cb}) end
}
function reply(request, body, status)
  request.cb({is_done=true, is_error=status==0, response_code=status or 200, text=body})
end
function row(name)
  return {steam_name=name, total_games=10, total_wins=7,
          liberal_games=6, liberal_wins=4, fascist_games=3, fascist_wins=2,
          hitler_games=1, hitler_wins=1, gamble_attempts=0, gamble_successes=0}
end
function ranking(name) return {users={{fixture1=row(name)}}} end
function multiplayer(count)
  started = true
  seat(count)
  onLoad('')
  gameState.startTime = os.time() - 60
end
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class ScoreboardTests(unittest.TestCase):
    def new_board(self):
        vm = LuaRuntime()
        vm.execute(script_files()[1][SCOREBOARD].read_text(encoding="utf-8"))
        vm.execute(TABLE)
        return vm

    def test_public_rankings_do_not_identify_local_players_or_submit_results(self):
        for seats, shared, marker in ((1, False, ""), (10, True, ""), (10, False, PUBLIC_STATS_ONLY)):
            with self.subTest(seats=seats, hotseat=shared, marker=marker):
                vm = self.new_board()
                vm.globals().notes = marker
                vm.globals().count = seats
                vm.globals().shared = shared
                vm.execute(r"""
                    seat(count, shared)
                    started = true
                    onLoad('')
                    assert(#gets == 1 and gets[1].url ==
                      'https://shstats.herokuapp.com/api/users?game_type=expansion&num_players=10&season=2&date_range=Any&sort_by=total_wr')
                    assert(label('Overall Leaderboard') and label('Loading...') and label('Refresh'))
                    reply(gets[1], ranking('First'))
                    assert(label('1. First') and label('70%'))
                    click('handleChangeViewToLeaderLib')
                    assert(gets[2].url:find('sort_by=liberal_wr',1,true))
                    reply(gets[2], ranking('Second'))
                    assert(label('1. Second') and label('66%'))
                    click('handleChangeViewToLeaderFas')
                    assert(gets[3].url:find('sort_by=fascist_wr',1,true))
                    reply(gets[3], ranking('Third'))
                    assert(label('1. Third') and label('75%'))
                    click('handleChangeViewToMisc')
                    assert(gets[4].url:find('/api/games?',1,true))
                    reply(gets[4], {stats={{num_players=8, total_games=0, liberal_wins=0,
                                            liberal_wins_policy=0, fascist_wins_policy=0}}})
                    assert(label('8 players:') and label('-'))
                    assert(onSave()=='' and next(gameState.sessionPlayers)==nil)
                    handleLookupSelf(nil,'White')
                    lookupPlayer()
                    getStats()
                    postGame()
                    updateGameResults()
                    postGamble({steam_id='fixture1',gamble_result='win'})
                    handleRecordLibWinPolicy(nil,'White')
                    assert(#posts==0 and #gets==4 and not gameState.isRecorded)
                    for _,req in ipairs(gets) do
                      assert(not req.url:find('steam_') and not req.url:find('fixture'))
                    end
                """)

    def test_multiplayer_lobby_activates_seated_stats_and_lookup(self):
        self.new_board().execute(r"""
            seat(1)
            onLoad('')
            assert(label('Overall Leaderboard'))
            seat(8)
            onPlayerChangeColor('Blue')
            changed()
            assert(#gets==3 and gets[2].url=='https://api.github.com/repos/sionar/shstats/releases/latest')
            assert(gets[3].url:find('/api/get_stats?game_type=expansion',1,true))
            assert(gets[3].url:find('A%20%26%20B%2B%23',1,true))
            assert(not gets[3].url:find('role') and not gets[3].url:find('fixture9'))
            assert(gameState.numPlayers==8 and gameState.hostId=='fixture1')
            assert(label('Overall\nLeaderboard') and label('Record Lib\nPolicy Win'))
            reply(gets[3], {users={fixture1=row('Player One')}})
            assert(label('Player One') and label('70%'))
            click('handleChangeViewToLeaderAll')
            click('handleChangeViewToLookup')
            handleChangeLookupName(nil,'White','A&B +#',false)
            click('handleLookup')
            assert(gets[5].url:find('/api/search?',1,true))
            assert(gets[5].url:find('&steam_name=A%26B%20%2B%23',1,true))
            reply(gets[5], {users={fixture1=row('Searched')}})
            assert(label('Searched') and label('Gamble Success Rate: -'))
            click('handleLookupSelf')
            assert(gets[6].url:find('steam_id=fixture1',1,true) and not gets[6].url:find('steam_name'))
            reply(gets[6], {}, 404)
            assert(label('Player not found') and not label('Searched'))
            click('handleChangeViewToMain')
            started = true
            checkStartedTimer()
            assert(gameState.isStarted and gameState.sessionPlayers.White.role == 'hitler')
            assert(#posts == 0)
        """)

    def test_a_running_save_loaded_alone_recovers_when_players_join(self):
        self.new_board().execute(r"""
            started = true
            seat(1)
            onLoad('')
            assert(label('Overall Leaderboard') and #gets==1)
            seat(10)
            table.remove(connected,6)
            Player.Blue.steam_id=''
            onPlayerChangeColor('Orange')
            changed()
            assert(label('Secret Hitler Statistics') and #gets==3)
            gameState.startTime = os.time()-60
            click('handleRecordLibWinPolicy')
            assert(#posts==0)
            Player.Blue.steam_id='fixture6'
            table.insert(connected,Player.Blue)
            changed = nil
            onPlayerChangeColor('Blue')
            changed()
            assert(gameState.isStarted and gameState.numPlayers==10)
            assert(gameState.sessionPlayers.Blue.steam_id=='fixture6' and isRecordable())
            assert(not compareVersions('0.10.0', '0.4.0'))
        """)

    def test_latest_request_wins_and_network_errors_leave_controls_usable(self):
        self.new_board().execute(r"""
            seat(10, true)
            onLoad('')
            click('handleChangeDateRange')
            assert(gets[2].url:find('date_range=1w',1,true))
            reply(gets[2], ranking('Current'))
            reply(gets[1], ranking('Old'))
            assert(label('1. Current') and not label('1. Old'))
            click('handleChangeNumPlayers')
            assert(gets[3].url:find('num_players=0',1,true))
            reply(gets[3], {users={}})
            assert(label('No games match these filters'))
            click('handleChangeSeason')
            assert(gets[4].url:find('season=0',1,true))
            reply(gets[4], 'denied', 0)
            for _,failure in ipairs({{503,'unavailable'}, {200,'html'}, {200,{}}}) do
              assert(label('SHStats unavailable. Check network access and retry.') and label('Refresh'))
              click('handleChangeViewToMain')
              reply(gets[#gets], failure[2], failure[1])
            end
            click('handleChangeViewToLeaderAll')
            reply(gets[#gets], ranking('Back'))
            assert(label('1. Back') and not label('Loading...'))
            handleChangeMinGamesValue(nil,'White','',false)
            handleChangeOffsetValue(nil,'White','',false)
            assert(statsSettings.offset==1 and statsSettings.minGames==0)
            assert(#posts==0)
        """)

    def test_seven_columns_share_one_response_and_preserve_the_selected_ranking(self):
        self.new_board().execute(r"""
            seat(10,true)
            onLoad('')
            click('handleChangeViewToLeaderLib')
            click('handleToggleLeaderboardStats')
            assert(label('Compact view') and label('Loading...') and #gets==2)
            local rows = {}
            for i=1,12 do rows[i]={user=row('Rank '..i)} end
            -- Remove one player using the selected role's games, not total games.
            rows[1].user.liberal_games = 1
            rows[1].user.liberal_wins = 0
            reply(gets[2], {users=rows})
            handleChangeMinGamesValue(nil,'White','2',false)
            handleChangeOffsetValue(nil,'White','2',false)
            assert(label('Ranks 2-11 of 11') and label('By Liberal win %'))
            assert(label('2. Rank 3') and label('11. Rank 12'))
            assert(label('Overall\nwin %') and label('Liberal\nwin %') and label('Fascist\n+ Hitler'))
            assert(label('Fascist\nonly') and label('Hitler\nonly'))
            local first, rates = {}, 0
            for _,b in ipairs(buttons) do
              if b.position[3]==-1.2 then table.insert(first,b.label) end
              if b.label:match('^%d+%%$') then rates=rates+1 end
            end
            assert(table.concat(first,'|')=='2. Rank 3|10|70%|66%|75%|66%|100%' and rates==50)
            click('handleToggleLeaderboardStats')
            assert(label('Show all stats') and label('Liberal Games') and not label('Hitler\nonly'))
            assert(label('2. Rank 3') and label('6') and label('66%') and not label('75%'))
            assert(#gets==2 and #posts==0 and statsSettings.view=='leaderLib')
            assert(statsSettings.minGames==2 and statsSettings.offset==2)
            click('handleToggleLeaderboardStats')
            click('handleChangeViewToLeaderFas')
            reply(gets[3], {users=rows})
            assert(label('Compact view') and label('By Fascist + Hitler win %'))
            assert(#gets==3 and #posts==0)
        """)

    def test_expanded_multiplayer_ranking_distinguishes_no_plays_from_no_wins(self):
        self.new_board().execute(r"""
            multiplayer(10)
            click('handleChangeViewToLeaderAll')
            local onlyLib = row('Player')
            onlyLib.total_games,onlyLib.total_wins=6,0
            onlyLib.liberal_wins=0
            onlyLib.fascist_games,onlyLib.fascist_wins=0,0
            onlyLib.hitler_games,onlyLib.hitler_wins=0,0
            reply(gets[3], {users={{fixture1=onlyLib}}})
            click('handleToggleLeaderboardStats')
            local values = {}
            for _,b in ipairs(buttons) do
              if b.position[3]==-1.2 then table.insert(values,b.label) end
            end
            assert(table.concat(values,'|')=='1. Player|6|0%|0%|-|-|-')
            assert(#gets==3 and #posts==0)
            assert(onSave().ss.showAllStats)
            handleChangeOffsetValue(nil,'White','6',false)
            assert(label('Set Starting Rank to 1 or lower'))
            handleChangeMinGamesValue(nil,'White','7',false)
            assert(label('No players meet Min Games'))
        """)

    def test_multiplayer_record_update_and_gambler_use_original_service(self):
        self.new_board().execute(r"""
            multiplayer(10)
            assert(#gets==2 and #posts==0)
            reply(gets[1], {tag_name='0.4.0'})
            click('handleRecordFasWinHitler', 'Orange')
            assert(#posts==0)
            click('handleRecordLibWinPolicy', 'Red')
            click('handleRecordFasWinHitler')
            assert(#posts==1 and posts[1].url==baseUrl .. 'games')
            local form = posts[1].form
            assert(form.submitter_id=='fixture1' and form.game_type=='expansion' and form.num_players==10)
            assert(form.winning_team=='liberal' and form.win_type=='policy')
            local seen={}
            for i=0,9 do
              seen[form['steam_id' .. i]] = form['role' .. i]
            end
            assert(seen.fixture1=='hitler' and seen.fixture2=='fascist' and seen.fixture3=='liberal')
            assert(not gameState.isRecorded)
            reply(posts[1], {game={id=42}})
            assert(gameState.isRecorded and gameState.gameId==42)
            click('handleRecordFasWinHitler')
            assert(#posts==2 and posts[2].url==baseUrl .. 'games/42')
            assert(posts[2].form.winning_team=='fascist' and posts[2].form.win_type=='hitler')
            reply(posts[2], {})
            assert(lastMessage:find('updated'))
            postGamble({steam_id='fixture7',gamble_result='lose'})
            assert(#posts==3 and posts[3].url==baseUrl .. 'gamble/')
            assert(posts[3].form.steam_id=='fixture7' and posts[3].form.gamble_result=='lose')
        """)

    def test_failed_recording_can_be_retried_without_a_bogus_update(self):
        self.new_board().execute(r"""
            multiplayer(8)
            reply(gets[1], {tag_name='0.5.0'})
            click('handleRecordLibWinHitler')
            assert(#posts==0)
            reply(gets[1], {tag_name='0.4.0'})
            gameState.startTime=os.time()
            click('handleRecordLibWinHitler')
            assert(#posts==0)
            gameState.startTime=os.time()-60
            click('handleRecordLibWinHitler')
            assert(posts[1].form.num_players==8)
            reply(posts[1], 'bad gateway', 502)
            assert(not gameState.isRecorded)
            click('handleRecordFasWinPolicy')
            assert(posts[2].url==baseUrl .. 'games')
            reply(posts[2], {game={id=9}},201)
            assert(gameState.isRecorded and gameState.gameId==9)
            seat(10,true)
            postGamble({steam_id='fixture1',gamble_result='win'})
            click('handleRecordFasWinHitler')
            assert(#posts==2 and onSave()=='')
        """)


if __name__ == "__main__":
    unittest.main()
