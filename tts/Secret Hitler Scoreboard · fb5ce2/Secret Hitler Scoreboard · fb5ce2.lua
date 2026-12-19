-- Bundled source SHStats/tts/Scoreboard.ttslua
-- Bundled source main.ttslua
------------------Constants
VERSION = '0.4.0'
DEBUG = false
COLORS = {'White', 'Red', 'Orange', 'Yellow', 'Green', 'Blue', 'Purple', 'Pink', 'Teal', 'Brown'}
START_POS = {['Secret Hitler: CE'] = {x = 100, y = 1.1, z = 8}, ['Secret Hitler: 55'] = {x = 0, y = 1.1, z = 70}}
CURRENT_SEASON = 2


------------------Variables
gameState = {
  gameType = 'expansion',
  isStarted = false,
  isRecorded = false,
  sessionPlayers = {},
  numPlayers = 0,
  startTime = 0,
  winningTeam = '',
  winType = '',
  hostId = '',
  hostName = '',
  gameId = ''
}
leaderboard = {}
overallStats = {}
stats = {}
statsSettings = {
  view = 'main',
  -- The Workshop save uses these filters. Its previous players are not imported.
  numPlayers = 10,
  gameType = 'expansion',
  season = CURRENT_SEASON,
  dateRange = 'Any',
  offset = 1,
  minGames = 0,
  showAllStats = false,
  isLatestVersion = true,
  lookupFound = false,
  lookupId = nil,
  lookupName = '',
  lookupStats = {}
}

-- The same linked script runs on every save. Hotseat shares one Steam ID.
-- Public leaderboards and aggregate stats need no player or session data.
local publicOnly
local waitingForPlayers = false
local function isLocalTable()
  if self.getGMNotes() == 'SHStats: public only' then return true end
  local connected = Player.getPlayers()
  if #connected < 2 then return true end
  local seen = {}
  for _,player in ipairs(connected) do
    local id = player.steam_id
    if not id or id == '' or id == '0' or seen[id] then return true end
    seen[id] = true
  end
  return false
end

------------------Events
function onLoad(saveString)
  if saveString ~= '' and not isLocalTable() then
    local save = JSON.decode(saveString)
    gameState = save['gs'] or gameState
    statsSettings = save['ss'] or statsSettings
  end
  gameState.isRecorded = false
  gameState.startTime = os.time()
  moveBoard()
  self.tooltip = false -- The tile's name popup covers the first two rows.
  self.setDescription('v ' .. VERSION .. '\nMade by Sionar')
  updatePlayers()
  if not gameState.isStarted then checkStarted() end
end

function onSave()
  if publicOnly or isLocalTable() then return '' end
  local save = {}
  save['gs'] = gameState
  save['ss'] = statsSettings
  local saveString = JSON.encode(save)
  return saveString
end

function onPlayerChangeColor(playerColor)
  -- A host can reopen a running save alone before the other players rejoin.
  if not gameState.isStarted or waitingForPlayers or (publicOnly and not isLocalTable()) then
    Timer.destroy('playerChangeColor')
    Timer.create({identifier='playerChangeColor', function_name='updatePlayers', delay=5})
  end
end

------------------onLoad Functions
function updatePlayers()
  local previous = publicOnly
  publicOnly = isLocalTable()
  gameState.isStarted = Global.getVar('started') or false
  gameState.sessionPlayers = {}
  waitingForPlayers = false
  if publicOnly then
    gameState.numPlayers, gameState.hostId, gameState.hostName = 0, '', ''
    if not previous then
      statsSettings.view = 'leaderAll'
      sendRequest()
    end
    return
  end
  if previous ~= false then
    updateHost()
    checkVersion()
    if previous then statsSettings.view = 'main' end
  end
  local roles = Global.getTable('roles') or {}
  local players = gameState.isStarted and Global.getTable('players') or getSeatedPlayers()
  for _,color in ipairs(players) do
    local p = Player[color]
    if p and p.steam_id and p.steam_id ~= '' and p.steam_id ~= '0' then
      gameState.sessionPlayers[color] = {steam_id = p.steam_id, role = roles[color] or '', steam_name = p.steam_name}
    else
      waitingForPlayers = true
    end
  end
  gameState.numPlayers = #players
  if statsSettings.view == 'main' or previous == nil then sendRequest() end
  broadcastToAll("Seated players updated", stringColorToRGB("Blue"))
end

function moveBoard()
  local globalName = Global.getVar('MOD_NAME')
  if globalName == 'Secret Hitler: CE' or globalName == 'Secret Hitler: 55' then
    local allObjs = getAllObjects()
    local numFound = 0
    for k,v in pairs(allObjs) do
      if v.getName() == 'Secret Hitler Scoreboard' then
        numFound = numFound + 1
      end
    end
    local xOffset = (numFound - 1) * 30
    self.setPositionSmooth({START_POS[globalName].x + xOffset, START_POS[globalName].y, START_POS[globalName].z})
    self.setLock(true)
  end
end

function updateHost()
  local allPlayers = Player.getPlayers()
  for i,v in ipairs(allPlayers) do
    if v.host then
      gameState.hostId = v.steam_id
      gameState.hostName = v.steam_name
      return
    end
  end
end

function checkStarted()
  Wait.time(checkStartedTimer, 5)
end

function checkStartedTimer()
  local isStarted = Global.getVar('started')
  if isStarted then
    gameState.isStarted = true
    updatePlayers()
  else
    checkStarted()
  end
end

function checkReset()
  Wait.time(checkResetTimer, 2)
end

function checkResetTimer()
  local isStarted = Global.getVar('started')
  if not isStarted and gameState.isRecorded then
    gameState.isRecorded = false
    gameState.isStarted = false
    gameState.startTime = os.time()
    gameState.gameId = ''
    checkStarted()
  else
    checkReset()
  end
end

------------------Main Functions
function toggleGameType()
  if gameState.gameType == 'vanilla' then
    gameState.gameType = 'expansion'
    statsSettings.gameType = 'expansion'
  else
    gameState.gameType = 'vanilla'
    statsSettings.gameType = 'vanilla'
  end
  sendRequest()
end

function toggleNumPlayers()
  if statsSettings.numPlayers < 10 and statsSettings.numPlayers >= 5 then
    statsSettings.numPlayers = statsSettings.numPlayers + 1
  elseif statsSettings.numPlayers == 10 then
    statsSettings.numPlayers = 0
  elseif statsSettings.numPlayers == 0 then
    statsSettings.numPlayers = 5
  end
  sendRequest()
end

function toggleSeason()
  if statsSettings.season == CURRENT_SEASON then
    statsSettings.season = 0
  else
    statsSettings.season = statsSettings.season + 1
  end
  sendRequest()
end

function toggleDateRange()
  if statsSettings.dateRange == 'Any' then
    statsSettings.dateRange = '1w'
  elseif statsSettings.dateRange == '1w' then
    statsSettings.dateRange = '1m'
  elseif statsSettings.dateRange == '1m' then
    statsSettings.dateRange = '3m'
  elseif statsSettings.dateRange == '3m' then
    statsSettings.dateRange = '6m'
  elseif statsSettings.dateRange == '6m' then
    statsSettings.dateRange = '1y'
  elseif statsSettings.dateRange == '1y' then
    statsSettings.dateRange = 'Any'
  end
  sendRequest()
end

function isRecordable()
  if publicOnly or isLocalTable() then return false end
  local currTime = os.time()
  if not gameState.isStarted then
    broadcastToAll('Error recording game: Game not started.', {1,0,0})
    return false
  elseif waitingForPlayers or gameState.numPlayers < 5 then
    broadcastToAll('Error recording game: Not enough players seated', {1,0,0})
    return false
  elseif currTime - gameState.startTime < 30 then
    broadcastToAll('Error recording game: You are trying to record a game too soon.', {1,0,0})
    return false
  elseif not statsSettings.isLatestVersion then
    broadcastToAll('Error recording game: There is a newer version of the Scoreboard available.', {1,0,0})
  else
    return true
  end
end

local recording = false
function recordGame(team, winType)
  if recording or not isRecordable() then return end
  gameState.winningTeam, gameState.winType = team, winType
  recording = true
  if not gameState.isRecorded then
    postGame()
  else
    updateGameResults()
  end
  renderView()
end

function sendRequest()
  if statsSettings.view == 'main' then
    getStats()
  elseif statsSettings.view == 'misc' then
    getOverallStats()
  elseif statsSettings.view == 'leaderAll' then
    getLeaderboard('total_wr')
  elseif statsSettings.view == 'leaderLib' then
    getLeaderboard('liberal_wr')
  elseif statsSettings.view == 'leaderFas' then
    getLeaderboard('fascist_wr')
  elseif statsSettings.view == 'lookup' then
    lookupPlayer()
  end
end

-- Bundled source main.ttslua
-- Bundled source requests.ttslua
baseUrl = 'https://shstats.herokuapp.com/api/'
githubUrl = 'https://api.github.com/repos/sionar/shstats/releases/latest'

local function succeeded(request)
  return request.is_done and not request.is_error and request.response_code >= 200 and request.response_code < 300
end

local function decodeReply(request)
  if not succeeded(request) then return nil end
  local ok, value = pcall(JSON.decode, request.text)
  if ok and type(value) == 'table' then return value end
end

function checkVersion()
  WebRequest.get(githubUrl, checkVersionCb)
end

function checkVersionCb(request)
  local response = decodeReply(request)
  if response and type(response.tag_name) == 'string' and response.tag_name:match('^%d+%.%d+%.%d+$') then
    local latestVersion = response.tag_name
    statsSettings.isLatestVersion = compareVersions(latestVersion, VERSION)
    if not statsSettings.isLatestVersion then
      Wait.time(function() broadcastToAll('There is a new version of Secret Hitler Scoreboard available. Games cannot be recorded from this Scoreboard.', stringColorToRGB('Red')) end, 5, 2)
    end
  end
end

function split(inputStr, sep)
  if sep == nil then
    sep = "%s"
  end
  local out = {}
  for str in string.gmatch(inputStr, "([^"..sep.."]+)") do
    table.insert(out, str)
  end
  return out
end

function compareVersions(latestVersion, thisVersion)
  local v1 = split(latestVersion, ".")
  local v2 = split(thisVersion, ".")
  for i=1,3 do
    local latest, current = tonumber(v1[i]) or 0, tonumber(v2[i]) or 0
    if latest ~= current then return current > latest end
  end
  return true
end

local function queryValue(value)
  return (tostring(value):gsub('[^%w%-._~]', function(c)
    -- TTS stores UTF-16. Leave non-ASCII characters intact for Unity's URL
    -- encoder, since string.byte would replace them with question marks.
    if string.unicode and string.unicode(c) > 127 then return c end
    return string.format('%%%02X', string.byte(c))
  end))
end

local function filters()
  return '?game_type=' .. statsSettings.gameType .. '&num_players=' .. statsSettings.numPlayers ..
         '&season=' .. statsSettings.season .. '&date_range=' .. statsSettings.dateRange
end

-- Render immediately, even when TTS is waiting for network permission. A late
-- response for a previous filter or leaderboard must not replace the new one.
local requestNumber = 0
local notice = ''
local function fetch(query, field, receive)
  requestNumber = requestNumber + 1
  local number, view = requestNumber, statsSettings.view
  notice = 'Loading...'
  renderView()
  WebRequest.get(baseUrl .. query, function(request)
    if number ~= requestNumber or view ~= statsSettings.view then return end
    local response = decodeReply(request)
    notice = ''
    if response and type(response[field]) == 'table' then
      receive(response[field])
    elseif view == 'lookup' and request.response_code == 404 then
      notice = 'Player not found'
    elseif view == 'lookup' and request.response_code == 400 then
      notice = 'Enter a Steam name or ID'
    else
      notice = 'SHStats unavailable. Check network access and retry.'
    end
    renderView()
  end)
end

function getStats()
  if publicOnly or isLocalTable() then return end
  local query = 'get_stats' .. filters()
  local i = 0
  for _,v in pairs(gameState.sessionPlayers) do
    if v.steam_id and v.steam_id ~= '' and v.steam_name then
      query = query .. '&steam_id' .. i .. '=' .. queryValue(v.steam_id) ..
              '&steam_name' .. i .. '=' .. queryValue(v.steam_name)
      i = i+1
    end
  end
  stats = {}
  if i == 0 then
    requestNumber = requestNumber + 1
    notice = 'Waiting for seated players'
    renderView()
    return
  end
  fetch(query, 'users', function(users) stats = users end)
end

function getOverallStats()
  overallStats = {}
  fetch('games' .. filters(), 'stats', function(groups) overallStats = groups end)
end

function getLeaderboard(sort_by)
  leaderboard = {}
  fetch('users' .. filters() .. '&sort_by=' .. sort_by, 'users', function(users)
    leaderboard = users
    if #users == 0 then notice = 'No games match these filters' end
  end)
end

function lookupPlayer()
  if publicOnly or isLocalTable() then return end
  local query = 'search' .. filters()
  if statsSettings.lookupId and statsSettings.lookupId ~= '' then
    query = query .. '&steam_id=' .. queryValue(statsSettings.lookupId)
  end
  if statsSettings.lookupName and statsSettings.lookupName ~= '' then
    query = query .. '&steam_name=' .. queryValue(statsSettings.lookupName)
  end
  statsSettings.lookupFound = false
  fetch(query, 'users', function(users)
    local _, result = next(users)
    statsSettings.lookupFound = result ~= nil
    statsSettings.lookupStats = result or {}
    if not result then notice = 'Player not found' end
  end)
end

function postGame()
  if publicOnly or isLocalTable() then return end
  local endpoint = baseUrl .. 'games'
  local form = {
    game_type = gameState.gameType,
    submitter_id = tostring(gameState.hostId),
    submitter_name = tostring(gameState.hostName),
    winning_team = gameState.winningTeam,
    win_type = gameState.winType,
  }
  local i = 0
  for k,v in pairs(gameState.sessionPlayers) do
    if v.steam_id and v.steam_name and v.role then
      form['steam_id'..(i)] = tostring(v.steam_id)
      form['steam_name'..(i)] = tostring(v.steam_name)
      form['role'..(i)] = v.role
    end
    i = i+1
  end
  form.num_players = i
  WebRequest.post(endpoint, form, postGameCb)
end

function postGameCb(request)
  recording = false
  if request.is_done then
    local response = decodeReply(request)
    local gameId = response and type(response.game) == 'table' and response.game.id
    if not gameId then
      broadcastToAll('There was an issue recording the game.', {1,0,0})
      return
    end
    gameState.gameId = gameId
    gameState.isRecorded = true
    checkReset()
    local color = gameState.winningTeam == 'liberal' and 'Blue' or 'Red'
    local winningTeamStr = gameState.winningTeam == 'liberal' and 'Liberal ' or 'Fascist '
    broadcastToAll(winningTeamStr .. gameState.winType .. ' win recorded.', stringColorToRGB(color))
    sendRequest()
  end
end

function updateGameResults()
  if publicOnly or isLocalTable() then return end
  local endpoint = baseUrl .. 'games/' .. gameState.gameId
  local form = {
    game_type = gameState.gameType,
    submitter_id = tostring(gameState.hostId),
    submitter_name = tostring(gameState.hostName),
    winning_team = gameState.winningTeam,
    win_type = gameState.winType,
  }
  WebRequest.post(endpoint, form, updateGameResultsCb)
end

function updateGameResultsCb(request)
  recording = false
  if request.is_done then
    if not succeeded(request) then
      broadcastToAll('There was an issue updating the game results.', {1,0,0})
      return
    end
    local color = gameState.winningTeam == 'liberal' and 'Blue' or 'Red'
    local winningTeamStr = gameState.winningTeam == 'liberal' and 'Liberal ' or 'Fascist '
    broadcastToAll('Game result was updated to a ' .. winningTeamStr .. gameState.winType .. ' win.', stringColorToRGB(color))
    sendRequest()
  end
end

function postGamble(payload)
  if publicOnly or isLocalTable() or not gameState.isStarted or gameState.numPlayers < 5 then return end
  local endpoint = baseUrl .. 'gamble/'
  WebRequest.post(endpoint, payload, nil)
end

-- Bundled source requests.ttslua
-- Bundled source button_handlers.ttslua
------------------Button Handlers
function nullFunc() end

function hasPermission(playerColor)
  local player = Player[playerColor]
  local permission = player.admin or player.promoted
  if not permission then
    player.print('You do not have permission to do this action.', {1,0,0})
  end
  return permission
end

function handleUpdatePlayers(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  updatePlayers()
end


function handleChangeGameType(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  toggleGameType()
end

function handleChangeNumPlayers(clickedButton, playerColor)
  toggleNumPlayers()
end

function handleChangeSeason(clickedButton, playerColor)
  toggleSeason()
end

function handleChangeDateRange(clickedButton, playerColor)
  toggleDateRange()
end

function handleRecordLibWinPolicy(clickedButton, playerColor)
  if not hasPermission(playerColor)  then return end
  recordGame('liberal', 'policy')
end

function handleRecordLibWinHitler(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  recordGame('liberal', 'hitler')
end

function handleRecordFasWinPolicy(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  recordGame('fascist', 'policy')
end

function handleRecordFasWinHitler(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  recordGame('fascist', 'hitler')
end

function handleChangeViewToMain(clickedButton, playerColor)
  if publicOnly then
    sendRequest()
    return
  end
  statsSettings.view = 'main'
  getStats()
end

function handleChangeViewToMisc(clickedButton, playerColor)
  statsSettings.view = 'misc'
  getOverallStats()
end

function handleChangeViewToLeaderAll(clickedButton, playerColor)
  statsSettings.view = 'leaderAll'
  getLeaderboard('total_wr')
end

function handleChangeViewToLeaderLib(clickedButton, playerColor)
  statsSettings.view = 'leaderLib'
  getLeaderboard('liberal_wr')
end

function handleChangeViewToLeaderFas(clickedButton, playerColor)
  statsSettings.view = 'leaderFas'
  getLeaderboard('fascist_wr')
end

function handleToggleLeaderboardStats()
  -- SHStats already sent every role for these players. Keep the ranking,
  -- filters and starting rank, even while a different tab is loading.
  statsSettings.showAllStats = not statsSettings.showAllStats
  renderView()
end

function handleChangeViewToLookup(clickedButton, playerColor)
  if publicOnly then return end
  requestNumber = requestNumber + 1
  notice = ''
  statsSettings.view = 'lookup'
  statsSettings.lookupFound = false
  renderView()
end

function handleLookup(clickedButton, playerColor)
  lookupPlayer()
end

function handleLookupSelf(clickedButton, playerColor)
  if publicOnly then return end
  statsSettings.lookupName = ''
  statsSettings.lookupId = Player[playerColor].steam_id
  lookupPlayer()
end

function handleChangeMinGamesValue(obj, playerColor, inputValue, isSelected)
  if not isSelected then
    if tonumber(inputValue) and tonumber(inputValue) >= 0 then
      statsSettings.minGames = tonumber(inputValue)
      renderView()
    end
  end
end

function handleChangeOffsetValue(obj, playerColor, inputValue, isSelected)
  if not isSelected then
    if tonumber(inputValue) and tonumber(inputValue) > 0 then
      statsSettings.offset = tonumber(inputValue)
      renderView()
    end
  end
end

function handleChangeLookupName(obj, playerColor, inputValue, isSelected)
  if not isSelected then
    statsSettings.lookupName = inputValue
    renderView()
  end
end

function handleChangeLookupId(obj, playerColor, inputValue, isSelected)
  if not isSelected then
    statsSettings.lookupId = inputValue
    renderView()
  end
end

-- Bundled source button_handlers.ttslua
-- Bundled source views.ttslua
------------------Views
function renderView()
  local viewFunctions = {
    main = renderMainView,
    misc = renderMiscView,
    leaderAll = renderLeaderboardView,
    leaderLib = renderLeaderboardView,
    leaderFas = renderLeaderboardView,
    lookup = renderLookupView
  }
  self.clearInputs()
  self.clearButtons()
  viewFunctions[statsSettings.view]()
  renderHeader()
  renderButtonPanel()
  if notice ~= '' then
    self.createButton({click_function = 'nullFunc', label = notice, function_owner = self,
      position = {0, 0.2, 0}, width = 0, height = 0, font_size = 155,
      font_color = stringColorToRGB('White'), scale = {0.25,0.25,0.25}})
  end
end

function renderHeader()
  local labelColors = {main = "Yellow", misc = "Yellow", lookup = "Yellow", leaderAll = "Purple", leaderLib = "Blue", leaderFas = "Red"}
  local titleText = {main = "Secret Hitler Statistics", misc = "Overall Statistics", lookup = "Lookup Player", leaderAll = "Overall Leaderboard", leaderLib = "Liberal Leaderboard", leaderFas = "Fascist Leaderboard"}
  self.createButton({click_function = 'nullFunc', label = 'SHStats by Sionar', font_color = {0.69,0.76,0.85}, function_owner = self,
      position = {-1.32, 0.2, -1.7}, width = 0, height = 0, font_size = 122, scale = {0.25,0.25,0.25}})
  self.createButton({click_function = 'nullFunc', label = titleText[statsSettings.view], color = {0,0,0}, font_color = stringColorToRGB(labelColors[statsSettings.view]), function_owner = self,
      position = {0, 0.2, -1.7}, width = 0, height = 0, font_size = 180, scale = {0.25,0.25,0.25}})
end

local function renderFilters()
  local buttonParam = {}
  if gameState.gameType == 'vanilla' then
      buttonParam = {click_function = 'handleChangeGameType', label = "Game Type: Vanilla", color = {246/255,218/255,136/255}, font_color = stringColorToRGB('Black'), function_owner = self,
          position = {-1.28,0.2,1.30}, width = 2200, height = 250, font_size = 180, tooltip = 'Current game mode is set to vanilla', scale = {0.25,0.25,0.25}}
  else
      buttonParam = {click_function = 'handleChangeGameType', label = "Game Type: Expansion", color = {96/255,160/255,91/255}, font_color = stringColorToRGB('White'), function_owner = self,
          position = {-1.28,0.2,1.30}, width = 2200, height = 250, font_size = 180, tooltip = 'Current game mode is set to expansion', scale = {0.25,0.25,0.25}}
  end
  self.createButton(buttonParam)

  local gameSizeText = statsSettings.numPlayers == 0 and 'Any' or tostring(statsSettings.numPlayers)
  buttonParam = {click_function = 'handleChangeNumPlayers', label = "Num Players: "..gameSizeText, color = {91/255,37/255,206/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.45}, width = 2200, height = 250, font_size = 150, tooltip = 'Set which game size to show stats for.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  local seasonText = statsSettings.season == 0 and 'All' or tostring(statsSettings.season)
  buttonParam = {click_function = 'handleChangeSeason', label = "Season: "..seasonText, color = {255/255,205/255,100/255}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {-1.28,0.2,1.60}, width = 2200, height = 250, font_size = 150, tooltip = 'Set which season to show stats for.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeDateRange', label = "Date Range: "..statsSettings.dateRange, color = {206/255,91/255,37/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.75}, width = 2200, height = 250, font_size = 150, tooltip = 'Set the limit for age of recorded games.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)
end

function renderButtonPanel()
  renderFilters()
  if statsSettings.view == 'main' then
    renderButtonPanelMain()
  else
    renderButtonPanelOther()
  end
end

function floatAsPercentage(value)
  -- Empty seasons and roles with no games have no win rate.
  if value ~= value or value == math.huge then return '-' end
  return math.floor(value * 100) .. '%'
end

function renderButtonPanelMain()
  local buttonParam
  buttonParam = {click_function = 'handleUpdatePlayers', label = "Update\nPlayers", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {-0.32,0.2,1.6}, width = 1000, height = 800, font_size = 200, scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToLeaderAll', label = "Overall\nLeaderboard", color = {0.5,0,0.75,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {0.32,0.2,1.5}, width = 1000, height = 400, font_size = 100, scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToMisc', label = "Misc\nStats", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {0.32,0.2,1.7}, width = 1000, height = 400, font_size = 120, scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleRecordLibWinPolicy', label = "Record Lib\nPolicy Win", color = {0,0,1,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {0.96,0.2,1.5}, width = 1000, height = 400, font_size = 100, tooltip = 'Record a liberal win by policy.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleRecordLibWinHitler', label = "Record Lib\nHitler Win", color = {0,0,1,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {0.96,0.2,1.7}, width = 1000, height = 400, font_size = 100, tooltip = 'Record a liberal win by shooting Hitler.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleRecordFasWinPolicy', label = "Record Fas\nPolicy Win", color = {1,0,0,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {1.6,0.2,1.5}, width = 1000, height = 400, font_size = 100, tooltip = 'Record a fascist win by policy.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleRecordFasWinHitler', label = "Record Fas\nHitler Win", color = {1,0,0,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {1.6,0.2,1.7}, width = 1000, height = 400, font_size = 100, tooltip = 'Record a Hitler win - Hitler was elected as chancellor in Hitler territory. (!rh)', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)
end

function renderButtonPanelOther()
  local buttonParam
  buttonParam = {click_function = 'handleChangeViewToMain', label = publicOnly and 'Refresh' or "Main\nStats", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {-0.32,0.2,1.6}, width = 1000, height = 800, font_size = publicOnly and 155 or 200, scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToMisc', label = "Misc\nStats", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {0.32,0.2,1.6}, width = 1000, height = 800, font_size = 200, scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToLeaderAll', label = "Overall\nLeaderboard", color = {0.5,0,0.75,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {0.96,0.2,1.5}, width = 1000, height = 400, font_size = 100, tooltip = 'Show the overall leaderboard.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToLeaderLib', label = "Liberal\nLeaderboard", color = {0,0,1,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {0.96,0.2,1.7}, width = 1000, height = 400, font_size = 100, tooltip = 'Show the liberal leaderboard.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToLeaderFas', label = "Fascist\nLeaderboard", color = {1,0,0,1}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {1.6,0.2,1.5}, width = 1000, height = 400, font_size = 100, tooltip = 'Show the fascist leaderboard.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  if publicOnly then
    self.createButton({click_function = 'nullFunc', label = "Public stats\nonly", function_owner = self,
      position = {1.6,0.2,1.7}, width = 0, height = 0, font_size = 115,
      font_color = stringColorToRGB('White'), scale = {0.25,0.25,0.25}})
    return
  end
  buttonParam = {click_function = 'handleChangeViewToLookup', label = "Lookup\nPlayer", color = {0,1,0.25,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {1.6,0.2,1.7}, width = 1000, height = 400, font_size = 100, tooltip = "Lookup a player's stats", scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)
end

function renderMainView()
  renderMainTableHeader()
  renderMainTableRows()
end

function renderMainTableHeader()
  local labels = {'Name', 'Games Played', 'Total\nWinrate', 'Lib\nWinrate', 'Fas+H\nWinrate', 'Fas\nWinrate', 'Hitler\nWinrate'}
  local xStart = -1.5
  local xInc = 0.5
  local yStart = -1.5
  local buttonParam = {}
  for i,v in ipairs(labels) do
    buttonParam = {click_function = 'nullFunc', label = labels[i], color = {0,0,0}, font_color = stringColorToRGB('White'), function_owner = self,
        position = {xStart + (i-1) * xInc,0.2,yStart}, width = 0, height = 0, font_size = 140, scale = {0.25,0.25,0.25}}
    self.createButton(buttonParam)
  end
end

function renderMainTableRows()
  for i,color in ipairs(COLORS) do
    if gameState.sessionPlayers[color] then
      renderMainTableRow(i, color)
    end
  end
end

local function winRate(wins, games)
  if games == 0 then return '-' end
  return math.floor(100 * wins / games) .. '%'
end

local function playerColumns(name, s)
  return {
    name, tostring(s.total_games),
    winRate(s.total_wins, s.total_games),
    winRate(s.liberal_wins, s.liberal_games),
    winRate(s.fascist_wins + s.hitler_wins, s.fascist_games + s.hitler_games),
    winRate(s.fascist_wins, s.fascist_games),
    winRate(s.hitler_wins, s.hitler_games)
  }
end

function renderMainTableRow(index, color)
  local xStart = -1.5
  local xInc = 0.5
  local yStart = -1.2
  local yInc = 0.2
  local buttonParam = {}
  local playerStats = stats[Player[color].steam_id]
  if not playerStats then
    return
  end
  local labels = playerColumns(playerStats.steam_name, playerStats)
  local buttonParam = {}
  for i,v in ipairs(labels) do
    buttonParam = {click_function = 'nullFunc', label = labels[i], color = {0,0,0}, font_color = stringColorToRGB(color), function_owner = self,
        position = {xStart + (i-1) * xInc,0.2, yStart + (index-1) * yInc}, width = 0, height = 0, font_size = 140, scale = {0.25,0.25,0.25}}
    self.createButton(buttonParam)
  end
end

function renderMiscView()
  local i = 0
  local zInc = 0.4
  local zStart = -1.5
  for k,group in pairs(overallStats) do
    renderMiscRow(group, zStart + zInc * i)
    i = i+1
  end
end

function renderMiscRow(group, zVal)
  local zSpacing = 0.75
  local categoryLabel = (group.num_players == "any") and "Any number of players:" or group.num_players .. " players:"
  local statLabels = {"Total Games", "Liberal Winrate", "%Liberal Wins by Policy", "Fascist Winrate", "%Fascist Wins by Policy"}
  local valueLabels = {
    group.total_games,
    floatAsPercentage(group.liberal_wins/group.total_games),
    floatAsPercentage(group.liberal_wins_policy/group.liberal_wins),
    floatAsPercentage(1 - group.liberal_wins/group.total_games),
    floatAsPercentage(group.fascist_wins_policy/(group.total_games - group.liberal_wins)),
  }
  local colors = {"Purple", "Blue", "Blue", "Red", "Red"}

  self.createButton({click_function = 'nullFunc', label = categoryLabel, color = {0,0,0}, font_color = stringColorToRGB("White"), function_owner = self,
      position = {0, 0.2, zVal}, width = 0, height = 0, font_size = 160, scale = {0.25,0.25,0.25}})
  for i=1,5 do
    self.createButton({click_function = 'nullFunc', label = statLabels[i], color = {0,0,0}, font_color = stringColorToRGB(colors[i]), function_owner = self,
        position = {zSpacing * (i-3), 0.2, zVal + 0.1}, width = 0, height = 0, font_size = 100, scale = {0.25,0.25,0.25}})
    self.createButton({click_function = 'nullFunc', label = valueLabels[i], color = {0,0,0}, font_color = stringColorToRGB(colors[i]), function_owner = self,
        position = {zSpacing * (i-3), 0.2, zVal + 0.2}, width = 0, height = 0, font_size = 100, scale = {0.25,0.25,0.25}})
  end

end

-- The selected board still controls the ranking and Min Games. The expanded
-- view always includes total games and all five rates, as on Main Stats.
local ranking = {
  leaderAll = {column=3, games='Total Games', name='overall'},
  leaderLib = {column=4, games='Liberal Games', name='Liberal'},
  leaderFas = {column=5, games='Fascist + Hitler Games', name='Fascist + Hitler'}
}
local compactX = {-1.2, 0, 1.2}
local detailedX = {-1.32, -0.57, -0.16, 0.28, 0.72, 1.18, 1.64}
local detailedHeaders = {'Player', 'Total\ngames', 'Overall\nwin %', 'Liberal\nwin %',
                         'Fascist\n+ Hitler', 'Fascist\nonly', 'Hitler\nonly'}
local gold = {1, 0.84, 0.36}
local white = {1, 1, 1}
local alternate = {0.78, 0.86, 0.96}

local function rankedGames(s)
  if statsSettings.view == 'leaderLib' then return s.liberal_games end
  if statsSettings.view == 'leaderFas' then return s.fascist_games + s.hitler_games end
  return s.total_games
end

local function leaderboardText(label, x, z, size, color)
  self.createButton({click_function='nullFunc', function_owner=self,
    label=tostring(label), font_color=color, font_size=size, position={x,0.2,z},
    width=0, height=0, scale={0.25,0.25,0.25}})
end

local function renderRankingRow(s, rank, z)
  local selected = ranking[statsSettings.view]
  local detailed = statsSettings.showAllStats
  local x = detailed and detailedX or compactX
  local name = rank .. '. ' .. s.steam_name:gsub('[\r\n\t]', ' ')
  local labels = playerColumns(name, s)
  local rowColor = rank % 2 == 1 and white or alternate
  if not detailed then
    labels = {name, tostring(rankedGames(s)), labels[selected.column]}
    rowColor = stringColorToRGB(COLORS[rank%10 + 1])
  end
  for i,value in ipairs(labels) do
    local color = detailed and i == selected.column and gold or rowColor
    local size = detailed and 164 or 180
    if i == 1 then size = math.min(size, math.floor((detailed and 2800 or 3550) / #name)) end
    leaderboardText(value, x[i], z, size, color)
  end
end

function renderLeaderboardView()
  local selected = ranking[statsSettings.view]
  local detailed = statsSettings.showAllStats
  local x = detailed and detailedX or compactX
  local headers = detailed and detailedHeaders or {'Player', selected.games, 'Winrate'}
  if detailed then
    leaderboardText('- = no games in role', 1.32, -1.7, 122, {0.69,0.76,0.85})
  end
  for i,heading in ipairs(headers) do
    local size = detailed and 148 or (#heading > 16 and 146 or 180)
    leaderboardText(heading, x[i], -1.46, size, detailed and i == selected.column and gold or white)
  end

  local first = tonumber(statsSettings.offset) or 1
  local rank = 0
  for _,entry in ipairs(leaderboard) do
    for _,s in pairs(entry) do
      if rankedGames(s) >= statsSettings.minGames then
        rank = rank + 1
        if rank >= first and rank < first + 10 then renderRankingRow(s, rank, -1.2 + (rank-first)*0.2) end
      end
    end
  end
  if #leaderboard > 0 and rank < first then
    local message = rank == 0 and 'No players meet Min Games' or 'Set Starting Rank to ' .. rank .. ' or lower'
    leaderboardText(message, 0, 0, 155, white)
  end
  renderLeaderboardButtons(rank)
end

function renderLeaderboardButtons(count)
  local detailed = statsSettings.showAllStats
  self.createButton({click_function='handleToggleLeaderboardStats', function_owner=self,
    label=detailed and 'Compact view' or 'Show all stats',
    tooltip=detailed and 'Show games and win rate for the selected ranking.' or
      'Compare overall, Liberal, Fascist + Hitler, Fascist-only and Hitler-only win rates.',
    color={0.08,0.37,0.44}, font_color=white, font_size=178,
    position={-1.28,0.2,1.0}, width=2200, height=460, scale={0.25,0.25,0.25}})
  if count > 0 then
    local first = tonumber(statsSettings.offset) or 1
    local summary = count .. ' players'
    if first <= count then summary = 'Ranks ' .. first .. '-' .. math.min(first+9, count) .. ' of ' .. count end
    leaderboardText(summary, -0.1, 0.93, 140, white)
    if detailed then
      leaderboardText('By ' .. ranking[statsSettings.view].name .. ' win %', -0.1, 1.07, 130, gold)
    end
  end
  self.createButton({click_function = 'nullFunc', label = "Min Games", color = {0,0,0}, font_color = stringColorToRGB("White"), function_owner = self,
      position = {0.9, 0.2, 0.9}, width = 0, height = 0, font_size = 160, scale = {0.25,0.25,0.25}})
  self.createInput({ input_function = 'handleChangeMinGamesValue', function_owner = self, label = statsSettings.offset,
    alignment = 3, position = {0.9, 0.2, 1.05}, scale = {0.25,0.25,0.25}, width = 800, height = 300, font_size = 250, value = statsSettings.minGames, validation = 2, tab = 1,
    })

  self.createButton({click_function = 'nullFunc', label = "Starting Rank", color = {0,0,0}, font_color = stringColorToRGB("White"), function_owner = self,
      position = {1.5, 0.2, 0.9}, width = 0, height = 0, font_size = 160, scale = {0.25,0.25,0.25}})
  self.createInput({ input_function = 'handleChangeOffsetValue', function_owner = self, label = statsSettings.offset,
    alignment = 3, position = {1.5, 0.2, 1.05}, scale = {0.25,0.25,0.25}, width = 800, height = 300, font_size = 250, value = statsSettings.offset, validation = 2, tab = 1,
    })
end

function renderLookupView()
  renderLookupButtons()
  renderLookupTable()
end

function renderLookupButtons()
  self.createInput({ input_function = 'handleChangeLookupName', function_owner = self, label = 'Steam Name', value = statsSettings.lookupName,
    alignment = 3, position = {-1, 0.2, -1.4}, scale = {0.25,0.25,0.25}, width = 2400, height = 300, font_size = 250, tab = 2,
  })
  self.createInput({ input_function = 'handleChangeLookupId', function_owner = self, label = 'Steam Id', value = statsSettings.lookupId,
    alignment = 3, position = {1, 0.2, -1.4}, scale = {0.25,0.25,0.25}, width = 2400, height = 300, font_size = 250, validation = 2, tab = 2,
  })

  self.createButton({click_function = 'handleLookup', label = "Lookup", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {0,0.2,-1.5}, width = 1000, height = 200, font_size = 100, tooltip = "Lookup a player's stats by their steam id or steam name", scale = {0.25,0.25,0.25}})

  self.createButton({click_function = 'handleLookupSelf', label = "Lookup Self", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {0,0.2,-1.3}, width = 1000, height = 200, font_size = 100, tooltip = "Lookup your own stats", scale = {0.25,0.25,0.25}})
end

function renderLookupTable()
  if statsSettings.lookupFound then
    local labelsLeft = {}
    table.insert(labelsLeft, "Games Played: " .. statsSettings.lookupStats.total_games)
    table.insert(labelsLeft, "Games Won: " .. statsSettings.lookupStats.total_wins)
    table.insert(labelsLeft, "Total Winrate: " .. floatAsPercentage(statsSettings.lookupStats.total_wins / statsSettings.lookupStats.total_games))
    table.insert(labelsLeft, "% of Games as Liberal: " .. floatAsPercentage(statsSettings.lookupStats.liberal_games / statsSettings.lookupStats.total_games))
    table.insert(labelsLeft, "Liberal Games Played: " .. statsSettings.lookupStats.liberal_games)
    table.insert(labelsLeft, "Liberal Games Won: " .. statsSettings.lookupStats.liberal_wins)
    table.insert(labelsLeft, "Liberal Winrate: " .. floatAsPercentage(statsSettings.lookupStats.liberal_wins / statsSettings.lookupStats.liberal_games))
    if statsSettings.gameType == 'expansion' then
      table.insert(labelsLeft, "Gamble Attempts: " .. statsSettings.lookupStats.gamble_attempts)
    end

    local labelsRight = {}
    table.insert(labelsRight, "Fascist Games Played: " .. statsSettings.lookupStats.fascist_games)
    table.insert(labelsRight, "Fascist Games Won: " .. statsSettings.lookupStats.fascist_wins)
    table.insert(labelsRight, "Fascist Winrate: " .. floatAsPercentage(statsSettings.lookupStats.fascist_wins / statsSettings.lookupStats.fascist_games))
    table.insert(labelsRight, "Fas+Hitler Winrate: " .. floatAsPercentage((statsSettings.lookupStats.fascist_wins + statsSettings.lookupStats.hitler_wins) / (statsSettings.lookupStats.fascist_games + statsSettings.lookupStats.hitler_games)))
    table.insert(labelsRight, "Hitler Games Played: " .. statsSettings.lookupStats.hitler_games)
    table.insert(labelsRight, "Hitler Games Won: " .. statsSettings.lookupStats.hitler_wins)
    table.insert(labelsRight, "Hitler Winrate: " .. floatAsPercentage(statsSettings.lookupStats.hitler_wins / statsSettings.lookupStats.hitler_games))
    if statsSettings.gameType == 'expansion' then
      table.insert(labelsRight, "Gamble Success Rate: " .. floatAsPercentage(statsSettings.lookupStats.gamble_successes / statsSettings.lookupStats.gamble_attempts))
    end

    self.createButton({click_function = 'nullFunc', label = statsSettings.lookupStats.steam_name, color = {0,0,0}, font_color = stringColorToRGB("White"), function_owner = self,
        position = {0, 0.2, -1}, width = 0, height = 0, font_size = 400, scale = {0.25,0.25,0.25}})
    local colorsLeft = {'Purple', 'Purple', 'Purple', 'Blue', 'Blue', 'Blue', 'Blue', 'Green'}
    local colorsRight = {'Red', 'Red', 'Red', 'Red', 'Red', 'Red', 'Red', 'Green'}
    local zStart = -0.8
    local zInc = 0.2
    for i, v in ipairs(labelsLeft) do
      self.createButton({click_function = 'nullFunc', label = v, color = {0,0,0}, font_color = stringColorToRGB(colorsLeft[i]), function_owner = self,
          position = {-0.8, 0.2, zStart + zInc * i}, width = 0, height = 0, font_size = 240, scale = {0.25,0.25,0.25}})
    end
    for i, v in ipairs(labelsRight) do
      self.createButton({click_function = 'nullFunc', label = v, color = {0,0,0}, font_color = stringColorToRGB(colorsRight[i]), function_owner = self,
          position = {0.8, 0.2, zStart + zInc * i}, width = 0, height = 0, font_size = 240, scale = {0.25,0.25,0.25}})
    end
  end
end

-- Bundled source views.ttslua

-- Bundled source SHStats/tts/Scoreboard.ttslua
--Scripts can be found on https://github.com/sionar/SHTools
