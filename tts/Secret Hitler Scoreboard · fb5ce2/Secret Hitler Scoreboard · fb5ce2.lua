-- Bundled source SHStats/tts/Scoreboard.ttslua
-- Bundled source main.ttslua
------------------Constants
VERSION = '0.4.0'
DEBUG = false
-- The local playtest table must not send player identities or test results.
local DEVELOPMENT_MODE = true
COLORS = {'White', 'Red', 'Orange', 'Yellow', 'Green', 'Blue', 'Purple', 'Pink', 'Teal', 'Brown'}
START_POS = {['Secret Hitler: CE'] = {x = 100, y = 1.1, z = 8}, ['Secret Hitler: 55'] = {x = 0, y = 1.1, z = 70}}
CURRENT_SEASON = 2


------------------Variables
gameState = {
  gameType = 'vanilla',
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
  numPlayers = 0,
  gameType = 'vanilla',
  season = 2,
  dateRange = 'Any',
  offset = 1,
  minGames = 0,
  isLatestVersion = true,
  lookupFound = false,
  lookupId = nil,
  lookupName = '',
  lookupStats = {}
}

------------------Events
function onLoad(saveString)
  if DEVELOPMENT_MODE then
    moveBoard()
    self.setDescription('Local development table. Online statistics are paused.')
    self.createButton({
      click_function = 'nullFunc', function_owner = self,
      label = 'SH Expansion   /   Development', position = {0, 0.2, -0.18},
      font_color = {1, 0.85, 0.35}, font_size = 210, scale = {0.25, 0.25, 0.25},
      width = 0, height = 0
    })
    self.createButton({
      click_function = 'nullFunc', function_owner = self,
      label = 'Online statistics paused', position = {0, 0.2, 0.16},
      font_color = {1, 1, 1}, font_size = 155, scale = {0.25, 0.25, 0.25},
      width = 0, height = 0
    })
    return
  end
  if not (saveString == '') then
    local save = JSON.decode(saveString)
    gameState = save['gs'] or gameState
    statsSettings = save['ss'] or statsSettings
  end
  gameState.isRecorded = false
  gameState.startTime = os.time()
  updatePlayers()
  moveBoard()
  updateHost()
  checkStarted()
  checkVersion()
  getStats()
  self.setDescription('v ' .. VERSION .. '\nMade by Sionar')
end

function onSave()
  if DEVELOPMENT_MODE then return '' end
  local save = {}
  save['gs'] = gameState
  save['ss'] = statsSettings
  local saveString = JSON.encode(save)
  return saveString
end

function onPlayerChangeColor(playerColor)
  if DEVELOPMENT_MODE then return end
  if not gameState.isStarted then
    Timer.destroy('playerChangeColor')
    Timer.create({identifier='playerChangeColor', function_name='updatePlayers', delay=5})
  end
end

------------------onLoad Functions
function updatePlayers()
  local nextGameState = {}
  for k,v in pairs(gameState) do
    nextGameState[k] = gameState[k]
  end
  local entry = {}
  local roles = {}
  local sessionPlayers = {}
  local globalName = Global.getVar('MOD_NAME')
  if globalName == 'Secret Hitler: CE' or globalName == 'Secret Hitler: 55'  then
    roles = Global.getTable('roles')
    nextGameState.isStarted = Global.getVar('started')
  end
  local players = nil
  if not nextGameState.isStarted then
    players = getSeatedPlayers()
  else
    players = Global.getTable('players')
  end
  if players ~= nil then
    for k,v in pairs(players) do
      sessionPlayers[v] = {steam_id = Player[v].steam_id, role = roles[v] or '', steam_name = Player[v].steam_name}
    end
  end
  nextGameState.numPlayers = #players
  nextGameState.sessionPlayers = sessionPlayers
  gameState = nextGameState
  getStats()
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
  if DEVELOPMENT_MODE then return false end
  local currTime = os.time()
  if not gameState.isStarted then
    broadcastToAll('Error recording game: Game not started.', {1,0,0})
    return false
  elseif gameState.numPlayers < 5 then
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

function recordGame()
  if not isRecordable() then return end

  if not gameState.isRecorded then
    gameState.isRecorded = true
    postGame()
    checkReset()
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

function checkVersion()
  if DEVELOPMENT_MODE then return end
  WebRequest.get(githubUrl, checkVersionCb)
end

function checkVersionCb(request)
  if request.is_done then
    local response = JSON.decode(request.text)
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
  if v1[1] > v2[1] then return false
  elseif v1[1] < v2[1] then return true end
  if v1[2] > v2[2] then return false
  elseif v1[2] < v2[2] then return true end
  if v1[3] > v2[3] then return false
  else return true end
end

function generateQuery()
  local query = 'get_stats?game_type=' .. statsSettings.gameType .. '&num_players=' .. statsSettings.numPlayers .. '&season=' .. statsSettings.season .. '&date_range=' .. statsSettings.dateRange .. '&'
  local i = 0
  for k,v in pairs(gameState.sessionPlayers) do
    if v.steam_id and v.steam_name then
      query = query .. 'steam_id' .. i .. '=' .. v.steam_id .. '&' .. 'steam_name' .. i .. '=' .. v.steam_name .. '&'
    end
    i = i+1
  end
  return query
end

function getStats()
  if DEVELOPMENT_MODE then return end
  local query = generateQuery()
  local endpoint = baseUrl .. query
  WebRequest.get(endpoint, getStatsCb)
end

function getStatsCb(request)
  if request.is_done then
    if (request.response_code) == 500 then
      broadcastToAll('Stats could not be fetched.', {1,0,0})
      return
    end
    local response = JSON.decode(request.text)
    stats = response.users
    renderView()
  end
end

function getOverallStats()
  if DEVELOPMENT_MODE then return end
  local query = 'games?game_type=' .. statsSettings.gameType .. '&num_players=' .. statsSettings.numPlayers .. '&season=' .. statsSettings.season .. '&date_range=' .. statsSettings.dateRange
  local endpoint = baseUrl .. query
  WebRequest.get(endpoint, getOverallStatsCb)
end

function getOverallStatsCb(request)
  if request.is_done then
    if (request.response_code) == 500 then
      broadcastToAll('Stats could not be fetched.', {1,0,0})
      return
    end
    local response = JSON.decode(request.text)
    overallStats = response.stats
    renderView()
  end
end

function getLeaderboard(sort_by)
  if DEVELOPMENT_MODE then return end
  local query = 'users?game_type=' .. statsSettings.gameType .. '&num_players=' .. statsSettings.numPlayers .. '&season=' .. statsSettings.season .. '&date_range=' .. statsSettings.dateRange .. '&sort_by=' .. sort_by
  local endpoint = baseUrl .. query
  WebRequest.get(endpoint, getLeaderboardCb)
end

function getLeaderboardCb(request)
  if request.is_done then
    if (request.response_code) == 500 then
      broadcastToAll('Stats could not be fetched.', {1,0,0})
      return
    end
    local response = JSON.decode(request.text)
    leaderboard = {}
    for i,v in ipairs(response.users) do
      table.insert(leaderboard, v)
    end
    renderView()
  end
end

function lookupPlayer()
  if DEVELOPMENT_MODE then return end
  local steamIdStr = statsSettings.lookupId and statsSettings.lookupId ~='' and 'steam_id=' .. statsSettings.lookupId .. '&' or ''
  local steamNameStr = statsSettings.lookupName and statsSettings.lookupName ~= '' and 'steam_name=' .. statsSettings.lookupName .. '&' or ''
  local query = 'search?game_type=' .. statsSettings.gameType .. '&num_players=' .. statsSettings.numPlayers .. '&season=' .. statsSettings.season .. '&date_range=' .. statsSettings.dateRange .. '&'.. steamIdStr .. steamNameStr
  local endpoint = baseUrl .. query
  WebRequest.get(endpoint, lookupCb)
end

function lookupCb(request)
  if request.is_done then
    if (request.response_code) == 500 then
      statsSettings.lookupFound = false
      broadcastToAll('Stats could not be fetched.', {1,0,0})
      renderView()
      return
    end
    if (request.response_code) == 404 then
      statsSettings.lookupFound = false
      broadcastToAll('User not found.', {1,0,0})
      renderView()
      return
    end
    if (request.response_code) == 400 then
      statsSettings.lookupFound = false
      broadcastToAll('At least one input field must be filled in.', {1,0,0})
      renderView()
      return
    end

    local response = JSON.decode(request.text)
    local users = response.users
    for k,v in pairs(users) do
      statsSettings.lookupStats = v
    end
    statsSettings.lookupFound = true
    renderView()
  end
end

function postGame()
  if DEVELOPMENT_MODE then return end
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
  if request.is_done then
    if request.response_code == 500 or request.response_code == 400 then
      broadcastToAll('There was an issue recording the game.', {1,0,0})
      gameState.isRecorded = false
      return
    end
    local response = JSON.decode(request.text)
    gameState.gameId = response.game.id
    local color = gameState.winningTeam == 'liberal' and 'Blue' or 'Red'
    local winningTeamStr = gameState.winningTeam == 'liberal' and 'Liberal ' or 'Fascist '
    broadcastToAll(winningTeamStr .. gameState.winType .. ' win recorded.', stringColorToRGB(color))
    getStats()
  end
end

function updateGameResults()
  if DEVELOPMENT_MODE then return end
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
  if request.is_done then
    if request.response_code == 500 or request.response_code == 400 or request.response_code == 404 or request.response_code == 422 then
      broadcastToAll('There was an issue updating the game results.', {1,0,0})
      return
    end
    local color = gameState.winningTeam == 'liberal' and 'Blue' or 'Red'
    local winningTeamStr = gameState.winningTeam == 'liberal' and 'Liberal ' or 'Fascist '
    broadcastToAll('Game result was updated to a ' .. winningTeamStr .. gameState.winType .. ' win.', stringColorToRGB(color))
    getStats()
  end
end

function postGamble(payload)
  if DEVELOPMENT_MODE then return end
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
  gameState.winningTeam = 'liberal'
  gameState.winType = 'policy'
  recordGame()
end

function handleRecordLibWinHitler(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  gameState.winningTeam = 'liberal'
  gameState.winType = 'hitler'
  recordGame()
end

function handleRecordFasWinPolicy(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  gameState.winningTeam = 'fascist'
  gameState.winType = 'policy'
  recordGame()
end

function handleRecordFasWinHitler(clickedButton, playerColor)
  if not hasPermission(playerColor) then return end
  gameState.winningTeam = 'fascist'
  gameState.winType = 'hitler'
  recordGame()
end

function handleChangeViewToMain(clickedButton, playerColor)
  statsSettings.view = 'main'
  getStats()
  renderView()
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

function handleChangeViewToLookup(clickedButton, playerColor)
  statsSettings.view = 'lookup'
  statsSettings.lookupFound = false
  renderView()
end

function handleLookup(clickedButton, playerColor)
  lookupPlayer()
end

function handleLookupSelf(clickedButton, playerColor)
  statsSettings.lookupId = Player[playerColor].steam_id
  lookupPlayer()
end

function handleChangeMinGamesValue(obj, playerColor, inputValue, isSelected)
  if not isSelected then
    if tonumber(inputValue) >= 0 then
      statsSettings.minGames = tonumber(inputValue)
      renderView()
    end
  end
end

function handleChangeOffsetValue(obj, playerColor, inputValue, isSelected)
  if not isSelected then
    if tonumber(inputValue) > 0 then
      statsSettings.offset = inputValue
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
  viewFunctions = {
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
end

function renderHeader()
  local labelColors = {main = "Yellow", misc = "Yellow", lookup = "Yellow", leaderAll = "Purple", leaderLib = "Blue", leaderFas = "Red"}
  local titleText = {main = "Secret Hitler Statistics", misc = "Overall Statistics", lookup = "Lookup Player", leaderAll = "Overall Leaderboard", leaderLib = "Liberal Leaderboard", leaderFas = "Fascist Leaderboard"}
  self.createButton({click_function = 'nullFunc', label = titleText[statsSettings.view], color = {0,0,0}, font_color = stringColorToRGB(labelColors[statsSettings.view]), function_owner = self,
      position = {0, 0.2, -1.7}, width = 0, height = 0, font_size = 180, scale = {0.25,0.25,0.25}})
end

function renderButtonPanel()
  if statsSettings.view == 'main' then
    renderButtonPanelMain()
  else
    renderButtonPanelOther()
  end
end

function floatAsPercentage(value)
  return math.floor(value * 100) .. '%'
end

function renderButtonPanelMain()
  local buttonParam = {}
  if gameState.gameType == 'vanilla' then
      buttonParam = {click_function = 'handleChangeGameType', label = "Game Type: Vanilla", color = {246/255,218/255,136/255}, font_color = stringColorToRGB('Black'), function_owner = self,
          position = {-1.28,0.2,1.30}, width = 2200, height = 250, font_size = 180, tooltip = 'Current game mode is set to vanilla', scale = {0.25,0.25,0.25}}
  else
      buttonParam = {click_function = 'handleChangeGameType', label = "Game Type: Expansion", color = {96/255,160/255,91/255}, font_color = stringColorToRGB('White'), function_owner = self,
          position = {-1.28,0.2,1.30}, width = 2200, height = 250, font_size = 180, tooltip = 'Current game mode is set to expansion', scale = {0.25,0.25,0.25}}
  end
  self.createButton(buttonParam)

  local gameSizeText = 'Any'
  if statsSettings.numPlayers ~= 0 then
      gameSizeText = statsSettings.numPlayers
  end
  buttonParam = {click_function = 'handleChangeNumPlayers', label = "Num Players: "..gameSizeText, color = {91/255,37/255,206/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.45}, width = 2200, height = 250, font_size = 150, tooltip = 'Set which game size to show stats for.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  local seasonText = statsSettings.season or ''
  if statsSettings.season == 0 then
    seasonText = 'All'
  end
  buttonParam = {click_function = 'handleChangeSeason', label = "Season: "..seasonText, color = {255/255,205/255,100/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.60}, width = 2200, height = 250, font_size = 150, tooltip = 'Set which season to show stats for.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeDateRange', label = "Date Range: "..statsSettings.dateRange, color = {206/255,91/255,37/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.75}, width = 2200, height = 250, font_size = 150, tooltip = 'Set the limit for age of recorded games.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)


  buttonParam = {click_function = 'handleUpdatePlayers', label = "Update\nPlayers", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {-0.32,0.2,1.6}, width = 1000, height = 800, font_size = 200, scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeViewToMisc', label = "Misc\nStats", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {0.32,0.2,1.6}, width = 1000, height = 800, font_size = 200, scale = {0.25,0.25,0.25}}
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
  local buttonParam = {}
  if gameState.gameType == 'vanilla' then
      buttonParam = {click_function = 'handleChangeGameType', label = "Game Type: Vanilla", color = {246/255,218/255,136/255}, font_color = stringColorToRGB('Black'), function_owner = self,
          position = {-1.28,0.2,1.30}, width = 2200, height = 250, font_size = 180, tooltip = 'Current game mode is set to vanilla', scale = {0.25,0.25,0.25}}
  else
      buttonParam = {click_function = 'handleChangeGameType', label = "Game Type: Expansion", color = {96/255,160/255,91/255}, font_color = stringColorToRGB('White'), function_owner = self,
          position = {-1.28,0.2,1.30}, width = 2200, height = 250, font_size = 180, tooltip = 'Current game mode is set to expansion', scale = {0.25,0.25,0.25}}
  end
  self.createButton(buttonParam)

  local gameSizeText = 'Any'
  if statsSettings.numPlayers ~= 0 then
      gameSizeText = statsSettings.numPlayers
  end
  buttonParam = {click_function = 'handleChangeNumPlayers', label = "Num Players: "..gameSizeText, color = {91/255,37/255,206/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.45}, width = 2200, height = 250, font_size = 150, tooltip = 'Set which game size to show stats for.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  local seasonText = statsSettings.season or ''
  if statsSettings.season == 0 then
    seasonText = 'All'
  end
  buttonParam = {click_function = 'handleChangeSeason', label = "Season: "..seasonText, color = {255/255,205/255,100/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.60}, width = 2200, height = 250, font_size = 150, tooltip = 'Set which season to show stats for.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)

  buttonParam = {click_function = 'handleChangeDateRange', label = "Date Range: "..statsSettings.dateRange, color = {206/255,91/255,37/255}, font_color = stringColorToRGB('White'), function_owner = self,
      position = {-1.28,0.2,1.75}, width = 2200, height = 250, font_size = 150, tooltip = 'Set the limit for age of recorded games.', scale = {0.25,0.25,0.25}}
  self.createButton(buttonParam)


  buttonParam = {click_function = 'handleChangeViewToMain', label = "Main\nStats", color = {1,1,1,1}, font_color = stringColorToRGB('Black'), function_owner = self,
      position = {-0.32,0.2,1.6}, width = 1000, height = 800, font_size = 200, scale = {0.25,0.25,0.25}}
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

  buttonParam = {click_function = 'handleChangeViewToLookup', label = "Lookup\nPlayer", color = {0,1,0.25,1}, font_color = stringColorToRGB('White'), function_owner = self,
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
  local labels = {
    playerStats.steam_name,
    playerStats.total_games,
    floatAsPercentage(playerStats.total_wins/playerStats.total_games),
    floatAsPercentage(playerStats.liberal_wins/playerStats.liberal_games),
    floatAsPercentage((playerStats.fascist_wins + playerStats.hitler_wins)/(playerStats.fascist_games + playerStats.hitler_games)),
    floatAsPercentage(playerStats.fascist_wins/playerStats.fascist_games),
    floatAsPercentage(playerStats.hitler_wins/playerStats.hitler_games),
  }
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

function renderLeaderboardView()
  local filteredLeaderboard = {}
  local numGames = {}
  for i,v in ipairs(leaderboard) do
    for id,stats in pairs(v) do
      numGames = {leaderAll = stats.total_games, leaderLib = stats.liberal_games, leaderFas = stats.fascist_games + stats.hitler_games}
      if numGames[statsSettings.view] >= statsSettings.minGames then
        table.insert(filteredLeaderboard, v)
      end
    end
  end

  local xInc = 1.2
  local xVal = {-1 * xInc, 0, xInc}
  local zStart = -1.2
  local zInc = 0.2
  local tableLabels = {"Player", "Total Games", "Winrate"}
  local startIdx = statsSettings.offset
  local endIdx = startIdx + 9 <= #filteredLeaderboard and startIdx + 9 or #filteredLeaderboard

  for i=1,3 do
    self.createButton({click_function = 'nullFunc', label = tableLabels[i], color = {0,0,0}, font_color = stringColorToRGB("White"), function_owner = self,
        position = {xVal[i], 0.2, -1.5}, width = 0, height = 0, font_size = 180, scale = {0.25,0.25,0.25}})
  end


  for idx=startIdx, endIdx do
    renderLeaderboardRow(filteredLeaderboard, idx, xVal, zStart + (idx-startIdx) * zInc)
  end
  renderLeaderboardButtons()
end

function renderLeaderboardRow(leaderboard, idx, xVal, zVal)
  for k,v in pairs(leaderboard[idx]) do
    local key = k
    local stats = v
    local playerLabel = idx .. ". " .. stats.steam_name
    local totalGamesLabel
    local winrateLabel
    if statsSettings.view == 'leaderAll' then
      totalGamesLabel = stats.total_games
      winrateLabel = stats.total_games > 0 and floatAsPercentage((stats.liberal_wins + stats.fascist_wins + stats.hitler_wins)/stats.total_games) or "0%"
    elseif statsSettings.view == 'leaderLib' then
      totalGamesLabel = stats.liberal_games
      winrateLabel = stats.liberal_games > 0 and floatAsPercentage((stats.liberal_wins )/stats.liberal_games) or "0%"
    elseif statsSettings.view == 'leaderFas' then
      totalGamesLabel = stats.fascist_games + stats.hitler_games
      winrateLabel = (stats.fascist_games + stats.hitler_games) > 0 and floatAsPercentage((stats.fascist_wins + stats.hitler_wins)/(stats.fascist_games + stats.hitler_games)) or "0%"
    end
    local labels = {playerLabel, totalGamesLabel, winrateLabel}

    for i=1,3 do
      self.createButton({click_function = 'nullFunc', label = labels[i], color = {0,0,0}, font_color = stringColorToRGB(COLORS[idx%10 + 1]), function_owner = self,
          position = {xVal[i], 0.2, zVal}, width = 0, height = 0, font_size = 180, scale = {0.25,0.25,0.25}})
    end
  end
end

function renderLeaderboardButtons()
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
  renderButtonPanelOther()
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
