-- Created by LostGod on 5/8/2016
-- Heavily modified by Lost Savage
-- Lots of code from Sionar
-- Also used code from smiling Aktheon, SwiftPanda,
-- Rodney, Markimus, Morten G, Hmmmpf and l55tremine
-- Scripts can be found on https://github.com/LostSavage/SecretHitlerCE
MOD_NAME = "Secret Hitler: CE"
UPDATE_VERSION = 112
ADD_ON_VERSION = 6
-- Bundled source SecretHitlerCE/main.ttslua
--Static

--Boards and Buttons
settingsPannel_guid = '39d283'
fasPannel_guid = 'c09dbd'
drawPileBoard_guid = 'a5b10f'
discardPileBoard_guid = '3e225f'
radio_string = '●'
check_string = '✓'

--Decks/Cards
hitler_deck_guid = '5997ea'
fascist_deck_guids = {'5f2055','fb58cf', '4a3cf4'}
fascist_deck_extra_guid = 'd60f75'
liberal_deck_guids = {'b156f7', 'd1735a', 'c8ab2a', 'b2873d', '313939', '40d8f5'}
liberal_deck_extra_guid = '304115'
extraRole_card_guids = {'675a6f', '16e480', '0a5960', '02b664', '328440', '05df40', '98f4dd', '7b4b46', 'ccb7ed', 'c2309a'}
fakeMembership_card_guid = '55d1c3'
fascistMembership_card_guid = 'e4d489'
liberalMembership_card_guid = 'a73564'
GREY_POLICY_RIGHT = -9
GREY_EXPANSION_RIGHT = 9

--Placards and Tracker
PRESIDENT_GUID = "4d3d8f"
PREV_PRESIDENT_GUID = "780217"
PREV_PRESIDENT_POS = {x = -16.5, y = 1.06, z = -17}
PREV_PRESIDENT_ROT = {x = 0, y = 270, z = 0}
CHANCELOR_GUID = "7dba7e"
PREV_CHANCELOR_GUID = "448483"
PREV_CHANCELOR_POS = {x = 16.5, y = 1.06, z = -17}
PREV_CHANCELOR_ROT = {x = 0, y = 90, z = 0}
ELECTION_TRACKER_GUID = "dd57c4"

--Scripting Zones
DRAW_ZONE_GUID = '6463d3'
DISCARD_ZONE_GUID = 'b9bd6e'
ABILITIESPILE_ZONE_GUID = 'eea120'
EFFECTSPILE_ZONE_GUID = '374a16'
fascist_zone_guids = {'1f0149', '390247', '6c3840', '13e460', '441bbf', '6a906e', '488053'}
liberal_zone_guids = {'12b8ce', '3cabfa', '6f02b7', '939e6d', '3f80ba', 'a6b76f'}
topdeck_zone_guid = 'c0b577'
policySafety_zone_guids = {White = 'e99663', Brown = '13b335', Red = 'd7774a', Orange = 'f601b1', Yellow = '620e09', Green = 'b7c2d8', Teal = '162d55', Blue = '0aa61b', Purple = 'fdc17a', Pink = 'c4d8e8'}

--Other
HIDDEN_ZONE_GUIDS = {White = "f13d0b", Brown = "90049b", Red = "134297", Orange = "344002", Yellow = "9b5558", Green = "7a8301", Teal = "568a75", Blue = "dbd95e", Purple = "cc1b94", Pink = "d954ee"}
trusted_players = {'76561197992512677'}
boardGreen_rgb = {14/255, 45/255, 18/255}
boardBrown_rgb = {53/255, 27/255, 17/255}
lastVote_guids = {'88c953', 'ba4919', 'b7dcde', '4598da'}
-- @{100, 100, 100+} hidden zones
-- @{-100, 100, -100} is used to delete/spawn objects

--Variable
customOnly = nil
bannerZoneGuid = nil
topdeck = false
lastDrawCt = nil
lastPlayerCt = nil
votes = {}
disableVote = false
votePassed = false
blockDraw = false
local runoff, resumeRunoff, roundCheck

--Wait timers
voteWaitId = nil
policyWaitId = nil
boardCardWaitId = nil

--Saved data
activePowerColor = nil
bannerGuids = {}
bulletInfo = {
	type = 'Custom_Model',
	mesh = 'https://steamusercontent-a.akamaihd.net/ugc/487893695357489958/2749FC201350D558AC9DF373861E4323C8B354BB/',
	diffuse = '',
	assetbundle = nil,
	assetbundle_secondary = nil,
	convex = true,
	image = nil,
	material = 2,
	specular_color = {1, 1, 0.5882353},
	specular_intensity = 1.7,
	specular_sharpness = 8.0,
	fresnel_strength = 0,
	use_grid = false,
	colorTint = {0, 0, 0.0382530019},
	scale = {0.75, 0.75, 0.75},
	action = 'Shoots',
	status = 'Dead',
	shooterColor = nil
}
fascists = {}
forcePres = nil
greyAvatarGuids = {}
greyPlayerSteamIds = {}
greyPlayerHandGuids = {}
hitler = {}
imprisonInfo = {
	type = 'Custom_Model',
	mesh = 'https://steamusercontent-a.akamaihd.net/ugc/993492686551248783/B83B87475B885192F8F820E381F1D70A2E3F1919/',
	diffuse = 'https://steamusercontent-a.akamaihd.net/ugc/993492686551247160/63699220060380A49761207FF81A12E1AB00A597/',
	assetbundle = nil,
	assetbundle_secondary = nil,
	convex = true,
	image = nil,
	material = 2,
	specular_color = {0.737, 0.737, 0.737},
	specular_intensity = 0.9,
	specular_sharpness = 7.0,
	fresnel_strength = 0,
	use_grid = false,
	colorTint = {1, 1, 1},
	scale = {4, 4, 4},
	action = 'Imprisons',
	status = 'Imprisoned',
	shooterColor = nil
}
inspected = {}
jaCardGuids = {}
lastFascistPlayed = 0
lastLiberalPlayed = 0
lastChan = nil
lastPres = nil
lastVote = ''
mainNotes = ''
neinCardGuids = {}
notate = {
	line = nil,
	action = ''
}
noteTakerNotes = {}
noteTakerCurrLine = 0
options = {
	autoNotate = false,
	dealPartyCards = false,
	dealRoleCards = false,
	expansionAmount = 2,
	expansionOptionEnabled = 0, -- [1 SwapGov, 2 Reverse, 4 SwapPower, 8 SetupPowerAbilities]
	expansionOptionStatus = 0, -- [1 SwapGov, 2 Reverse]
	expansionOptionText = {'Pres -> Chan', 'Chan -> Pres', 'Clockwise', 'Counterclockwise'},
	fascistCards = 11,
	greyCards = 0,
	gameType = 0, -- [0 Original, 2 Custom]
	liberalCards = 6,
	noteType = 1, -- [1 Dark wood, 2 Light wood, 3 Red wood, 4 Black plastic, 5 Board image, 6 Swiss cheese, 7 Private only, 8 Cooperative]
	policySafety = true,
	scriptedVoting = true,
	security = true,
	shufflePlayers = false,
	shuffleHost = true,
	voteHistory = false,
	zoneType = 4 -- [1 None, 2 Small, 3 Gap (version 1), 4 Gap (version 2), 5 Large, 6 11-12 Players]
}
players = {}
playerRoleCardGuids = {}
playerStatusButtonGuids = {}
playerStatus = { --[1 Board, 2 Not Hitler, 3 Vote Only, 4 Silenced, 5 Dead, 6 Dead not Hitler]
	White = 1,
	Brown = 1,
	Red = 1,
	Orange = 1,
	Yellow = 1,
	Green = 1,
	Teal = 1,
	Blue = 1,
	Purple = 1,
	Pink = 1,
	Tan = 1,
	Maroon = 1
}
roles = {}
started = nil
text = {
	hitler = 'Hitler',
	liberal = 'Liberal',
	liberalAbbr = 'Liberal',
	liberalArticle = 'a',
	liberalLetter = 'L',
	fascist = 'Fascist',
	fascistAbbr = 'Fascist',
	fascistArticle = 'a',
	fascistLetter = 'F',
	grey = 'Grey',
	greyAbbr = 'Grey',
	greyArticle = 'a',
	greyLetter = 'G',
	policy = 'policy'
}
voteNotes = ''
voteNotebook = ''

-- Called when a game finishes loading
function onLoad(saveString)
	local cardState
	--saveString = ''
	if not (saveString == '') then
		local save = JSON.decode(saveString)
		activePowerColor = save['a']
		bannerGuids = save['b']
		bulletInfo = save['bi']
		fascists = save['f']
		forcePres = save['fp']
		greyAvatarGuids = save['gag']
		greyPlayerSteamIds = save['gp']
		greyPlayerHandGuids = save['gphg']
		hitler = save['h']
		imprisonInfo = save['ii']
		inspected = save['in']
		jaCardGuids = save['ja']
		lastFascistPlayed = save['lfp']
		lastLiberalPlayed = save['llp']
		lastChan = save['lc']
		lastPres = save['lp']
		lastVote = save['lv']
		mainNotes = save['mn']
		neinCardGuids = save['nein']
		notate = save['note']
		noteTakerNotes = save['ntn']
		noteTakerCurrLine = save['ntcl']
		options = save['o']
		players = save['p']
		playerRoleCardGuids = save['prcg']
		playerStatus = save['ps']
		playerStatusButtonGuids = save['psbg']
		roles = save['r']
		started = save['s']
		text = save['t']
		voteNotes = save['vn']
		voteNotebook = save['vnb']
		if save.runoff then resumeRunoff(save.runoff) end
		cardState = save.expansionPlays
		if save.passedVote then
			disableVote, votePassed, blockDraw = true, true, save.passedVote.drew
		end
	end
	alwaysInit()
	if getObjectFromGUID('a0ae61') then setupAbilityPlays(cardState) end
	if not started then
		mainNotes = '[FFFF00]Secret Hitler: Consolidator Edition\n' ..
						'Version ' ..  UPDATE_VERSION .. ' (' .. string.len(Global.getLuaScript()) .. ')\n' ..
						'\n[-]Based on the board game:\n\n[FF0000]Secret Hitler[-]\ndesigned by\n[0080F8]Max Temkin[-],\n[0080F8]Mike Boxleiter[-],\n[0080F8]Tommy Maranges[-]\nand Illustrated by\n[0080F8]Mackenzie Schubert.[-]\n\n' ..
						'Check the notebook for additional\ninformation and subscribe on the\nworkshop to make sure you have the\nlatest version.\n\n' ..
						'Only the president can draw cards.\n\nTo topdeck a card move the election tracker\nto the \34REVEAL & PASS TOP POLICY\34 circle.\n\n'
		setNotes(mainNotes)
		local status, err = pcall(init)
		if not status then
			printToAll('ERROR LOADING: ' .. err, {1,0,0})
		end
		settingsPannelMakeButtons()
		refreshBoardCards()
	end
	if not noteTakerCurrLine or noteTakerCurrLine == 0 then
		noteTakerNotes = {}
		noteTakerCurrLine = 0
		addNewLine()
	end
end

function onSave()
	local save = {}
	save.expansionPlays = savedAbilityPlays()
	save['a'] = activePowerColor
	save['b'] = bannerGuids
	save['bi'] = bulletInfo
	save['f'] = fascists
	save['fp'] = forcePres
	save['gag'] = greyAvatarGuids
	save['gp'] = greyPlayerSteamIds
	save['gphg'] = greyPlayerHandGuids
	save['h'] = hitler
	save['ii'] = imprisonInfo
	save['in'] = inspected
	save['ja'] = jaCardGuids
	save['lfp'] = lastFascistPlayed
	save['llp'] = lastLiberalPlayed
	save['lc'] = lastChan
	save['lp'] = lastPres
	save['lv'] = lastVote
	save['mn'] = mainNotes
	save['nein'] = neinCardGuids
	save['note'] = notate
	save['ntn'] = noteTakerNotes
	save['ntcl'] = noteTakerCurrLine
	save['o'] = options
	save['p'] = players
	save['prcg'] = playerRoleCardGuids
	save['ps'] = playerStatus
	save['psbg'] = playerStatusButtonGuids
	save['r'] = roles
	save['s'] = started
	save['t'] = text
	save['vn'] = voteNotes
	save['vnb'] = voteNotebook
	if started and options.scriptedVoting and votePassed and getObjectFromGUID('a0ae63') then
		save.passedVote = {drew = blockDraw}
	else
		save.runoff = runoff
	end
	local saveString = JSON.encode(save)

	return saveString
end

function refreshHiddenZones()
	for _, player in pairs(MAIN_PLAYABLE_COLORS) do
		if options.zoneType == 1 then
			--Hide the hidden zone so we can still use it later
			tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
			tmpObj.setScale({0.01, 0.01, 0.01})
			local colorToNumber = {White = 1, Brown = 2, Red = 3, Orange = 4, Yellow = 5, Green = 6, Teal = 7, Blue = 8, Purple = 9, Pink = 10}
			tmpObj.setPosition({100, 100, 100 + colorToNumber[player] * 2})
		elseif options.zoneType == 2 then
			tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
			tmpObj.setScale({15.3268776, 5.1, 6.35014629})
			forceObjectToPlayer(tmpObj, player, {forward = 0, right = 0, up = 0, forceHeight = 3.51}, NO_ROT)
		elseif options.zoneType == 3 then
			local pos = {White = {29.65, 3.51, -32.75}, Brown = {0, 3.51, -32.75}, Red = {-29.65, 3.51, -32.75}, Orange = {-50.2, 3.51, -19.25}, Yellow = {-50.2, 3.51, 19.25}, Green = {-29.65, 3.51, 32.75}, Teal = {0, 3.51, 32.75}, Blue = {29.65, 3.51, 32.75}, Purple = {50.2, 3.51, 19.25}, Pink = {50.2, 3.51, -19.25}}
			local scale = {White = {28.4, 5.1, 10.1}, Brown = {28.4, 5.1, 10.1}, Red = {28.4, 5.1, 10.1}, Orange = {9.55, 5.1, 37.25}, Yellow = {9.55, 5.1, 37.25}, Green = {28.4, 5.1, 10.1}, Teal = {28.4, 5.1, 10.1}, Blue = {28.4, 5.1, 10.1}, Purple = {9.55, 5.1, 37.25}, Pink = {9.55, 5.1, 37.25}}

			tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
			tmpObj.setPosition(pos[player])
			tmpObj.setScale(scale[player])
			tmpObj.setRotation(NO_ROT)
		elseif options.zoneType == 4 then
			local pos = {White = {29.65, 3.51, -31.9}, Brown = {0, 3.51, -31.9}, Red = {-29.65, 3.51, -31.9}, Orange = {-50.2, 3.51, -19.25}, Yellow = {-50.2, 3.51, 19.25}, Green = {-29.65, 3.51, 31.9}, Teal = {0, 3.51, 31.9}, Blue = {29.65, 3.51, 31.9}, Purple = {50.2, 3.51, 19.25}, Pink = {50.2, 3.51, -19.25}}
			local scale = {White = {28.4, 5.1, 11.8}, Brown = {28.4, 5.1, 11.8}, Red = {28.4, 5.1, 11.8}, Orange = {9.55, 5.1, 37.25}, Yellow = {9.55, 5.1, 37.25}, Green = {28.4, 5.1, 11.8}, Teal = {28.4, 5.1, 11.8}, Blue = {28.4, 5.1, 11.8}, Purple = {9.55, 5.1, 37.25}, Pink = {9.55, 5.1, 37.25}}

			tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
			tmpObj.setPosition(pos[player])
			tmpObj.setScale(scale[player])
			tmpObj.setRotation(NO_ROT)
		elseif options.zoneType == 5 then
			local pos = {White = {29.3, 3.51, -31.9}, Brown = {0, 3.51, -31.9}, Red = {-29.3, 3.51, -31.9}, Orange = {-49.4, 3.51, -19}, Yellow = {-49.4, 3.51, 19}, Green = {-29.3, 3.51, 31.9}, Teal = {0, 3.51, 31.9}, Blue = {29.3, 3.51, 31.9}, Purple = {49.4, 3.51, 19}, Pink = {49.4, 3.51, -19}}
			local scale = {White = {29.3, 5.1, 11.8}, Brown = {29.3, 5.1, 11.8}, Red = {29.3, 5.1, 11.8}, Orange = {10.8, 5.1, 38.0}, Yellow = {10.8, 5.1, 38.0}, Green = {29.3, 5.1, 11.8}, Teal = {29.3, 5.1, 11.8}, Blue = {29.3, 5.1, 11.8}, Purple = {10.8, 5.1, 38.0}, Pink = {10.8, 5.1, 38.0}}

			tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
			tmpObj.setPosition(pos[player])
			tmpObj.setScale(scale[player])
			tmpObj.setRotation(NO_ROT)
		elseif options.zoneType == 6 then
			local pos = {White = {-29.3, 3.51, -49.4}, Brown = {-49.4, 3.51, -29.3}, Red = {-49.4, 3.51, 0}, Orange = {-49.4, 3.51, 29.3}, Yellow = {-29.3, 3.51, 49.4}, Green = {0, 3.51, 49.4}, Teal = {29.3, 3.51, 49.4}, Blue = {49.4, 3.51, 29.3}, Purple = {49.4, 3.51, 0}, Pink = {49.4, 3.51, -29.3}}
			local scale = {White = {28.4, 5.1, 10.8}, Brown = {10.8, 5.1, 28.4}, Red = {10.8, 5.1, 28.4}, Orange = {10.8, 5.1, 28.4}, Yellow = {28.4, 5.1, 10.8}, Green = {28.4, 5.1, 10.8}, Teal = {28.4, 5.1, 10.8}, Blue = {10.8, 5.1, 28.4}, Purple = {10.8, 5.1, 28.4}, Pink = {10.8, 5.1, 28.4}}

			tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
			tmpObj.setPosition(pos[player])
			tmpObj.setScale(scale[player])
			tmpObj.setRotation(NO_ROT)

			local handPos = {White = {-29.3, 4.46, -51.66}, Brown = {-51.66, 4.46, -29.3}, Red = {-51.66, 4.46, 0}, Orange = {-51.66, 4.46, 29.3}, Yellow = {-29.3, 4.46, 51.66}, Green = {0, 4.46, 51.66}, Teal = {29.3, 4.46, 51.66}, Blue = {51.66, 4.46, 29.3}, Purple = {51.66, 4.46, 0}, Pink = {51.66, 4.46, -29.3}}
			local handRot = {White = {0, 0, 0}, Brown = {0, 90, 0}, Red = {0, 90, 0}, Orange = {0, 90, 0}, Yellow = {0, 180, 0}, Green = {0, 180, 0}, Teal = {0, 180, 0}, Blue = {0, 270, 0}, Purple = {0, 270, 0}, Pink = {0, 270, 0}}
			local handParams = {
				scale = {11.66, 5.4, 4.87}
			}

			handParams.position = handPos[player]
			handParams.rotation = handRot[player]
			Player[player].setHandTransform(handParams)

			tmpObj = getObjectFromGUID(policySafety_zone_guids[player])
			forceObjectToPlayer(tmpObj, player, {forward = 0, right = 0, up = 0, forceHeight = 3.51}, NO_ROT)
		end
	end
	if options.zoneType == 6 then
		broadcastToAll('Alpha release ... still work in progress.', {1,1,1})
		local params = {type = 'Custom_Model', sound = false}
		local tableExt = {}
		local custom = {
			mesh = 'https://steamusercontent-a.akamaihd.net/ugc/933812827275737908/4A39E65F99D7809D6055BED44C2B2AF420776850/',
			diffuse = 'https://steamusercontent-a.akamaihd.net/ugc/933812827275738471/DBC87C418A1CBD45F4EB56EB0F63B65E7F042F1F/',
			type = 4,
			material = 1,
			specular_color = {223/255, 207/255, 190/255},
			specular_intensity = 0.05,
			specular_sharpness = 6.3
		}
		for i = 1, 2 do
			tableExt[i] = spawnObject(params)
			tableExt[i].setCustomObject(custom)
			tableExt[i].setLock(true)
			tableExt[i].setRotation({0, 270, 0})
			tableExt[i].setScale({0.74, 1, 1})
			tableExt[i].setLuaScript(
				'function onLoad()\r\n' ..
				'	self.interactable = false\r\n' ..
				'end\r\n')
		end
		tableExt[1].setPosition({0, 0.1, -46.2})
		tableExt[2].setPosition({0, 0.1, 46.2})
		params = {
			type = 'Custom_Assetbundle',
			scale = {14.2, 2.55, 5.4},
			callback = 'greyPlayerHandCallback',
			sound = false
		}
		custom = {
			assetbundle = 'https://steamusercontent-a.akamaihd.net/ugc/933813375181578705/3961A9B3B73895140CA5055A8745BEE4A3E39299/'
		}
		local playerHands = {}
		for i, color in ipairs(GREY_PLAYABLE_COLORS) do
			playerHands[i] = spawnObject(params)
			playerHands[i].setCustomObject(custom)
			playerHands[i].setColorTint(GREY_PLAYABLE_COLORS_RGB[color])
			playerHands[i].setDescription(color .. ' Hand')
			playerHands[i].setLock(true)
		end
		playerHands[1].setPosition({29.3, 3.5, -49.4}) -- Tan
		playerHands[2].setPosition({0, 3.5, -49.4}) -- Maroon
		refreshUI()
	end
end

function onObjectEnterScriptingZone(zone, enterObject)
	if enterObject then
		if zone.guid == topdeck_zone_guid and enterObject.guid == ELECTION_TRACKER_GUID then
			editButtonByLabel(drawPileBoard_guid, 'Draw 3', 'Topdeck', 'topdeckCard')
		elseif started and (zone.guid == DISCARD_ZONE_GUID or inTable(liberal_zone_guids, zone.guid)
				or inTable(fascist_zone_guids, zone.guid)) and isPolicyCard(enterObject) then
			-- A policy may reach its slot after the card's own drop check.
			createPolicyCardWait()
		end
	end
end

function onObjectLeaveScriptingZone(zone, leaveObject)
	if leaveObject then
		if zone.guid == topdeck_zone_guid and leaveObject.guid == ELECTION_TRACKER_GUID then
			editButtonByLabel(drawPileBoard_guid, 'Topdeck', 'Draw 3', 'drawThree')
		elseif options.policySafety then
			if inTable(policySafety_zone_guids, zone.guid) and leaveObject.tag == 'Card' and
				(leaveObject.getDescription() == FASCISTPOLICY_STRING or
				 leaveObject.getDescription() == LIBERALPOLICY_STRING) then
				if not leaveObject.is_face_down and leaveObject.held_by_color then
					broadcastToColor('Keep your policy cards face down\nwhen removing them from your hand!', leaveObject.held_by_color, {1, 0, 0})
					leaveObject.deal(1, leaveObject.held_by_color)
				end
			end
		end
	end
end

function alwaysInit()
	local tmpObj

	-- Initialize the pseudo random number generator
	math.randomseed(os.time())

	refreshUI()
	refreshStatusButtons()
	refreshExpansionButtons()

	local drawPileBoard = getObjectFromGUID(drawPileBoard_guid)
	if drawPileBoard then
		local button = {
			click_function = 'drawThree',
			label = 'Draw 3',
			function_owner = Global,
			position = {0, 0.14, 3.7},
			rotation = {0, 0, 0},
			width = 2700,
			height = 1300,
			font_size = 650
		}
		drawPileBoard.createButton(button)
	end

	for _, cardGUID in ipairs(extraRole_card_guids) do
		local card = getObjectFromGUID(cardGUID)
		if card then card.interactable = false	end
	end
	tmpObj = getObjectFromGUID(fakeMembership_card_guid)
	if tmpObj then	tmpObj.interactable = false end
	tmpObj = getObjectFromGUID(fascistMembership_card_guid)
	if tmpObj then	tmpObj.interactable = false end
	tmpObj = getObjectFromGUID(liberalMembership_card_guid)
	if tmpObj then	tmpObj.interactable = false end
end

function refreshStatusButtons()
	local tmpObj
	local buttonGUID

	for _, buttonGUID in ipairs(playerStatusButtonGuids) do
		tmpObj = getObjectFromGUID(buttonGUID)
		if tmpObj then
			tmpObj.clearButtons()
			local ownerColor = tmpObj.getName()
			local button = {
				function_owner = self,
				position = {0, 0.2, 0},
				rotation = {0, 180, 0},
				width = 2900,
				height = 1500,
				font_size = 600,
				click_function = 'changePlayerStatus'
			}
			if _G.playerStatus[ownerColor] == 1 then
				if options.zoneType == 6 then
					local greenColors = {'Brown', 'Red', 'Blue', 'Purple'}
					if inTable(greenColors, ownerColor) then
						button.color = boardGreen_rgb
					else
						button.color = boardBrown_rgb
					end
				else
					button.color = boardGreen_rgb
				end
				button.label = ''
			elseif _G.playerStatus[ownerColor] == 2 then
				button.color = stringColorToRGB('Green')
				button.label = 'Not ' .. text.hitler
			elseif _G.playerStatus[ownerColor] == 3 then
				button.color = stringColorToRGB('Yellow')
				button.label = 'Vote Only'
			elseif _G.playerStatus[ownerColor] == 4 then
				button.color = stringColorToRGB('Blue')
				button.label = 'Silenced'
			elseif _G.playerStatus[ownerColor] == 5 then
				button.color = stringColorToRGB('Red')
				button.label = bulletInfo.status
			elseif _G.playerStatus[ownerColor] == 6 then
				button.color = stringColorToRGB('Red')
				button.label = bulletInfo.status .. '\nNot ' .. text.hitler
			else
				button.color = stringColorToRGB('Red')
				button.label = imprisonInfo.status
				button.font_size = 550
			end
			tmpObj.createButton(button)
		end
	end
end

function refreshExpansionButtons()
	local fasBoard = getObjectFromGUID(fasPannel_guid)
	if fasBoard then
		fasBoard.clearButtons()
		local button = {
			click_function = 'expansionOptionStatusSwapGov',
			function_owner = self,
			position = {12, 0.2, 6},
			rotation = {0, 0, 0},
			width = 2600,
			height = 800,
			font_size = 360
		}
		if bit32.band(options.expansionOptionStatus, 1) == 1 then
			button.font_color = {0, 0, 0}
			button.color =  stringColorToRGB('Orange')
			button.label = options.expansionOptionText[2]
		else
			button.font_color = stringColorToRGB('White')
			button.color =  boardGreen_rgb
			button.label = options.expansionOptionText[1]
		end
		if bit32.band(options.expansionOptionEnabled, 1) == 1 then
			fasBoard.createButton(button)
		end

		button.click_function = 'expansionOptionStatusReverse'
		button.position = {-12, 0.2, 6}
		button.width = 2800
		if bit32.band(options.expansionOptionStatus, 2) == 2 then
			button.font_color = {0, 0, 0}
			button.color =  stringColorToRGB('Orange')
			button.label = options.expansionOptionText[4]
		else
			button.font_color = stringColorToRGB('White')
			button.color =  boardGreen_rgb
			button.label = options.expansionOptionText[3]
		end
		if bit32.band(options.expansionOptionEnabled, 2) == 2 then
			fasBoard.createButton(button)
		end
	end
end

function init()
	local tmpObj

	tmpObj = getObjectFromGUID(hitler_deck_guid)
	if tmpObj == nil then error('Hitler Deck') end
	tmpObj.interactable = false
	tmpObj.setLock(true)

	for i = 1, #fascist_deck_guids do
		tmpObj = getObjectFromGUID(fascist_deck_guids[i])
		if tmpObj == nil then error('Fascist Deck ' .. fascist_deck_guids[i]) end
		tmpObj.interactable = false
		tmpObj.setLock(true)
	end

	for i = 1, #liberal_deck_guids do
		tmpObj = getObjectFromGUID(liberal_deck_guids[i])
		if tmpObj == nil then error('Liberal Deck ' .. liberal_deck_guids[i]) end
		tmpObj.interactable = false
		tmpObj.setLock(true)
	end

	tmpObj = getObjectFromGUID(fascist_deck_extra_guid)
	tmpObj.interactable = false
	tmpObj.setLock(true)

	tmpObj = getObjectFromGUID(liberal_deck_extra_guid)
	tmpObj.interactable = false
	tmpObj.setLock(true)

	tmpObj = getObjectFromGUID(PRESIDENT_GUID)
	if tmpObj == nil then error('President') end
	tmpObj.interactable = false
	tmpObj.setLock(true)
	tmpObj = getObjectFromGUID(CHANCELOR_GUID)
	if tmpObj == nil then error('Chancellor') end
	tmpObj.interactable = false
	tmpObj.setLock(true)
	tmpObj = getObjectFromGUID(PREV_PRESIDENT_GUID)
	if tmpObj == nil then error('Prev President') end
	tmpObj.setLock(true)
	tmpObj = getObjectFromGUID(PREV_CHANCELOR_GUID)
	if tmpObj == nil then error('Prev Chancellor') end
	tmpObj.setLock(true)

	tmpObj = getObjectFromGUID(ELECTION_TRACKER_GUID)
	if tmpObj == nil then error('Election Tracker') end
	tmpObj.setLock(true)

	for i, player in ipairs(MAIN_PLAYABLE_COLORS) do
		tmpObj = getObjectFromGUID(HIDDEN_ZONE_GUIDS[player])
		if tmpObj == nil then error(player .. ' Hidden Zone') end
	end

	--Expansion
	tmpObj = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
	if tmpObj then	tmpObj.interactable = false end
	tmpObj = getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
	if tmpObj then	tmpObj.interactable = false end

	if options.gameType ~= 2 then
		--delete board cards
		testActionUsedPolicyZones(
			function(p) return isBoardCard(p) or isPolicyNotUsedCard(p) end,
			function(p) p.destruct() end,
			nil)
	end
end

-- Hotseat gives every seat host rights. Pick just one owner in table order,
-- even if the list of players has been shuffled.
local function noteTakerOwner()
	local promoted, first
	for _, color in ipairs(MAIN_PLAYABLE_COLORS) do
		if inTable(players, color) then
			if Player[color].host then return color end
			if Player[color].admin then promoted = promoted or color end
			first = first or color
		end
	end
	-- With a spectating host, leave shared controls admin-only until assigned.
	return promoted or (options.noteType > 6 and first) or ''
end

function setupNoteTaker(color)
	-- Also find a board restored from a midgame save. Reassign it in place so
	-- the shared notes survive and the chat command cannot make copies.
	for _, board in ipairs(getObjects()) do
		if board.getVar('playerNoteTaker') ~= nil then
			if color then
				if not board.getVar('sharedHistory') then
					return 'Use the private notetaker menu to change its owner.'
				end
				setupPlayer(board, color)
			end
			return
		end
	end

	color = color or noteTakerOwner()
	local params = {position = {-100, 100, -100}, sound = false}
	if options.noteType == 1 then
		params.type = 'Chess_Board'
		params.scale = {1.55, 1.55, 1.55}
	elseif options.noteType == 2 then
		params.type = 'Go_Board'
		params.scale = {1.45, 1.45, 1.45}
	elseif options.noteType == 3 then
		params.type = 'Checker_Board'
		params.scale = {1.55, 1.55, 1.55}
	elseif options.noteType == 4 then
		params.type = 'reversi_board'
		params.scale = {1.45, 1.45, 1.45}
	elseif options.noteType == 5 then
		params.type = 'Custom_Board'
		params.scale = {1, 1, 1}
	elseif options.noteType == 6 then
		params.type = 'Custom_Model'
		params.scale = {1.05, 1.05, 1.05}
	elseif options.noteType > 6 then
		params.type = 'backgammon_board'
		params.scale = {1.8, 1.8, 1.8}
	end
	local notetaker = spawnObject(params)
	local shared = tostring(options.noteType < 7)
	notetaker.setLuaScript(newNoteTakerLuaScript(color, shared, tostring(options.noteType == 8),
		'false', 'false', 'false', shared))
	if options.noteType == 5 then
		local custom = {}
		custom.image = 'https://steamusercontent-a.akamaihd.net/ugc/486766424829587499//FDF54ECD5D1706DE0A590239E84D62CDE757FE46/'
		notetaker.setCustomObject(custom)
	elseif options.noteType == 6 then
		local custom = {}
		custom.diffuse = 'https://steamusercontent-a.akamaihd.net/ugc/478894184492866532/6639B6E1AB511AB10D53DB91B2A47A0A63410DDF/'
		custom.mesh = 'https://steamusercontent-a.akamaihd.net/ugc/478894184492865468/51C18F993BBDD5D1B55FE5261A625B2CE0B2FD9F/'
		custom.type = 4
		custom.material = 3
		notetaker.setCustomObject(custom)
	end
end

function onChat(messageIn, player)
	local message = string.gsub(messageIn, '%s+', ' ')
	local messageTable = string.tokenize(message, ' ')
	messageTable[1] = string.lower(messageTable[1])

	if messageTable[1] == 'roundcheck' and #messageTable == 1 then
		if player.admin then
			player.print(roundCheck())
		else
			player.print('Round check is available to the host and promoted players.')
		end
		return false
	elseif messageTable[1] == 'r' then
		if started then
			player:print(tellRole(player.color))
		else
			player:print('[FF0000]ERROR: Game not started.[-]')
		end
		return false
	elseif messageTable[1] == 'l' then
		player:print(lastVote)
		return false
	elseif messageTable[1] == 'list' then
		player:print('Connect order:')
		for _, p in pairs(Player.getPlayers()) do
			if player.admin then
				player:print(p.steam_name .. ' ' .. p.steam_id, stringColorToRGB(p.color))
			else
				player:print(p.steam_name, stringColorToRGB(p.color))
			end
		end
		return false
	elseif messageTable[1] == 'h' then
		if options.voteHistory then
			player:print(string.gsub(voteNotebook, '\n$', ''))
		else
			player:print('[FF0000]ERROR: Full vote history is not enabled.[-]')
		end
		return false
	elseif messageTable[1] == 'n' then
		player:print(string.gsub(noteTakerNotesString(100, false, true), '\n$', ''))
		return false
	elseif messageTable[1] == 'o' then
		player:print(string.gsub(tableToString(options), '\n$', ''))
		return false
	elseif messageTable[1] == 'v' then
		player:print(versionInfo())
		return false
	elseif messageTable[1] == 'notetaker' and player.admin then
		if started then
			if messageTable[2] then
				messageTable[2] = string.titlecase(messageTable[2])
				if inTable(MAIN_PLAYABLE_COLORS, messageTable[2]) then
					local message = setupNoteTaker(messageTable[2])
					if message then player.print(message) end
				else
					player:print('ERROR: Unknown color ' .. messageTable[2] .. '.', {1, 0, 0})
				end
			end
		else
			player:print('ERROR: Game has not started.', {1, 0, 0})
		end
		return false
	elseif messageTable[1] == 'returnvotes' and player.admin then
		if started then
			returnVoteCardsToHand()
		else
			player:print('ERROR: Game has not started.', {1, 0, 0})
		end
		return false
	elseif messageTable[1] == 'c' and player.admin then
		if messageTable[2] then
			messageTable[2] = string.titlecase(messageTable[2])
			if inTable(MAIN_PLAYABLE_COLORS, messageTable[2]) or messageTable[2] == 'Black' or messageTable[2] == 'Grey' then
				if messageTable[3] then
					local playerFound = getPlayerByNameSteamID(messageTable[3], Player.getPlayers())
					if playerFound then
						playerFound:changeColor(messageTable[2])
					else
						player:print('ERROR: ' .. messageTable[3] .. ' not found.', {1, 0, 0})
					end
				else
					player:changeColor(messageTable[2])
				end
			else
				player:print('ERROR: Unknown color ' .. messageTable[2] .. '.', {1, 0, 0})
			end
		else
			player:print('ERROR: No color given.', {1, 0, 0})
		end
		return false
	elseif messageTable[1] == 'promote' and (player.admin or inTable(trusted_players, player.steam_id)) then
		if messageTable[2] then
			local playerFound = getPlayerByNameSteamID(messageTable[2], Player.getPlayers())
			if playerFound then
				playerFound.promote()
			else
				player:print(messageTable[2] .. ' not found.', {1, 0, 0})
			end
		else
			player.promote()
		end
		return false
	elseif messageTable[1] == 'kick' and player.admin then
		if messageTable[2] then
			local playerFound = getPlayerByNameSteamID(messageTable[2], Player.getPlayers())
			if playerFound then
				playerFound.kick()
			else
				player:print(messageTable[2] .. ' not found.', {1, 0, 0})
			end
		end
		return false
	elseif messageTable[1] == 'grey' and player.admin then
		if messageTable[2] then
			messageTable[2] = string.titlecase(messageTable[2])
			if messageTable[2] == 'Lib' or messageTable[2] == 'Fas' then
				for _, p in pairs(Player.getPlayers()) do
					if inTable(fascists, p.color) then
						if messageTable[2] == 'Fas' then
							p:changeColor('Grey')
						end
					elseif inTable(hitler, p.color) then
						if messageTable[2] == 'Fas' then
							p:changeColor('Grey')
						end
					elseif inTable(players, p.color) then
						if messageTable[2] == 'Lib' then
							p:changeColor('Grey')
						end
					end
				end
			else
				player:print('Unknown team ' ..messageTable[2] .. '.', {1, 0, 0})
			end
		else
			player:print('No team given.', {1, 0, 0})
		end
		return false
	elseif messageTable[1] == 'help' then
		player:print(chatHelp(player.admin))
		return false
	end
	for _, color in pairs(GREY_PLAYABLE_COLORS) do
		if greyPlayerSteamIds[color] == player.steam_id then
			printToAll("[" .. stringColorToHex(color) .. "]" .. player.steam_name .. ":[-] " .. messageIn)
			return false
		end
	end
end

function chatHelp(admin)
	local msg = 'chat commands:\n' ..
					'   r - All the role information you can know\n' ..
					'   l - Shows the last vote\n' ..
					'   list - players by connect order (includes steam ids for admins)\n' ..
					'   h - Vote history\n' ..
					'   n - All of the notes\n' ..
					'   o - current options\n' ..
					'   v - Version info\n' ..
					'   help - This message'
	if admin then
		msg = msg .. '\nadmin chat commands:\n' ..
					'   notetaker color - move the shared notetaker to that color\n' ..
					'   roundcheck - privately check election progress\n' ..
					'   returnvotes - return all vote cards\n' ..
					'   c color [name* or steam id] - sets player to color\n' ..
					'   promote [name* or steam id] - promotes/demotes player\n' ..
					'   kick name* or steam id - kicks the player\n' ..
					'   grey [Fas or Lib] - moves team to grey (for use with Waitlist Tool)\n' ..
					'   * partial name allowed but must be distinct'
	end
	return msg
end

function settingsPannelMakeButtons()
	local settingsPannel = getObjectFromGUID(settingsPannel_guid)
	if settingsPannel then
		settingsPannel.clearButtons()

		local buttonParam = {
			font_color = {0, 0, 0},
			rotation = {0, 0, 0},
			width = 0,
			height = 0,
			font_size = 480,
			function_owner = self,
			click_function = 'nullFunction'
		}
		local startX = -6.1
		local offsetZ = 1.32

		local startZ = -22.9
		buttonParam.label = '[u]Game Type[/u]'
		buttonParam.position = {0, 0.2, startZ - 1.4}
		settingsPannel.createButton(buttonParam)
		makeSquareButtonLabel(settingsPannel, options.gameType == 0, radio_string, '', 'Original', 'gameTypeZero', {startX, 0.2, startZ}, 2.45, not customOnly)
		makeSquareButtonLabel(settingsPannel, options.gameType == 2, radio_string, '', 'Custom', 'gameTypeTwo', {startX, 0.2, startZ + offsetZ * 1}, 2.3, true)
		makeDecIncButtonsLabel(settingsPannel, options.liberalCards, '-', '+', 'Liberal Cards', 'decLiberalCards', 'incLiberalCards', {startX + 1.3, 0.2, startZ + offsetZ * 2}, 6.1, false, options.gameType == 2)
		makeDecIncButtonsLabel(settingsPannel, options.fascistCards, '-', '+', 'Fascist Cards', 'decFascistCards', 'incFascistCards', {startX + 1.3, 0.2, startZ + offsetZ * 3}, 6.1, false, options.gameType == 2)
		makeDecIncButtonsLabel(settingsPannel, options.greyCards, '-', '+', 'Grey Cards', 'decGreyCards', 'incGreyCards', {startX + 1.3, 0.2, startZ + offsetZ * 4}, 5.65, false, options.gameType == 2)

		startZ = -14.7
		buttonParam.label = '[u]Note Taker[/u]'
		buttonParam.position = {0, 0.2, startZ - 1.4}
		settingsPannel.createButton(buttonParam)
		local labels = {'Dark wood', 'Light wood (tintable)', 'Red wood (tintable)', 'Black plastic', 'Board image', 'Swiss cheese', 'Private only', 'Cooperative'}
		local offsets = {4.4, 6.6, 6.3, 4.7, 4.7, 4.7, 4.6, 4.6}
		makeDecIncButtonsLabel(settingsPannel, options.noteType, '-', '+', labels, 'decNoteType', 'incNoteType', {startX, 0.2, startZ}, offsets, false, true)
		makeSquareButtonLabel(settingsPannel, options.autoNotate, check_string, '', 'Auto notate', 'autoNotateFlip', {startX, 0.2, startZ + offsetZ}, 3.4, true)

		startZ = -10.5
		buttonParam.label = '[u]Hidden Zones[/u]'
		buttonParam.position = {0, 0.2, startZ - 1.4}
		settingsPannel.createButton(buttonParam)
		labels = {'None', 'Small', 'Gap (version 1)', 'Gap (version 2)', 'Large', '11-12 Players'}
		offsets = {3.2, 3.3, 5.3, 5.35, 3.3, 4.8}
		makeDecIncButtonsLabel(settingsPannel, options.zoneType, '-', '+', labels, 'decZoneType', 'incZoneType', {startX, 0.2, startZ}, offsets, false, options.zoneType ~= 6)

		startZ = -7.6
		buttonParam.label = '[u]Voting[/u]'
		buttonParam.position = {0, 0.2, startZ - 1.4}
		settingsPannel.createButton(buttonParam)
		makeSquareButtonLabel(settingsPannel, options.voteHistory, check_string, '', 'History', 'voteHistoryFlip', {startX, 0.2, startZ}, 2.3, true)
		makeSquareButtonLabel(settingsPannel, options.scriptedVoting, check_string, '', 'Scripted', 'scriptedVotingFlip', {startX, 0.2, startZ + offsetZ}, 2.5, true)

		startZ = -3.2
		buttonParam.label = '[u]Security[/u]'
		buttonParam.position = {0, 0.2, startZ - 1.4}
		settingsPannel.createButton(buttonParam)
		makeSquareButtonLabel(settingsPannel, options.security, check_string, '', 'Main security', 'mainSecurityFlip', {startX, 0.2, startZ}, 3.7, true)
		makeSquareButtonLabel(settingsPannel, options.policySafety, check_string, '', 'Policy safety', 'policySafetyFlip', {startX, 0.2, startZ + offsetZ}, 3.5, true)

		startZ = 1
		buttonParam.label = '[u]Other Options[/u]'
		buttonParam.position = {0, 0.2, startZ - 1.4}
		settingsPannel.createButton(buttonParam)
		makeSquareButtonLabel(settingsPannel, options.dealRoleCards, check_string, '', 'Deal role', 'roleCardFlip', {startX, 0.2, startZ}, 2.7, true)
		makeSquareButtonLabel(settingsPannel, options.dealPartyCards, check_string, '', 'Deal party membership', 'partyCardFlip', {startX, 0.2, startZ + offsetZ}, 5.8, true)
		makeSquareButtonLabel(settingsPannel, options.shufflePlayers, check_string, '', 'Shuffle players', 'shufflePlayersFlip', {startX, 0.2, startZ + offsetZ * 2}, 4, true)
		makeSquareButtonLabel(settingsPannel, options.shuffleHost, check_string, '', 'Shuffle host', 'shuffleHostFlip', {startX + 1.3, 0.2, startZ + offsetZ * 3}, 3.3, options.shufflePlayers)

		--Expansion
		local abilitiesDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
		if abilitiesDeck then
			startZ = 7.8
			buttonParam.label = '[u]Fan Expansion[/u]'
			buttonParam.position = {0, 0.2, startZ - 1.4}
			settingsPannel.createButton(buttonParam)
			makeDecIncButtonsLabel(settingsPannel, options.expansionAmount, '-', '+', 'Cards', 'decExpansionAmount', 'incExpansionAmount', {startX, 0.2, startZ}, 4.7, false, true)
			makeSquareButtonLabel(settingsPannel, bit32.band(options.expansionOptionEnabled, 1) == 1, check_string, '', 'Swap government', 'expansionOptionEnabledSwapGov', {startX, 0.2, startZ + offsetZ}, 4.7, true)
			makeSquareButtonLabel(settingsPannel, bit32.band(options.expansionOptionEnabled, 4) == 4, check_string, '', 'Swap power', 'expansionOptionEnabledSwapPower', {startX + 1.3, 0.2, startZ + offsetZ * 2}, 3.4, bit32.band(options.expansionOptionEnabled, 1) == 1)
			makeSquareButtonLabel(settingsPannel, bit32.band(options.expansionOptionEnabled, 2) == 2, check_string, '', 'Reverse', 'expansionOptionEnabledReverse', {startX, 0.2, startZ + offsetZ * 3}, 2.4, true)
			makeSquareButtonLabel(settingsPannel, bit32.band(options.expansionOptionEnabled, 8) == 8, check_string, '', 'Setup power abilities', 'expansionOptionEnabledSetupPowerAbilities', {startX, 0.2, startZ + offsetZ * 4}, 5.3, true)
		end

		buttonParam = {
			click_function = 'setupStart',
			label = 'Start',
			function_owner = self,
			position = {0, 0.2, 23.5},
			rotation = {0, 0, 0},
			width = 3300,
			height = 1700,
			font_size = 750
		}
		settingsPannel.createButton(buttonParam)
	else
		printToAll('ERROR: Settings pannel not found.', {1,0,0})
	end
end

function makeSquareButtonLabel(objectIn, valueIn, trueButtonTextIn, falseButtonTextIn, labelTextIn, clickFunctionIn, buttonPositionIn, textOffsetIn, enabledIn)
	local buttonParam = {
		rotation = {0, 0, 0},
		width = 600,
		height = 600,
		font_size = 480,
		function_owner = self,
		click_function = clickFunctionIn,
		position = buttonPositionIn
	}
	local textParam = {
		label = labelTextIn,
		font_color = {0, 0, 0},
		rotation = {0, 0, 0},
		width = 0,
		height = 0,
		font_size = 480,
		function_owner = self,
		click_function = 'nullFunction',
		position = {buttonPositionIn[1] + textOffsetIn, buttonPositionIn[2], buttonPositionIn[3]}
	}
	if valueIn then
		buttonParam.label = trueButtonTextIn
	else
		buttonParam.label = falseButtonTextIn
	end
	if not enabledIn then
		buttonParam.click_function = 'nullFunction'
		buttonParam.color = stringColorToRGB('Grey')
		buttonParam.font_color = {0.3, 0.3, 0.3}
		textParam.font_color = {0.3, 0.3, 0.3}
	end
	objectIn.createButton(buttonParam)
	objectIn.createButton(textParam)
end

function makeDecIncButtonsLabel(objectIn, valueIn, decButtonTextIn, incButtonTextIn, labelTextIn, decFunctionIn, incFunctionIn, positionIn, textOffsetIn, showValueIn, enabledIn)
	local buttonParam = {
		font_color = {0, 0, 0},
		rotation = {0, 0, 0},
		width = 0,
		height = 0,
		font_size = 480,
		function_owner = self,
		click_function = 'nullFunction'
	}

	local valueOffset
	if type(labelTextIn) == 'table' then
		valueOffset = 0
		buttonParam.label = labelTextIn[valueIn]
		buttonParam.position = {positionIn[1] + textOffsetIn[valueIn], positionIn[2], positionIn[3]}
	else
		valueOffset = 1.3
		buttonParam.label = labelTextIn
		buttonParam.position = {positionIn[1] + textOffsetIn, positionIn[2], positionIn[3]}
	end
	if not enabledIn then
		buttonParam.font_color = {0.3, 0.3, 0.3}
	end
	objectIn.createButton(buttonParam)

	if not enabledIn then
		buttonParam.color = stringColorToRGB('Grey')
	end
	buttonParam.label = decButtonTextIn
	buttonParam.position = positionIn
	buttonParam.width = 600
	buttonParam.height = 600
	if enabledIn then
		buttonParam.click_function = decFunctionIn
	end
	objectIn.createButton(buttonParam)

	buttonParam.label = incButtonTextIn
	buttonParam.position = {positionIn[1] + 1.3 + valueOffset, positionIn[2], positionIn[3]}
	if enabledIn then
		buttonParam.click_function = incFunctionIn
	end
	objectIn.createButton(buttonParam)

	if valueOffset > 0 then
		buttonParam.label = valueIn
		if enabledIn then
			buttonParam.click_function = incFunctionIn
		end
		buttonParam.position = {positionIn[1] + valueOffset, positionIn[2], positionIn[3]}
		objectIn.createButton(buttonParam)
	end
end

function gameTypeZero(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.gameType = 0
		options.fascistCards = 11
		options.liberalCards = 6
		options.greyCards = 0
		refreshBoardCards()
		settingsPannelMakeButtons()
	end
end

function gameTypeTwo(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.gameType = 2
		refreshBoardCards()
		settingsPannelMakeButtons()
	end
end

function decNoteType(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.noteType > 1 then
			options.noteType = options.noteType - 1
		end
		settingsPannelMakeButtons()
	end
end

function incNoteType(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.noteType < 8 then
			options.noteType = options.noteType + 1
		end
		settingsPannelMakeButtons()
	end
end

function decZoneType(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.zoneType > 1 then
			options.zoneType = options.zoneType - 1
		end
		refreshHiddenZones()
		settingsPannelMakeButtons()
	end
end

function incZoneType(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.zoneType < 6 then
			options.zoneType = options.zoneType + 1
		end
		refreshHiddenZones()
		settingsPannelMakeButtons()
	end
end

function roleCardFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.dealRoleCards = not options.dealRoleCards
		settingsPannelMakeButtons()
	end
end

function partyCardFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.dealPartyCards = not options.dealPartyCards
		settingsPannelMakeButtons()
	end
end

function scriptedVotingFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.scriptedVoting = not options.scriptedVoting
		settingsPannelMakeButtons()
	end
end

function autoNotateFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.autoNotate = not options.autoNotate
		settingsPannelMakeButtons()
	end
end

function mainSecurityFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.security = not options.security
		settingsPannelMakeButtons()
	end
end

function policySafetyFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.policySafety = not options.policySafety
		settingsPannelMakeButtons()
	end
end

function voteHistoryFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.voteHistory = not options.voteHistory
		settingsPannelMakeButtons()
	end
end

function shufflePlayersFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.shufflePlayers = not options.shufflePlayers
		settingsPannelMakeButtons()
	end
end

function shuffleHostFlip(clickedObject, playerColor)
	if Player[playerColor].admin then
		options.shuffleHost = not options.shuffleHost
		settingsPannelMakeButtons()
	end
end

function expansionOptionEnabledSwapGov(clickedObject, playerColor)
	if Player[playerColor].admin then
		if bit32.band(options.expansionOptionEnabled, 1) == 1 then
			options.expansionOptionEnabled = options.expansionOptionEnabled - 1
		else
			options.expansionOptionEnabled = options.expansionOptionEnabled + 1
		end
		refreshExpansionButtons()
		settingsPannelMakeButtons()
	end
end

function expansionOptionEnabledReverse(clickedObject, playerColor)
	if Player[playerColor].admin then
		if bit32.band(options.expansionOptionEnabled, 2) == 2 then
			options.expansionOptionEnabled = options.expansionOptionEnabled - 2
		else
			options.expansionOptionEnabled = options.expansionOptionEnabled + 2
		end
		refreshExpansionButtons()
		settingsPannelMakeButtons()
	end
end

function expansionOptionEnabledSwapPower(clickedObject, playerColor)
	if Player[playerColor].admin then
		if bit32.band(options.expansionOptionEnabled, 4) == 4 then
			options.expansionOptionEnabled = options.expansionOptionEnabled - 4
		else
			options.expansionOptionEnabled = options.expansionOptionEnabled + 4
		end
		settingsPannelMakeButtons()
	end
end

function expansionOptionEnabledSetupPowerAbilities(clickedObject, playerColor)
    if Player[playerColor].admin then
        if bit32.band(options.expansionOptionEnabled, 8) == 8 then
            options.expansionOptionEnabled = options.expansionOptionEnabled - 8
        else
            options.expansionOptionEnabled = options.expansionOptionEnabled + 8
        end
        refreshExpansionButtons()
        settingsPannelMakeButtons()
    end
end

function expansionOptionStatusSwapGov(clickedObject, playerColor)
	if Player[playerColor].admin then
		if bit32.band(options.expansionOptionStatus, 1) == 1 then
			options.expansionOptionStatus = options.expansionOptionStatus - 1
		else
			options.expansionOptionStatus = options.expansionOptionStatus + 1
		end
		refreshExpansionButtons()
	end
end

function expansionOptionStatusReverse(clickedObject, playerColor)
	if Player[playerColor].admin then
		if bit32.band(options.expansionOptionStatus, 2) == 2 then
			options.expansionOptionStatus = options.expansionOptionStatus - 2
		else
			options.expansionOptionStatus = options.expansionOptionStatus + 2
		end
		refreshExpansionButtons()
	end
end

function decLiberalCards(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.liberalCards > 5 then
			options.liberalCards = options.liberalCards - 1
		end
		settingsPannelMakeButtons()
	end
end

function incLiberalCards(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.liberalCards < 8 then
			options.liberalCards = options.liberalCards + 1
		end
		settingsPannelMakeButtons()
	end
end

function decFascistCards(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.fascistCards > 10 then
			options.fascistCards = options.fascistCards - 1
		end
		settingsPannelMakeButtons()
	end
end

function incFascistCards(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.fascistCards < 15 then
			options.fascistCards = options.fascistCards + 1
		end
		settingsPannelMakeButtons()
	end
end

function decGreyCards(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.greyCards > 0 then
			options.greyCards = options.greyCards - 1
		end
		settingsPannelMakeButtons()
	end
end

function incGreyCards(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.greyCards < 2 then
			options.greyCards = options.greyCards + 1
		end
		settingsPannelMakeButtons()
	end
end

function decExpansionAmount(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.expansionAmount > 0 then
			options.expansionAmount = options.expansionAmount - 1
		end
		settingsPannelMakeButtons()
	end
end

function incExpansionAmount(clickedObject, playerColor)
	if Player[playerColor].admin then
		if options.expansionAmount < 4 then
			options.expansionAmount = options.expansionAmount + 1
		end
		settingsPannelMakeButtons()
	end
end

function addJaCard(cardIn)
	local player = string.gsub(cardIn.getDescription(), '\'s Ja Card', '')
	jaCardGuids[player] = cardIn.getGUID()
end

function addNeinCard(cardIn)
	local player = string.gsub(cardIn.getDescription(), '\'s Nein Card', '')
	neinCardGuids[player] = cardIn.getGUID()
end

function displayBannerCardsCoroutine()
	local tmpZone = getObjectFromGUID(bannerZoneGuid)
	local inZone = tmpZone.getObjects()
	local policyCard = nil
	local boardCard = nil

	-- get the cards
	for _, j in ipairs(inZone) do
		if isPolicyCard(j) then
			policyCard = j
		elseif isBoardCard(j) and not isSubBoardCard(j) then
			boardCard = j
		end
	end

	-- kill old banners
	if bannerGuids then
		for _, j in ipairs(bannerGuids) do
			destroyObjectByGUID(j)
		end
	end
	bannerGuids = {}

	-- display and board card handler
	if policyCard and boardCard and not topdeck then
		displayBannerCard(policyCard, -14.5, 0)
		displayBannerCard(boardCard, 20.5, 4)
		boardCardHandler(boardCard)
	else
		displayBannerCard(policyCard, 0, 0)
		if lastPres and not topdeck then
			movePlacards(nextPres(lastPres), true)
		end
	end

	-- A topdeck finishes the old round without moving either placard.
	if topdeck then shxNextGovernment() end
	topdeck = false

	-- Win check
	if lastLiberalPlayed > 5 or lastFascistPlayed > 6 then
		if not options.dealRoleCards then giveRoleCards() end
	end

	return true
end

function displayBannerCard(card, offset, bannerGuidsOffset)
	local bannerCard = {}
	local params = {sound = false}
	params.snap_to_grid = false
	params.position = {offset, 43, 144}
	bannerCard[1] = card.clone(params)
	params.position = {-offset, 43, -144}
	bannerCard[2] = card.clone(params)
	params.position = {144, 43, -offset}
	bannerCard[3] = card.clone(params)
	params.position = {-144, 43, offset}
	bannerCard[4] = card.clone(params)
	wait(5)
	bannerCard[1].setRotation({90, 180, 0})
	bannerCard[2].setRotation({90, 0, 0})
	bannerCard[3].setRotation({90, 270, 0})
	bannerCard[4].setRotation({90, 90, 0})
	for i, j in ipairs(bannerCard) do
		bannerCard[i].setScale({13, 0, 13})
		bannerCard[i].setLock(true)
		bannerCard[i].interactable = false
		bannerGuids[i + bannerGuidsOffset] = bannerCard[i].guid
	end
end

function boardCardHandler(card)
	local powerHolder = lastPres
	if bit32.band(options.expansionOptionEnabled, 4) == 4 and bit32.band(options.expansionOptionStatus, 1) == 1 then
		powerHolder = lastChan
	end
	if powerHolder then
		if isBoardCardInspect(card) then
			--expansion
			local abilitiesDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
			if abilitiesDeck then
				broadcastToAll('Delaying inspect 5 seconds...', {1,1,1})
				sleep(5)
			end
			if not options.dealPartyCards then createInspectButtons(powerHolder) end
			if options.autoNotate then
				notateInfo(powerHolder, 'inspects', '', '', true)
			end
		elseif isBoardCardPickPres(card) then
			if options.autoNotate then
				notateInfo(powerHolder, 'gives pres to', '', '', true)
			end
		elseif isBoardCardBullet(card) then
			giveBullet(powerHolder)
			bulletInfo.shooterColor = powerHolder
			if options.autoNotate then
				notateInfo(powerHolder, string.lower(bulletInfo.action), '', '', true)
			end
		elseif isBoardCardImprison(card) then
			giveImprison(powerHolder)
			imprisonInfo.shooterColor = powerHolder
			if options.autoNotate then
				notateInfo(powerHolder, string.lower(imprisonInfo.action), '', '', true)
			end
		elseif isBoardCardTopCard(card) then
			smartBroadcastToColor('Examine the top card from the deck and put it back in the draw pile.', powerHolder, {1, 1, 1})
			drawCards(1, powerHolder)
			if options.autoNotate then
				notateInfo(powerHolder, 'examines deck:', '', '', false)
			end
		elseif isBoardCardTopThree(card) then
			smartBroadcastToColor('Examine the top three cards from the deck and put them back in the draw pile (right to left to keep the order).', powerHolder, {1, 1, 1})
			drawCards(3, powerHolder)
			if options.autoNotate then
				notateInfo(powerHolder, 'examines deck:', '', '', false)
			end
		end
	else
		printToAll('ERROR: Player ' .. powerHolder .. ' not found.', {1,0,0})
	end

	if powerHolder and lastPres then
		if isBoardCardPickPres(card) then
			local saveForcePres = forcePres
			forcePres = nil
			movePlacards(powerHolder, true)
			if saveForcePres then
				forcePres = saveForcePres
			else
				forcePres = nextPres(lastPres)
			end
		else
			movePlacards(nextPres(lastPres), true)
		end
	end
end

local function canPreside(color)
	local status = playerStatus[color] or 1
	return inTable(players, color) and (status <= 2 or status == 4)
end

function nextPres(playerIn)
	-- The deal shuffles players. Follow the physical seats for at most one lap.
	local step = bit32.band(options.expansionOptionStatus, 2) == 2 and -1 or 1
	local count = #ALL_PLAYABLE_COLORS
	for index, color in ipairs(ALL_PLAYABLE_COLORS) do
		if color == playerIn then
			for offset = 1, count do
				local nextColor = ALL_PLAYABLE_COLORS[(index - 1 + step * offset) % count + 1]
				if canPreside(nextColor) then return nextColor end
			end
			return nil
		end
	end
end

function movePlacards(playerIn, returnVoteCards, beforeCounters)
	shxNextGovernment()
	shxEndElection()
	runoff = nil -- A new presidency ends any pending response or second ballot.
	local moveToPlayer = playerIn
	if forcePres then
		-- The regular successor may have died during a special election.
		moveToPlayer = canPreside(forcePres) and forcePres or nextPres(forcePres)
		forcePres = nil
	end

	--Expansion
	expansionCounters(beforeCounters)

	if options.scriptedVoting and returnVoteCards then
		returnVoteCardsToHand()
		disableVote = false
		blockDraw = false
		votePassed = false
	end

	if not moveToPlayer then
		broadcastToAll('No eligible President. Check player statuses.', {1,0.7,0.2})
		return
	end
	local tmpPres = getObjectFromGUID(PRESIDENT_GUID)
	if tmpPres then
		tmpPres.setVar('lastPres', moveToPlayer)
		giveObjectToPlayer(tmpPres, moveToPlayer, {forward = 11, right = 0, up = 0, forceHeight = 2.2}, NO_ROT, false, false)
	end
	local tmpChan = getObjectFromGUID(CHANCELOR_GUID)
	if tmpChan then giveObjectToPlayer(tmpChan, moveToPlayer, {forward = 11, right = 0, up = 0, forceHeight = 2.8}, NO_ROT, false, false) end
end

function giveBullet(playerIn)
	giveBulletImprison(playerIn, bulletInfo, "markDead")
end

function markDead(tableIn)
	if type(tableIn) == 'table' then
		local victimColor = closestPlayer(tableIn[1], players, 18)
		if victimColor and victimColor ~= bulletInfo.shooterColor then
			bulletInfo.shooterColor = nil
			_G.playerStatus[victimColor] = 5
			refreshStatusButtons()
			Wait.time(function() tableIn[1].setLock(true) end, 2)
			if options.autoNotate then
				if notate.line and notate.action == string.lower(bulletInfo.action) then
					notateColor2ByObject(tableIn)
				end
			end
		end
	end
end

function giveImprison(playerIn)
	giveBulletImprison(playerIn, imprisonInfo, "markImprisoned")
end

function markImprisoned(tableIn)
	if type(tableIn) == 'table' then
		local victimColor = closestPlayer(tableIn[1], players, 18)
		if victimColor and victimColor ~= imprisonInfo.shooterColor then
			imprisonInfo.shooterColor = nil
			_G.playerStatus[victimColor] = 7
			refreshStatusButtons()
			Wait.time(function() tableIn[1].setLock(true) end, 2)
			if options.autoNotate then
				if notate.line and notate.action == string.lower(imprisonInfo.action) then
					notateColor2ByObject(tableIn)
				end
			end
		end
	end
end

function giveBulletImprison(playerIn, itemInfo, funcName)
	local params = {type = itemInfo.type, sound = false}
	local item = spawnObject(params)
	custom = {
		mesh = itemInfo.mesh,
		diffuse = itemInfo.diffuse,
		assetbundle = itemInfo.assetbundle,
		assetbundle_secondary = itemInfo.assetbundle_secondary,
		image = itemInfo.image,
		convex = itemInfo.convex,
		material = itemInfo.material,
		specular_color = itemInfo.specular_color,
		specular_intensity = itemInfo.specular_intensity,
		specular_sharpness = itemInfo.specular_sharpness,
		fresnel_strength = itemInfo.fresnel_strength
	}
	item.use_grid = itemInfo.use_grid
	item.setCustomObject(custom)
	item.setColorTint(itemInfo.colorTint)
	item.setScale(itemInfo.scale)
	item.setLuaScript(
			'function onDrop(playerColor)\r\n' ..
			'	Global.call(\'' .. funcName .. '\', {self})\r\n' ..
			'end\r\n')
	wait(5)
	item.setPosition({0, 30, 0})
	giveObjectToPlayer(item, playerIn, {forward = 20, right = 0, up = 0, forceHeight = 6}, NO_ROT)
end

function createPolicyCardWait()
	if policyWaitId then
		Wait.stop(policyWaitId)
	end
	policyWaitId = Wait.time(function()
		policyWaitId = nil
		startPolicyCardCheck()
	end, 1)
end

function startPolicyCardCheck()
	startLuaCoroutine(Global, 'policyCardCoroutine')
end

function policyCardCoroutine()
	local cardLists = {}
	local drawZone = nil
	local discardZone = nil

	local homeTracker = function()
		local tracker = getObjectFromGUID(ELECTION_TRACKER_GUID)
		if tracker then
			tracker.setPositionSmooth(electionTrackerOrgPos)
			tracker.setRotationSmooth({0, 315, 0})
		end
	end

	local movePrevPlacards = function()
		if lastPres and lastChan then
			local tmpPres = getObjectFromGUID(PREV_PRESIDENT_GUID)
			if tmpPres then giveObjectToPlayer(tmpPres, lastPres, {forward = 11, right = 0, up = 0, forceHeight = 1.1}, NO_ROT, false, false) end
			local tmpChan = getObjectFromGUID(PREV_CHANCELOR_GUID)
			if tmpChan then giveObjectToPlayer(tmpChan, lastChan, {forward = 11, right = 0, up = 0, forceHeight = 1.1}, NO_ROT, false, false) end
		end
	end

	local homePrevPlacards = function()
		local tmpPres = getObjectFromGUID(PREV_PRESIDENT_GUID)
		if tmpPres then
			tmpPres.setRotationSmooth(PREV_PRESIDENT_ROT, false, false)
			tmpPres.setPositionSmooth(PREV_PRESIDENT_POS, false, false)
		end
		local tmpChan = getObjectFromGUID(PREV_CHANCELOR_GUID)
		if tmpChan then
			tmpChan.setRotationSmooth(PREV_CHANCELOR_ROT, false, false)
			tmpChan.setPositionSmooth(PREV_CHANCELOR_POS, false, false)
		end
	end

	drawZone = getObjectFromGUID(DRAW_ZONE_GUID)
	discardZone = getObjectFromGUID(DISCARD_ZONE_GUID)

	if drawZone == nil or discardZone == nil then
		return true
	end

	-- Get the status of all cards and decks from the zones
	cardLists = getPolicyCardStatus(true)

	if options.security then
		-- protect the cards
		if #cardLists.drawDeckList == 1 and #cardLists.drawList > 1 then
			local tmpDeck = getObjectFromGUID(cardLists.drawDeckList[1])
			if tmpDeck then
				tmpDeck.interactable = false
			end
		end
		if #cardLists.discardDeckList == 1 and #cardLists.discardList > 1 then
			local tmpDeck = getObjectFromGUID(cardLists.discardDeckList[1])
			if tmpDeck then
				tmpDeck.interactable = false
			end
		end

		--Expansion
		tmpObj = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
		if tmpObj then tmpObj.interactable = false end
		tmpObj = getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
		if tmpObj then tmpObj.interactable = false end

		-- Msg if cards are added to the draw deck
		if lastDrawCt and #cardLists.drawList > lastDrawCt and #cardLists.drawDeckList == 1 then
			broadcastToAll('WARNING: One or more cards have been added to the draw deck!', {1,0,0})
		end

		if started and #cardLists.fascistList > options.fascistCards then
			broadcastToAll('CHEATING DETECTED: Too many ' .. text.fascistAbbr ..  ' ' .. text.policy .. ' cards.', {1,0,0})
		end
		if started and #cardLists.liberalList > options.liberalCards then
			broadcastToAll('CHEATING DETECTED: Too many ' .. text.liberalAbbr ..  ' ' .. text.policy .. ' cards.', {1,0,0})
		end
		if started and #cardLists.greyList > options.greyCards then
			broadcastToAll('CHEATING DETECTED: Too many ' .. text.greyAbbr ..  ' ' .. text.policy .. ' cards.', {1,0,0})
		end
	end
	lastDrawCt = #cardLists.drawList

	-- Location of all cards is known
	if started and #cardLists.fascistList == options.fascistCards and #cardLists.liberalList == options.liberalCards and #cardLists.greyList == options.greyCards and (#cardLists.discardDeckList == 0 or #cardLists.discardDeckList == 1) then
		shxCheckDiscard(cardLists)
		-- Reshuffle
		local autoNotateReshuffle = false
		if #cardLists.drawList < 3 and #cardLists.discardDeckList == 1 and (#cardLists.drawDeckList == 0 or #cardLists.drawDeckList == 1) then
			if cardLists.drawDeckList[1] then
				local tmpDeck = getObjectFromGUID(cardLists.drawDeckList[1])
				pos = tmpDeck.getPosition()
			else
				pos = getPositionByGUID(DRAW_ZONE_GUID)
			end
			broadcastToAll('Starting reshuffle...', {1,1,1})
			local discardDeck = getObjectFromGUID(cardLists.discardDeckList[1])
			discardDeck.setPositionSmooth({pos['x'], 3, pos['z']}, false, true)
			sleep(2)
			local expectedCards = #cardLists.drawList + #cardLists.discardList
			local drawDeck = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
			if drawDeck and #drawDeck.getObjects() == expectedCards then
				lastDrawCt = expectedCards
				shxBeforeShuffle(drawDeck.getGUID())
				drawDeck.shuffle()
				broadcastToAll('reshuffle done.', {1,1,1})
				if options.autoNotate then
					autoNotateReshuffle = true
				end
				local discardPileBoard = getObjectFromGUID(discardPileBoard_guid)
				if discardPileBoard then
					discardPileBoard.setName(0)
				end
			else
				broadcastToAll('ERROR: reshuffle FAILED! Please fix the issue.', {1,0,0})
				return true
			end
		end

		-- Banners and board card handler
		local liberalSlot = #cardLists.liberalPlayedList + #cardLists.liberalNotUsedList
		local fascistSlot = #cardLists.fascistPlayedList + #cardLists.fascistNotUsedList
		if #cardLists.liberalPlayedList > 0 and liberalSlot > lastLiberalPlayed then
			local zone = getObjectFromGUID(liberal_zone_guids[liberalSlot])
			local cardType = nil
			for _, j in ipairs(zone and zone.getObjects() or {}) do
				if isLiberalPolicyCard(j) and not j.is_face_down then
					cardType = text.liberalLetter
				elseif isGreyPolicyCard(j) and not j.is_face_down then
					cardType = text.greyLetter
				end
			end
			if cardType then
				lastLiberalPlayed = liberalSlot
				bannerZoneGuid = liberal_zone_guids[liberalSlot]
				shxPolicyPlaced('Liberal')
				if options.autoNotate then
					if topdeck then
						notateInfo('', 'Topdeck:', '', '[0080F8]' .. cardType .. '[-]', false)
					elseif bit32.band(options.expansionOptionStatus, 1) == 1 then
						notateInfo(lastChan, '>', lastPres, '[0080F8]' .. cardType .. '[-]', false)
					else
						notateInfo(lastPres, '>', lastChan, '[0080F8]' .. cardType .. '[-]', false)
					end
					homeTracker()
				end
				if topdeck then
					homePrevPlacards()
				else
					movePrevPlacards()
				end
				startLuaCoroutine(Global, 'displayBannerCardsCoroutine')
			end
		elseif #cardLists.fascistPlayedList > 0 and fascistSlot > lastFascistPlayed then
			local zone = getObjectFromGUID(fascist_zone_guids[fascistSlot])
			local cardType = nil
			for _, j in ipairs(zone and zone.getObjects() or {}) do
				if isFascistPolicyCard(j) and not j.is_face_down then
					cardType = text.fascistLetter
				elseif isGreyPolicyCard(j) and not j.is_face_down then
					cardType = text.greyLetter
				end
			end
			if cardType then
				lastFascistPlayed = fascistSlot
				bannerZoneGuid = fascist_zone_guids[fascistSlot]
				shxPolicyPlaced('Fascist')
				if options.autoNotate then
					if topdeck then
						notateInfo('', 'Topdeck:', '', '[FF0000]' .. cardType .. '[-]', false)
					elseif bit32.band(options.expansionOptionStatus, 1) == 1 then
						notateInfo(lastChan, '>', lastPres, '[FF0000]' .. cardType .. '[-]', false)
					else
						notateInfo(lastPres, '>', lastChan, '[FF0000]' .. cardType .. '[-]', false)
					end
					homeTracker()
					if lastFascistPlayed == 4 then notateInfo('', '', '', '[FF0000]' .. text.hitler .. ' territory![-]', false) end
				end
				if topdeck then
					homePrevPlacards()
				else
					movePrevPlacards()
				end
				startLuaCoroutine(Global, 'displayBannerCardsCoroutine')
			end
		end
		if autoNotateReshuffle then notateInfo('', '', '', '*Reshuffle*', false) end
		if lastLiberalPlayed or lastFascistPlayed then
			-- Lock placed policy cards
			if boardCardWaitId then
				Wait.stop(boardCardWaitId)
			end
			boardCardWaitId = Wait.time(
				function()
					testReadyToLock(
						function(p)
							return isPolicyCard(p) and not p.is_face_down
						end, boardCardWaitId)
				end, 1, -1)
		end
	end

	return true
end

-- Count a space once, regardless of the order TTS returns the objects in it.
-- A policy can cover a "Not Used" tile. Counting both looks one space ahead.
local function scanPolicyTrack(zones, matches, policies, played, unused, grey)
	local found = false
	for index = #zones, 1, -1 do
		local zone = getObjectFromGUID(zones[index])
		local occupied, marker
		for _, card in ipairs(zone and zone.getObjects() or {}) do
			if matches(card) then
				smartTableInsert(policies, card.guid)
				smartTableInsert(played, card.guid)
				occupied = true
			elseif isGreyPolicyCard(card) then
				smartTableInsert(grey, card.guid)
				smartTableInsert(played, card.guid)
				occupied = true
			elseif isPolicyNotUsedCard(card) then
				marker = card.guid
			end
		end
		if occupied then
			found = true
		elseif found and marker then
			smartTableInsert(unused, marker)
		end
	end
end

function getPolicyCardStatus(removeCards)
	local returnTable = {}
	returnTable.fascistList = {}
	returnTable.fascistPlayedList = {}
	returnTable.fascistNotUsedList = {}
	returnTable.liberalList = {}
	returnTable.liberalPlayedList = {}
	returnTable.liberalNotUsedList = {}
	returnTable.greyList = {}
	returnTable.drawList = {}
	returnTable.drawDeckList = {}
	returnTable.discardList = {}
	returnTable.discardDeckList = {}
	local removeCt = 0
	local cardError = false
	local drawZone = nil
	local discardZone = nil

	drawZone = getObjectFromGUID(DRAW_ZONE_GUID)
	discardZone = getObjectFromGUID(DISCARD_ZONE_GUID)

	local inZone = drawZone.getObjects()
	for i, j in ipairs(inZone) do
		if isFascistPolicyCard(j) then
			smartTableInsert(returnTable.fascistList, j.guid)
			smartTableInsert(returnTable.drawList, j.guid)
			smartTableInsert(returnTable.drawDeckList, j.guid)
		elseif isLiberalPolicyCard(j) then
			smartTableInsert(returnTable.liberalList, j.guid)
			smartTableInsert(returnTable.drawList, j.guid)
			smartTableInsert(returnTable.drawDeckList, j.guid)
		elseif isGreyPolicyCard(j) then
			smartTableInsert(returnTable.greyList, j.guid)
			smartTableInsert(returnTable.drawList, j.guid)
			smartTableInsert(returnTable.drawDeckList, j.guid)
		elseif j.tag == 'Deck' then
			smartTableInsert(returnTable.drawDeckList, j.guid)
			local inDeck = j.getObjects()
			for k, l in ipairs(inDeck) do
				if l.description == FASCISTPOLICY_STRING then
					smartTableInsert(returnTable.fascistList, l.guid)
					smartTableInsert(returnTable.drawList, l.guid)
				elseif l.description == LIBERALPOLICY_STRING then
					smartTableInsert(returnTable.liberalList, l.guid)
					smartTableInsert(returnTable.drawList, l.guid)
				elseif l.description == GREYPOLICY_STRING then
					smartTableInsert(returnTable.greyList, l.guid)
					smartTableInsert(returnTable.drawList, l.guid)
				elseif removeCards and removeCt < (#inDeck - 1) then
					local params = {}
					params.position = {0,5,0}
					params.guid = l.guid
					local card = j.takeObject(params)
					if not cardError then
						cardError = true
						printToAll('ERROR: That is not a policy card.', {1,0,0})
					end
					removeCt = removeCt + 1
				end
			end
		end
	end
	removeCt = 0
	inZone = discardZone.getObjects()
	for i, j in ipairs(inZone) do
		-- When Smuggler keeps the presidential discard, the Chancellor's
		-- discard can be a lone card. The next election still needs to start.
		if isPolicyCard(j) then
			local list = isLiberalPolicyCard(j) and returnTable.liberalList
				or isFascistPolicyCard(j) and returnTable.fascistList or returnTable.greyList
			smartTableInsert(list, j.guid)
			smartTableInsert(returnTable.discardList, j.guid)
			smartTableInsert(returnTable.discardDeckList, j.guid)
		elseif j.tag == 'Deck' then
			smartTableInsert(returnTable.discardDeckList, j.guid)
			local inDeck = j.getObjects()
			for k, l in ipairs(inDeck) do
				if l.description == FASCISTPOLICY_STRING then
					smartTableInsert(returnTable.fascistList, l.guid)
					smartTableInsert(returnTable.discardList, l.guid)
				elseif l.description == LIBERALPOLICY_STRING then
					smartTableInsert(returnTable.liberalList, l.guid)
					smartTableInsert(returnTable.discardList, l.guid)
				elseif l.description == GREYPOLICY_STRING then
					smartTableInsert(returnTable.greyList, l.guid)
					smartTableInsert(returnTable.discardList, l.guid)
				elseif removeCards and removeCt < (#inDeck - 1) then
					local params = {}
					params.position = {0,5,0}
					params.guid = l.guid
					local card = j.takeObject(params)
					if not cardError then
						cardError = true
						printToAll('ERROR: That is not a policy card.', {1,0,0})
					end
					removeCt = removeCt + 1
				end
			end
		end
	end
	scanPolicyTrack(liberal_zone_guids, isLiberalPolicyCard, returnTable.liberalList,
		returnTable.liberalPlayedList, returnTable.liberalNotUsedList, returnTable.greyList)
	scanPolicyTrack(fascist_zone_guids, isFascistPolicyCard, returnTable.fascistList,
		returnTable.fascistPlayedList, returnTable.fascistNotUsedList, returnTable.greyList)

	shxCountStash(returnTable)
	return returnTable
end

function allPolicyCardsKnown()
	local cardLists = {}

	cardLists = getPolicyCardStatus(false)
	if started and #cardLists.fascistList == options.fascistCards and #cardLists.liberalList == options.liberalCards and #cardLists.greyList == options.greyCards and #cardLists.drawDeckList == 1 and (#cardLists.discardDeckList == 0 or #cardLists.discardDeckList == 1) then
		return true
	end

	return false
end

-- Runoff uses the last failed ticket. The normal ballot return is independent
-- of how long the table takes to agree on a play.
function runoffPending()
    return runoff ~= nil and runoff.phase == 'returning' and not votePassed
end

function runoffRevoting()
    return runoff ~= nil and runoff.phase == 'revote'
end

function runoffBeforeVoting()
    if not started or disableVote or votePassed or blockDraw or topdeck or shxBlackmailDue() then return false end
    local zone = getObjectFromGUID(topdeck_zone_guid)
    if zone and inTable(zone.getObjects(), getObjectFromGUID(ELECTION_TRACKER_GUID)) then return false end
    return allPolicyCardsKnown()
end

local function trackerPosition()
    local tracker = getObjectFromGUID(ELECTION_TRACKER_GUID)
    return tracker and tracker.getPosition().x
end

function runoffTargets()
    if shxBlackmailDue() then return {},'Settle Blackmailer first.' end
    local s = runoff
    if not s then return {}, 'No failed first ballot.' end
    if votePassed or s.final then return {}, 'No failed first ballot.' end
    -- The previous-government placards and status buttons cover ordinary
    -- eligibility. Physical effects and exceptions are the table's call.
    local living = 0
    for _,color in ipairs(players) do
        local status = playerStatus[color] or 1
        if status <= 2 or status == 4 then living = living + 1 end
    end
    local previousP = living > 5 and closestPlayer(getObjectFromGUID(PREV_PRESIDENT_GUID),players,18)
    local previousC = closestPlayer(getObjectFromGUID(PREV_CHANCELOR_GUID),players,18)
    local targets = {}
    for _,color in ipairs(players) do
        if color ~= s.pres and color ~= s.chan and color ~= s.replacement
            and (playerStatus[color] or 1) <= 2 and not shxUnpopular(color)
            and color ~= previousP and color ~= previousC then
            table.insert(targets,color)
        end
    end
    return targets, 'No other eligible Chancellor.'
end

local function noteFailedTicket(pres,chan,result)
    if not options.autoNotate then return end
    local lineSave = noteTakerCurrLine
    noteTakerCurrLine = #noteTakerNotes
    if not noteTakerBlankLine(noteTakerCurrLine) then addNewLine() end
    local index = noteTakerCurrLine
    local entry = noteTakerNotes[index]
    entry.color1, entry.action, entry.color2 = pres, '>', chan
    entry.result = '[222222]' .. result .. '[-]'
    noteTakerCurrLine = lineSave
    refreshNotes(nil)
    return index
end

local function resetBallot(s)
    if not s.returned then
        returnVoteCardsToHand()
        s.returned = true
    end
    disableVote, blockDraw, votePassed = false, false, false
end

local function finishFailedVote(s)
    if runoff ~= s or s.phase ~= 'returning' then return end
    runoff = nil
    if votePassed then return end -- Decider or the Vote Passed tool.
    shxNoPolicy()
    resetBallot(s)
    if not s.final then s.blackmails = shxBlackmailSnapshot() end
    local x = trackerPosition()
    if s.pres ~= getPres() then s.changed = 'President'
    elseif s.chan ~= getChan() then s.changed = 'Chancellor'
    elseif x and s.tracker and math.abs(x - s.tracker) > 0.45 then s.changed = 'tracker' end
    if s.changed then
        -- Count the failed round even if someone already moved the pieces.
        shxAdvanceBlackmails()
        if not s.final then
            s.phase = 'manual'
            runoff = s
        end
        return
    end
    s.note = noteFailedTicket(s.pres,s.chan,'Downvoted')
    if options.autoNotate and x then
        getObjectFromGUID(ELECTION_TRACKER_GUID).translate({electionTrackerMoveX,0,0})
        s.moved = true
    end
    s.forced = forcePres
    s.counters = {}
    movePlacards(nextPres(s.pres),false,s.counters)
    if not s.final then
        s.phase = 'advanced'
        runoff = s
    end
end

resumeRunoff = function(s)
    -- Older saves may have been taken while a response panel was open.
    if s.phase == 'settling' then s.final = true end
    if s.phase ~= 'advanced' and s.phase ~= 'revote' and s.phase ~= 'manual' then s.phase = 'returning' end
    runoff = s
    disableVote, blockDraw, votePassed = s.phase == 'returning', false, false
    if disableVote then Wait.time(function() finishFailedVote(s) end,5) end
end

local function undoFailedVote(s)
    -- translate animates in TTS. Match the destination while it is moving
    -- and replace that motion, without reversing a manual correction twice.
    local marker = getObjectFromGUID(ELECTION_TRACKER_GUID)
    if s.moved and s.tracker and marker and not marker.held_by_color then
        local pos = marker.getPositionSmooth() or marker.getPosition()
        if math.abs(pos.x - s.tracker - electionTrackerMoveX) < 0.45 then
            marker.setPositionSmooth({s.tracker,pos.y,pos.z},false,true)
        end
    end
    for guid,value in pairs(s.counters or {}) do
        local o = getObjectFromGUID(guid)
        if o and o.tag == 'Counter' and o.Counter.getValue() == value-1 then o.Counter.increment() end
    end
    if not forcePres then forcePres = s.forced end
    local entry = s.note and noteTakerNotes[s.note]
    if entry and entry.color1 == s.pres and entry.color2 == s.chan and entry.result == '[222222]Downvoted[-]' then
        entry.result = '[222222]Runoff[-]'
        refreshNotes(nil)
    end
end

local function seatChancellor(color)
    local placard = getObjectFromGUID(CHANCELOR_GUID)
    if not placard or not getPlayerPosRotVectors(color).pos then return false end
    giveObjectToPlayer(placard,color,{forward=11,right=0,up=0,forceHeight=2.8},NO_ROT,false,true)
    return true
end

function runoffResolve(color)
    if shxBlackmailDue() then return false,'Settle Blackmailer first.' end
    local s = runoff
    if not s then return false,'No failed ballot.' end
    if not inTable(runoffTargets(),color) then return false,'Check the last ballot.' end
    local president = getObjectFromGUID(PRESIDENT_GUID)
    if not president or not getPlayerPosRotVectors(s.pres).pos or not seatChancellor(color) then
        return false,'Check both placards.'
    end
    if s.phase == 'advanced' then
        undoFailedVote(s)
    elseif s.phase == 'returning' then
        resetBallot(s)
        noteFailedTicket(s.pres,s.chan,'Runoff')
    end
    if s.phase == 'advanced' or s.phase == 'manual' then shxRestoreBlackmails(s.blackmails) end
    if s.phase ~= 'manual' and (getPres() ~= s.pres or (s.phase == 'advanced' and president.getPositionSmooth())) then
        president.setVar('lastPres',s.pres)
        giveObjectToPlayer(president,s.pres,{forward=11,right=0,up=0,forceHeight=2.2},NO_ROT,false,true)
    end
    shxNoPolicy(true)
    s.phase,s.replacement = 'revote',color
    return true
end

local function failedVote(pres,chan,revote)
    if options.scriptedVoting and started and getObjectFromGUID('a0ae63') then
        resumeRunoff({phase='returning',pres=pres,chan=chan,tracker=trackerPosition(),
            final=revote})
    else
        noteFailedTicket(pres,chan,'Downvoted')
        if options.autoNotate then
            local tracker = getObjectFromGUID(ELECTION_TRACKER_GUID)
            if tracker then tracker.translate({electionTrackerMoveX,0,0}) end
        end
        movePlacards(nextPres(pres),false)
        startLuaCoroutine(Global,'waitReturnVoteCardsCoroutine')
    end
end

function createVoteWait()
	if started and options.scriptedVoting and not disableVote and not votePassed and not runoffPending() and not shxBlackmailDue() then
		if voteWaitId then
			Wait.stop(voteWaitId)
		end
		voteWaitId = Wait.time(function()
			voteWaitId = nil
			startVoteCheck()
		end, 1)
	end
end

-- The host can observe a move even when the individual card misses onDrop.
-- All paths use the same timers and the same physical ballot / policy checks.
local function isBallotCard(card)
	return inTable(jaCardGuids, card.guid) or inTable(neinCardGuids, card.guid)
end

local function checkTableCard(card)
	if not started or not card or card.tag ~= 'Card' then return end
	if isBallotCard(card) then
		createVoteWait()
	elseif isPolicyCard(card) then
		createPolicyCardWait()
	end
end

function onObjectDrop(_, card) checkTableCard(card) end
function onObjectRotate(card) checkTableCard(card) end

-- Keep the exact ticket and ballots until all reveal-time payments are settled.
-- Only then publish the outcome and start the usual failed-vote return timer.
local function publishBallot(ballot)
	shxWagerBallot(ballot)
	votes = ballot.votes
	disableVote = true
	voteNotes = getFinalVoteString(ballot.pres,ballot.chan,ballot.revote)
	setNotes(voteNotes .. '\n\n' .. mainNotes)
	local out = '[' .. stringColorToHex(ballot.pres) .. ']' .. ballot.pres .. '[-] > '
	out = out .. '[' .. stringColorToHex(ballot.chan) .. ']' .. ballot.chan .. '[-]\n' .. voteNotes
	voteNotebook = voteNotebook == '' and out or voteNotebook .. '\n\n' .. out
	lastVote = out
	for _, id in ipairs(lastVote_guids) do
		local obj = getObjectFromGUID(id)
		if obj then obj.TextTool.setValue(out) end
	end
	votePassed = string.find(out, 'Vote passes') ~= nil
end

-- Wide hands may keep the unused ballot over eight units from the center.
-- Only reveal the exact card accepted by this scan.
local function ballotOut(card, center)
	if findDistance(card.getPosition(), center) <= 8 then return false end
	for _, zone in ipairs(card.getZones and card.getZones() or {}) do
		if zone.type == 'Hand' or zone.tag == 'Hand' then return false end
	end
	return true
end

local function readBallot(color)
	local center = seatHandPosition(color)
	if not center then return 0, nil, 'missing hand zone' end
	local ja = jaCardGuids[color] and getObjectFromGUID(jaCardGuids[color])
	local nein = neinCardGuids[color] and getObjectFromGUID(neinCardGuids[color])
	if not ja or not nein then return 0, nil, 'missing ballot' end
	local a, b = ballotOut(ja, center), ballotOut(nein, center)
	if a and b then return 0, nil, 'both ballots out' end
	if not a and not b then return 0, nil, 'no ballot out' end
	local card = a and ja or nein
	if card.held_by_color then return 0, nil, 'held' end
	if not card.is_face_down then return 0, nil, 'face up' end
	return a and 1 or -1, card
end

-- Only called on request. Don't expose directions, card identities, or deck order.
roundCheck = function()
	if not started then return 'Round check | Waiting for Start.' end
	local pres, chan = getPres(), getChan()
	local marker = getObjectFromGUID(ELECTION_TRACKER_GUID)
	local step = marker and math.floor((marker.getPosition().x - electionTrackerOrgPos.x) / electionTrackerMoveX + 0.5)
	local lines = {'Round check | President ' .. (pres or 'missing') .. ' | Chancellor ' .. (chan or 'missing')
		.. ' | Tracker ' .. (step and tostring(step) or 'missing')}
	local function add(msg) table.insert(lines, msg) end
	if not options.scriptedVoting then add('Scripted voting is off.') end
	if not options.autoNotate then add('Auto notate is off. The tracker is manual.') end
	if marker and marker.held_by_color then add('Someone is holding the tracker.') end
	if shxBlackmailDue() then
		add('Waiting for Blackmailer payment.')
	elseif runoffPending() then
		add('Failed vote. Ballots return five seconds after the tally.')
	elseif topdeck or step == 3 then
		add('Topdeck. Enacting the policy resets the tracker without moving the placards again.')
	elseif votePassed then
		add(blockDraw and 'Vote passed. Waiting for the policy and discards.' or 'Vote passed. Waiting for Draw 3.')
	elseif disableVote then
		add('Voting is paused.')
	elseif options.scriptedVoting then
		local ready, eligible, pending = 0, 0, {}
		for _, color in ipairs(players) do
			if playerStatus[color] <= 3 then
				eligible = eligible + 1
				local _, card, problem = readBallot(color)
				if card then ready = ready + 1
				elseif problem ~= 'no ballot out' then table.insert(pending, color .. ' ' .. problem) end
			end
		end
		if runoff and runoff.phase == 'manual' then
			add('Automatic advance skipped. The ' .. (runoff.changed or 'table') .. ' moved during ballot return.')
		end
		add(('Ballots ready %d/%d%s'):format(ready, eligible, voteWaitId and ' | Check pending' or ''))
		if #pending > 0 then add(table.concat(pending, ', ')) end
	end
	if not getObjectFromGUID(DRAW_ZONE_GUID) or not getObjectFromGUID(DISCARD_ZONE_GUID) then
		add('Missing policy draw or discard zone.')
	else
		local piles = getPolicyCardStatus(false)
		local known = #piles.liberalList + #piles.fascistList + #piles.greyList
		local expected = options.liberalCards + options.fascistCards + options.greyCards
		add(('Policies accounted for %d/%d | Discard piles %d%s'):format(
			known, expected, #piles.discardDeckList, policyWaitId and ' | Check pending' or ''))
		if #piles.discardDeckList > 1 then add('Discards need to merge into one pile.') end
		if known ~= expected then add('Check for policies outside the piles and board slots.') end
		if #piles.liberalPlayedList + #piles.liberalNotUsedList > lastLiberalPlayed
				or #piles.fascistPlayedList + #piles.fascistNotUsedList > lastFascistPlayed then
			add('Unprocessed policy. Check that the tile is face up in the next open slot.')
		end
	end
	return table.concat(lines, '\n')
end

function startVoteCheck()
	if not started or not options.scriptedVoting or disableVote or votePassed or runoffPending() or shxBlackmailDue() then return end
	local cards, eligible = {}, 0
	votes = {}
	for _, color in ipairs(players) do
		votes[color] = 0
		if playerStatus[color] <= 3 then
			eligible = eligible + 1
			local value, card = readBallot(color)
			votes[color] = value
			if card then table.insert(cards, card) end
		end
	end

	local pres, chan
	if #cards > 0 and #cards == eligible then pres, chan = getPres(), getChan() end
	if pres and chan then
		local ballot = {pres=pres,chan=chan,votes=votes,revote=runoffRevoting()}
		runoff = nil
		disableVote = true
		for _, card in ipairs(cards) do card.flip() end
		if not shxEndElection(ballot) then publishBallot(ballot) end
	else
		local preliminary = getPrelimVoteString()
		if voteNotes ~= preliminary then
			voteNotes = preliminary
			setNotes(voteNotes .. '\n\n' .. mainNotes)
		end
		-- One pending check covers a late release, a missed drop, or a voter
		-- becoming Dead or Silenced. Stop on resolution or full withdrawal.
		if #cards > 0 then createVoteWait() end
	end
end

function expansionCounters(beforeCounters)
	local allObjs = getAllObjects()
	local tmpObj

	for _, tmpObj in ipairs(allObjs) do
		if tmpObj then
			if tmpObj.tag == 'Counter' and (string.match(tmpObj.getName(), 'Turns') or string.match(tmpObj.getName(), 'Rounds')) then
				if beforeCounters then beforeCounters[tmpObj.getGUID()] = tmpObj.Counter.getValue() end
				tmpObj.Counter.decrement()
			end
		end
	end
end

function waitReturnVoteCardsCoroutine()
	sleep(5)
	returnVoteCardsToHand()
	disableVote = false
	blockDraw = false
	votePassed = false

	return true
end

function returnVoteCardsToHand()
	for i, playerColor in pairs(players) do
		jaCard = getObjectFromGUID(jaCardGuids[playerColor])
		neinCard = getObjectFromGUID(neinCardGuids[playerColor])
		if jaCard and neinCard then
			if greyPlayer(playerColor) then
				giveObjectToPlayer(jaCard, playerColor, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, {x = 0, y = 180, z = 180, exactRot = true}, false, true)
				giveObjectToPlayer(neinCard, playerColor, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, {x = 0, y = 180, z = 180, exactRot = true}, false, true)
			else
				jaCard.deal(1, playerColor)
				neinCard.deal(1, playerColor)
			end
		end
	end
end

function getFinalVoteString(pres,chan,revote)
	local jaCount = 0
	local neinCount = 0
	local out = '[i]Ja votes[/i]: '
	for i, playerColor in pairs(ALL_PLAYABLE_COLORS) do -- used for the order
		if votes[playerColor] == 1 and inTable(players, playerColor) then
			if string.sub(out, -1) == ']' then out = out .. ', ' end
			out = out .. '[' .. stringColorToHex(playerColor) .. ']' .. playerColor .. '[-]'
			jaCount = jaCount + 1
		end
	end
	if jaCount == 0 then out = out .. 'None' end
	out = out .. '[/i]\n[i]Nein votes[/i]:[i] '
	for i, playerColor in pairs(ALL_PLAYABLE_COLORS) do -- used for the order
		if votes[playerColor] == -1 and inTable(players, playerColor) then
			if string.sub(out, -1) == ']' then out = out .. ', ' end
			out = out .. '[' .. stringColorToHex(playerColor) .. ']' .. playerColor .. '[-]'
			neinCount = neinCount + 1
		end
	end
	if neinCount == 0 then out = out .. 'None' end
	out = out .. '[/i]'
	if jaCount > neinCount then
		runoff = nil
		broadcastToAll('Vote passes', stringColorToRGB('Green'))
		out = '[' .. stringColorToHex('Green') .. ']-<<<<· Vote passes <══¦-•\n' .. '[-]' .. out
	else
		broadcastToAll('Vote fails', stringColorToRGB('Red'))
		out = '[' .. stringColorToHex('Red') .. ']-<<<<· Vote fails <══¦-•\n' .. '[-]' .. out
		failedVote(pres,chan,revote)
	end

	return out
end

function getPrelimVoteString()
	local out = '[u]Voted[/u]:[i] '
	for i, playerColor in pairs(ALL_PLAYABLE_COLORS) do -- used for the order
		if votes[playerColor] ~= 0 and inTable(players, playerColor) and not (_G.playerStatus[playerColor] > 3) then
			if string.sub(out, -1) == ']' then out = out .. ', ' end
			out = out .. '[' .. stringColorToHex(playerColor) .. ']' .. playerColor .. '[-]'
		end
	end
	out = out .. '[/i]\n[u]Waiting on[/u]:[i] '
	for i, playerColor in pairs(ALL_PLAYABLE_COLORS) do -- used for the order
		if votes[playerColor] == 0 and inTable(players, playerColor) and not (_G.playerStatus[playerColor] > 3) then
			if string.sub(out, -1) == ']' then out = out .. ', ' end
			out = out .. '[' .. stringColorToHex(playerColor) .. ']' .. playerColor .. '[-]'
		end
	end
	out = out .. '[/i]'

	return out
end

function editButtonByLabel(objectGUIDIn, oldLabelIn, newLabelIn, newFunctionIn)
	local bObject = getObjectFromGUID(objectGUIDIn)
	if bObject then
		local buttonList = bObject.getButtons()
		if buttonList then
			local button
			for _, button in ipairs(buttonList) do
				if button.label == oldLabelIn then
					button.label = newLabelIn
					button.click_function = newFunctionIn
					bObject.editButton(button)
				end
			end
		end
	end
end

function topdeckCard(clickedObject, playerColor)
	if shxBlackmailDue() then return smartBroadcastToColor('Settle Blackmailer first.', playerColor, {1,0.7,0.2}) end
	if runoffPending() then return smartBroadcastToColor('Settle the failed election first.', playerColor, {1, 0.7, 0.2}) end
	if started then
		if playerColor == getPres() then
			drawDeck = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
			if drawDeck then
				lastPres = playerColor
				runoff = nil -- A revealed top policy cannot be undone by changing placards.
				shxNoPolicy()
				topdeck = true
				local params = {}
				params.position = {0, 2, 0}
				params.flip = true
				local card = drawDeck.takeObject(params)
				if isLiberalPolicyCard(card) then
					broadcastToAll('The topdeck is '.. text.liberalArticle .. ' ' .. text.liberal .. ' ' .. text.policy .. '!', {0.1, 0.3, 1})
				else
					broadcastToAll('The topdeck is '.. text.fascistArticle .. ' ' .. text.fascist .. ' ' .. text.policy .. '!', {1,0,0})
				end
			else
				broadcastToAll('ERROR: Draw deck not found.', {1, 0, 0})
			end
		else
			printToColor('ERROR: You are not the president.', playerColor, {1, 0, 0})
		end
	else
		printToColor('ERROR: Game not started.', playerColor, {1, 0, 0})
	end
end

function drawThree(clickedObject, playerColor)
	if shxBlackmailDue() then return smartBroadcastToColor('Settle Blackmailer first.', playerColor, {1,0.7,0.2}) end
	if runoffPending() then return smartBroadcastToColor('Settle the failed election first.', playerColor, {1, 0.7, 0.2}) end
	if started then
		local drawPlayer = getPres()
		local drawPlayerText = 'president'
		if bit32.band(options.expansionOptionStatus, 1) == 1 then
			drawPlayer = getChan()
			drawPlayerText = 'chancellor'
		end
		if playerColor == drawPlayer then
			if blockDraw then
				smartBroadcastToColor('ERROR: You can only draw once (move the Chancellor placard to reset).', playerColor, {1, 0, 0})
			else
				if not options.scriptedVoting or votePassed then
					blockDraw = true
					shxWagerDraw()
					drawCards(3, playerColor)
				else
					smartBroadcastToColor('ERROR: Vote did not pass.', playerColor, {1, 0, 0})
				end
			end
		else
			smartBroadcastToColor('ERROR: You are not the ' .. drawPlayerText .. '.', playerColor, {1, 0, 0})
		end
	else
		smartBroadcastToColor('ERROR: Game not started.', playerColor, {1, 0, 0})
	end
end

function drawCards(amount, playerColor)
	if shxBlackmailDue() then return smartBroadcastToColor('Settle Blackmailer first.', playerColor, {1,0.7,0.2}) end
	local drawCt = 0
	local drawDeck = nil

	drawDeck = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
	if drawDeck then
		drawCt = #drawDeck.getObjects()
		if drawCt > (amount - 1) then
			lastPres = getPres()
			lastChan = getChan()
			if greyPlayer(playerColor) then
				deal12P(amount, playerColor)
			else
				drawDeck.deal(amount, playerColor)
			end
			if amount == 1 then
				broadcastToAll('Dealing 1 card to ' .. playerColor .. '.', stringColorToRGBExtra(playerColor))
			else
				broadcastToAll('Dealing ' .. amount .. ' cards to ' .. playerColor .. '.', stringColorToRGBExtra(playerColor))
			end
		else
			broadcastToAll('ERROR: Too few cards to deal.', {1, 0, 0})
		end
	else
		broadcastToAll('ERROR: Draw deck not found.', {1, 0, 0})
	end
end

function getPres()
	local tempObj = getObjectFromGUID(PRESIDENT_GUID)
	return closestPlayer(tempObj, players, 1000)
end

function getChan()
	local tempObj = getObjectFromGUID(CHANCELOR_GUID)
	return closestPlayer(tempObj, players, 1000)
end

function onPlayerChangedColor(color)
	shxCheckOracleSeat()
	refreshUI()
	if started then
		if color ~= 'Grey' and color ~= 'Black' then
			printToColor('--------------------------------------',color, {1, 1, 1})
			printToColor('Welcome! ' .. Player[color].steam_name,color, {1, 1, 1})
			printToColor('--------------------------------------',color, {1, 1, 1})
			Player[color]:print(tellRole(color))
			printToColor('--------------------------------------',color, {1, 1, 1})
			Player[color]:print(chatHelp(Player[color].admin))
		elseif color == 'Black' then
			printToAll('--------------------------------------', {1, 1, 1})
			local hcol = stringColorToRGBExtra(color)
			printToAll('All hail the omniscient Black player ' .. Player[color].steam_name, {hcol['r'], hcol['g'], hcol['b']})
			printToAll('--------------------------------------', {1, 1, 1})
			Player[color]:print(tellRole(color))
			printToColor('--------------------------------------',color, {1, 1, 1})
			Player[color]:print(chatHelp(Player[color].admin))
		end
	else
		local needRefresh = true
		if lastPlayerCt then
			if lastPlayerCt < 7 and #getSeatedPlayers() < 7 then
				needRefresh = false
			elseif lastPlayerCt > 6 and lastPlayerCt < 9 and
					 #getSeatedPlayers() > 6 and #getSeatedPlayers() < 9 then
				needRefresh = false
			elseif lastPlayerCt > 8 and #getSeatedPlayers() > 8 then
				needRefresh = false
			end
		end
		if needRefresh then
			refreshBoardCards()
		end
	end

	if options.zoneType == 6 and color ~= 'Grey' then
		local colorFound = nil

		for testColor, steamId in pairs(greyPlayerSteamIds) do
			if steamId == Player[color].steam_id then
				colorFound = testColor
				break
			end
		end
		if colorFound then
			greyPlayerSteamIds[colorFound] = nil
			destroyObjectByGUID(greyAvatarGuids[colorFound])
			local textObj = getObjectFromGUID(GREY_TEXT_GUIDS[colorFound])
			if textObj then
				textObj.TextTool.setValue(' ')
			end
		end
	end
end

-- Validate before setup assigns players, removes the Players deck or changes
-- a zone. Fixed-deck saves do not have an album.
function shxReadyForDeal(args)
    local album = getObjectFromGUID('a0af10')
    if not album then return true end
    local seats = #getSeatedPlayers()
    if not args.draft and options.zoneType == 6 then
        for _,color in ipairs(GREY_PLAYABLE_COLORS) do
            if greyPlayerSteamIds[color] then seats = seats + 1 end
        end
    end
    local draws = seats * (args.draft and 4 or options.expansionAmount)
    if not args.draft and bit32.band(options.expansionOptionEnabled, 8) == 8 then
        local function countPowers(zones, open, hidden)
            for _,guid in ipairs(zones) do
                local zone = getObjectFromGUID(guid)
                if zone then
                    for _,card in ipairs(zone.getObjects()) do
                        if open(card) or hidden(card) then draws = draws + 1 end
                    end
                end
            end
        end
        countPowers(liberal_zone_guids, isBoardCardBelowAbility, isBoardCardBelowHiddenAbility)
        countPowers(fascist_zone_guids, isBoardCardAboveAbility, isBoardCardAboveHiddenAbility)
    end
    local ok,result = pcall(function()
        return album.call('galleryValidate', {draws=draws, draft=args.draft})
    end)
    if ok and result == true then return true end
    local why = ok and type(result)=='string' and result or 'The album could not check the decks. Reload the setup save.'
    broadcastToColor((args.draft and 'Cannot draft. ' or 'Cannot start. ') .. why, args.color, {1,0.8,0.45})
    return false
end

function setupStart(clickedObject, playerColor)
	if Player[playerColor].admin then
        if not shxReadyForDeal({color=playerColor}) then return end
		startLuaCoroutine(Global, 'setupCoroutine')
	else
		broadcastToColor('Only the host or a promoted player can start the game.', playerColor, {1,0,0})
	end
end

function setupCoroutine()
	local tmpObj

	--Get seated players
	players = getSeatedPlayers()

	if #players < 5 then
		printToAll('Not enough players!', {1,1,1})
		return true
	end

	----Expansion stuff
	local objs = getAllObjects()
	for k,v in pairs(objs) do
		if v.tag == 'Deck' and v.getName() == 'Players' then
			v.destruct()
			break
		end
	end

	-------------------

	local playerOneName = Player[players[1]].steam_name
	if not playerOneName or string.match(playerOneName, 'Player %d') then
		printToAll('Hotseat game detected.', {1,1,1})
		if options.shufflePlayers then
			options.shufflePlayers = false
			printToAll('Shuffle players is now disabled.', {1,0,0})
		end
		if options.policySafety then
			options.policySafety = false
			printToAll('Policy safety is now disabled.', {1,0,0})
		end
	end

	if options.shufflePlayers then
		printToAll('Shuffling Players...', {1,1,1})
		shufflePlayers()
		printToAll('shuffling done.', {1,1,1})
	end

	--Hidden zones and status buttons
	for i, player in pairs(MAIN_PLAYABLE_COLORS) do
		if not inTable(players, player) then
			destroyObjectByGUID(HIDDEN_ZONE_GUIDS[player])
		else
			if options.zoneType == 1 then
				local params = {
					type = 'BlockRectangle',
					scale = {15, 0.25, 0.5},
					position = {-100, 100, -100},
					sound = false
				}
				local block = spawnObject(params)
				block.setColorTint(stringColorToRGB(player))
				block.setLock(true)
				forceObjectToPlayer(block, player, {forward = 7, right = 0, up = 0, forceHeight = 1.09}, FACE_UP_ROT)
			end
			-- Player Status Buttons
			local paramsStatus = {
				type = 'backgammon_piece_white',
				position = {-100, 100, -100},
				callback = 'statusButtonCallback',
				sound = false
			}
			local buttonStatusBase = spawnObject(paramsStatus)
			buttonStatusBase.setName(player)
			buttonStatusBase.setColorTint(stringColorToRGB(player))
			buttonStatusBase.setLock(true)
			forceObjectToPlayer(buttonStatusBase, player, {forward = 11, right = -8.5, up = 0, forceHeight = 1.09}, FACE_UP_ROT)
		end
	end
	if options.zoneType == 6 then -- Tan and Maroon
		local paramsStatus = {
			type = 'backgammon_piece_white',
			callback = 'statusButtonCallback',
			sound = false
		}
		for _, color in ipairs(GREY_PLAYABLE_COLORS) do
			if greyPlayerSteamIds[color] then
				table.insert(players, 1, color)
				local buttonStatusBase = spawnObject(paramsStatus)
				buttonStatusBase.setName(color)
				buttonStatusBase.setColorTint(stringColorToRGBExtra(color))
				buttonStatusBase.setRotation({0, 180, 0})
				buttonStatusBase.setLock(true)
				forceObjectToPlayer(buttonStatusBase, color, {forward = 11, right = -8.5, up = 0, forceHeight = 1.09}, FACE_UP_ROT)
			else
				destroyObjectByGUID(greyPlayerHandGuids[color])
			end
		end
	end
	if #players > 10 then
		table.insert(fascist_deck_guids, 1, fascist_deck_extra_guid)
	else
		destroyObjectByGUID(fascist_deck_extra_guid)
	end
	if #players > 11 then
		table.insert(liberal_deck_guids, 1, liberal_deck_extra_guid)
	else
		destroyObjectByGUID(liberal_deck_extra_guid)
	end

	--Expansion
	local abilitiesDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
	if abilitiesDeck then
		abilitiesDeck.randomize()
		for _, player in pairs(players) do
			if greyPlayer(player) then
				for i = 1, options.expansionAmount, 1 do
					local params = {}
					local card = abilitiesDeck.takeObject(params)
					if card then
						giveObjectToPlayer(card, player, {forward = GREY_FORWARD, right = GREY_EXPANSION_RIGHT, up = GREY_UP}, FACE_DOWN_ROT, false, true)
					end
				end
			else
				abilitiesDeck.deal(options.expansionAmount, player)
			end
		end
		if bit32.band(options.expansionOptionEnabled, 8) == 8 then
			Wait.frames(function() setupPowerAbilities(abilitiesDeck) end, 2)
		end
	elseif not getObjectFromGUID('a0af10') then
		local tmpZone = getObjectFromGUID(ABILITIESPILE_ZONE_GUID)
		if tmpZone then
			local inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				destroyObject(j)
			end
			destroyObject(tmpZone)
		end
		tmpZone = getObjectFromGUID(EFFECTSPILE_ZONE_GUID)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				destroyObject(j)
			end
			destroyObject(tmpZone)
		end
	end

	setupNoteTaker()

	--destroy the settings pannel
	destroyObjectByGUID(settingsPannel_guid)

	local numFascists = 0

	--figure out number of fascists
	if #players > 10 then
		numFascists = 4
	elseif #players > 8 then
		numFascists = 3
	elseif #players > 6 then
		numFascists = 2
	else
		numFascists = 1
	end

	printToAll( #players .. ' player game starting!', {1,1,1})

	local fascistDecks = {}
	local liberalDecks = {}

	for i = 1, #fascist_deck_guids do
 		fascistDecks[i] = getObjectFromGUID(fascist_deck_guids[i])
 	end
 	for i = 1, #liberal_deck_guids do
 		liberalDecks[i] = getObjectFromGUID(liberal_deck_guids[i])
 	end

	shuffleTable(fascistDecks)
	shufflePosition(fascistDecks)
	shuffleTable(liberalDecks)
	shufflePosition(liberalDecks)

	wait(5)

	--Figure out which decks we're using
	local player_decks = {}
	for i = 1, #players do
		if i == 1 then
			player_decks[i] = getObjectFromGUID(hitler_deck_guid)
		elseif i <= numFascists+1 then
			player_decks[i] = fascistDecks[i-1]
		else
			player_decks[i] = liberalDecks[i-numFascists-1]
		end
	end

	--Cleanup Extra Cards
	for i = numFascists + 1, #fascist_deck_guids do
		destroyObject(fascistDecks[i])
	end
	for i = #players - numFascists, #liberal_deck_guids do
		destroyObject(liberalDecks[i])
	end

	--Shuffle Roles/Players
	shuffleTable(player_decks)
	shufflePosition(player_decks)
	shuffleTable(players)

	wait(5)

	--Deal the Cards
	for i, player in ipairs(players) do
		for j = 1, #player_decks[i].getObjects() do
			local params = {}
			local card = player_decks[i].takeObject(params)

			local description = card.getDescription()
			local offset = 0;

			if description == 'Hitler Role Card' then
				roles[player] = 'hitler'
				table.insert(hitler, 1, player)
				offset = -2
			elseif description == 'Fascist Role Card' then
				roles[player] = 'fascist'
				table.insert(fascists, 1, player)
				offset = -2
			elseif description == 'Liberal Role Card' then
				roles[player] = 'liberal'
				offset = -2
			elseif description == 'Fascist Party Card' or
				description == 'Liberal Party Card' then
				offset = -1
				if options.dealPartyCards then
					if greyPlayer(player) then
						giveObjectToPlayer(card, player, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, FACE_DOWN_ROT, false, true)
					else
						giveObjectToPlayer(card, player, {forward = 0, right = offset, up = 0}, FACE_DOWN_ROT, false, true)
					end
				else
					destroyObject(card)
				end
			elseif description == 'Ja Card' then
				card.setDescription(player .. '\'s Ja Card')
				card.setLuaScript(
					'collision = false -- workaround for rewind error\r\n' ..
					'\r\n' ..
					'function onObjectSpawn(spawnObject)\r\n' ..
					'	Global.call(\'callFunction\', {fcn = \'addJaCard\', params = {self}})\r\n' ..
					'end\r\n' ..
					'\r\n' ..
					'function onDrop(playerColor)\r\n' ..
					'	local options = Global.getTable(\'options\')\r\n' ..
					'	if options.scriptedVoting then\r\n' ..
					'		collision = true\r\n' ..
					'		Global.call(\'createVoteWait\')\r\n' ..
					'	end\r\n' ..
					'end\r\n' ..
					'\r\n' ..
					'function onCollisionEnter(collisionInfo)\r\n' ..
					'	local options = Global.getTable(\'options\')\r\n' ..
					'	if collision and options.scriptedVoting then\r\n' ..
					'		Global.call(\'createVoteWait\')\r\n' ..
					'	end\r\n' ..
					'end\r\n')
				card.setScale({1.51, 1, 1.51})
				offset = 1
				if greyPlayer(player) then
					giveObjectToPlayer(card, player, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, FACE_DOWN_ROT, false, true)
				else
					giveObjectToPlayer(card, player, {forward = 0, right = offset, up = 0}, FACE_UP_ROT, false, true)
				end
			elseif description == 'Nein Card' then
				card.setDescription(player .. '\'s Nein Card')
				card.setLuaScript(
					'collision = false -- workaround for rewind error\r\n' ..
					'\r\n' ..
					'function onObjectSpawn(spawnObject)\r\n' ..
					'	Global.call(\'callFunction\', {fcn = \'addNeinCard\', params = {self}})\r\n' ..
					'end\r\n' ..
					'\r\n' ..
					'function onDrop(playerColor)\r\n' ..
					'	local options = Global.getTable(\'options\')\r\n' ..
					'	if options.scriptedVoting then\r\n' ..
					'		collision = true\r\n' ..
					'		Global.call(\'createVoteWait\')\r\n' ..
					'	end\r\n' ..
					'end\r\n' ..
					'\r\n' ..
					'function onCollisionEnter(collisionInfo)\r\n' ..
					'	local options = Global.getTable(\'options\')\r\n' ..
					'	if collision and options.scriptedVoting then\r\n' ..
					'		Global.call(\'createVoteWait\')\r\n' ..
					'	end\r\n' ..
					'end\r\n')
				card.setScale({1.51, 1, 1.51})
				offset = 2
				if greyPlayer(player) then
					giveObjectToPlayer(card, player, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, FACE_DOWN_ROT, false, true)
				else
					giveObjectToPlayer(card, player, {forward = 0, right = offset, up = 0}, FACE_UP_ROT, false, true)
				end
			end
			if offset == -2 then
				if options.dealRoleCards then
					if greyPlayer(player) then
						giveObjectToPlayer(card, player, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, FACE_DOWN_ROT, false, true)
					else
						giveObjectToPlayer(card, player, {forward = 0, right = offset, up = 0}, FACE_DOWN_ROT, false, true)
					end
				else
					local tmpGUID = player_decks[i].getVar('displayGuid')
					if not tmpGUID then
						tmpGUID = string.format('%06x', tonumber(card.getGUID(), 16) + 1)
					end
					playerRoleCardGuids[player] = tmpGUID
					destroyObject(card)
				end
			end
		end
	end

	mainNotes = 'For long games the old notes will be\nremoved automatically by the note taker.\nThis is functionality does not work well when\nenabling player names in the notes.\n\n'
	mainNotes = mainNotes .. 'Only the president can draw cards.\n\nTo topdeck a card move the election tracker\nto the \34REVEAL & PASS TOP POLICY\34 circle.\n\n'
	if not options.dealRoleCards then
		mainNotes = mainNotes .. '[FFFF00]No role cards will be dealt.[-]\n\n'
	end
	if not options.dealPartyCards then
		mainNotes = mainNotes .. '[FFFF00]No party membership cards will be dealt.[-]\n\n'
	end
	mainNotes = mainNotes .. 'There are [0000FF][b]' .. #players - #fascists - #hitler .. ' ' .. string.upper(text.liberal) .. 'S[/b][-]\nagainst '
	if #fascists > 0 then
		mainNotes = mainNotes .. '[FF0000][b]' .. #fascists .. ' ' .. string.upper(text.fascist) .. '[/b][-]'
	end
	if #hitler > 1 and #fascists > 0 then
		mainNotes = mainNotes .. ','
	end
	if #hitler > 1 then
		mainNotes = mainNotes .. ' [FF0000][b]' .. #hitler - 1 .. ' FAKE ' .. string.upper(text.hitler)
	end
	if #hitler == 2 then
		mainNotes = mainNotes .. '[/b][-]'
	elseif #hitler > 2 then
		mainNotes = mainNotes .. 'S[/b][-]'
	end
	mainNotes = mainNotes .. ' and [FF0000][b]' .. string.upper(text.hitler) .. '[/b][-].\n'
	mainNotes = mainNotes .. string.upper(text.hitler)
	if #players < 7 then
		mainNotes = mainNotes .. ' [b]knows[/b] who the '
	else
		mainNotes = mainNotes .. ' [b]doesn\'t know[/b] who the '
	end
	mainNotes = mainNotes .. string.upper(text.fascist) .. 'S are.\n\n'
	setNotes(mainNotes)

	-- Pick a random first president
	local randomPlayer = math.random(#players)
	local president = getObjectFromGUID(PRESIDENT_GUID)
	local pos = president.getPosition()
	president.setVar('lastPres', players[randomPlayer])
	president.setPositionSmooth({0, pos['y']+7, 0})
	local chancelor = getObjectFromGUID(CHANCELOR_GUID)
	pos = chancelor.getPosition()
	chancelor.setPositionSmooth({0, pos['y']+14, 0})

	-- Policy card setup
	for i = 1, options.liberalCards do
		spawnLiberalPolicy(getPositionByGUID(DRAW_ZONE_GUID), FACE_DOWN_ROT)
	end
	for i = 1, options.fascistCards do
		spawnFascistPolicy(getPositionByGUID(DRAW_ZONE_GUID), FACE_DOWN_ROT)
	end
	for i = 1, options.greyCards do
		spawnGreyPolicy(getPositionByGUID(DRAW_ZONE_GUID), FACE_DOWN_ROT)
	end

	sleep(0.5)

	-- Tell everyone their role
	printToAll('--------------------------------------', {1,1,1})
	for _, color in ipairs(players) do
		if greyPlayer(color) then
			local playerObj = getPlayerObj(color)
			if playerObj then
				playerObj:print(tellRole(color))
			end
		else
			Player[color]:print(tellRole(color))
		end
	end
	printToAll('--------------------------------------', {1,1,1})

	-- Move and tell first pres
	giveObjectToPlayer(president, players[randomPlayer], {forward = 11, right = 0, up = 0, forceHeight = 3}, NO_ROT)
	giveObjectToPlayer(chancelor, players[randomPlayer], {forward = 11, right = 0, up = 0, forceHeight = 5.5}, NO_ROT)
	local hcol = stringColorToRGBExtra(players[randomPlayer])
	printToAll(players[randomPlayer] .. ' is first president!', hcol)
	printToAll('--------------------------------------', {1,1,1})
	for _, color in ipairs(players) do
		if greyPlayer(color) then
			local playerObj = getPlayerObj(color)
			if playerObj then
				playerObj:print(chatHelp(playerObj.admin))
			end
		else
			Player[color]:print(chatHelp(Player[color].admin))
		end
	end

	deleteCustomBoardCards()

	sleep(1)

	--Shuffle the policy deck
	if not shuffleDrawDeck() then
		broadcastToAll('ERROR: Unable to shuffle draw deck! Restart required.', {1,0,0})
		return true
	end

	-- interactable/unlock other items
	president.setLock(false)
	president.interactable = true
	chancelor.setLock(false)
	chancelor.interactable = true
	tmpObj = getObjectFromGUID(ELECTION_TRACKER_GUID)
	tmpObj.setLock(false)
	if #players == 5 then
		destroyObjectByGUID(PREV_PRESIDENT_GUID)
	else
		tmpObj = getObjectFromGUID(PREV_PRESIDENT_GUID)
		tmpObj.setLock(false)
	end
	tmpObj = getObjectFromGUID(PREV_CHANCELOR_GUID)
	tmpObj.setLock(false)

	-- Lock placed board cards
	testActionUsedPolicyZones(
		function(p) return isBoardCard(p) or isPolicyNotUsedCard(p) end,
		function(p) p.setLock(true) end,
		boardCardWaitId)

	--Set the started variable to true
	started = true
	refreshStatusButtons()
	refreshUI()

	return true
end

function setupPowerAbilities(abilitiesDeck)
	local tmpZoneGuid
	local params = {index = 1}
	local card
	for _, tmpZoneGuid in ipairs(liberal_zone_guids) do
		tmpZone = getObjectFromGUID(tmpZoneGuid)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				if isBoardCardBelowAbility(j) then
					local pos = j.getPosition()
					pos["z"] = pos["z"] - 7.8
					card = abilitiesDeck.takeObject(params)
					card.setPositionSmooth(pos)
					card.setRotationSmooth(FACE_UP_ROT)
				elseif isBoardCardBelowHiddenAbility(j) then
					local pos = j.getPosition()
					pos["z"] = pos["z"] - 7.8
					card = abilitiesDeck.takeObject(params)
					card.setPositionSmooth(pos)
					card.setRotationSmooth(FACE_DOWN_ROT)
				end
			end
		end
	end
	for _, tmpZoneGuid in ipairs(fascist_zone_guids) do
		tmpZone = getObjectFromGUID(tmpZoneGuid)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				if isBoardCardAboveAbility(j) then
					local pos = j.getPosition()
					pos["z"] = pos["z"] + 7.7
					card = abilitiesDeck.takeObject(params)
					card.setPositionSmooth(pos)
					card.setRotationSmooth(FACE_UP_ROT)
				elseif isBoardCardAboveHiddenAbility(j) then
					local pos = j.getPosition()
					pos["z"] = pos["z"] + 7.7
					card = abilitiesDeck.takeObject(params)
					card.setPositionSmooth(pos)
					card.setRotationSmooth(FACE_DOWN_ROT)
				end
			end
		end
	end
end

function statusButtonCallback(objIn, paramsIn)
	table.insert(playerStatusButtonGuids, 1, objIn.getGUID())
end

function greyPlayerHandCallback(objIn, paramsIn)
	local color = string.gsub(objIn.getDescription(), ' Hand', '')
	greyPlayerHandGuids[color] = objIn.getGUID()
	objIn.AssetBundle.playLoopingEffect(1)
end

function changePlayerStatus(clickedObject, playerColor)
	if Player[playerColor].admin then
		local ownerColor = clickedObject.getName()
		_G.playerStatus[ownerColor] = _G.playerStatus[ownerColor] + 1
		local abilitiesDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
		if not abilitiesDeck then
			if _G.playerStatus[ownerColor] == 3 then
				_G.playerStatus[ownerColor] = 5
			end
		end
		--fixme > 7 to allow Imprisoned
		if _G.playerStatus[ownerColor] > 6 then _G.playerStatus[ownerColor] = 1 end
		refreshStatusButtons()
	else
		printToColor('ERROR: You are not the host or a promoted player.', playerColor, {1, 0, 0})
	end
end

function tellRole(player)
	local msg = ''
	if player == 'Black' then
		if #hitler == 0 and #fascists == 0 and #players > 0 then
			msg = msg .. '[0080F8]Everyone is ' .. text.liberalArticle .. ' ' .. text.liberal .. '![-]\n'
		else
			for _, l in pairs(hitler) do
				msg = msg .. '[' .. stringColorToHex(l) .. ']' .. l .. ' is ' .. text.hitler .. '!' .. '[-]\n'
			end
			for _, l in pairs(fascists) do
				msg = msg .. '[' .. stringColorToHex(l) .. ']' .. l .. ' is ' .. text.fascistArticle .. ' ' .. text.fascist .. '!' .. '[-]\n'
			end
		end
	else
		local role = roles[player]
		if role == 'fascist' then
			msg = msg .. '[' .. stringColorToHex(player) .. ']You are ' .. text.fascistArticle .. ' [FF0000]' .. text.fascist .. '[-]![-]\n'
			for _, l in pairs(hitler) do
				msg = msg .. '[' .. stringColorToHex(l) .. ']' .. l .. ' is ' .. text.hitler .. '!' .. '[-]\n'
			end
			for _, l in pairs(fascists) do
				if not (l == player) then
					msg = msg .. '[' .. stringColorToHex(l) .. ']' .. l .. ' is ' .. text.fascistArticle .. ' ' .. text.fascist .. ', too!' .. '[-]\n'
				end
			end
		elseif role == 'hitler' then
			msg = msg .. '[' .. stringColorToHex(player) .. ']You are [FF0000]' .. text.hitler .. '[-]![-]\n'
			if #players < 7 then
				for _, l in pairs(hitler) do
					if not (l == player) then
						msg = msg .. '[' .. stringColorToHex(l) .. ']' .. l .. ' is also ' .. text.hitler .. '!' .. '[-]\n'
					end
				end
				for _, l in pairs(fascists) do
					msg = msg .. '[' .. stringColorToHex(l) .. ']' .. l .. ' is ' .. text.fascistArticle .. ' ' .. text.fascist .. '!' .. '[-]\n'
				end
			end
		elseif role == 'liberal' then
			msg = msg .. '[' .. stringColorToHex(player) .. ']You are ' .. text.liberalArticle .. ' [0080F8]' .. text.liberal .. '[-]![-]\n'
		else
			msg = msg .. player .. ' is not Playing!\n'
		end
	end

	return string.gsub(msg, '\n$', '')
end

function shuffleDrawDeck()
	local drawDeck = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
	if drawDeck then
		shxBeforeShuffle(drawDeck.getGUID())
		drawDeck.shuffle()
		return true
	end

	return false
end

function toggleSecurity()
	if options.security then
		broadcastToAll('WARNING: Security has been disabled!', {1,0,0})
		local allObjs = getAllObjects()
		local tmpObj

		for _, tmpObj in ipairs(allObjs) do
			if isPolicyCard(tmpObj) then
				tmpObj.interactable = true
			elseif tmpObj.tag == 'Deck' then
				tmpObj.interactable = true
			end
		end
	else
		broadcastToAll('Security is enabled.', {0,1,0})
		createPolicyCardWait()
	end
	options.security = not options.security
end

function createInspectButtons(powerHolder)
	function createInspectButtonsCoroutine()
		local membershipCard = getObjectFromGUID(fakeMembership_card_guid)
		if membershipCard then
			activePowerColor = powerHolder
			if greyPlayer(powerHolder) then
				smartBroadcastToColor('Use the UI to inspect a player.', powerHolder, {1, 1, 1})
			else
				broadcastToColor('Click on the party membership card of the person you want to inspect.', powerHolder, {1, 1, 1})
			end
			for i, playerColor in ipairs(players) do
				if playerColor ~= powerHolder and not inTable(inspected, playerColor) and not (_G.playerStatus[playerColor] > 4) then
					local params = {rotation = {0, 0, 0}, sound = false}
					card = membershipCard.clone(params)
					card.setDescription('Fake Party Card')
					card.setLuaScript(
						'playerColor = \'' .. playerColor .. '\'\r\n\r\n' ..
						'function onCollisionEnter(collision_info)\r\n' ..
						'	if Global.call(\'greyPlayer\', {playerColor}) then\r\n' ..
						'		--hard coded\r\n' ..
						'		self.setRotation({0, 180, 0})\r\n' ..
						'	else\r\n' ..
						'		local ph = Player[playerColor].getPlayerHand()\r\n' ..
						'		if ph then\r\n' ..
						'			self.setRotation({0, ph[\'rot_y\']+180, 0})\r\n' ..
						'		end\r\n' ..
						'	end\r\n' ..
						'	self.setLock(true)\r\n' ..
						'end\r\n\r\n' ..
						'function onLoad(saveString)\r\n' ..
						'	local button = {}\r\n' ..
						'	button.click_function = \'' .. playerColor .. 'Inspected\'\r\n' ..
						'	button.label = \'Inspect\\n' .. playerColor .. '\'\r\n' ..
						'	button.function_owner = Global\r\n' ..
						'	button.position = {0, 1, 0}\r\n' ..
						'	button.rotation = {0, 0, 0}\r\n' ..
						'	button.width = 1000\r\n' ..
						'	button.height = 1500\r\n' ..
						'	button.font_size = 150\r\n' ..
						'	self.createButton(button)\r\n' ..
						'end')
					card.setPosition({0, 30 + (i * 0.25), 0})
					card.setLock(false)
					wait(5)
					giveObjectToPlayer(card, playerColor, {forward = 16.5, right = 0, up = 0}, FACE_UP_ROT, false, true)
				end
			end
		else
			printToAll('ERROR: Base membership card not found.', {1,0,0})
		end

		return true
	end
	startLuaCoroutine(Global, 'createInspectButtonsCoroutine')
end

function playerInspected(clickedObject, inspectorColor, checkedColor)
	if inspectorColor == activePowerColor and needInspect() then
		local role = roles[checkedColor]
		local playerColor = stringColorToRGBExtra(checkedColor)
		local roleText
		local roleColor
		if role == 'hitler' or role == 'fascist' then
			roleText = text.fascistArticle .. ' ' .. string.lower(text.fascist)
			roleColor = {1, 0, 0}
		else
			roleText = text.liberalArticle .. ' ' .. string.lower(text.liberal)
			roleColor = {0.1, 0.3, 1}
		end
		printToAll(inspectorColor .. ' inspected ' .. checkedColor, playerColor)
		smartBroadcastToColor(checkedColor .. ' is ' .. roleText .. '!', inspectorColor, roleColor)
		table.insert(inspected, 1, checkedColor)
		removeInspect()
		if options.autoNotate and notate.line and notate.action == 'inspects' then
			noteTakerNotes[notate.line].color2 = checkedColor
			refreshNotes(nil)
			notate.line = nil
			notate.action = ''
		end
		activePowerColor = nil
	end
end

function WhiteInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'White')
end

function BrownInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Brown')
end

function RedInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Red')
end

function OrangeInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Orange')
end

function YellowInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Yellow')
end

function GreenInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Green')
end

function TealInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Teal')
end

function BlueInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Blue')
end

function PurpleInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Purple')
end

function PinkInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Pink')
end

function TanInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Tan')
end

function MaroonInspected(clickedObject, inspectorColor)
	playerInspected(clickedObject, inspectorColor, 'Maroon')
end

function removeInspect()
	local allObjs = getAllObjects()
	for _, object in ipairs(allObjs) do
		if object.tag == 'Card' and (object.getDescription() == 'Fake Party Card') then
			destroyObject(object)
		end
	end
end

function needInspect()
	local allObjs = getAllObjects()
	for _, object in ipairs(allObjs) do
		if object.tag == 'Card' and (object.getDescription() == 'Fake Party Card') then
			return true
		end
	end
	return false
end

function giveRoleCards()
	if not options.dealRoleCards then
		for i, player in ipairs(players) do
			local card = getObjectFromGUID(playerRoleCardGuids[player])
			if card then
				local pos = card.getPosition()
				local params = {position = {pos['x'], pos['y'] + 1 + i * 0.1, pos['z']}, sound = false}
				local newCard = card.clone(params)
				newCard.interactable = true
				newCard.setLock(false)
				if greyPlayer(player) then
					forceObjectToPlayer(newCard, player, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, FACE_DOWN_ROT)
				else
					forceObjectToPlayer(newCard, player, {forward = 0, right = -2, up = 0}, FACE_DOWN_ROT)
				end
			end
		end
		options.dealRoleCards = true
	end
end

function shufflePlayers()
	local shufflePlayers = {}
	local playerColors = {}

	for i, value in pairs(Player.getPlayers()) do
		if (value ~= nil and value.color ~= 'Grey' and value.color ~= 'Black' and (value.host == false or options.shuffleHost)) then
			table.insert(playerColors, value.color)
			table.insert(shufflePlayers, value)
		end
	end

	for i, value in pairs(playerColors) do
		if #shufflePlayers > 1 then
			local tempRandInt = math.random(#shufflePlayers)
			if (Player[playerColors[i]] ~= nil and Player[playerColors[i]].seated and shufflePlayers[tempRandInt].steam_id ~= Player[playerColors[i]].steam_id) then
				Player[playerColors[i]].changeColor('Grey')
			end
			shufflePlayers[tempRandInt].changeColor(playerColors[i])
			table.remove(shufflePlayers, tempRandInt)
		else
			shufflePlayers[1].changeColor(playerColors[i])
		end
	end
end

function notateColor2ByObject(tableIn)
	if type(tableIn) == 'table' then
		if tableIn[1] then
			local playerColor = closestPlayer(tableIn[1], players, 18)
			if playerColor and notate.line then
				if noteTakerNotes[notate.line] then
					if noteTakerNotes[notate.line].color1 ~= playerColor then
						noteTakerNotes[notate.line].color2 = playerColor
						refreshNotes(nil)
						notate.line = nil
						notate.action = ''
					end
				end
			end
		end
	end
end

-- Bundled source SecretHitlerCE/main.ttslua
-- Bundled source SecretHitlerCE/cardsboard.ttslua

--Board cards
TOPTHREE_STRING = "The president examines\nthe top three cards."
PICKPRES_STRING = "The president picks\nthe next presidential\ncandidate."
INSPECT_STRING = "The president\ninvestigates a\nplayer\'s identity\ncard."
BULLET_STRING = "The president must\nkill a player."
TOPCARD_STRING = "The president examines\nthe top card."
IMPRISON_STRING = "The president must\nimprison a player."
PRESTAKESABOVE_STRING = "The president takes\nthe card above."
PRESTAKESBELOW_STRING = "The president takes\nthe card below."
PRESTAKESHIDDENABOVE_STRING = "The president takes\nthe hidden card above."
PRESTAKESHIDDENBELOW_STRING = "The president takes\nthe hidden card below."
PRESGIVESABOVE_STRING = "The president gives\nthe card above\nto another player."
PRESGIVESBELOW_STRING = "The president gives\nthe card below\nto another player."
PRESGIVESHIDDENABOVE_STRING = "The president gives\nthe card above\nto another player\nafter examining it."
PRESGIVESHIDDENBELOW_STRING = "The president gives\nthe card below\nto another player\nafter examining it."
DOESNOTHING_STRING = "The president\ndoes nothing."
VETO_STRING = "Veto power is\nunlocked."
CHANCELLOR_STRING = "The chancellor gets the power."
--Policy cards
LIBERALPOLICY_STRING = "Liberal Policy"
FASCISTPOLICY_STRING = "Fascist Policy"
GREYPOLICY_STRING = "Grey Policy"
NOTUSED_STRING = "Not Used"

function isBoardCard(objIn)
	if objIn.tag == "Card" and
	   (objIn.getDescription() == TOPTHREE_STRING or
		 objIn.getDescription() == PICKPRES_STRING or
	    objIn.getDescription() == INSPECT_STRING or
	    objIn.getDescription() == BULLET_STRING or
		 objIn.getDescription() == TOPCARD_STRING or
		 objIn.getDescription() == IMPRISON_STRING or
		 objIn.getDescription() == PRESTAKESABOVE_STRING or
		 objIn.getDescription() == PRESTAKESBELOW_STRING or
		 objIn.getDescription() == PRESTAKESHIDDENABOVE_STRING or
		 objIn.getDescription() == PRESTAKESHIDDENBELOW_STRING or
		 objIn.getDescription() == PRESGIVESABOVE_STRING or
		 objIn.getDescription() == PRESGIVESBELOW_STRING or
		 objIn.getDescription() == PRESGIVESHIDDENABOVE_STRING or
		 objIn.getDescription() == PRESGIVESHIDDENBELOW_STRING or
		 objIn.getDescription() == DOESNOTHING_STRING or
		 objIn.getDescription() == VETO_STRING or
		 objIn.getDescription() == CHANCELLOR_STRING) then
		return true
	end
	return false
end

function isSubBoardCard(objIn)
	if objIn.tag == "Card" and
	   (objIn.getDescription() == VETO_STRING or
		 objIn.getDescription() == CHANCELLOR_STRING) then
		return true
	end
	return false
end

function isBoardCardAboveAbility(objIn)
	if objIn.tag == "Card" and
	   (objIn.getDescription() == PRESTAKESABOVE_STRING or
		 objIn.getDescription() == PRESGIVESABOVE_STRING) then
		return true
	end
	return false
end

function isBoardCardAboveHiddenAbility(objIn)
	if objIn.tag == "Card" and
	   (objIn.getDescription() == PRESTAKESHIDDENABOVE_STRING or
		 objIn.getDescription() == PRESGIVESHIDDENABOVE_STRING) then
		return true
	end
	return false
end

function isBoardCardBelowAbility(objIn)
	if objIn.tag == "Card" and
	   (objIn.getDescription() == PRESTAKESBELOW_STRING or
		 objIn.getDescription() == PRESGIVESBELOW_STRING) then
		return true
	end
	return false
end

function isBoardCardBelowHiddenAbility(objIn)
	if objIn.tag == "Card" and
	   (objIn.getDescription() == PRESTAKESHIDDENBELOW_STRING or
		 objIn.getDescription() == PRESGIVESHIDDENBELOW_STRING) then
		return true
	end
	return false
end

function isBoardCardTopThree(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == TOPTHREE_STRING then
		return true
	end
	return false
end

function isBoardCardPickPres(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == PICKPRES_STRING then
		return true
	end
	return false
end

function isBoardCardInspect(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == INSPECT_STRING then
		return true
	end
	return false
end

function isBoardCardBullet(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == BULLET_STRING then
		return true
	end
	return false
end

function isBoardCardTopCard(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == TOPCARD_STRING then
		return true
	end
	return false
end

function isBoardCardImprison(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == IMPRISON_STRING then
		return true
	end
	return false
end

function isPolicyCard(objIn)
	if objIn.tag == "Card" and (objIn.getDescription() == FASCISTPOLICY_STRING
		or objIn.getDescription() == LIBERALPOLICY_STRING
		or objIn.getDescription() == GREYPOLICY_STRING)
		and not objIn.held_by_color then
		return true
	end
	return false
end

function isFascistPolicyCard(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == FASCISTPOLICY_STRING
		and not objIn.held_by_color then
		return true
	end
	return false
end

function isLiberalPolicyCard(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == LIBERALPOLICY_STRING
		and not objIn.held_by_color then
		return true
	end
	return false
end

function isGreyPolicyCard(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == GREYPOLICY_STRING
		and not objIn.held_by_color then
		return true
	end
	return false
end

function isPolicyNotUsedCard(objIn)
	if objIn.tag == "Card" and objIn.getDescription() == NOTUSED_STRING
		and not objIn.held_by_color then
		return true
	end
	return false
end

function refreshBoardCards()
	if options.gameType == 2 then
		deleteCustomBoardCards()
		spawnCustomBoardCards()
		-- Unlock board cards
		testActionUsedPolicyZones(
			function(p) return isBoardCard(p) or isPolicyNotUsedCard(p) end,
			function(p) p.setLock(false) end,
			boardCardWaitId)
	else
		--delete board cards
		deleteCustomBoardCards()
		testActionUsedPolicyZones(
			function(p) return isBoardCard(p) or isPolicyNotUsedCard(p) end,
			function(p) p.destruct() end,
			nil)
		spawnNotUsedFascist(getPositionByGUIDOffsetZ(fascist_zone_guids[1], 0.1))
		spawnNotUsedLiberal(getPositionByGUIDOffsetZ(liberal_zone_guids[1], 0.1))
		if #getSeatedPlayers() > 8 then
			spawnInspectOrange(getPositionByGUIDOffsetZ(fascist_zone_guids[2], 0.1))
			spawnInspectOrange(getPositionByGUIDOffsetZ(fascist_zone_guids[3], 0.1))
			spawnPickPresOrange(getPositionByGUIDOffsetZ(fascist_zone_guids[4], 0.1))
		elseif #getSeatedPlayers() > 6 then
			spawnInspectOrange(getPositionByGUIDOffsetZ(fascist_zone_guids[3], 0.1))
			spawnPickPresOrange(getPositionByGUIDOffsetZ(fascist_zone_guids[4], 0.1))
		else
			spawnTopThreeOrange(getPositionByGUIDOffsetZ(fascist_zone_guids[4], 0.1))
		end
		spawnBulletRed(getPositionByGUIDOffsetZ(fascist_zone_guids[5], 0.1))
		spawnBulletRed(getPositionByGUIDOffsetZ(fascist_zone_guids[6], 0.1))
		spawnVetoRed(getPositionByGUIDOffsetZ(fascist_zone_guids[6], -2))
		if boardCardWaitId then
			Wait.stop(boardCardWaitId)
		end
		boardCardWaitId = Wait.time(
			function()
				testReadyToLock(
					function(p)
						return isBoardCard(p) or isPolicyNotUsedCard(p)
					end, boardCardWaitId)
			end, 5, -1)
	end
	lastPlayerCt = #getSeatedPlayers()
end

function testActionUsedPolicyZones(testFunc, actionFunc, waitID)
	local tmpZoneGuid
	if waitID then
		Wait.stop(waitID)
	end
	for _, tmpZoneGuid in ipairs(liberal_zone_guids) do
		tmpZone = getObjectFromGUID(tmpZoneGuid)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				if testFunc(j) then
					actionFunc(j)
				end
			end
		end
	end
	for _, tmpZoneGuid in ipairs(fascist_zone_guids) do
		tmpZone = getObjectFromGUID(tmpZoneGuid)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				if testFunc(j) then
					actionFunc(j)
				end
			end
		end
	end
end

function testReadyToLock(testFunc, waitID)
	local lock = true
	--check if anything is loading
	for _, j in pairs(getAllObjects()) do
		if j.loading_custom and j.tag ~= "3D Text" then lock = false end
	end
	--check if resting
	if lock then
		for _, tmpZoneGuid in ipairs(liberal_zone_guids) do
			tmpZone = getObjectFromGUID(tmpZoneGuid)
			if tmpZone then
				inZone = tmpZone.getObjects()
				for _, j in ipairs(inZone) do
					if testFunc(j) then
						if not j.resting then lock = false end
					end
				end
			end
		end
	end
	if lock then
		for _, tmpZoneGuid in ipairs(fascist_zone_guids) do
			tmpZone = getObjectFromGUID(tmpZoneGuid)
			if tmpZone then
				inZone = tmpZone.getObjects()
				for _, j in ipairs(inZone) do
					if testFunc(j) then
						if not j.resting then lock = false end
					end
				end
			end
		end
	end
	if lock then
		-- lock board cards
		testActionUsedPolicyZones(
			function(p) return testFunc(p) end,
			function(p) p.setLock(true) end,
			waitID)
	end
end

function deleteCustomBoardCards()
	local tmpZoneGuid
	local inUse = {}
	for _, tmpZoneGuid in ipairs(liberal_zone_guids) do
		tmpZone = getObjectFromGUID(tmpZoneGuid)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				if isBoardCard(j) or isPolicyNotUsedCard(j) then
					smartTableInsert(inUse, j.getGUID())
				end
			end
		end
	end
	for _, tmpZoneGuid in ipairs(fascist_zone_guids) do
		tmpZone = getObjectFromGUID(tmpZoneGuid)
		if tmpZone then
			inZone = tmpZone.getObjects()
			for _, j in ipairs(inZone) do
				if isBoardCard(j) or isPolicyNotUsedCard(j) then
					smartTableInsert(inUse, j.getGUID())
				end
			end
		end
	end
	for _, j in pairs(getAllObjects()) do
		if (isBoardCard(j) or isPolicyNotUsedCard(j)) and not inTable(inUse, j.getGUID()) then
			destroyObject(j);
		end
	end
end

function spawnCustomBoardCards()
	spawnTopThreeOrange({-38, 2, 19})
	spawnTopThreeRed({-38, 2, 15})
	spawnTopThreeBlue({-38, 2, 11})
	spawnInspectOrange({-34, 2, 19})
	spawnInspectRed({-34, 2, 15})
	spawnInspectBlue({-34, 2, 11})
	spawnPickPresOrange({-30, 2, 19})
	spawnPickPresRed({-30, 2, 15})
	spawnPickPresBlue({-30, 2, 11})
	spawnBulletOrange({-26, 2, 19})
	spawnBulletRed({-26, 2, 15})
	spawnBulletBlue({-26, 2, 11})
	spawnVetoOrange({-36, 2, 8})
	spawnVetoRed({-36, 2, 6})
	spawnVetoBlue({-36, 2, 4})
	spawnNotUsedFascist({-32, 2, 6})
	spawnNotUsedLiberal({-28, 2, 6})
	spawnTopCardOrange({-36, 2, 1})
	spawnTopCardRed({-36, 2, -3})
	spawnTopCardBlue({-36, 2, -7})
	spawnImprisonOrange({-32, 2, 1})
	spawnImprisonRed({-32, 2, -3})
	spawnImprisonBlue({-32, 2, -7})
	spawnDoesNothingOrange({-28, 2, 1})
	spawnDoesNothingRed({-28, 2, -3})
	spawnDoesNothingBlue({-28, 2, -7})
	spawnPresTakesOrange({-38, 2, -11})
	spawnPresTakesRed({-38, 2, -15})
	spawnPresTakesBlue({-38, 2, -19})
	spawnPresTakesHiddenOrange({-34, 2, -11})
	spawnPresTakesHiddenRed({-34, 2, -15})
	spawnPresTakesHiddenBlue({-34, 2, -19})
	spawnPresGivesOrange({-30, 2, -11})
	spawnPresGivesRed({-30, 2, -15})
	spawnPresGivesBlue({-30, 2, -19})
	spawnPresGivesHiddenOrange({-26, 2, -11})
	spawnPresGivesHiddenRed({-26, 2, -15})
	spawnPresGivesHiddenBlue({-26, 2, -19})
	--spawnChancellorOrange({-36, 2, -22})
	--spawnChancellorRed({-32, 2, -22})
	--spawnChancellorBlue({-28, 2, -22})
end

function spawnTopThreeOrange(pos)
	return spawnBoardCard("10000", TOPTHREE_STRING, pos)
end

function spawnTopThreeRed(pos)
	return spawnBoardCard("10001", TOPTHREE_STRING, pos)
end

function spawnTopThreeBlue(pos)
	return spawnBoardCard("10002", TOPTHREE_STRING, pos)
end

function spawnPickPresOrange(pos)
	return spawnBoardCard("10003", PICKPRES_STRING, pos)
end

function spawnPickPresRed(pos)
	return spawnBoardCard("10004", PICKPRES_STRING, pos)
end

function spawnPickPresBlue(pos)
	return spawnBoardCard("10005", PICKPRES_STRING, pos)
end

function spawnInspectOrange(pos)
	return spawnBoardCard("10006", INSPECT_STRING, pos)
end

function spawnInspectRed(pos)
	return spawnBoardCard("10007", INSPECT_STRING, pos)
end

function spawnInspectBlue(pos)
	return spawnBoardCard("10008", INSPECT_STRING, pos)
end

function spawnBulletOrange(pos)
	return spawnBoardCard("10009", BULLET_STRING, pos)
end

function spawnBulletRed(pos)
	return spawnBoardCard("10010", BULLET_STRING, pos)
end

function spawnBulletBlue(pos)
	return spawnBoardCard("10011", BULLET_STRING, pos)
end

function spawnTopCardOrange(pos)
	return spawnBoardCard("10012", TOPCARD_STRING, pos)
end

function spawnTopCardRed(pos)
	return spawnBoardCard("10013", TOPCARD_STRING, pos)
end

function spawnTopCardBlue(pos)
	return spawnBoardCard("10014", TOPCARD_STRING, pos)
end

function spawnImprisonOrange(pos)
	return spawnBoardCard("10015", IMPRISON_STRING, pos)
end

function spawnImprisonRed(pos)
	return spawnBoardCard("10016", IMPRISON_STRING, pos)
end

function spawnImprisonBlue(pos)
	return spawnBoardCard("10017", IMPRISON_STRING, pos)
end

function spawnPresTakesOrange(pos)
	return spawnBoardCard("10018", PRESTAKESABOVE_STRING, pos)
end

function spawnPresTakesRed(pos)
	return spawnBoardCard("10019", PRESTAKESABOVE_STRING, pos)
end

function spawnPresTakesBlue(pos)
	return spawnBoardCard("10020", PRESTAKESBELOW_STRING, pos)
end

function spawnPresTakesHiddenOrange(pos)
	return spawnBoardCard("10021", PRESTAKESHIDDENABOVE_STRING, pos)
end

function spawnPresTakesHiddenRed(pos)
	return spawnBoardCard("10022", PRESTAKESHIDDENABOVE_STRING, pos)
end

function spawnPresTakesHiddenBlue(pos)
	return spawnBoardCard("10023", PRESTAKESHIDDENBELOW_STRING , pos)
end

function spawnPresGivesOrange(pos)
	return spawnBoardCard("10024", PRESGIVESABOVE_STRING, pos)
end

function spawnPresGivesRed(pos)
	return spawnBoardCard("10025", PRESGIVESABOVE_STRING, pos)
end

function spawnPresGivesBlue(pos)
	return spawnBoardCard("10026", PRESGIVESBELOW_STRING, pos)
end

function spawnPresGivesHiddenOrange(pos)
	return spawnBoardCard("10027", PRESGIVESHIDDENABOVE_STRING, pos)
end

function spawnPresGivesHiddenRed(pos)
	return spawnBoardCard("10028", PRESGIVESHIDDENABOVE_STRING, pos)
end

function spawnPresGivesHiddenBlue(pos)
	return spawnBoardCard("10029", PRESGIVESHIDDENBELOW_STRING, pos)
end

function spawnDoesNothingOrange(pos)
	return spawnBoardCard("10030", DOESNOTHING_STRING, pos)
end

function spawnDoesNothingRed(pos)
	return spawnBoardCard("10031", DOESNOTHING_STRING, pos)
end

function spawnDoesNothingBlue(pos)
	return spawnBoardCard("10032", DOESNOTHING_STRING, pos)
end

function spawnBoardCard(cardID, desc, pos)
   local params = {
      json =
			"{" ..
			"\"Name\": \"Card\", " ..
			"\"Transform\": {\"posX\": 0,\"posY\": 0,\"posZ\": 0,\"rotX\": 0,\"rotY\": 0,\"rotZ\": 0,\"scaleX\": 1,\"scaleY\": 1,\"scaleZ\": 1}, " ..
			"\"CardID\": " .. cardID .. ", " ..
			"\"CustomDeck\": {" ..
			"\"" .. string.sub(cardID, 1, 3) .. "\": {" ..
			"\"FaceURL\": \"https://steamusercontent-a.akamaihd.net/ugc/809997459545222830/36C579AD5879CA194D3142C7C1940E2AE19F888E/\", " ..
			"\"BackURL\": \"https://steamusercontent-a.akamaihd.net/ugc/809997459545150312/0CAC8BEF72548FBBABB723081596771432C78476/\", " ..
			"\"NumWidth\": 10, " ..
			"\"NumHeight\": 7, " ..
			"\"BackIsHidden\": false, " ..
			"\"UniqueBack\": false " ..
			"}" ..
			"}" ..
			"}",
      position = pos,
      rotation = FACE_UP_ROT,
      scale = {x = 1, y = 1, z = 1},
      sound = false
   }
	local card = spawnObjectJSON(params)
	card.setDescription(desc)
	card.use_grid = false
   return card
end

function spawnVetoOrange(pos)
	return spawnSubBoardCard("10100", VETO_STRING, pos)
end

function spawnVetoRed(pos)
	return spawnSubBoardCard("10101", VETO_STRING, pos)
end

function spawnVetoBlue(pos)
	return spawnSubBoardCard("10102", VETO_STRING, pos)
end

function spawnChancellorOrange(pos)
	return spawnSubBoardCard("10103", CHANCELLOR_STRING, pos)
end

function spawnChancellorRed(pos)
	return spawnSubBoardCard("10104", CHANCELLOR_STRING, pos)
end

function spawnChancellorBlue(pos)
	return spawnSubBoardCard("10105", CHANCELLOR_STRING, pos)
end

function spawnSubBoardCard(cardID, desc, pos)
   local params = {
      json =
			"{" ..
			"\"Name\": \"Card\", " ..
			"\"Transform\": {\"posX\": 0,\"posY\": 0,\"posZ\": 0,\"rotX\": 0,\"rotY\": 0,\"rotZ\": 0,\"scaleX\": 1,\"scaleY\": 1,\"scaleZ\": 1}, " ..
			"\"CardID\": " .. cardID .. ", " ..
			"\"CustomDeck\": {" ..
			"\"" .. string.sub(cardID, 1, 3) .. "\": {" ..
			"\"FaceURL\": \"https://steamusercontent-a.akamaihd.net/ugc/972100947052102628/F255D2E89C2A1D4FAA9C1AEC714802863A388D8C/\", " ..
			"\"BackURL\": \"https://steamusercontent-a.akamaihd.net/ugc/972100947052102628/F255D2E89C2A1D4FAA9C1AEC714802863A388D8C/\", " ..
			"\"NumWidth\": 3, " ..
			"\"NumHeight\": 2, " ..
			"\"BackIsHidden\": false, " ..
			"\"UniqueBack\": true " ..
			"}" ..
			"}" ..
			"}",
      position = pos,
      rotation = FACE_UP_ROT,
      scale = {x = 0.3, y = 1, z = 0.3},
      sound = false
   }
	local card = spawnObjectJSON(params)
	card.setDescription(desc)
	card.use_grid = false
   return card
end

function spawnLiberalPolicy(pos, rot)
	return spawnPolicyCard("10200", LIBERALPOLICY_STRING, pos, rot, true)
end

function spawnFascistPolicy(pos, rot)
	return spawnPolicyCard("10201", FASCISTPOLICY_STRING, pos, rot, true)
end

function spawnGreyPolicy(pos, rot)
	return spawnPolicyCard("10203", GREYPOLICY_STRING, pos, rot, true)
end

function spawnNotUsedLiberal(pos)
	return spawnPolicyCard("10204", NOTUSED_STRING, pos, FACE_UP_ROT, false)
end

function spawnNotUsedFascist(pos)
	return spawnPolicyCard("10205", NOTUSED_STRING, pos, FACE_UP_ROT, false)
end

function spawnPolicyCard(cardID, desc, pos, rot, luaBool)
   local params = {
      json =
			"{" ..
			"\"Name\": \"Card\", " ..
			"\"Transform\": {\"posX\": 0,\"posY\": 0,\"posZ\": 0,\"rotX\": 0,\"rotY\": 0,\"rotZ\": 0,\"scaleX\": 1,\"scaleY\": 1,\"scaleZ\": 1}, " ..
			"\"CardID\": " .. cardID .. ", " ..
			"\"CustomDeck\": {" ..
			"\"" .. string.sub(cardID, 1, 3) .. "\": {" ..
			"\"FaceURL\": \"https://steamusercontent-a.akamaihd.net/ugc/968725783513761884/D20A41E646CE901CA81FC067E81072BBDA9313C4/\", " ..
			"\"BackURL\": \"https://steamusercontent-a.akamaihd.net/ugc/486767005708571374/C5FBC566556E3FBE9A6C8ACCDB2472FA911A253A/\", " ..
			"\"NumWidth\": 4, " ..
			"\"NumHeight\": 2, " ..
			"\"BackIsHidden\": false, " ..
			"\"UniqueBack\": false " ..
			"}" ..
			"}" ..
			"}",
      position = pos,
      rotation = rot,
      scale = {x = 1.51, y = 1, z = 1.51},
      sound = false
   }
	local card = spawnObjectJSON(params)
	card.setDescription(desc)
	card.use_grid = false
	if luaBool then
		card.setLuaScript(
			'enabled = false -- workaround for rewind error\r\n' ..
			'\r\n' ..
			'function onDrop(playerColor)\r\n' ..
			'	enabled = true\r\n' ..
			'	Global.call(\'createPolicyCardWait\')\r\n' ..
			'end\r\n' ..
			'\r\n' ..
			'function onCollisionEnter(collisionInfo)\r\n' ..
			'	if enabled then\r\n' ..
			'		Global.call(\'createPolicyCardWait\')\r\n' ..
			'	end\r\n' ..
			'end\r\n')
	end
   return card
end

-- Bundled source SecretHitlerCE/cardsboard.ttslua
-- Bundled source SecretHitlerCE/UI.ttslua

UIActionTable = {}
UITargetColorTable = {}
UIPlayerNameTable = {}
UIInputTable = {}

function refreshUI()
	if options.zoneType == 6 then
		local abilitiesDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
		if abilitiesDeck then
			UI.setAttribute("greyCommandsExp", "visibility", "Grey")
			UI.setAttribute("greyCommands", "visibility", " ")
		else
			UI.setAttribute("greyCommands", "visibility", "Grey")
			UI.setAttribute("greyCommandsExp", "visibility", " ")
		end
		UI.setAttribute("greyPolicy", "visibility", "Grey")
		UI.setAttribute("greyVote", "visibility", "Grey")
		UI.setAttribute("adminButton", "visibility", "Admin")
		UI.setAttribute("admin", "visibility", "Admin")
		UI.setAttribute("adminButton", "active", "true")
	end
	if started then
		local youHitler = " "
		local youFas = " "
		local youLib = " "
		local youNotPlaying = "Grey"
		local hitWhite = ""
		local hitBrown = ""
		local hitRed = ""
		local hitOrange = ""
		local hitYellow = ""
		local hitGreen = ""
		local hitTeal = ""
		local hitBlue = ""
		local hitPurple = ""
		local hitPink = ""
		local hitTan = ""
		local hitMaroon = ""
		local fasWhite = ""
		local fasBrown = ""
		local fasRed = ""
		local fasOrange = ""
		local fasYellow = ""
		local fasGreen = ""
		local fasTeal = ""
		local fasBlue = ""
		local fasPurple = ""
		local fasPink = ""
		local fasTan = ""
		local fasMaroon = ""

		if options.zoneType == 6 then
			youNotPlaying = " "
			for _, playerColor in pairs(GREY_PLAYABLE_COLORS) do
				if roles[playerColor] == "hitler" then
					UI.setValue("hit" .. playerColor, playerColor .. " is " .. text.hitler .. "!")
				elseif roles[playerColor] == "fascist" then
					UI.setValue("fas" .. playerColor, playerColor .. " is " .. text.fascistArticle .. " " .. text.fascist .. "!")
				end
			end
		end
		for _, playerColor in pairs(MAIN_PLAYABLE_COLORS) do
			UI.setAttribute("player" .. playerColor, "visibility", playerColor)
			if roles[playerColor] == "hitler" then
				UI.setValue("hit" .. playerColor, playerColor .. " is " .. text.hitler .. "!")
				if youHitler == " " then
					youHitler = playerColor
				else
					youHitler = youHitler .. "|" .. playerColor
				end
			elseif roles[playerColor] == "fascist" then
				UI.setValue("fas" .. playerColor, playerColor .. " is " .. text.fascistArticle .. " " .. text.fascist .. "!")
				if youFas == " " then
					youFas = playerColor
				else
					youFas = youFas .. "|" .. playerColor
				end
			elseif roles[playerColor] == "liberal" then
				if youLib == " " then
					youLib = playerColor
				else
					youLib = youLib .. "|" .. playerColor
				end
			else
				if youNotPlaying == " " then
					youNotPlaying = playerColor
				else
					youNotPlaying = youNotPlaying .. "|" .. playerColor
				end
			end
		end
		hitWhite = hitVisibility("White")
		hitBrown = hitVisibility("Brown")
		hitRed = hitVisibility("Red")
		hitOrange = hitVisibility("Orange")
		hitYellow = hitVisibility("Yellow")
		hitGreen = hitVisibility("Green")
		hitTeal = hitVisibility("Teal")
		hitBlue = hitVisibility("Blue")
		hitPurple = hitVisibility("Purple")
		hitPink = hitVisibility("Pink")
		hitTan = hitVisibility("Tan")
		hitMaroon = hitVisibility("Maroon")
		fasWhite = fasVisibility("White")
		fasBrown = fasVisibility("Brown")
		fasRed = fasVisibility("Red")
		fasOrange = fasVisibility("Orange")
		fasYellow = fasVisibility("Yellow")
		fasGreen = fasVisibility("Green")
		fasTeal = fasVisibility("Teal")
		fasBlue = fasVisibility("Blue")
		fasPurple = fasVisibility("Purple")
		fasPink = fasVisibility("Pink")
		fasTan = fasVisibility("Tan")
		fasMaroon = fasVisibility("Maroon")

		UI.setValue("youLib", "You are " .. text.liberalArticle .. " " .. text.liberal .. "!")
		UI.setValue("youFas", "You are " .. text.fascistArticle .. " " .. text.fascist .. "!")
		UI.setValue("youHitler", "You are " .. text.hitler .. "!")
		UI.setAttribute("youLib", "visibility", youLib)
		UI.setAttribute("youFas", "visibility", youFas)
		UI.setAttribute("youHitler", "visibility", youHitler)
		UI.setAttribute("youNotPlaying", "visibility", youNotPlaying)
		UI.setAttribute("hitWhite", "visibility", hitWhite)
		UI.setAttribute("hitBrown", "visibility", hitBrown)
		UI.setAttribute("hitRed", "visibility", hitRed)
		UI.setAttribute("hitOrange", "visibility", hitOrange)
		UI.setAttribute("hitYellow", "visibility", hitYellow)
		UI.setAttribute("hitGreen", "visibility", hitGreen)
		UI.setAttribute("hitTeal", "visibility", hitTeal)
		UI.setAttribute("hitBlue", "visibility", hitBlue)
		UI.setAttribute("hitPurple", "visibility", hitPurple)
		UI.setAttribute("hitPink", "visibility", hitPink)
		UI.setAttribute("hitTan", "visibility", hitTan)
		UI.setAttribute("hitMaroon", "visibility", hitMaroon)
		UI.setAttribute("fasWhite", "visibility", fasWhite)
		UI.setAttribute("fasBrown", "visibility", fasBrown)
		UI.setAttribute("fasRed", "visibility", fasRed)
		UI.setAttribute("fasOrange", "visibility", fasOrange)
		UI.setAttribute("fasYellow", "visibility", fasYellow)
		UI.setAttribute("fasGreen", "visibility", fasGreen)
		UI.setAttribute("fasTeal", "visibility", fasTeal)
		UI.setAttribute("fasBlue", "visibility", fasBlue)
		UI.setAttribute("fasPurple", "visibility", fasPurple)
		UI.setAttribute("fasPink", "visibility", fasPink)
		UI.setAttribute("fasTan", "visibility", fasTan)
		UI.setAttribute("fasMaroon", "visibility", fasMaroon)
	end
end

function hitVisibility(colorIn)
	local visList = ""

	if inTable(hitler, colorIn) then
		visList = "Black"
		for _, playerColor in pairs(fascists) do
			if playerColor ~= colorIn and not inTable(GREY_PLAYABLE_COLORS, playerColor) then
				visList = visList .. "|" .. playerColor
			end
		end
		if #players < 7 then
			for _, playerColor in pairs(hitler) do
				if playerColor ~= colorIn and not inTable(GREY_PLAYABLE_COLORS, playerColor) then
					visList = visList .. "|" .. playerColor
				end
			end
		end
	end

	if visList == "" then
		visList = " "
	end

	return visList
end

function fasVisibility(colorIn)
	local visList = ""

	if inTable(fascists, colorIn) then
		visList = "Black"
		for _, playerColor in pairs(fascists) do
			if playerColor ~= colorIn and not inTable(GREY_PLAYABLE_COLORS, playerColor) then
				visList = visList .. "|" .. playerColor
			end
		end
		if #players < 7 then
			for _, playerColor in pairs(hitler) do
				if playerColor ~= colorIn and not inTable(GREY_PLAYABLE_COLORS, playerColor) then
					visList = visList .. "|" .. playerColor
				end
			end
		end
	end

	if visList == "" then
		visList = " "
	end

	return visList
end

function chooseChan12P(targetColor, playerColor)
	local player = getPlayerObj(playerColor)
	local currPres = getPres()
	if currPres == playerColor then
		local tmpChan = getObjectFromGUID(CHANCELOR_GUID)
		if tmpChan then giveObjectToPlayer(tmpChan, targetColor, {forward = 11, right = 0, up = 0, forceHeight = 2.8}, NO_ROT, false, false) end
	else
		player.print("You are not the current president.", {1,0,0})
	end
end

function deal12P(amount, playerColor)
	function deal12PCoroutine()
		local drawDeck = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
		local takeParam = {}

		for i = 1, amount do
			local card = drawDeck.takeObject(takeParam)
			local cardRot = {x = 0, y = 180, z = 180, exactRot = true}
			giveObjectToPlayer(card, playerColor, {forward = GREY_FORWARD, right = GREY_POLICY_RIGHT, up = GREY_UP}, cardRot, false, true)
			sleep(0.1)
		end
		sleep(2)
		printPolicyCards12P("Draw", playerColor)
		return 1
	end
	startLuaCoroutine(Global, "deal12PCoroutine")
end

function discard12P(policy, playerColor)
	local discardZone = getObjectFromGUID(DISCARD_ZONE_GUID)
	if discardZone then
		local pos = discardZone.getPosition()
		pos = {pos['x'], 2.5, pos['z']}
		local result = moveCard12P(nil, policy, pos, FACE_DOWN_ROT, playerColor)
		if result ~= -1 then
			smartBroadcastToColor("You discarded a " .. policy .. " card.", playerColor, {1, 1, 1})
		end
	else
		broadcastToAll("ERROR: Discard zone not found", {1, 0, 0})
	end
end

function givePres12P(targetColor, playerColor)
	local player = getPlayerObj(playerColor)
	local currPres = getPres()
	if currPres == playerColor then
		movePlacards(targetColor, true)
	else
		player.print("You are not the current president.",{1,0,0})
	end
end

function moveCard12P(name, description, pos, rot, playerColor)
	local foundIndex = nil

	local zoneObjs = getObjsFromZone(GREY_HAND_ZONE_GUIDS[playerColor])
	if #zoneObjs == nil then
		smartBroadcastToColor("ERROR: No cards found in your hand.", playerColor, {1, 0, 0})
		return -1
	end
	if name == nil then
		for i = 1, #zoneObjs do
			if string.match(zoneObjs[i].description, description) then
				foundIndex = i
				break
			end
		end
	else
		for i = 1, #zoneObjs do
			if string.match(string.lower(zoneObjs[i].name), string.lower(name)) then
				foundIndex = i
				break
			end
		end
	end
	if foundIndex == nil then
		smartBroadcastToColor("ERROR: Card not found.", playerColor, {1, 0, 0})
		return -1
	end
	if zoneObjs[foundIndex].deck_guid == nil then
		local card = getObjectFromGUID(zoneObjs[foundIndex].guid)
		card.setPositionSmooth(pos)
		card.setRotationSmooth(rot)
	else
		local deck = getObjectFromGUID(zoneObjs[foundIndex].deck_guid)
		takeParam =
		{
			position = pos,
			rotation = rot,
			index = zoneObjs[foundIndex].index
		}
		deck.takeObject(takeParam)
	end

	return zoneObjs[foundIndex]
end

function printPolicyCards12P(mode, playerColor)
	local player = getPlayerObj(playerColor)
	local zoneObjs = {}
	local policyCardStr = ""
	local expansionCardStr = "Your other cards are:"
	local outStr = ""

	if player then
		zoneObjs = getObjsFromZone(GREY_HAND_ZONE_GUIDS[playerColor])
		for k, v in pairs(zoneObjs) do
			if v.description == "Liberal Policy" then
				policyCardStr = policyCardStr .. "[0000FF]L[-]"
			elseif v.description == "Fascist Policy" then
				policyCardStr = policyCardStr .. "[FF0000]F[-]"
			elseif not (string.match(v.description, "Ja Card") or string.match(v.description, "Nein Card")) then
				expansionCardStr = expansionCardStr .. "\n" .. v.name
			end
		end
		if mode == "Draw" then
			outStr = "You drew " .. policyCardStr .. ".\n"
		elseif mode == "Check" then
			if policyCardStr == "" then
				outStr = "You have no policy cards.\n"
			else
				outStr = "Your policy cards are:" .. policyCardStr .. "\n"
			end
		end
		if expansionCardStr == "Your other cards are:" or mode == "Draw" then
			bigBroadcast(outStr, player)
		else
			bigBroadcast(outStr .. expansionCardStr, player)
		end
	end
end

function vote12P(playerColor, voteName)
	function vote12PCoroutine()
		local jaCard = getObjectFromGUID(jaCardGuids[playerColor])
		local neinCard = getObjectFromGUID(neinCardGuids[playerColor])

		-- move found cards back
		if jaCard then
			local jaCardRot = {x = 0, y = 180, z = 180, exactRot = true}
			giveObjectToPlayer(jaCard, playerColor, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, jaCardRot, false, true)
		end
		if neinCard then
			local neinCardRot = {x = 0, y = 180, z = 180, exactRot = true}
			giveObjectToPlayer(neinCard, playerColor, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, neinCardRot, false, true)
		end
		sleep(0.1)
		-- move vote out
		moveCard12P(nil, voteName, GREY_VOTE_POS[playerColor], FACE_DOWN_ROT, playerColor)

		return 1
	end
	startLuaCoroutine(Global, "vote12PCoroutine")
end

function playerNameUIIF(player, value, id)
	UIPlayerNameTable[player.steam_id] = value
end

function sitMaroonUIB(player, value, id)
	sitColorGrey(player, "Maroon")
end

function sitTanUIB(player, value, id)
	sitColorGrey(player, "Tan")
end

function sitColorGrey(player, color)
	if player.admin then
		if UIPlayerNameTable[player.steam_id] then
			local sitPlayer = getPlayerByNameSteamID(UIPlayerNameTable[player.steam_id], Player.getSpectators())
		 	if not sitPlayer then
				player.broadcast(UIPlayerNameTable[player.steam_id] .. " not found or is not grey.", {1, 0, 0})
		      return
		 	end
			if inTable(greyPlayerSteamIds, sitPlayer.steam_id) then
		   	player.broadcast(sitPlayer.steam_name .. " is already seated.", {1, 0, 0})
		      return
			end
			printToAll(sitPlayer.steam_name .. " is color " .. color .. ".", GREY_PLAYABLE_COLORS_RGB[color])
			local textObj = getObjectFromGUID(GREY_TEXT_GUIDS[color])
			textObj.TextTool.setValue(sitPlayer.steam_name)
			greyPlayerSteamIds[color] = sitPlayer.steam_id
			local objParam = {
				type = "Custom_Model",
				position = GREY_AVATAR_POS[color],
				rotation = {0, 0, 0},
				scale = {2.5, 2.5, 1},
				callback = "greyAvatarCallback",
				sound = false
			}
			if greyAvatarGuids[color] then
				destroyObjectByGUID(greyAvatarGuids[color])
			end
			local avatar = spawnObject(objParam)
			avatar.setLock(true)
			avatar.setDescription(color .. " Avatar")
			avatar.interactable = false
			local customParam = {
				diffuse = generateAvatarImageUrl(sitPlayer.steam_id),
				mesh = "https://steamusercontent-a.akamaihd.net/ugc/933813375177509684/900B7683E01C43C394C408BC38E034B305F1B3AA/",
				collider = "https://steamusercontent-a.akamaihd.net/ugc/487893695356616224/E3E39A827C062914E4185D8757A81D4D14892B8B/",
				type = 0,
				material = 3
			}
			avatar.setCustomObject(customParam)
		end
	end
end

function greyAvatarCallback(objIn, paramsIn)
	local color = string.gsub(objIn.getDescription(), " Avatar", "")
	greyAvatarGuids[color] = objIn.getGUID()
end

function removeColorGreyUIB(player, value, id)
	if player.admin then
		local sitPlayer = getPlayerByNameSteamID(UIPlayerNameTable[player.steam_id], Player.getSpectators())
	 	if not sitPlayer then
			player.broadcast(UIPlayerNameTable[player.steam_id] .. " not found or is not grey.", {1, 0, 0})
	      return
	 	end
		local colorFound = getGreyColor(sitPlayer.steam_id)
		if colorFound then
			greyPlayerSteamIds[colorFound] = nil
			destroyObjectByGUID(greyAvatarGuids[colorFound])
			local textObj = getObjectFromGUID(GREY_TEXT_GUIDS[colorFound])
			if textObj then
				textObj.TextTool.setValue(" ")
			end
		else
			player.print(sitPlayer.steam_name .. " is not seated.")
		end
	end
end

function tellRoleButtonUIB(player, value, id)
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
   	bigBroadcast(tellRole(colorFound), player)
	else
		bigBroadcast(tellRole(player.color), player)
	end
end

function voteJaUIB(player, value, id)
	if not started then
		player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		vote12P(colorFound, "Ja Card")
	else
		player.print("You are not seated.")
	end
end

function voteNeinUIB(player, value, id)
	if not started then
		player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		vote12P(colorFound, "Nein Card")
	else
		player.print("You are not seated.")
	end
end

function voteRemoveUIB(player, value, id)
	if not started then
		player.print('Game has not started.')
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		local jaCard = getObjectFromGUID(jaCardGuids[colorFound])
		local neinCard = getObjectFromGUID(neinCardGuids[colorFound])
		if jaCard then
			local jaCardRot = {x = 0, y = 180, z = 180, exactRot = true}
			giveObjectToPlayer(jaCard, colorFound, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, jaCardRot, false, true)
		end
		if neinCard then
			local neinCardRot = {x = 0, y = 180, z = 180, exactRot = true}
			giveObjectToPlayer(neinCard, colorFound, {forward = GREY_FORWARD, right = GREY_RIGHT, up = GREY_UP}, neinCardRot, false, true)
		end
	else
		player.print('You are not seated.')
	end
end

function UIDrawCards(player, value, id)
	if not started then
   	player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		drawThree(nil, colorFound)
	else
		player.print("You are not seated.")
	end
end

function discardFUIB(player, value, id)
	if not started then
		player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		discard12P("Fascist Policy", colorFound)
   else
		player.print("You are not seated.")
	end
end

function discardLUIB(player, value, id)
	if not started then
   	player.print("Game has not started.")
		return
   end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
   	discard12P("Liberal Policy", colorFound)
	else
   	player.print("You are not seated.")
	end
end

function checkCardsUIB(player, value, id)
	if not started then
		player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		printPolicyCards12P("Check", colorFound)
	else
		player.print("You are not seated.")
	end
end

function actionUID(player, value, id)
	UIActionTable[player.steam_id] = value
end

function colorUID(player, value, id)
	UITargetColorTable[player.steam_id] = value
end

function inputUIIF(player, value, id)
	UIInputTable[player.steam_id] = value
end

function startUIB(player, value, id)
	if not started then
		player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		if UIActionTable[player.steam_id] == "Choose Chancellor" then
			chooseChan12P(UITargetColorTable[player.steam_id], colorFound)
		elseif UIActionTable[player.steam_id] == "Inspect Player" then
			playerInspected(nil, colorFound, UITargetColorTable[player.steam_id])
		elseif UIActionTable[player.steam_id] == "Give Presidency To" then
			givePres12P(UITargetColorTable[player.steam_id], colorFound)
		elseif UIActionTable[player.steam_id] == "Discard Ability" then
			discardAbility(UIInputTable[player.steam_id], colorFound)
		elseif UIActionTable[player.steam_id] == "Reveal Ability" then
			revealAbility(UIInputTable[player.steam_id], colorFound)
		elseif UIActionTable[player.steam_id] == "Examine Ability Deck" then
			examineAbilityDeck(colorFound)
		elseif UIActionTable[player.steam_id] == "Take from Ability Deck" then
			takeAbility(UIInputTable[player.steam_id], colorFound)
		elseif UIActionTable[player.steam_id] == "Give Card to" then
			giveCardExp(UIInputTable[player.steam_id], UITargetColorTable[player.steam_id], colorFound)
		end
 	else
		player.print("You are not seated.")
	end
end

function discardAbility(cardName, playerColor)
	local abilityDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
	local pos = abilityDeck.getPosition()
	local result = {}

	result = moveCard12P(cardName, nil, pos, FACE_DOWN_ROT, playerColor)
	if result ~= -1 then
		smartBroadcastToColor("You discarded " .. result.name, playerColor, {1, 1, 1})
	end
end

function revealAbility(cardName, playerColor)
	local pos = GREY_ABILITY_POS[playerColor]
	local result = {}

	result = moveCard12P(cardName, nil, pos, FACE_UP_ROT, playerColor)
	if result ~= -1 then
		broadcastToAll(playerColor .. " has played " .. result.name, {1, 1, 1})
	end
end

function examineAbilityDeck(playerColor)
	local player = getPlayerObj(playerColor)
	local abilityDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
	local deckString = ""
	if abilityDeck == nil then
		player.broadcast("ERROR: Ability deck not found.", {1, 1, 1})
		return
	end
	local deckTable = abilityDeck.getObjects()
	player.print("Cards in the ability deck:")
	for k, v in pairs(deckTable) do
		deckString = deckString .. v.nickname .. " "
	end
	player.print(deckString)
	broadcastToAll(playerColor .. " examines the Ability deck.", {1, 1, 1})
end

function takeAbility(cardName, playerColor)
	local player = getPlayerObj(playerColor)
	local foundIndex = nil
	local abilityDeck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
	if abilityDeck == nil then
		player.broadcast("ERROR: Ability deck not found.", {1, 0, 0})
		return
	end
	local deckTable = abilityDeck.getObjects()
	for k,v in pairs(deckTable) do
		if string.match(string.lower(v.nickname), string.lower(cardName)) then
			foundIndex = v.index
		end
	end
	if foundIndex == nil then
		player.broadcast("ERROR: Ability not found in deck.", {1, 0, 0})
	else
		local info = getPlayerPosRotVectors(playerColor)
		if info.pos then
			local takeParams = {
				index = foundIndex,
				position = info.pos
			}
			abilityDeck.takeObject(takeParams)
			player.broadcast("You drew " .. deckTable[foundIndex + 1].nickname .. " [FFFFFF]from the Ability deck.", {1, 1, 1})
			broadcastToAll(playerColor .. " takes an ability from the Ability deck", {1, 1, 1})
		end
	end
end

function giveCardExp(cardName, targetColor, playerColor)
	local info = getPlayerPosRotVectors(targetColor)
	local result = {}

	if info.pos then
		result = moveCard12P(cardName, nil, info.pos, FACE_DOWN_ROT, playerColor)
	end
	if result ~= -1 then
		smartBroadcastToColor("You gave " .. targetColor .. " the " .. result.name .. " card.", playerColor, {1, 1, 1})
	end
end

function closeAdminUIB(player, value, id)
	if player.admin then
		UI.setAttribute("admin", "active", false)
		UI.setAttribute("adminButton", "active", true)
	end
end

function showAdminUIB(player, value, id)
	if player.admin then
		UI.setAttribute("admin", "active", true)
		UI.setAttribute("adminButton", "active", false)
	end
end

function drawCardsUIB(player, value, id)
	if not started then
   		player.print("Game has not started.")
		return
	end
	local colorFound = getGreyColor(player.steam_id)
	if colorFound then
		drawThree(player, colorFound)
	else
		player.print("You are not seated.")
	end
end

-- Bundled source SecretHitlerCE/UI.ttslua

-- SH Expansion • shared card and Expansion Tool actions
-- The table decides when and how often to play. Only explicit actions open
-- private choices. A dismissed choice has no effect on any other player.
do
    local refs = {Oracle='a0ae61',Pactmaker='a0ae62',Runoff='a0ae63',
        Blackmailer='a0ae64',Conspirator='a0ae65',Smuggler='a0ae66',
        Wager='a0ae67',Scavenger='a0ae68',Benefactor='a0ae69'}
    local game, dialogs = nil, {}
    local blackmail = {}
    local gold = {1,0.86,0.55}
    local function announce(text) broadcastToAll(text,gold) end
    local function warn(color,text) smartBroadcastToColor(text,color,gold) end
    local function seat(color)
        if not color or not inTable(players,color) then return nil end
        local user = getPlayerObj(color)
        if user and (greyPlayer(color) or user.seated) then return user end
    end

    local function seats(exclude)
        local list = {}
        for _,color in ipairs(players) do
            if color ~= exclude and seat(color) then table.insert(list,color) end
        end
        return list
    end

    local function ask(color,prompt,choices,accept)
        local user = seat(color)
        if not user or #choices == 0 then return end
        local id, request = user.steam_id, {}
        dialogs[color] = request
        user.showOptionsDialog(prompt,choices,1,function(choice)
            if dialogs[color] ~= request then return end
            dialogs[color] = nil
            local current = seat(color)
            if current and current.steam_id == id and inTable(choices,choice) then accept(choice) end
        end)
    end

    function savedAbilityPlays()
        return game
    end

    -- Track physical second states, including copies with fresh GUIDs.
    local visible = {}
    local function track(o)
        if not game or not o or o.tag ~= 'Card' or o.getStateId() ~= 2 then return end
        local name = o.getName():gsub('%[%x%x%x%x%x%x%]',''):gsub('%[%-%]','')
        if refs[name] and o.getGMNotes() == 'Ability' then visible[o.getGUID()] = {card=o,name=name} end
    end

    function onObjectSpawn(o) track(o) end
    function onObjectStateChange(o,oldGuid)
        track(o)
        local state=game
        if not state then return end
        local newGuid = o.getGUID()
        if not oldGuid or oldGuid==newGuid then return end
        for _,mapping in ipairs({state.playedBy,state.free,state.enchants}) do
            if mapping[oldGuid] then mapping[newGuid],mapping[oldGuid] = mapping[oldGuid],nil end
        end
        for _,bet in ipairs(state.wagers) do
            if bet.card==oldGuid then bet.card=newGuid end
        end
    end

    local function privateZone(o)
        for _,zone in ipairs(o.getZones()) do
            if zone.tag == 'Hand' or zone.tag == 'Fog' or zone.tag == 'FogOfWar'
                or zone.type == 'Hand' or zone.type == 'Fog' or zone.type == 'FogOfWar'
                or zone.name == 'HandTrigger' or zone.name == 'FogOfWarTrigger' then return true end
        end
        return false
    end

    local function faceUp(o,allowPlain)
        return not o.is_face_down and not o.held_by_color and (allowPlain or o.getStateId()==2)
            and not privateZone(o)
    end

    local maintain
    local function refresh()
        maintain()
        for guid,item in pairs(visible) do
            local card = item.card
            if card.isDestroyed() then
                visible[guid] = nil
            else
                -- TTS can reuse the previous loop's stack slot here.
                local found,oldLabel = false,nil
                for _,button in ipairs(card.getButtons() or {}) do
                    if button.click_function == 'shxCardClick' then found,oldLabel = button.index,button.label break end
                end
                if faceUp(card) then
                    local release = game.stash and game.stash.anchor == guid
                    local label = release and 'Release' or 'Play'
                    if found and oldLabel and oldLabel ~= label then card.removeButton(found) found=false end
                    if not found then
                        local tip = item.name=='Runoff' and 'Right-click for eligible Chancellors' or ''
                        if item.name=='Blackmailer' then tip='Right-click to end an active Blackmailed effect' end
                        if item.name=='Wager' then tip='Right-click if the government enacted no policy' end
                        if release then tip='Release to top of policy deck' end
                        card.createButton({label=label,click_function='shxCardClick',function_owner=Global,
                            tooltip=tip,position={0,0.71,1.34},width=release and 860 or 660,height=178,font_size=139,
                            scale={0.54,0.54,0.54},color={0.085,0.065,0.10,1},font_color=gold})
                    end
                elseif found then card.removeButton(found) end
            end
        end
    end

    -- Use the ordered physical deck as a revision key. If anyone draws or
    -- shuffles during a private dialog, never apply the choice to another deck.
    local function policies()
        local d = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
        if not d then return nil,'Check the policy deck.' end
        if d.held_by_color or not d.is_face_down or d.getQuantity() < 4 then
            return nil,'Oracle needs a single face-down deck with at least four policies.'
        end
        local tiles, signature = d.getObjects(), {d.getGUID()}
        if #tiles ~= d.getQuantity() then return nil,'Check the policy deck.' end
        for _,item in ipairs(tiles) do
            local t = item.description
            if t ~= FASCISTPOLICY_STRING and t ~= LIBERALPOLICY_STRING and t ~= GREYPOLICY_STRING then
                return nil,'Check the policy deck before playing Oracle.'
            end
            table.insert(signature,item.guid .. string.sub(t,1,1))
        end
        return d, table.concat(signature,'/'), tiles
    end

    local function exchange(deck, tiles)
        local function take(tile, height)
            return deck.takeObject({index=tile.index,position=deck.getPosition()+Vector(0,height,0),
                rotation=deck.getRotation(),smooth=false})
        end
        -- The new TTS putObject accepts a zero-based insertion position.
        -- Fourth out first leaves index zero stable even in a four-tile deck.
        local fourth = take(tiles[4], 3)
        if not fourth then return false end
        local first = take(tiles[1], 5)
        if not first then deck.putObject(fourth,3) return false end
        deck.putObject(fourth,0)
        deck.putObject(first,3)
        local after = deck.getObjects()
        if #after ~= #tiles then return false end
        for i,item in ipairs(after) do
            local expected = tiles[i==1 and 4 or i==4 and 1 or i]
            if item.guid ~= expected.guid or item.description ~= expected.description then return false end
        end
        return true
    end

    -- The effects pile includes old cards. Only the approved artifacts
    -- enter the draw. TTS GUID 6dce28 is shared, so use container indices.
    local artifacts = {
        ['Cursed Crown']=true, ['Ring of Power']=true, ['Amulet of Warding']=true,
        ['Nullification Collar']=true, ['Last Horcrux']=true, ['Mirror of Kalandra']=true,
        ['Staff of Necromancy']=true, ['Sword of Accolades']=true, ['Forbidden Grimoire']=true,
        ['Dagger of Compulsion']=true, ['Deed of Inheritance']=true, ['Chalice of Accord']=true
    }
    local function artifactName(s)
        local title = (string.gsub(s,'%[%x%x%x%x%x%x%]',''):gsub('%[%-%]',''))
        return title:match('^Artifact: (.+)$')
    end
    local function available()
        local d = getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
        if not d then return nil,'Check the effects deck.' end
        if d.held_by_color or not d.is_face_down then return nil,'Check the face-down effects deck.' end
        local pool, seen = {}, {}
        for _,item in ipairs(d.getObjects()) do
            local title = artifactName(item.name)
            if title and artifacts[title] and not seen[title] then
                seen[title] = true
                table.insert(pool,item)
            end
        end
        if #pool < 2 then return nil,'Pactmaker needs two different available artifacts.' end
        return d,pool
    end

    local function destination(color)
        local pos = getPlayerPosRotVectors(color)
        if not pos or not pos.pos then return nil end
        -- Prefer an empty space on the public side of the bearer's hand.
        local objects = getObjects()
        for _,offset in ipairs({6, -6, 10, -10, 2, -2}) do
            local x = pos.pos.x + pos.vForward.x * 13 + pos.vRight.x * offset
            local z = pos.pos.z + pos.vForward.z * 13 + pos.vRight.z * offset
            local clear = true
            for _,o in ipairs(objects) do
                if o.tag=='Card' or o.tag=='Deck' then
                    local at = o.getPosition()
                    if math.abs(at.x-x) < 3.8 and math.abs(at.z-z) < 3.8 then clear=false break end
                end
            end
            if clear then return {position={x,2.6,z}, rotation={0,pos.rot.y+180,180},smooth=false} end
        end
    end

    -- Local Hotseat players share one Steam ID. Only in that case do we also
    -- bind a receipt to the seat. Online players can still change seats.
    local function receiptSeat(user, color)
        for _,other in ipairs(players) do
            if other ~= color then
                local otherUser = seat(other)
                if otherUser and otherUser.steam_id == user.steam_id then return color end
            end
        end
    end

    local function actingColor(color)
        if color == 'Grey' then return getGreyColor(Player[color].steam_id) end
        return color
    end

    -- A declared card can lie face down before somebody else flips it or
    -- helps with Page 2. Keep the originating seat through that handoff.
    function onObjectLeaveZone(zone,o)
        if started and (zone.type=='Hand' or zone.tag=='Hand') and isBallotCard(o) then createVoteWait() end
        local state=game
        if not state then return end
        if not started or o.tag~='Card' or o.getGMNotes()~='Ability' then return end
        local owner
        if zone.type=='Hand' or zone.tag=='Hand' then
            owner=zone.getValue()
        else
            for color,guid in pairs(greyPlayerHandGuids or {}) do
                if guid==zone.getGUID() then owner=color break end
            end
        end
        if owner and inTable(players,owner) then
            local guid=o.getGUID()
            state.playedBy[guid]=state.free[guid] or owner
        end
    end

    function onPlayerAction(player,action,targets)
        if game and started and action==Player.Action.FlipOver then
            local color=actingColor(player.color)
            if not seat(color) then return end
            for _,o in ipairs(targets) do
                if o.tag=='Card' and o.is_face_down and o.getGMNotes()=='Ability' and not privateZone(o) then
                    local guid=o.getGUID()
                    game.playedBy[guid]=game.free[guid] or game.playedBy[guid] or color
                end
            end
        end
    end

    function onObjectEnterContainer(_,o)
        -- The last discard can merge straight into a deck, losing its script.
        if started and isPolicyCard(o) then createPolicyCardWait() end
        if game and o.tag=='Card' then
            local guid=o.getGUID()
            game.playedBy[guid],game.free[guid]=nil,nil
            blackmail.stored(guid)
        end
    end

    function shxMyPactmakerDraws(color)
        color = actingColor(color)
        local user = seat(color)
        if not user or not game then return end
        local ownerSeat = receiptSeat(user,color)
        if ownerSeat and Turns.turn_color ~= color then return end
        local messages = {}
        for _,entry in ipairs(game.receipts) do
            if user.steam_id == entry.id and ownerSeat == entry.seat then
                table.insert(messages, entry.text)
            end
        end
        if #messages == 0 then return warn(color,'No draws.') end
        if ownerSeat then
            -- All Hotseat players can read the same chat history.
            local text = (table.concat(messages,'\n\n'):gsub('%[%x%x%x%x%x%x%]',''):gsub('%[%-%]',''))
            user.showInfoDialog(text)
        else
            for _,message in ipairs(messages) do user.print(message) end
        end
    end

    -- Hotseat may keep its HUD bound to the original host seat or Grey.
    -- Only address that shared client while the intended player has control.
    local function privateViewers(user,color)
        if not receiptSeat(user,color) then return color end
        if Turns.turn_color~=color then return nil end
        local localColors = {}
        for _,other in ipairs(players) do
            local occupant = seat(other)
            if occupant and occupant.steam_id==user.steam_id then
                table.insert(localColors,other)
            end
        end
        if user.host then table.insert(localColors,'Host') end
        return table.concat(localColors,'|')
    end

    -- A reading lasts only for this reveal. Never put the faces or a deck
    -- signature in savedAbilityPlays, chat, or the public action log.
    local reading
    local function hideOracle()
        if not reading or not reading.shown then return end
        reading.shown = false
        UI.setAttribute('shxOracle','active','false')
        UI.setAttribute('shxOracle','visibility',' ')
        UI.setValue('shxOracleOwner','')
        for _,index in ipairs({1,4}) do
            UI.setAttribute('shxOracle'..index,'uvRect','0.75 0 0.25 0.5')
            UI.setValue('shxOracleName'..index,'')
        end
    end

    local function clearOracle()
        hideOracle()
        reading = nil
    end

    local function checkOracle()
        local r = reading
        if not r then return end
        local user = seat(r.actor)
        if not started or not user or user.steam_id~=r.id or receiptSeat(user,r.actor)~=r.shared then
            return clearOracle()
        end
        local deck,key,tiles = policies()
        if not deck or key~=r.revision then
            clearOracle()
            return warn(r.actor,'Deck changed. No swap.')
        end
        return user,deck,tiles
    end

    local function resolveOracle(r,swap)
        if not r or r~=reading then return end
        local user,deck,tiles = checkOracle()
        if not user or not privateViewers(user,r.actor) then return end
        clearOracle()
        if swap and not exchange(deck,tiles) then warn(r.actor,'Check the policy deck.') end
    end

    function shxOracleChoose(player,_,id)
        local r = reading
        if not r then return end
        if not r.shown or player.steam_id~=r.id then return end
        if not r.shared and player.color~=r.actor then return end
        if id=='shxOracleSwap' or id=='shxOracleKeep' then
            resolveOracle(r,id=='shxOracleSwap')
        end
    end

    local function showOracle()
        local r = reading
        if not r then return end
        local user,_,tiles = checkOracle()
        if not user then return end
        local viewers = privateViewers(user,r.actor)
        if not viewers then return hideOracle() end
        -- Extra spectator seats share Grey, which is never a private XML
        -- target. Retain a player-addressed picker for those and older saves.
        if greyPlayer(r.actor) or not UI.getAttribute or not UI.getAttribute('shxOracle','id') then
            r.picker = true
            local prompt = 'Oracle  •  1: '..tiles[1].description..'    4: '..tiles[4].description
            return ask(r.actor,prompt,{'Keep order','Swap first and fourth'},function(choice)
                resolveOracle(r,choice=='Swap first and fourth')
            end)
        end
        UI.setAttribute('shxOracle','visibility',viewers)
        UI.setValue('shxOracleOwner','Private to '..r.actor)
        for _,index in ipairs({1,4}) do
            local name = tiles[index].description
            -- First row of the board's 4x2 sheet, from the lower-left UV origin.
            local x = name==LIBERALPOLICY_STRING and '0' or name==FASCISTPOLICY_STRING and '0.25' or '0.75'
            UI.setAttribute('shxOracle'..index,'uvRect',x..' 0.5 0.25 0.5')
            UI.setValue('shxOracleName'..index,name)
        end
        r.shown = true
        UI.setAttribute('shxOracle','active','true')
    end

    local function oracle(actor,helper)
        if reading and not reading.picker and checkOracle() and reading.actor~=actor then
            return warn(helper,'Finish the current Oracle choice first.')
        end
        local deck,revision = policies()
        if not deck then return warn(helper,revision) end
        local user = seat(actor)
        if not user then return end
        clearOracle()
        reading = {actor=actor,id=user.steam_id,shared=receiptSeat(user,actor),revision=revision}
        announce(actor .. ' played Oracle.')
        showOracle()
    end

    local function pactmaker(p)
        local actor, other = seat(p.actor), seat(p.target)
        if not actor or not other or p.actor == p.target then return warn(p.helper,'Choose another connected player.') end
        local deck, pool = available()
        if type(pool) ~= 'table' then return warn(p.helper,pool) end
        if not deck then return warn(p.helper,'Check the effects deck.') end
        local toOther, toActor = destination(p.target), destination(p.actor)
        if not toOther then return warn(p.helper,'Clear space in front of the target.') end
        if not toActor then return warn(p.helper,'Clear space in front of your seat.') end

        -- Pick two without replacement. Draw directly to the opposite seats,
        -- face down, and only send private receipts after both cards arrive.
        local one = table.remove(pool,math.random(#pool))
        local two = pool[math.random(#pool)]
        local size = deck.getQuantity()
        toOther.index = one.index
        local a = deck.takeObject(toOther)
        if not a then return warn(p.helper,'Check the effects deck and retry.') end
        local b = nil
        if size == 2 then
            b = deck.remainder
            if b then b.setRotation(toActor.rotation) b.setPosition(toActor.position) end
        else
            for _,item in ipairs(deck.getObjects()) do
                if item.name == two.name then
                    toActor.index = item.index
                    b = deck.takeObject(toActor)
                    break
                end
            end
        end
        if not b or a.getName() ~= one.name or b.getName() ~= two.name then
            if size > 3 and not deck.isDestroyed() then
                if b then deck.putObject(b,toActor.index) end
                deck.putObject(a,one.index)
                return warn(p.helper,'The effects deck changed. Recheck it and retry.')
            end
            return warn(p.helper,'Check the last two effects.')
        end
        local function receipt(user,owner,bearer,item)
            local message = artifactName(item.name) .. ' on ' .. bearer
            local shared = receiptSeat(user,owner)
            table.insert(game.receipts,{id=user.steam_id,seat=shared,text=message})
            if not shared then user.print(message)
            elseif Turns.turn_color == owner then user.showInfoDialog(message) end
        end
        receipt(actor,p.actor,p.target,one)
        receipt(other,p.target,p.actor,two)
        announce(p.actor .. ' played Pactmaker on ' .. p.target .. '.')
    end

    -- Private choices use seat identities, never a shared response panel.
    -- Saved records contain plain data. Callbacks are valid only for the
    -- current player, request, and step, and can be reopened with Reply.
    local function hand(color)
        if greyPlayer(color) then
            local zone = getObjectFromGUID(greyPlayerHandGuids[color])
            return zone and zone.getObjects() or {}
        end
        local player = seat(color)
        return player and player.getHandObjects() or {}
    end

    local function plainTitle(text)
        return (text:gsub('%[%x%x%x%x%x%x%]',''):gsub('%[%-%]',''))
    end

    local function unused(color)
        local result,seen = {},{}
        local function include(o)
            if o.tag == 'Card' and o.getGMNotes() == 'Ability' and not o.held_by_color then
                local guid = o.getGUID()
                if seen[guid] then return end
                seen[guid] = true
                result[#result+1] = {guid=guid,name=plainTitle(o.getName())}
            end
        end
        for _,o in ipairs(hand(color)) do include(o) end
        -- A free ability stays concealed in front of its owner until used.
        for guid,owner in pairs(game.free) do
            if owner == color then
                local o = getObjectFromGUID(guid)
                if o and o.is_face_down and not o.held_by_color and not privateZone(o) then include(o) end
            end
        end
        return result
    end

    local function rememberFree(color,card)
        local state=game
        if not state then return end
        local user = seat(color)
        if not user then return end
        local shared = receiptSeat(user,color)
        local text = 'Free  •  ' .. plainTitle(card.getName())
        local guid=card.getGUID()
        state.free[guid],state.playedBy[guid] = color,color
        table.insert(state.receipts,{id=user.steam_id,seat=shared,text=text})
        if not shared then user.print(text) end
    end

    local function transfer(from,to,selected)
        local dest = destination(to)
        if not dest then return false end
        for _,item in ipairs(unused(from)) do
            if item.guid == selected.guid and item.name == selected.name then
                local card = getObjectFromGUID(item.guid)
                if not card or card.getLock() then return false end
                card.hide_when_face_down = true
                card.setRotation(dest.rotation)
                card.setPosition(dest.position)
                rememberFree(to,card)
                return true
            end
        end
        return false
    end

    local function ballotPair(color)
        local ja,nein = jaCardGuids[color],neinCardGuids[color]
        if not ja or not nein then return nil end
        local cards = {}
        for _,o in ipairs(hand(color)) do
            if not o.held_by_color then cards[o.getGUID()] = o end
        end
        if cards[ja] and cards[nein] then return {Ja=cards[ja],Nein=cards[nein]} end
        return false
    end

    local function voter(color)
        return (playerStatus[color] or 1) <= 3 and (not options.scriptedVoting or ballotPair(color) ~= false)
    end

    local function findRequest(color)
        for _,p in ipairs(game.pending) do
            if p.ids[color] then return p end
        end
    end

    local function currentRequest(p)
        if findRequest(p.actor) ~= p then return false end
        for color,id in pairs(p.ids) do
            local user = seat(color)
            if not user or user.steam_id ~= id then return false end
        end
        return true
    end

    -- Scriptless copies leave both real ballots in each player's hand. In
    -- particular, a Conspirator vote must never complete a government ballot.
    local pairMarker = 'Conspirator ballot'
    local function placePairVote(p,color,answer)
        local guid = (answer=='Yes' and jaCardGuids or neinCardGuids)[color]
        local source = guid and getObjectFromGUID(guid)
        local dest = source and destination(color)
        if not dest then return end -- the private choice still works on a crowded table
        local data = JSON.decode(source.getJSON())
        data.GUID,data.States,data.LuaScript,data.LuaScriptState,data.XmlUI = nil,nil,'','',''
        data.Nickname,data.Description,data.GMNotes = 'Conspirator','',pairMarker
        data.Locked,data.Tooltip,data.HideWhenFaceDown,data.Hands = true,false,true,false
        local card = spawnObjectJSON({json=JSON.encode(data),position=dest.position,
            rotation=dest.rotation,sound=false})
        if card then
            card.interactable=false
            p.ballots=p.ballots or {}
            p.ballots[color]=card.getGUID()
        end
    end

    local function clearPairVotes(ballots)
        for _,guid in pairs(ballots or {}) do
            local o=getObjectFromGUID(guid)
            if o and o.getGMNotes()==pairMarker then o.destruct() end
        end
    end

    local function revealPairVotes(p)
        local ballots=p.ballots
        if not ballots then return end
        p.ballots=nil
        for _,guid in pairs(ballots) do
            local o=getObjectFromGUID(guid)
            if o and o.getGMNotes()==pairMarker then o.setRotation({0,o.getRotation().y,0}) end
        end
        -- Presentation only. Both votes are already public and rewards can
        -- be chosen immediately, with no time limit.
        Wait.time(function() clearPairVotes(ballots) end,4)
    end

    local function finishRequest(p)
        for i,entry in ipairs(game.pending) do
            if entry == p then
                if p.ballots then clearPairVotes(p.ballots) end
                table.remove(game.pending,i)
                return
            end
        end
    end

    local offerChoice, beginStash, showStash
    local noticeSeat = nil

    -- Hotseat has a shared chat log. The current seat gets a private, passive
    -- line on screen, cleared on handoff. Online the recipient gets a whisper.
    local function clearDemand(color)
        if noticeSeat and (not color or noticeSeat==color) then
            UI.setAttribute('shxDemand','active','false')
            UI.setValue('shxDemand','')
            noticeSeat = nil
        end
    end

    local function showDemand(p,summary)
        local color,user = p.other,seat(p.other)
        if not user then return end
        local text = 'Blackmailer  •  ' .. (summary or (p.actor .. ' demands ' .. p.demand))
        if receiptSeat(user,color) then
            local viewers = privateViewers(user,color)
            if not viewers then return end
            noticeSeat = color
            UI.setAttribute('shxDemand','visibility',viewers)
            UI.setValue('shxDemand',text)
            UI.setAttribute('shxDemand','active','true')
        else
            user.broadcast(text,gold)
        end
    end

    function onPlayerTurn(player)
        if noticeSeat and player.color~=noticeSeat then clearDemand() end
        if reading and reading.shared and player.color~=reading.actor then hideOracle() end
    end

    function shxCheckOracleSeat()
        if reading then checkOracle() end
    end

    function onPlayerDisconnect(player)
        if reading and player.steam_id==reading.id then clearOracle() end
    end

    function shxBlackmailDue()
        return game ~= nil and game.ballot ~= nil
    end

    local function firstPayment()
        for _,p in ipairs(game.pending) do
            if p.kind=='Blackmailer' and p.stage=='pay' then return p end
        end
    end

    -- A second copy can target a different pair. Settle them in play order
    -- and publish this ballot only once, after the last handoff.
    local function continueBallot()
        local ballot = game.ballot
        if not ballot then return end
        local p = firstPayment()
        if not p then
            game.ballot = nil
            publishBallot(ballot)
            return
        end
        voteNotes = 'Blackmailer  •  ' .. p.other .. ' owes ' .. p.actor .. ' an ability.'
        setNotes(voteNotes .. '\n\n' .. mainNotes)
        announce(voteNotes)
        offerChoice(p,p.other)
    end

    local function opposite(demand,vote)
        return (demand=='Upvote' and vote==-1) or (demand=='Downvote' and vote==1)
    end

    function shxEndElection(ballot)
        if not game or game.ballot then return shxBlackmailDue() end
        clearDemand()
        if ballot and ballot.votes then blackmail.revealed(ballot) end
        game.deaths = {}
        game.election = game.election + 1
        for i=#game.pending,1,-1 do
            local p = game.pending[i]
            if p.kind=='Blackmailer' and p.stage=='waiting' and ballot and ballot.votes
                and opposite(p.demand,ballot.votes[p.other]) and currentRequest(p) and #unused(p.other)>0 then
                p.demand,p.stage = nil,'pay'
            elseif p.kind=='Blackmailer' or p.kind=='Smuggler' then
                table.remove(game.pending,i)
            end
        end
        if not firstPayment() then return false end
        game.ballot = ballot
        continueBallot()
        return true
    end

    local function canRead(color)
        local user = seat(color)
        return user and (not receiptSeat(user,color) or Turns.turn_color == color)
    end

    local function newRequest(kind,actor,other)
        local p = {kind=kind,actor=actor,other=other,ids={[actor]=seat(actor).steam_id}}
        if other then p.ids[other] = seat(other).steam_id end
        for color in pairs(p.ids) do
            local old = findRequest(color)
            if old then
                if currentRequest(old) then return nil end
                finishRequest(old)
            end
        end
        table.insert(game.pending,p)
        return p
    end

    local function chooseItem(color,title,items,onPick)
        local names,byName = {},{}
        for i,item in ipairs(items) do
            local key = tostring(i) .. '  •  ' .. item.name
            names[i],byName[key] = key,item
        end
        ask(color,title,names,function(label) onPick(byName[label]) end)
    end

    -- Sample by GUID without exposing cards on the table. Only the selected
    -- card leaves the deck. Unchosen cards stay in place. Reserve the other
    -- player's choices so two simultaneous picks can never claim one card.
    local function abilityDeck()
        local deck = getDeckFromZoneByGUID(ABILITIESPILE_ZONE_GUID)
        if not deck or deck.held_by_color or not deck.is_face_down then return nil end
        return deck
    end

    local function sampleAbilities(p,color,n)
        local deck = abilityDeck()
        if not deck then return nil end
        local reserved,byId,pool = {},{},{}
        for _,job in ipairs(game.pending) do
            for who,prize in pairs(job.prizes or {}) do
                if job ~= p or who ~= color then
                    for _,item in ipairs(prize.items or {}) do reserved[item.guid] = true end
                end
            end
        end
        for _,item in ipairs(deck.getObjects()) do
            if item.gm_notes == 'Ability' and not reserved[item.guid] then
                byId[item.guid] = true
                pool[#pool+1] = {guid=item.guid,name=plainTitle(item.name)}
            end
        end
        local prize = p.prizes[color]
        if prize.items and #prize.items==n then
            local complete = true
            for _,item in ipairs(prize.items) do if not byId[item.guid] then complete=false end end
            if complete then return prize.items end
        end
        prize.items = nil
        if #pool < n then return nil end
        local choices = {}
        for i=1,n do choices[i] = table.remove(pool,math.random(#pool)) end
        prize.items = choices
        return choices
    end

    local function takeFree(color,item)
        local deck,dest = abilityDeck(),destination(color)
        if not deck or not dest then return false end
        for _,row in ipairs(deck.getObjects()) do
            if row.guid == item.guid and row.gm_notes == 'Ability' and plainTitle(row.name) == item.name then
                dest.index = row.index
                local card = deck.takeObject(dest)
                if not card then return false end
                rememberFree(color,card)
                return true
            end
        end
        return false
    end

    -- Public wagers are independent of private choices. A bet belongs to
    -- one ticket. Only the two winning options are ever sent to the bettor.
    local function sameSeat(color,id)
        local user = seat(color)
        return user and user.steam_id == id
    end

    -- Blackmailed is independent of the one-ballot payment queue. No hand is
    -- read, held or moved by this effect. A copy may have its own three rounds.
    do
        local panelID = 'a0af10'
        local requested,attached = {},{}
        local effects,history={},{}
        function blackmail.reset(state)
            effects,history=state.blackmails,state.blackmailLog
            requested,attached={},{}
        end

        function blackmail.threeRounds()
            local panel=getObjectFromGUID(panelID)
            if panel then return panel.call('galleryVersion',{id='blackmailer'})=='blackmailer' end
            -- Fixed decks and pre-album saves have their rule on the reference.
            local ref=getObjectFromGUID(refs.Blackmailer)
            return ref and ref.getDescription and plainTitle(ref.getDescription()):find('Blackmailed',1,true)
        end

        local function authorized(user)
            return user and (user.host or user.admin)
        end

        local function matches(p)
            return sameSeat(p.actor,p.actorID) and sameSeat(p.other,p.otherID)
        end

        local function active(p)
            for _,effect in ipairs(effects) do if effect==p then return true end end
            return false
        end

        local function privateNotice(color)
            if not canRead(color) then return end
            local lines,first={},nil
            for _,p in ipairs(effects) do
                if p.other==color and p.demand and matches(p) then
                    first=first or p
                    table.insert(lines,p.actor..' demands '..p.demand)
                end
            end
            if first then showDemand(first,table.concat(lines,'   /   ')) return true end
        end

        local function offer(p,manual)
            local color=p.actor
            if p.voted or p.demand or not matches(p) or not canRead(color) then return end
            if not manual and (dialogs[color] or requested[p] or findRequest(color)) then return end
            local round=p.round
            ask(color,'Blackmailer  •  '..p.other..'  •  '..round..' / 3',{'Upvote','Downvote'},function(demand)
                if not active(p) or p.round~=round or p.demand or p.voted
                    or not matches(p) or not canRead(color) then return end
                p.demand=demand
                privateNotice(p.other)
                -- Mimic can give one caster more than one active target.
                -- Ask one at a time, including on a shared Hotseat screen.
                for _,other in ipairs(effects) do
                    if other.actor==color and offer(other) then break end
                end
            end)
            requested[p]=dialogs[color]
            return true
        end

        local function dismiss(p)
            if requested[p] and dialogs[p.actor]==requested[p] then dialogs[p.actor]=nil end
            requested[p]=nil
        end

        function blackmail.reply(color)
            for _,p in ipairs(effects) do
                if p.actor==color and offer(p,true) then return true end
            end
            return privateNotice(color)
        end

        local function markerButton(p,o)
            local label=p.round..' / 3'
            if attached[p]==label then return end
            local button={label=label,click_function='shxBlackmailedClick',function_owner=Global,
                position={0,0.71,1.34},scale={0.54,0.54,0.54},width=610,height=166,font_size=128,
                font_color=gold,color={0.11,0.05,0.16,1},
                tooltip=p.actor..' → '..p.other..'   •   Repeat demand / Right-click to end Blackmail'}
            for _,b in ipairs(o.getButtons() or {}) do
                if b.click_function=='shxBlackmailedClick' then button.index=b.index break end
            end
            if button.index then o.editButton(button) else o.createButton(button) end
            attached[p]=label
        end

        local function placeMarker(p)
            local dest=destination(p.other)
            if not dest then return end
            local rot={0,dest.rotation[2],0}
            local deck=getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
            local marker=nil
            if deck then
                for _,row in ipairs(deck.getObjects()) do
                    if plainTitle(row.name)=='Blackmailed' then
                        marker=deck.takeObject({index=row.index,position=dest.position,rotation=rot,smooth=false})
                        break
                    end
                end
            end
            -- Mimic and the tool still work when the physical copy is already out.
            if not marker then
                local panel=getObjectFromGUID(panelID)
                local original=getObjectFromGUID('a0af64')
                local raw=panel and panel.call('galleryPiece',{id='blackmailed'})
                if not raw and original then raw=original.getJSON() end
                if not raw then return end
                local data=JSON.decode(raw)
                if plainTitle(data.Nickname)~='Blackmailed' then return end
                data.GUID,data.Locked,data.GMNotes=nil,false,'Blackmailed copy'
                marker=spawnObjectJSON({json=JSON.encode(data),position=dest.position,rotation=rot,sound=false})
                p.copy=true
            end
            if marker then p.marker=marker.getGUID() end
        end

        local function remove(p,stored)
            for i,entry in ipairs(effects) do
                if entry==p then
                    table.remove(effects,i)
                    dismiss(p)
                    attached[p]=nil
                    clearDemand(p.other)
                    local marker=nil
                    if not stored and p.marker then marker=getObjectFromGUID(p.marker) end
                    if marker and plainTitle(marker.getName())=='Blackmailed' then
                        for _,b in ipairs(marker.getButtons() or {}) do
                            if b.click_function=='shxBlackmailedClick' then marker.removeButton(b.index) end
                        end
                        local deck=getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
                        if p.copy then marker.destruct()
                        elseif deck and not marker.held_by_color then deck.putObject(marker,deck.getQuantity()) end
                    end
                    return true
                end
            end
        end

        function blackmail.stored(guid)
            for _,p in ipairs(effects) do
                if p.marker==guid then return remove(p,true) end
            end
        end

        local function mayEnd(user,p)
            return authorized(user) or user and actingColor(user.color)==p.actor and user.steam_id==p.actorID
        end

        local function finish(user,p)
            if mayEnd(user,p) and remove(p) then
                announce(user.color..' ended Blackmail on '..p.other..'.')
            end
        end

        function shxBlackmailedClick(card,color,alt)
            if not game then return end
            local user=Player[color]
            for _,p in ipairs(effects) do
                if p.marker==card.getGUID() then
                    if alt then return finish(user,p) end
                    local who=actingColor(color)
                    if who==p.other then return privateNotice(who) end
                    if who==p.actor and canRead(who) and matches(p) then
                        if p.demand then privateNotice(p.other) else offer(p,true) end
                    end
                    return
                end
            end
        end

        function blackmail.endMenu(color)
            local user=Player[color]
            if not user or not game then return end
            local items,labels={},{}
            for _,p in ipairs(effects) do
                if mayEnd(user,p) then
                    table.insert(items,p)
                    table.insert(labels,p.actor..' → '..p.other..'   •   '..p.round..' / 3')
                end
            end
            if #items==0 then return user.broadcast('No Blackmail you can end.',gold) end
            local id=user.steam_id
            user.showOptionsDialog('End Blackmail',labels,1,function(_,i)
                local now=Player[color]
                if now and now.steam_id==id and items[i] then finish(now,items[i]) end
            end)
        end

        function blackmail.begin(actor,helper)
            local state=game
            if not state then return end
            local id=seat(actor).steam_id
            local targets,ids={},{}
            for _,color in ipairs(seats(actor)) do
                if (playerStatus[color] or 1)<5 then
                    table.insert(targets,color)
                    ids[color]=seat(color).steam_id
                end
            end
            if #targets==0 then return warn(helper,'No other active player.') end
            ask(helper,'Blackmailer  •  '..actor..'  →',targets,function(other)
                local current=game
                if not current then return end
                if current~=state or not sameSeat(actor,id) or not sameSeat(other,ids[other])
                    or (playerStatus[other] or 1)>=5 or not blackmail.threeRounds() then return end
                for _,p in ipairs(effects) do
                    if p.actor==actor and p.other==other then
                        if not matches(p) then return warn(helper,'End the previous Blackmail first.') end
                        if p.demand then privateNotice(other) else offer(p,true) end
                        return
                    end
                end
                current.blackmailSeq=current.blackmailSeq+1
                local p={id=current.blackmailSeq,actor=actor,other=other,round=1,actorID=id,otherID=ids[other]}
                placeMarker(p)
                table.insert(effects,p)
                announce(actor..' played Blackmailer on '..other..'.')
                if not p.marker then warn(helper,'Place Blackmailed by hand. Right-click Blackmailer to end it.') end
                offer(p)
            end)
        end

        -- Save only the instruction and the matching completed ballot for a
        -- dispute. The moderator's picker never lists unresolved demands.
        local function record(p,ballot)
            table.insert(history,{actor=p.actor,other=p.other,demand=p.demand,round=p.round,
                pres=ballot and ballot.pres,chan=ballot and ballot.chan,revote=ballot and ballot.revote,
                vote=ballot and ballot.votes[p.other]})
        end

        function blackmail.revealed(ballot)
            local state=game
            if not state then return end
            for _,p in ipairs(effects) do
                if p.demand and matches(p) then record(p,ballot) end
                p.voted=true
                dismiss(p)
            end
            for _,p in ipairs(state.pending) do
                if p.kind=='Blackmailer' and p.stage=='waiting' and currentRequest(p) then record(p,ballot) end
            end
            state.blackmailPres=#effects>0 and ballot.pres or nil
        end

        function blackmail.revealMenu(color)
            local user=Player[color]
            if not user or not game then return end
            if not authorized(user) then return user.broadcast('Host or promoted players only.',gold) end
            local labels,results={},{}
            for i=#history,1,-1 do
                local row=history[i]
                local label='#'..i..'  '..row.actor..' → '..row.other
                if row.round then label=label..'  •  '..row.round..'/3' end
                if row.pres and row.chan then label=label..'  •  '..row.pres..' / '..row.chan end
                if row.revote then label=label..' (Runoff)' end
                table.insert(labels,label)
                table.insert(results,row)
            end
            if #labels==0 then return user.broadcast('No completed Blackmail votes.',gold) end
            local state,id=game,user.steam_id
            user.showOptionsDialog('Reveal Blackmails  •  Show one vote to the table',labels,1,function(_,i)
                local now,row=Player[color],results[i]
                if game~=state or not row or not authorized(now) or now.steam_id~=id then return end
                local vote=({[1]='Upvote',[-1]='Downvote',[0]='No vote'})[row.vote] or 'Not recorded'
                announce('Blackmailer '..labels[i]..'  •  Demand: '..row.demand..'  •  Vote: '..vote)
            end)
        end

        function shxAdvanceBlackmails()
            if not game or topdeck then return end -- a failed election and its topdeck are one round
            game.blackmailPres=nil
            clearDemand()
            for i=#effects,1,-1 do
                local p=effects[i]
                dismiss(p)
                if p.demand and not p.voted and not options.scriptedVoting then record(p) end
                if p.round>=3 then
                    remove(p)
                else
                    p.round,p.demand,p.voted=p.round+1,nil,nil
                end
            end
            for _,p in ipairs(effects) do offer(p) end
        end

        -- A late Runoff can undo the automatic placard advance. The replacement
        -- ballot belongs to the original round, including the final one.
        function shxBlackmailSnapshot()
            if game and #effects>0 then return JSON.decode(JSON.encode(effects)) end
        end

        function shxRestoreBlackmails(snapshot)
            if not game or not snapshot then return end
            for _,old in ipairs(snapshot) do
                local found=nil
                for _,p in ipairs(effects) do
                    if old.id==p.id then
                        dismiss(p)
                        p.round,p.demand,p.voted=old.round,old.demand,old.voted
                        found=p
                        break
                    end
                end
                if not found and old.round==3 then
                    old.marker,old.copy=nil,nil
                    placeMarker(old)
                    table.insert(effects,old)
                    found=old
                end
                if found then privateNotice(found.other) end
            end
        end

        function blackmail.maintain()
            for i=#effects,1,-1 do
                local p=effects[i]
                local o=p.marker and getObjectFromGUID(p.marker)
                if p.marker and not o then
                    remove(p,true)
                else
                    if o then markerButton(p,o) end
                    if not matches(p) then
                        dismiss(p)
                        clearDemand(p.other)
                    elseif not receiptSeat(seat(p.actor),p.actor) then
                        offer(p)
                    end
                end
            end
        end

        function blackmail.handoff(turn)
            if not turn or not seat(turn) or not receiptSeat(seat(turn),turn) then return end
            local state=game
            Wait.time(function()
                if game==state and Turns.turn_color==turn then
                    privateNotice(turn)
                    for _,p in ipairs(effects) do
                        if p.actor==turn then offer(p) end
                    end
                end
            end,0.7)
        end
    end

    local function publicAbility(o)
        return o and o.tag=='Card' and o.getGMNotes()=='Ability' and faceUp(o,true)
    end

    local function wagerCard(guid)
        local o = guid and getObjectFromGUID(guid)
        if publicAbility(o) and plainTitle(o.getName())=='Wager' then return o end
    end

    local function publicWager()
        local found
        for _,o in ipairs(getObjects()) do
            if publicAbility(o) and plainTitle(o.getName())=='Wager' then
                if found then return nil end -- multiple copies, leave the handoff to the table
                found=o
            end
        end
        return found
    end

    local function policyOnTrack(lists)
        return #lists.liberalPlayedList+#lists.liberalNotUsedList>lastLiberalPlayed
            or #lists.fascistPlayedList+#lists.fascistNotUsedList>lastFascistPlayed
    end

    -- Voting and drawing do not settle a bet. Also check the physical tracks
    -- and discards while the scripted policy check is still waiting to run.
    local function wagerOpen(pres,chan,round)
        if not started or not pres or not chan or topdeck or shxBlackmailDue()
            or (disableVote and not votePassed) or runoffPending() then return false end
        local zone = getObjectFromGUID(topdeck_zone_guid)
        if zone and inTable(zone.getObjects(),getObjectFromGUID(ELECTION_TRACKER_GUID)) then return false end
        if round.closed and round.pres==pres and round.chan==chan then return false end
        local lists = getPolicyCardStatus(false)
        return not policyOnTrack(lists) and not (round.discards and #lists.discardList>=round.discards+3)
    end

    local function startWager(actor,helper,card)
        local state = game
        if not state then return end
        local pres,chan = getPres(),getChan()
        local round = state.wagerRound
        if not wagerOpen(pres,chan,round) then return warn(helper,'No open government to bet on.') end
        if actor==pres or actor==chan then return warn(helper,'You are in this government.') end
        local id = seat(actor).steam_id
        card=card or publicWager()
        local guid = card and card.getGUID()
        ask(helper,'Wager  •  '..actor,{'Liberal','Fascist'},function(side)
            if game~=state or not sameSeat(actor,id) or state.wagerRound~=round or not wagerOpen(pres,chan,round)
                or pres~=getPres() or chan~=getChan() or guid and not wagerCard(guid) then
                return warn(helper,'Check the government and Wager.')
            end
            for _,bet in ipairs(state.wagers) do
                if bet.actor==actor then return warn(helper,'Already wagered.') end
                if bet.card==guid then guid=nil end -- a copied play has no claim on the original
            end
            table.insert(state.wagers,{actor=actor,id=id,side=side,pres=pres,chan=chan,card=guid,
                voted=votePassed or round.discards~=nil})
            announce(actor..' wagered '..side..'.')
        end)
    end

    local function refund(bet)
        local card = wagerCard(bet.card)
        local dest = card and sameSeat(bet.actor,bet.id) and destination(bet.actor)
        if dest and not card.getLock() then
            card.hide_when_face_down = true
            card.setRotation(dest.rotation)
            card.setPosition(dest.position)
            rememberFree(bet.actor,card)
        end
        -- Page 2 may represent Mimic or a card that was already put away.
        -- Never move another player's physical card in that case.
        announce(bet.actor..' takes Wager back as a free ability.')
    end

    function shxNoPolicy(newTicket)
        if not game then return end
        game.wagerRound = newTicket==true and {} or {closed=true,pres=getPres(),chan=getChan()}
        local bets = game.wagers
        game.wagers = {}
        for _,bet in ipairs(bets) do refund(bet) end
    end

    function shxPresidentMoved(color)
        local state=game
        if not state then return end
        if not color then return end
        if #state.blackmails>0 and state.blackmailPres and state.blackmailPres~=color then
            return shxNextGovernment()
        end
        for _,pres in pairs(state.nextUnpopular) do
            if pres~=color then return shxNextGovernment() end
        end
        for _,bet in ipairs(state.wagers) do
            if bet.voted and bet.pres~=color then return shxNoPolicy(true) end
        end
        if state.wagerRound.pres and state.wagerRound.pres~=color then state.wagerRound={} end
    end

    local function sameTicket(bet,pres,chan)
        -- The placards are stacked while the President is still nominating.
        return pres==bet.pres and (bet.chan==pres or chan==bet.chan)
            and bet.actor~=pres and bet.actor~=chan
    end

    function shxWagerBallot(ballot)
        if not game then return end
        local round=game.wagerRound
        if round.closed or round.pres then
            game.wagerRound={pres=ballot.pres,chan=ballot.chan}
        else
            round.pres,round.chan=ballot.pres,ballot.chan
        end
        for i=#game.wagers,1,-1 do
            local bet = game.wagers[i]
            if bet.voted or not sameTicket(bet,ballot.pres,ballot.chan) then
                refund(table.remove(game.wagers,i))
            else
                bet.chan,bet.voted = ballot.chan,true
            end
        end
    end

    function shxWagerDraw()
        if not game then return end
        local n = #getPolicyCardStatus(false).discardList
        -- Preserve this baseline even when the first bet comes after Draw 3.
        local round=game.wagerRound
        local pres,chan=getPres(),getChan()
        if round.pres and (round.pres~=pres or round.chan~=chan) then
            round={}
            game.wagerRound=round
        end
        round.pres,round.chan,round.discards=pres,chan,n
        for i=#game.wagers,1,-1 do
            local bet = game.wagers[i]
            if not sameTicket(bet,getPres(),getChan()) then
                refund(table.remove(game.wagers,i))
            else
                bet.voted,bet.chan = true,chan
            end
        end
    end

    function shxCheckDiscard(lists)
        if not game then return end
        local start = game.wagerRound.discards
        if start and #lists.discardList>=start+3 and not policyOnTrack(lists) then
            return shxNoPolicy() -- Naysayer or a veto, before a possible reshuffle
        end
    end

    -- Denouncer keeps its original, whether in the deck or already in play.
    -- Only the temporary Wager copy is removed at expiry.
    local function unpopularCopy(color)
        local dest = destination(color)
        if not dest then return end
        local core = getObjectFromGUID('e5ff79')
        local data
        if core and core.tag=='Card' and plainTitle(core.getName())=='Unpopular' then
            data = JSON.decode(core.getJSON())
        else
            local deck = getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
            if not deck then return end
            for _,row in ipairs(JSON.decode(deck.getJSON()).ContainedObjects or {}) do
                if row.CardID==133506 and plainTitle(row.Nickname)=='Unpopular' then data=row break end
            end
        end
        if not data then return end
        data.GUID,data.Locked,data.GMNotes = nil,false,'Wager penalty'
        data.LuaScript,data.LuaScriptState,data.XmlUI = '','',''
        local obj = spawnObjectJSON({json=JSON.encode(data),position=dest.position,
            rotation={0,dest.rotation[2],0},sound=false})
        return obj and obj.getGUID()
    end

    function shxUnpopular(color)
        return game and game.unpopular[color]~=nil
    end

    local function expirePenalties()
        for color,item in pairs(game.unpopular) do
            if item.expiring then
                local marker = item.guid and getObjectFromGUID(item.guid)
                if marker and marker.getGMNotes()=='Wager penalty' then marker.destruct() end
                game.unpopular[color]=nil
            end
        end
    end

    function shxNextGovernment()
        local state=game
        if not state then return end
        shxAdvanceBlackmails()
        expirePenalties()
        -- Losing the bet is public when the policy lands, but the restriction
        -- and its separate marker start only when the next round begins.
        for color in pairs(state.nextUnpopular) do
            state.unpopular[color]={guid=unpopularCopy(color)}
            announce(color..' gained Unpopular from Wager.')
        end
        state.nextUnpopular={}
        shxNoPolicy(true)
    end

    -- Drawing by GUID keeps the other card private even if the deck is
    -- shuffled between the offer and the choice. A two-card deck collapses
    -- to a single remainder when the free card leaves.
    local function giveOrdinary(color,other,deck)
        local card
        if deck and not deck.isDestroyed() then
            for _,row in ipairs(deck.getObjects()) do
                if row.guid==other.guid and row.gm_notes=='Ability' and plainTitle(row.name)==other.name then
                    local pos = getPlayerPosRotVectors(color)
                    local x,z = pos.pos.x,pos.pos.z
                    card = deck.takeObject({index=row.index,position={x,3,z},rotation={0,pos.rot.y+180,180},smooth=false})
                    break
                end
            end
        end
        if not card then
            -- After a two-card pile dissolves TTS may leave no usable deck
            -- object. Claim only the offered card, still hidden on the pile.
            local zone = getObjectFromGUID(ABILITIESPILE_ZONE_GUID)
            for _,o in ipairs(zone and zone.getObjects() or {}) do
                if o.tag=='Card' and o.getGUID()==other.guid and o.getGMNotes()=='Ability'
                    and plainTitle(o.getName())==other.name and o.is_face_down
                    and not o.held_by_color and not o.getLock() and not privateZone(o) then
                    card=o
                    break
                end
            end
        end
        if not card then return false end
        card.hide_when_face_down=true
        if greyPlayer(color) then
            giveObjectToPlayer(card,color,{forward=GREY_FORWARD,right=GREY_RIGHT,up=GREY_UP},
                {x=0,y=180,z=180,exactRot=true},false,true)
        else
            card.deal(1,color)
        end
        return true
    end

    local function wagerPrize(p,color)
        local prize = p.prizes[color]
        if not prize then return end
        local function deliver(deck)
            if giveOrdinary(color,prize.owed,deck) then finishRequest(p)
            else warn(color,'Check the remaining card. Use Reply to retry.') end
        end
        if prize.owed then return deliver(abilityDeck()) end
        local items = sampleAbilities(p,color,2)
        if not items then return warn(color,'Need two available abilities. Use Reply to retry.') end
        chooseItem(color,'You won your wager. Pick a free card.',items,function(chosen)
            if not canRead(color) or not currentRequest(p) or prize.owed then return end
            local deck = abilityDeck()
            local lastPair = deck and deck.getQuantity()==2
            if not deck or sampleAbilities(p,color,2)~=items or not takeFree(color,chosen) then
                return warn(color,'Check both cards and table space. Use Reply to retry.')
            end
            prize.owed = items[1]==chosen and items[2] or items[1]
            if lastPair then
                -- Give the last physical card time to enter the pile zone.
                -- Replay, a seat change or a completed handoff invalidates this callback.
                Wait.frames(function()
                    if currentRequest(p) and p.prizes[color]==prize then deliver(abilityDeck()) end
                end,6)
            else
                deliver(deck)
            end
        end)
    end

    local function payWinners()
        for i=#game.wins,1,-1 do
            local winner = game.wins[i]
            local color = winner.actor
            if sameSeat(color,winner.id) and not findRequest(color) then
                local p = newRequest('Wager',color)
                p.stage,p.prizes = 'reward',{[color]={}}
                table.remove(game.wins,i)
                sampleAbilities(p,color,2)
                offerChoice(p,color)
            end
        end
    end

    function shxPolicyPlaced(side)
        if not game then return end
        for _,item in pairs(game.unpopular) do item.expiring=true end
        if topdeck then return shxNoPolicy() end
        game.wagerRound={closed=true,pres=getPres(),chan=getChan()}
        local bets = game.wagers
        game.wagers = {}
        for _,bet in ipairs(bets) do
            local color = bet.actor
            if not sameTicket(bet,getPres(),getChan()) or options.scriptedVoting and not votePassed then
                refund(bet)
            elseif bet.side==side then
                announce(color..' won Wager.')
                table.insert(game.wins,bet)
            else
                game.nextUnpopular[color]=bet.pres
            end
        end
        if #game.wins>0 then payWinners() end
    end

    -- The table resolves saves, substitutions and any Last Will first.
    -- A vote-only flag on its own is not evidence of a new death.
    local function checkDeaths()
        for _,color in ipairs(players) do
            local status = playerStatus[color]
            local died = status==5 or status==6 or (status==3 and game.wasDead[color])
            if died and not game.wasDead[color] then
                game.deathSeq = game.deathSeq+1
                game.deaths[color]=game.deathSeq
            elseif not died then
                game.deaths[color]=nil
            end
            game.wasDead[color]=died or nil
        end
    end

    local function scavenge(p,color)
        local function validDeath()
            checkDeaths()
            return p.event==game.deaths[p.victim] and sameSeat(p.victim,p.victimId)
        end
        if not validDeath() then return finishRequest(p) end
        local items=unused(p.victim)
        if #items==0 then
            finishRequest(p)
            return warn(color,'No unused abilities.')
        end
        chooseItem(color,'Scavenger  •  Take from '..p.victim,items,function(item)
            if not canRead(color) or not currentRequest(p) then return end
            if not validDeath() then return finishRequest(p) end
            if not transfer(p.victim,color,item) then
                return warn(color,'Check the card and table space. Use Reply to retry.')
            end
            finishRequest(p)
        end)
    end

    local function startScavenger(actor,helper)
        checkDeaths()
        local id,events,targets = seat(actor).steam_id,{},{}
        for _,color in ipairs(seats(actor)) do
            if game.deaths[color] then
                events[color]={event=game.deaths[color],id=seat(color).steam_id}
                targets[#targets+1]=color
            end
        end
        if #targets==0 then return warn(helper,'No recent death. Check the player status.') end
        ask(helper,'Scavenger  •  '..actor,targets,function(victim)
            checkDeaths()
            local death=events[victim]
            if not sameSeat(actor,id) or not sameSeat(victim,death.id)
                or game.deaths[victim]~=death.event or shxBlackmailDue() then return end
            local p = newRequest('Scavenger',actor)
            if not p then return warn(helper,'Finish the current choice first.') end
            p.stage,p.victim,p.event,p.victimId='take',victim,death.event,death.id
            announce(actor..' played Scavenger on '..victim..'.')
            offerChoice(p,actor)
        end)
    end

    -- Only the five printed scrolls still in the physical effects pile.
    local scrolls = {Clever=true,Indomitable=true,Experienced=true,Vengeful=true,Vigorous=true}
    local function scrollName(title)
        local name = plainTitle(title or ''):match('^Enchantment: (.+)$')
        if name and scrolls[name] then return name end
    end

    local function enchanted(card)
        local guid=card.getGUID()
        local linked = game.enchants[guid]
        if linked then
            local scroll=getObjectFromGUID(linked)
            if scroll and scrollName(scroll.getName()) and not privateZone(scroll) then return true end
            game.enchants[guid]=nil
        end
        -- Enchanter may already have put a physical scroll on the card.
        for _,o in ipairs(getObjects()) do
            if o.tag=='Card' and faceUp(o,true) and scrollName(o.getName()) then
                local p,q=card.getPosition(),o.getPosition()
                if (p.x-q.x)^2+(p.z-q.z)^2 < 2.3^2 then return true end
            end
        end
        return false
    end

    local function scrollSpace(card)
        -- Prefer a clear spot beside the revealed ability. Fall back to a
        -- short overlap at the top when the play area is crowded.
        for _,offset in ipairs({{2.43,1.1,0},{-2.43,1.1,0},{0,1.1,-3.35},{0,1.1,3.35}}) do
            local pos = card.positionToWorld(offset)
            local clear=true
            for _,o in ipairs(getObjects()) do
                if o~=card and (o.tag=='Card' or o.tag=='Deck') then
                    local p=o.getPosition()
                    if (pos.x-p.x)^2+(pos.z-p.z)^2 < 3.5^2 then clear=false break end
                end
            end
            if clear then return pos,false end
        end
        return card.positionToWorld({0,0.15,-2.25}),true
    end

    local function canEnchant(actor,card)
        local state=game
        if not state then return false end
        if not publicAbility(card) then return false end
        local guid=card.getGUID()
        -- Manually staged cards with no known player stay a table ruling.
        return (state.free[guid] or state.playedBy[guid])~=actor and not enchanted(card)
    end

    local function equip(actor,helper,item)
        local card = getObjectFromGUID(item.guid)
        if not canEnchant(actor,card) or plainTitle(card.getName())~=item.title then
            return warn(helper,'Check the revealed ability and its enchantment.')
        end
        local deck=getDeckFromZoneByGUID(EFFECTSPILE_ZONE_GUID)
        if not deck or deck.held_by_color or not deck.is_face_down then return warn(helper,'Check the effects pile.') end
        local pool={}
        for _,row in ipairs(deck.getObjects()) do
            if scrollName(row.name) then pool[#pool+1]=row end
        end
        if #pool==0 then return announce(actor..' played Benefactor. No enchantments left.') end
        local row=pool[math.random(#pool)]
        local pos,lock=scrollSpace(card)
        local marker=deck.takeObject({index=row.index,position={pos.x,pos.y,pos.z},
            rotation={0,card.getRotation().y,0},smooth=false})
        if not marker then return warn(helper,'Check the effects pile.') end
        if lock then marker.setLock(true) end
        game.enchants[item.guid]=marker.getGUID()
        card.highlightOn({0.95,0.73,0.28},3)
        marker.highlightOn({0.95,0.73,0.28},3)
        announce(actor..' equipped '..scrollName(row.name)..' on '..item.title..'.')
    end

    local function startBenefactor(actor,helper,source)
        local id,items,seen = seat(actor).steam_id,{},{}
        for _,o in ipairs(getObjects()) do
            if o~=source and canEnchant(actor,o) then
                local name=plainTitle(o.getName())
                if source or name~='Benefactor' then
                    seen[name]=(seen[name] or 0)+1
                    items[#items+1]={guid=o.getGUID(),name=name,title=name}
                end
            end
        end
        if #items==0 then return warn(helper,"No unenchanted ability from another player.") end
        for _,item in ipairs(items) do
            if seen[item.name]>1 then item.name=item.name..' ('..item.guid..')' end
        end
        table.sort(items,function(a,b) return a.name<b.name end)
        chooseItem(helper,"Benefactor  •  Another player's ability",items,function(item)
            if sameSeat(actor,id) and not shxBlackmailDue() then equip(actor,helper,item) end
        end)
    end

    local function conspiratorDraw(p,color)
        local n = p.answers[p.actor]=='Yes' and p.answers[p.other]=='Yes' and 2 or 3
        return sampleAbilities(p,color,n),n
    end

    local function reward(p,color)
        local prize = p.prizes[color]
        if not prize then return end
        -- Commit to one path before showing any names. Reply resumes that
        -- path, even after a save, so a player cannot preview both offers.
        if prize.choose and #unused(prize.choose)>0 then
            return ask(color,'Conspirator  •  Choose a reward',{'Steal an ability','Draw three'},function(choice)
                if not canRead(color) or not currentRequest(p) or p.prizes[color]~=prize or not prize.choose then return end
                if choice=='Steal an ability' then
                    prize.from=prize.choose
                elseif not sampleAbilities(p,color,3) then
                    return warn(color,'Need three abilities. Use Reply to choose again.')
                end
                prize.choose=nil
                reward(p,color)
            end)
        end
        prize.choose=nil
        local items = prize.from and unused(prize.from) or {}
        if #items == 0 then
            prize.from = nil
            local count
            items,count = conspiratorDraw(p,color)
            if not items then return warn(color,'Need '..count..' available abilities. Use Reply to retry.') end
        end
        local title = prize.from and ('Conspirator  •  Take from ' .. prize.from) or 'Conspirator  •  Keep one free'
        chooseItem(color,title,items,function(item)
            if not canRead(color) or not currentRequest(p) or p.prizes[color] ~= prize then return end
            local ok
            if prize.from then ok = transfer(prize.from,color,item)
            else ok = takeFree(color,item) end
            if not ok then return warn(color,'Check the card and table space. Use Reply to retry.') end
            p.prizes[color] = nil
            if not next(p.prizes) then finishRequest(p) end
        end)
    end

    local function revealPair(p)
        local a,b = p.actor,p.other
        local first,second = p.answers[a],p.answers[b]
        if not first or not second then return end
        revealPairVotes(p)
        announce(a .. '  •  ' .. first .. '     ' .. b .. '  •  ' .. second)
        if first == 'No' and second == 'No' then return finishRequest(p) end
        p.stage,p.prizes = 'reward',{}
        if first == second then
            p.prizes[a],p.prizes[b] = {},{}
            conspiratorDraw(p,a)
            conspiratorDraw(p,b)
        else
            local winner = first == 'No' and a or b
            p.prizes[winner] = {choose=winner==a and b or a}
        end
        offerChoice(p,a)
        offerChoice(p,b)
    end

    offerChoice = function(p,color)
        if not p or not p.ids[color] or not canRead(color) or not currentRequest(p) then return end
        local stage = p.stage
        local function valid()
            return p.stage == stage and currentRequest(p) and canRead(color)
        end
        if stage=='take' and color==p.actor then
            return scavenge(p,color)
        elseif stage=='reward' and p.kind=='Wager' then
            return wagerPrize(p,color)
        elseif stage == 'stash' then
            return showStash(p,color)
        elseif stage == 'vote' and color == p.actor then
            ask(color,'Blackmailer  •  Demand from ' .. p.other,{'Upvote','Downvote'},function(demand)
                if not valid() then return end
                if not voter(p.other) or not runoffBeforeVoting() then
                    finishRequest(p)
                    return warn(color,'The target or election changed.')
                end
                p.demand,p.stage = demand,'waiting'
                announce(p.actor .. ' played Blackmailer on ' .. p.other .. '.')
                offerChoice(p,p.other)
            end)
        elseif stage == 'waiting' and color == p.other then
            showDemand(p)
        elseif stage == 'pay' and color == p.other and firstPayment()==p then
            local items = unused(color)
            if #items == 0 then
                return warn(color,'Return an unused ability to hand and press Reply.')
            end
            chooseItem(color,'Blackmailer  •  Give one to ' .. p.actor,items,function(item)
                if not valid() or firstPayment()~=p then return end
                if not transfer(color,p.actor,item) then return warn(color,'Check the card and table space. Use Reply to retry.') end
                finishRequest(p)
                continueBallot()
            end)
        elseif stage == 'choose' and not p.answers[color] then
            ask(color,'Conspirator  •  Place your vote face down',{'Yes','No'},function(answer)
                if not valid() or p.answers[color] then return end
                p.answers[color] = answer
                placePairVote(p,color,answer)
                revealPair(p)
            end)
        elseif stage == 'reward' then reward(p,color) end
    end

    function shxReply(color,cancel)
        color = actingColor(color)
        if not game or not color or not canRead(color) then return end
        if game.ballot then
            local due = firstPayment()
            if not due then return continueBallot() end
            -- Cancel on the payment picker just closes it. Only the recipient
            -- can acknowledge a physical handoff, or the host for a lost seat.
            local valid = currentRequest(due)
            if cancel and (color==due.actor and seat(color).steam_id==due.ids[color]
                    or (not valid and seat(color).host)) then
                finishRequest(due)
                announce(color .. ' settled Blackmailer by hand.')
                return continueBallot()
            end
            if not valid then return warn(color,'Seats changed. Settle Blackmailer by hand.') end
            if cancel or color~=due.other then return warn(color,'Waiting for ' .. due.other .. ' to pay.') end
            return offerChoice(due,color)
        end
        if reading and reading.actor==color then
            if cancel then return clearOracle() end
            return showOracle()
        end
        local p = findRequest(color)
        if not p then
            if not cancel and blackmail.reply(color) then return end
            return warn(color,'No pending choice.')
        end
        if not currentRequest(p) then
            if p.kind=='Blackmailer' then clearDemand(p.other) end
            finishRequest(p)
            return warn(color,'Seats changed. Play again.')
        end
        if cancel then
            if p.actor ~= color and p.stage ~= 'reward' then return warn(color,'Only the caster can cancel.') end
            if p.stage == 'reward' then
                p.prizes[color] = nil
                if next(p.prizes) then return end
            end
            if p.kind=='Blackmailer' then clearDemand(p.other) end
            finishRequest(p)
            return warn(color,'Choice cleared.')
        end
        if (p.stage=='vote' and color~=p.actor) or (p.stage=='waiting' and color~=p.other)
            or (p.stage=='choose' and p.answers[color]) or (p.stage=='reward' and not p.prizes[color]) then
            return warn(color,'Waiting for the other player.')
        end
        offerChoice(p,color)
    end

    local function beginPair(name,actor,helper)
        local election,id = game.election,seat(actor).steam_id
        local blackmail = name == 'Blackmailer'
        if blackmail and not runoffBeforeVoting() then return warn(helper,'Before voting only.') end
        local candidates = {}
        for _,color in ipairs(seats(actor)) do
            if not blackmail or voter(color) then candidates[#candidates+1] = color end
        end
        if #candidates == 0 then return warn(helper,'No eligible target.') end
        ask(helper,name .. '  •  ' .. actor .. '  →',candidates,function(other)
            if not seat(actor) or seat(actor).steam_id~=id or not seat(other) then return end
            if shxBlackmailDue() then return warn(helper,'Settle Blackmailer first.') end
            if blackmail and (game.election ~= election or not runoffBeforeVoting()) then return end
            local p = newRequest(name,actor,other)
            if not p then return warn(helper,'A choice is pending. Use Reply.') end
            if blackmail then
                p.stage = 'vote'
            else
                p.stage,p.answers = 'choose',{}
                announce(actor .. ' played Conspirator on ' .. other .. '.')
            end
            offerChoice(p,actor)
            if not blackmail then offerChoice(p,other) end
        end)
    end

    -- Smuggler keeps the real policy outside the piles. Store identity and
    -- original presentation flags only. Never save or announce its face.
    local function policyHand(color)
        local out = {}
        for _,o in ipairs(hand(color)) do
            if isPolicyCard(o) then out[#out+1] = {guid=o.getGUID(),name=o.getDescription()} end
        end
        return out
    end

    local function anchorFor(card)
        if card and faceUp(card) then return card end
        for _,item in pairs(visible) do
            if item.name == 'Smuggler' and not item.card.isDestroyed() and faceUp(item.card) then
                return item.card
            end
        end
        -- Page 2 can be used with the printed State 1 face on the table.
        for _,o in ipairs(getObjects()) do
            if o.tag=='Card' and o.getGMNotes()=='Ability' and plainTitle(o.getName())=='Smuggler'
                and faceUp(o,true) then return o end
        end
        -- A helper can play a copy even with the original in the deck.
        return getObjectFromGUID(refs.Smuggler)
    end

    local function restoreAnchor(s)
        local base = getObjectFromGUID(s.anchor)
        if base then base.setLock(s.locked) end
    end

    local function freezePolicy(o)
        o.hide_when_face_down = true
        o.tooltip = false
        o.interactable = false
        o.setLock(true)
    end

    local function dead(color)
        local status = playerStatus[color]
        return status == 3 or status == 5 or status == 6
    end

    showStash = function(p,color)
        local tiles = policyHand(color)
        if #tiles ~= 3 or color ~= getPres() or dead(color) or game.stash then
            finishRequest(p)
            return warn(color,'The President needs three policies in hand.')
        end
        chooseItem(color,'Smuggler  •  Stash one policy',tiles,function(item)
            if not canRead(color) or not currentRequest(p) then return end
            finishRequest(p)
            local base = getObjectFromGUID(p.anchor)
            local current = policyHand(color)
            if not base or base.held_by_color or (base.tag=='Card' and not faceUp(base,true))
                or color ~= getPres() or dead(color) or game.stash or #current ~= 3 then
                return warn(color,'The hand or card changed.')
            end
            local tile = nil
            for _,v in ipairs(current) do
                if v.guid == item.guid and v.name == item.name then tile = getObjectFromGUID(v.guid) end
            end
            if not tile or tile.getLock() then return warn(color,'Check the chosen policy.') end
            local deck = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
            -- Keep the title and Release button visible under the face-down tile.
            local pos = base.tag=='Card' and base.positionToWorld({0,0,-0.61}) or base.getPosition()
            local yaw = base.getRotation().y
            game.stash = {actor=color,id=p.ids[color],anchor=p.anchor,locked=base.getLock(),guid=item.guid,
                deck=deck and deck.getGUID(),tip=tile.tooltip,hidden=tile.hide_when_face_down}
            base.setLock(true)
            tile.hide_when_face_down = true
            tile.tooltip = false
            tile.setRotation({0,yaw,180})
            tile.setPosition({pos.x,pos.y+0.18,pos.z})
            freezePolicy(tile)
            announce(color .. ' stashed a policy on Smuggler.')
        end)
    end

    beginStash = function(actor,helper,card)
        if game.stash then return warn(helper,'Smuggler already holds a policy.') end
        if actor ~= getPres() or dead(actor) or #policyHand(actor)~=3 then
            return warn(helper,'The President needs three policies in hand.')
        end
        local base = anchorFor(card)
        if not base then return warn(helper,'Reveal Smuggler first.') end
        local p = newRequest('Smuggler',actor)
        if not p then return warn(helper,'A choice is pending. Use Reply.') end
        p.anchor,p.stage = base.getGUID(),'stash'
        offerChoice(p,actor)
    end

    function shxCountStash(lists)
        local s = game and game.stash
        if not s then return end
        local tile = getObjectFromGUID(s.guid)
        if not tile then return end
        if isLiberalPolicyCard(tile) then smartTableInsert(lists.liberalList,s.guid)
        elseif isFascistPolicyCard(tile) then smartTableInsert(lists.fascistList,s.guid)
        elseif isGreyPolicyCard(tile) then smartTableInsert(lists.greyList,s.guid) end
    end

    local function returnPolicy(s,deck,shuffle)
        local tile = getObjectFromGUID(s.guid)
        if not tile or not deck or deck.tag~='Deck' or not deck.is_face_down
            or deck.held_by_color or tile.held_by_color or not isPolicyCard(tile) then return false end
        -- Stop tracking before putObject. Randomization events may run in the
        -- same frame, and should never enqueue a second return.
        game.stash = nil
        tile.setLock(false)
        tile.interactable = true
        tile.tooltip = s.tip ~= false
        tile.hide_when_face_down = s.hidden ~= false
        deck.putObject(tile,0)
        local first = deck.getObjects()[1]
        if not first or first.guid ~= s.guid then
            if not tile.isDestroyed() and getObjectFromGUID(s.guid) then
                game.stash = s
                freezePolicy(tile)
            else
                restoreAnchor(s)
            end
            return false
        end
        restoreAnchor(s)
        lastDrawCt = deck.getQuantity()
        if shuffle then deck.shuffle() end
        return true
    end

    -- Scripted reshuffles call this immediately before their own shuffle.
    function shxBeforeShuffle(guid)
        local s = game and game.stash
        if not s then return end
        if not returnPolicy(s,getObjectFromGUID(guid),false) then s.recycle=true end
    end

    function onObjectRandomize(o)
        local s = game and game.stash
        if not s or not o or o.tag~='Deck' then return end
        local draw = getDeckFromZoneByGUID(DRAW_ZONE_GUID)
        if o.getGUID()==s.deck or (draw and draw.getGUID()==o.getGUID()) then
            s.recycle = true
        end
    end

    local function releasePolicy(helper,reset,byTool)
        local s = game.stash
        if not s then return warn(helper,'No stashed policy.') end
        if not byTool and (s.actor ~= helper or not seat(helper) or seat(helper).steam_id ~= s.id) then
            return warn(helper,'Only the owner can release this policy.')
        end
        if reset or dead(s.actor) then s.recycle=true end
        if not s.recycle and not runoffBeforeVoting() then return warn(helper,'Release before voting.') end
        if not returnPolicy(s,getDeckFromZoneByGUID(DRAW_ZONE_GUID),s.recycle) then
            return warn(helper,'Check the face-down policy deck.')
        end
        if s.recycle then announce('Smuggler returned a policy to the shuffle.')
        else announce(s.actor .. ' put the stashed policy on top.') end
    end

    local lastTurn = nil
    maintain = function()
        if not game then return end
        if reading then
            if reading.shared and Turns.turn_color~=reading.actor then hideOracle() end
            checkOracle()
        end
        if #game.blackmails>0 then blackmail.maintain() end
        if started and getObjectFromGUID('a0ae67') then
            checkDeaths()
            if #game.wins>0 then payWinners() end
        end
        local s = game.stash
        if s then
            local tile = getObjectFromGUID(s.guid)
            if not tile then
                -- A manual cleanup may already have put the tile in a pile.
                restoreAnchor(s)
                game.stash = nil
            else
                if dead(s.actor) or not getObjectFromGUID(s.anchor) then s.recycle = true end
                if s.recycle and returnPolicy(s,getDeckFromZoneByGUID(DRAW_ZONE_GUID),true) then
                    announce('Smuggler returned a policy to the shuffle.')
                end
            end
        end
        for guid in pairs(game.free) do
            local o = getObjectFromGUID(guid)
            if not o or (not o.held_by_color and (not o.is_face_down or privateZone(o))) then
                game.free[guid] = nil
            end
        end
        -- Hotseat shares a display and chat. Wait for the seat handoff before
        -- displaying that seat's own choice. Never put its contents in chat.
        local turn = Turns and Turns.turn_color
        if turn ~= lastTurn then
            clearDemand()
            lastTurn = turn
            if reading and reading.shared and reading.actor==turn and not reading.shown then showOracle() end
            if #game.blackmails>0 then blackmail.handoff(turn) end
            local p = turn and findRequest(turn)
            if p and seat(turn) and receiptSeat(seat(turn),turn) then
                local stage = p.stage
                Wait.time(function()
                    if Turns.turn_color==turn and p.stage==stage then offerChoice(p,turn) end
                end,0.7)
            end
        end
    end

    local function play(name,actor,helper,card)
        if not started then return warn(helper,'Start a game first.') end
        if shxBlackmailDue() then return warn(helper,'Settle Blackmailer first.') end
        local player = seat(actor)
        if not player or not seat(helper) then return warn(helper,'Choose a seated player.') end
        local id = player.steam_id
        if name == 'Wager' then
            startWager(actor,helper,card)
        elseif name == 'Scavenger' then
            startScavenger(actor,helper)
        elseif name == 'Benefactor' then
            startBenefactor(actor,helper,card)
        elseif name == 'Blackmailer' and blackmail.threeRounds() then
            blackmail.begin(actor,helper)
        elseif name == 'Blackmailer' or name == 'Conspirator' then
            beginPair(name,actor,helper)
        elseif name == 'Smuggler' then
            beginStash(actor,helper,card)
        elseif name == 'Oracle' then
            oracle(actor,helper)
        elseif name == 'Pactmaker' then
            local list = seats(actor)
            if #list == 0 then return warn(helper,'No other player.') end
            ask(helper,'Pactmaker  •  ' .. actor .. '  →',list,function(target)
                if seat(actor) and seat(actor).steam_id == id then
                    pactmaker({actor=actor,target=target,helper=helper})
                end
            end)
        elseif name == 'Runoff' then
            local list,reason = runoffTargets()
            if #list == 0 then return warn(helper,reason) end
            local ticket = runoff
            ask(helper,'Runoff  •  Target Chancellor',list,function(target)
                if ticket ~= runoff or not seat(actor) or seat(actor).steam_id ~= id then return end
                local ok,problem = runoffResolve(target)
                if ok then announce(actor .. ' played Runoff. Chancellor: ' .. target .. '.')
                else warn(helper,problem) end
            end)
        end
    end

    local function showRunoffChoices(color)
        local targets,reason = runoffTargets()
        warn(color,#targets > 0 and 'Runoff  •  ' .. table.concat(targets,', ') or reason)
    end

    function shxCardClick(card,color,alt)
        color = actingColor(color)
        if not color then return end
        local entry = visible[card.getGUID()]
        if not entry or not faceUp(card) then return end
        if alt and entry.name == 'Runoff' then return showRunoffChoices(color) end
        if alt and entry.name == 'Blackmailer' then return blackmail.endMenu(color) end
        if alt and entry.name == 'Wager' then
            if shxBlackmailDue() then return warn(color,'Settle Blackmailer first.') end
            for _,bet in ipairs(game.wagers) do
                if bet.actor==color or seat(color) and seat(color).host then return shxNoPolicy() end
            end
            return warn(color,'No Wager to return.')
        end
        if game.stash and game.stash.anchor==card.getGUID() then return releasePolicy(color,false,false) end
        play(entry.name,color,color,card)
    end

    function shxToolAbility(args)
        if args.name=='Reveal Blackmails' then return blackmail.revealMenu(args.helper) end
        if args.name=='End Blackmail' then return blackmail.endMenu(args.helper) end
        local name,helper = args.name,actingColor(args.helper)
        if not helper or not game then return end
        if not started then return warn(helper,'Start a game first.') end
        if not seat(helper) then return warn(helper,'Take a player seat first.') end
        if name == 'Reply' or name == 'Clear' then
            shxReply(helper,name=='Clear')
        elseif shxBlackmailDue() and name~='History' and name~='Draws' then
            return warn(helper,'Settle Blackmailer first.')
        elseif name == 'No policy' then
            if #game.wagers==0 then return warn(helper,'No outstanding Wager.') end
            shxNoPolicy()
        elseif name == 'Release' or name == 'Recycle' then
            releasePolicy(helper,name=='Recycle',true)
        elseif name == 'Draws' then
            return shxMyPactmakerDraws(helper)
        elseif name == 'Eligible' or name == 'Nein' then
            showRunoffChoices(helper)
        elseif name == 'History' then
            if not options.voteHistory then return warn(helper,'Vote history is off.') end
            seat(helper).print(voteNotebook ~= '' and voteNotebook or 'No votes yet.')
        elseif name == 'Place' then
            ask(helper,'Move Chancellor',seats(nil),function(target)
                if seatChancellor(target) then announce(helper .. ' moved Chancellor to ' .. target .. '.') end
            end)
        elseif refs[name] then
            ask(helper,name .. '  •  Play as',seats(nil),function(actor)
                play(name,actor,helper)
            end)
        end
    end

    local function bindReference(name,ref)
        ref.addContextMenuItem('Play as...',function(color)
            if Player[color] and Player[color].host then shxToolAbility({name=name,helper=color}) end
        end)
        if name == 'Pactmaker' then ref.addContextMenuItem('My draws',shxMyPactmakerDraws) end
    end

    function shxBindReference(args)
        local ref=refs[args.name] and getObjectFromGUID(refs[args.name])
        if ref then bindReference(args.name,ref) end
    end

    function setupAbilityPlays(saved)
        saved = saved or {}
        local state = {receipts=saved.receipts or {},free=saved.free or {},pending=saved.pending or {},
            wagers=saved.wagers or {},wagerRound=saved.wagerRound or {},
            wins=saved.wins or {},unpopular=saved.unpopular or {},
            nextUnpopular=saved.nextUnpopular or {},playedBy=saved.playedBy or {},
            deaths=saved.deaths or {},deathSeq=saved.deathSeq or 0,wasDead=saved.wasDead or {},enchants=saved.enchants or {},
            blackmails=saved.blackmails or {},blackmailLog=saved.blackmailLog or {},
            blackmailSeq=saved.blackmailSeq or 0,blackmailPres=saved.blackmailPres,
            stash=saved.stash,election=saved.election or 0,ballot=saved.ballot}
        game = state
        if not saved.wagerRound and state.wagers[1] then
            local bet=state.wagers[1]
            state.wagerRound={pres=bet.pres,chan=bet.chan,discards=bet.discards}
        end
        local pairVotes={}
        for _,p in ipairs(state.pending) do
            if p.kind=='Conspirator' then
                for color,answer in pairs(p.answers) do
                    if answer=='Cooperate' then p.answers[color]='Yes'
                    elseif answer=='Betray' then p.answers[color]='No' end
                end
                for _,guid in pairs(p.ballots or {}) do pairVotes[guid]=true end
            end
        end
        if state.ballot then
            disableVote,votePassed,blockDraw = true,false,false
        else
            -- A v3 midgame save can contain an unanswered pre-vote choice.
            for _,p in ipairs(state.pending) do
                if p.kind=='Blackmailer' and p.demand then
                    if p.demand=='Ja' then p.demand='Upvote' elseif p.demand=='Nein' then p.demand='Downvote' end
                    p.stage='waiting'
                end
            end
        end
        clearDemand()
        clearOracle()
        lastTurn = nil
        dialogs, visible = {}, {}
        blackmail.reset(state)
        for name,guid in pairs(refs) do
            local ref = getObjectFromGUID(guid)
            if ref then bindReference(name,ref) end
        end
        for _,o in ipairs(getObjects()) do
            if o.tag=='Card' and o.getGMNotes()==pairMarker then
                if pairVotes[o.getGUID()] then o.interactable=false else o.destruct() end
            else
                track(o)
            end
        end
        if state.stash then
            local tile = getObjectFromGUID(state.stash.guid)
            if tile then freezePolicy(tile) end
        end
        Wait.time(refresh,0.25,-1)
    end
end
-- End SH Expansion development abilities

-- Bundled source SecretHitlerCE/notetaker.ttslua

useColor = true
cooperative = false
colorMatch = false
useNames = false
playerNoteTaker = ''
privateFogGUID = nil
privateScreenGUID = nil
swapLF = false
moveTracker = true
prevPresColor = nil
prevChanColor = nil
nextPost = nil
forceMenu = nil
editMode = true -- true is right, false is left
--CUT HERE
menu_unicode = '☰'
up_unicode = '▲'
right_unicode = '►'
down_unicode = '▼'
left_unicode = '◄'

noteTakerNotes = {}
noteTakerCurrLine = 0

rightOffset = {White = 0, Brown = 0, Red = 0, Orange = 2.5, Yellow = -2.5, Green = 0, Teal = 0, Blue = 0, Purple = 2.5, Pink = -2.5}
colorOffset = {White = 0, Brown = 0, Red = 0, Orange = 0, Yellow = 0, Green = 5, Teal = 5, Blue = 5, Purple = 5, Pink = 5}
sharedHistory = false

-- Defaults (Custom_Board)
posXscale = 1
posY = 0.6
posZscale = 1
posZoffsetMenu = 0
posZoffsetPostRetrieve = 0
posZoffsetColors = 0
posZoffsetSettingsColors = 0
posZoffsetCenterButtons = 0
posZoffsetOther = 0
rotZ = 0
giveHeight = 0
giveForward = -19
buttonScale = 1
fontScale = 1
maxLines = 25
textColorReplace = 'FFFFFF]'

-- tracker (default)
electionTrackerOrgPos = {x = -3.970005, y = 1.27525151, z = -9.385001}
electionTrackerMoveX = 2.7

function noteTakerOnLoad(saveString)
	self.setDescription('Note Taker by Lost Savage\nBased on the work of:\nsmiling Aktheon,\nSwiftPanda,\nThe Blind Dragon\nand Max\n')
	if not (saveString == '') then
		local save = JSON.decode(saveString)
		useColor = save['c']
		cooperative = save['co']
		colorMatch = save['m']
		useNames = save['n']
		noteTakerNotes = save['ntn']
		noteTakerCurrLine = save['ntcl']
		playerNoteTaker = save['p']
		privateFogGUID = save['pfg']
		privateScreenGUID = save['psg']
		swapLF = save['s']
		moveTracker = save['t']
	end

	if self.name ~= 'backgammon_board' then
		sharedHistory = true
		Global.call('initNoteTakerValues', {self.name})
		if Global.getVar('noteTakerCurrLine') == 0 then
			Global.call('addNewLine')
		end
	else
		initNoteTakerValues(self.name)
		if noteTakerCurrLine == 0 then
			addNewLine()
		end
	end

	if sharedHistory or (playerNoteTaker and playerNoteTaker ~= '') then
		if forceMenu then
			forceMenu = false
			if sharedHistory then
				Global.call('menu', {self})
			else
				menu(self)
			end
		else
			if sharedHistory then
				Global.call('setupBoard', {self})
			else
				setupBoard(self)
			end
		end
	else
		if sharedHistory then
			Global.call('menu', {self})
		else
			menu(self)
		end
	end
end

function notetakerOnSave()
	local save = {}
	save['c'] = useColor
	save['co'] = cooperative
	save['m'] = colorMatch
	save['n'] = useNames
	save['ntn'] = noteTakerNotes
	save['ntcl'] = noteTakerCurrLine
	save['p'] = playerNoteTaker
	save['pfg'] = privateFogGUID
	save['psg'] = privateScreenGUID
	save['s'] = swapLF
	save['t'] = moveTracker

	local saveString = JSON.encode(save)

	return saveString
end

function notetakerOnDestroy()
	if privateScreenGUID then destroyObjectByGUID(privateScreenGUID) end
	if privateFogGUID then destroyObjectByGUID(privateFogGUID) end
end

function initNoteTakerValues(boardName)
	if type(boardName) == 'table' then
		boardName = boardName[1]
	end
	local options = Global.getTable('options')

	if boardName == 'Custom_Board' then
		if options.zoneType == 6 then
			posZoffsetMenu = -0.25
			posZoffsetCenterButtons = -0.25
		end
	elseif boardName == 'Chess_Board' then
		posXscale = -1
		posY = -0.9
		rotZ = 180
		if options.zoneType == 6 then
			posZoffsetMenu = -0.25
			posZoffsetCenterButtons = -0.25
		end
	elseif boardName == 'Checker_Board' then
		posXscale = -1
		posY = -0.1
		rotZ = 180
		giveHeight = 1
		if options.zoneType == 6 then
			posZoffsetMenu = -0.25
			posZoffsetCenterButtons = -0.25
		end
	elseif boardName == 'Go_Board' then
		posXscale = -1.1
		posY = -1.3
		posZscale = 1.1
		rotZ = 180
		giveHeight = -1
		buttonScale = 1.1
		fontScale = 1.1
		if options.zoneType == 6 then
			posZoffsetMenu = -0.25
			posZoffsetCenterButtons = -0.25
		end
	elseif boardName == 'reversi_board' then
		posXscale = -1.1
		posY = -1.5
		posZscale = 1.1
		rotZ = 180
		giveHeight = -1
		buttonScale = 1.1
		fontScale = 1.1
		if options.zoneType == 6 then
			posZoffsetMenu = -0.25
			posZoffsetCenterButtons = -0.25
		end
	elseif boardName == 'backgammon_board' then
		posXscale = -0.9
		posY = -0.1
		posZscale = 0.9
		posZoffsetMenu = -3.7
		posZoffsetColors = 4.5
		posZoffsetSettingsColors = 4.5
		if options.zoneType == 6 then
			posZoffsetCenterButtons = 4.25
		else
			posZoffsetCenterButtons = 4.5
		end
		posZoffsetOther = 4.2
		rotZ = 180
		giveHeight = 1
		giveForward = -26
		buttonScale = 0.9
		fontScale = 0.9
		maxLines = 10
		textColorReplace = '000000]'
		noteTakerSetNotes = function(stringIn)
			local out = string.gsub(stringIn, stringColorToHex('White') .. ']', textColorReplace)
			local screen = getObjectFromGUID(privateScreenGUID)
			if screen then
				screen.setDescription(out)
			end
		end
	elseif boardName == 'Custom_Model' then
		posXscale = 1.5
		posZscale = 1.5
		buttonScale = 1.5
		fontScale = 1.5
		if options.zoneType == 6 then
			posZoffsetMenu = -0.25
			posZoffsetCenterButtons = -0.25
		end
	end

	if options.scriptedVoting and boardName ~= 'backgammon_board' then
		maxLines = 19
	end

	if options.zoneType == 6 then
		rightOffset = {White = 0, Brown = 0, Red = 0, Orange = 0, Yellow = 0, Green = 0, Teal = 0, Blue = 0, Purple = 0, Pink = 0, Tan = 0, Maroon = 0}
		colorOffset = {White = 10, Brown = 1, Red = 1, Orange = 1, Yellow = 4, Green = 4, Teal = 4, Blue = 7, Purple = 7, Pink = 7, Tan = 10, Maroon = 10}
	end
end

-- Keep the existing board and its history when changing the view. A generated
-- note board should only manage its controls, never install another script.
function menuButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		menu(clickedObject)
	end
end

function menu(selfIn)
	if type(selfIn) == 'table' then
		selfIn = selfIn[1]
	end

	if selfIn.name == 'backgammon_board' then
		local screen = getObjectFromGUID(privateScreenGUID)
		if screen then
			forceObjectToPlayer(screen, selfIn.getVar('playerNoteTaker'), {forward = giveForward + 12.5, right = rightOffset[selfIn.getVar('playerNoteTaker')], up = 0, forceHeight = 0.9}, {x = 0, y = 180 - rotZ, z = 0})
			screen.setLock(true)
			startLuaCoroutine(selfIn, 'spawnFogCoroutine')
		else
			if selfIn.getVar('playerNoteTaker') ~= '' then
				forceMenu = true
				spawnScreen(selfIn)
				return
			end
		end
	end

	local buttonParam = {rotation = {0, 0, rotZ}, font_size = 300 * fontScale}
	if sharedHistory then
		buttonParam.function_owner = Global
	else
		buttonParam.function_owner = self
	end

	selfIn.clearButtons()

	local fakePlayerNoteTaker = false
	if selfIn.getVar('playerNoteTaker') == '' then
		fakePlayerNoteTaker = true
		selfIn.setVar('playerNoteTaker', 'White')
	end

	-- Who is the note taker?
	if selfIn.name == 'backgammon_board' then
		local screen = getObjectFromGUID(privateScreenGUID)
		if screen then
			screen.setDescription('\n\n\n\n\n\n\n\n\n                      Who is the note taker?')
		end
	else
		buttonParam.click_function = 'nullFunction'
		buttonParam.label = 'Who is the note taker?'
		buttonParam.position = {posXscale * 0, posY, (-7.3 * posZscale) + posZoffsetSettingsColors}
		buttonParam.height = 500 * buttonScale
		buttonParam.width = 3500 * buttonScale
		selfIn.createButton(buttonParam)
	end

	-- Player Options
	buttonParam.height = 700 * buttonScale
	buttonParam.width = 1800 * buttonScale
	if not cooperative or Player[selfIn.getVar('playerNoteTaker')].admin then
		buttonParam.click_function = 'setupWhite'
		buttonParam.label = 'White'
		buttonParam.position = {posXscale * 4, posY, (-1.25 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('White')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupBrown'
		buttonParam.label = 'Brown'
		buttonParam.position = {posXscale * 0, posY, (-1.25 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Brown')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupRed'
		buttonParam.label = 'Red'
		buttonParam.position = {posXscale * -4, posY, (-1.25 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Red')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupOrange'
		buttonParam.label = 'Orange'
		buttonParam.position = {posXscale * -6, posY, (-2.75 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Orange')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupYellow'
		buttonParam.label = 'Yellow'
		buttonParam.position = {posXscale * -6, posY, (-4.25 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Yellow')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupGreen'
		buttonParam.label = 'Green'
		buttonParam.position = {posXscale * -4, posY, (-5.75 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Green')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupTeal'
		buttonParam.label = 'Teal'
		buttonParam.position = {posXscale * 0, posY, (-5.75 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Teal')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupBlue'
		buttonParam.label = 'Blue'
		buttonParam.position = {posXscale * 4, posY, (-5.75 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Blue')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupPurple'
		buttonParam.label = 'Purple'
		buttonParam.position = {posXscale * 6, posY, (-4.25 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Purple')
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setupPink'
		buttonParam.label = 'Pink'
		buttonParam.position = {posXscale * 6, posY, (-2.75 * posZscale) + posZoffsetSettingsColors}
		buttonParam.color = stringColorToRGB('Pink')
		selfIn.createButton(buttonParam)
	end

	buttonParam.click_function = 'setupMe'
	buttonParam.label = 'Me'
	buttonParam.position = {posXscale * 0, posY, (-3.5 * posZscale) + posZoffsetSettingsColors}
	buttonParam.color = stringColorToRGB('White')
	selfIn.createButton(buttonParam)

	menuBase(selfIn)

	if fakePlayerNoteTaker then
		selfIn.setVar('playerNoteTaker', '')
	end
end

function menuBase(selfIn)
	local buttonParam = {rotation = {0, 0, rotZ}, font_size = 300 * fontScale}
	local text = Global.getTable('text')

	if sharedHistory then
		buttonParam.function_owner = Global
	else
		buttonParam.function_owner = self
	end

	buttonParam.click_function = 'flipUseNames'
	if useNames then buttonParam.label = 'x' else buttonParam.label = '' end
	buttonParam.position = {posXscale * -7.5, posY, (1.25 * posZscale) + posZoffsetOther}
	buttonParam.width = 300 * buttonScale
	buttonParam.height = 300 * buttonScale
	selfIn.createButton(buttonParam)
	buttonParam.label = 'Use player names'
	buttonParam.position = {posXscale * -4, posY, (1.25 * posZscale) + posZoffsetOther}
	buttonParam.width = 2700 * buttonScale
	buttonParam.height = 700 * buttonScale
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'flipUseColor'
	if useColor then buttonParam.label = 'x' else buttonParam.label = '' end
	buttonParam.position = {posXscale * -7.5, posY, (2.75 * posZscale) + posZoffsetOther}
	buttonParam.width = 300 * buttonScale
	buttonParam.height = 300 * buttonScale
	selfIn.createButton(buttonParam)
	buttonParam.label = 'Use color'
	buttonParam.position = {posXscale * -4, posY, (2.75 * posZscale) + posZoffsetOther}
	buttonParam.width = 2700 * buttonScale
	buttonParam.height = 700 * buttonScale
	selfIn.createButton(buttonParam)

	if selfIn.name ~= 'backgammon_board' or Player[selfIn.getVar('playerNoteTaker')].admin then
		buttonParam.click_function = 'flipMoveTracker'
		if moveTracker then buttonParam.label = 'x' else buttonParam.label = '' end
		buttonParam.position = {posXscale * -7.5, posY, (4.25 * posZscale) + posZoffsetOther}
		buttonParam.width = 300 * buttonScale
		buttonParam.height = 300 * buttonScale
		selfIn.createButton(buttonParam)
		buttonParam.label = 'Move tracker'
		buttonParam.position = {posXscale * -4, posY, (4.25 * posZscale) + posZoffsetOther}
		buttonParam.width = 2700 * buttonScale
		buttonParam.height = 700 * buttonScale
		selfIn.createButton(buttonParam)
	end

	buttonParam.click_function = 'flipSwapLF'
	if swapLF then buttonParam.label = 'x' else buttonParam.label = '' end
	buttonParam.position = {posXscale * -7.5, posY, (5.75 * posZscale) + posZoffsetOther}
	buttonParam.width = 300 * buttonScale
	buttonParam.height = 300 * buttonScale
	selfIn.createButton(buttonParam)
	buttonParam.label = 'Swap ' .. text.liberalLetter .. ' and ' .. text.fascistLetter
	buttonParam.position = {posXscale * -4, posY, (5.75 * posZscale) + posZoffsetOther}
	buttonParam.width = 2700 * buttonScale
	buttonParam.height = 700 * buttonScale
	selfIn.createButton(buttonParam)

	if selfIn.name == 'Checker_Board' or selfIn.name == 'Go_Board' then
		buttonParam.click_function = 'flipColorMatch'
		if colorMatch then buttonParam.label = 'x' else buttonParam.label = '' end
		buttonParam.position = {posXscale * -7.5, posY, (7.25 * posZscale) + posZoffsetOther}
		buttonParam.width = 300 * buttonScale
		buttonParam.height = 300 * buttonScale
		selfIn.createButton(buttonParam)
		buttonParam.label = 'Color match'
		buttonParam.position = {posXscale * -4, posY, (7.25 * posZscale) + posZoffsetOther}
		buttonParam.width = 2700 * buttonScale
		buttonParam.height = 700 * buttonScale
		selfIn.createButton(buttonParam)
	elseif selfIn.name == 'backgammon_board' and Player[selfIn.getVar('playerNoteTaker')].admin then
		buttonParam.click_function = 'flipCooperative'
		if cooperative then buttonParam.label = 'x' else buttonParam.label = '' end
		buttonParam.position = {posXscale * -7.5, posY, (7.25 * posZscale) + posZoffsetOther}
		buttonParam.width = 300 * buttonScale
		buttonParam.height = 300 * buttonScale
		selfIn.createButton(buttonParam)
		buttonParam.label = 'Cooperative'
		buttonParam.position = {posXscale * -4, posY, (7.25 * posZscale) + posZoffsetOther}
		buttonParam.width = 2700 * buttonScale
		buttonParam.height = 700 * buttonScale
		selfIn.createButton(buttonParam)
	end

	buttonParam.click_function = 'toggleSecurityButton'
	buttonParam.label = 'Toggle security'
	buttonParam.position = {posXscale * 4, posY, 1.25 * posZscale + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'giveRoleCardsButton'
	buttonParam.label = 'Give role cards'
	buttonParam.position = {posXscale * 4, posY, 4.25 * posZscale + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'forceVotePass'
	buttonParam.label = 'Vote Passed'
	buttonParam.position = {posXscale * 4, posY, 5.75 * posZscale + posZoffsetOther}
	selfIn.createButton(buttonParam)
end

function setupPlayer(clickedObject, playerIn)
	clickedObject.setVar('playerNoteTaker', playerIn)
	clickedObject.clearButtons()
	setupBoard(clickedObject)
end

function setupBoard(selfIn)
	if type(selfIn) == 'table' then
		selfIn = selfIn[1]
	end
	local playerNT = selfIn.getVar('playerNoteTaker')
	-- An unassigned board sits at White without granting that seat control.
	if playerNT == '' then playerNT = 'White' end
	if colorMatch then selfIn.setColorTint(stringColorToRGBExtra(playerNT)) end
	forceObjectToPlayer(selfIn, playerNT, {forward = giveForward, right = rightOffset[playerNT], up = 0, forceHeight = giveHeight}, {x = rotZ, y = 180 - rotZ, z = 0})
	selfIn.setLock(true)
	if selfIn.name == 'backgammon_board' then
		local screen = getObjectFromGUID(privateScreenGUID)
		if screen then
			forceObjectToPlayer(screen, playerNT, {forward = giveForward + 12.5, right = rightOffset[playerNT], up = 0, forceHeight = 0.9}, {x = 0, y = 180 - rotZ, z = 0})
			screen.setLock(true)
			refreshNotes(selfIn)
			startLuaCoroutine(selfIn, 'spawnFogCoroutine')
		else
			spawnScreen(selfIn)
			return
		end
	end
	local fName = setupBoardGetFunction(playerNT)
	_G[fName](selfIn, colorOffset[playerNT])
end

function setupBoardGetFunction(playerIn)
	local options = Global.getTable('options')
	if options.zoneType == 6 then
		return 'init12Player'
	elseif playerIn == 'Orange' or playerIn == 'Yellow' or playerIn == 'Purple' or playerIn == 'Pink' then
		return 'initVertical'
	else
		return 'initHorizontal'
	end
end

function setupMe(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, playerColor)
	end
end

function setupWhite(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'White')
	end
end

function setupBrown(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Brown')
	end
end

function setupRed(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Red')
	end
end

function setupOrange(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Orange')
	end
end

function setupYellow(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Yellow')
	end
end

function setupGreen(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Green')
	end
end

function setupTeal(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Teal')
	end
end

function setupBlue(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Blue')
	end
end

function setupPurple(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Purple')
	end
end

function setupPink(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		setupPlayer(clickedObject, 'Pink')
	end
end

function flipUseNames(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		useNames = not useNames
		refreshNotes(clickedObject)
		menu(clickedObject)
	end
end

function flipUseColor(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		useColor = not useColor
		refreshNotes(clickedObject)
		menu(clickedObject)
	end
end

function flipSwapLF(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		swapLF = not swapLF
		menu(clickedObject)
	end
end

function flipColorMatch(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		colorMatch = not colorMatch
		menu(clickedObject)
	end
end

function flipCooperative(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		cooperative = not cooperative
		menu(clickedObject)
	end
end

function flipMoveTracker(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		moveTracker = not moveTracker
		menu(clickedObject)
	end
end

function toggleSecurityButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		Global.call('toggleSecurity')
	end
end

function giveRoleCardsButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		Global.call('giveRoleCards')
	end
end

function forceVotePass(clickedObject, playerColor)
	if Global.call('shxBlackmailDue') then return Player[playerColor].broadcast('Settle Blackmailer first.') end
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		Global.setVar('votePassed', true)
		Global.setVar('blockDraw', false)
	end
end

function initHorizontal(selfIn, offset)
	local buttonParam = {rotation = {0, 0, rotZ}, width = 1800 * buttonScale, height = 700 * buttonScale, font_size = 300 * fontScale}

	if sharedHistory then
		buttonParam.function_owner = Global
	else
		buttonParam.function_owner = self
	end

	-- Players
	local color = offset + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 4, posY, (-2.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 0, posY, (-2.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -4, posY, (-2.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-3.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-5.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -4, posY, (-6.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 0, posY, (-6.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 4, posY, (-6.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-5.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-3.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	initCommon(selfIn)
end

function initVertical(selfIn, offset)
	local buttonParam = {rotation = {0, 0, rotZ}, width = 1800 * buttonScale, height = 700 * buttonScale, font_size = 300 * fontScale}

	if sharedHistory then
		buttonParam.function_owner = Global
	else
		buttonParam.function_owner = self
	end

	-- Players
	local color = offset + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-6.0 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-4.5 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-3.0 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 2, posY, (-2.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -2, posY, (-2.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-3.0 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-4.5 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-6.0 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -2, posY, (-6.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 10 then color = color - 10 end
	buttonParam.click_function = MAIN_PLAYABLE_COLORS[color]
	buttonParam.label = MAIN_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 2, posY, (-6.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(MAIN_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	initCommon(selfIn)
end

function init12Player(selfIn, offset)
	local buttonParam = {rotation = {0, 0, rotZ}, width = 1800 * buttonScale, height = 700 * buttonScale, font_size = 300 * fontScale}

	if sharedHistory then
		buttonParam.function_owner = Global
	else
		buttonParam.function_owner = self
	end

	-- Players
	local color = offset + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 4, posY, (-1.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 0, posY, (-1.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -4, posY, (-1.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-3.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-4.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -6, posY, (-6.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * -4, posY, (-7.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 0, posY, (-7.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 4, posY, (-7.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-6.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-4.75 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	color = color + 1
	if color > 12 then color = color - 12 end
	buttonParam.click_function = ALL_PLAYABLE_COLORS[color]
	buttonParam.label = ALL_PLAYABLE_COLORS[color]
	buttonParam.position = {posXscale * 6, posY, (-3.25 * posZscale) + posZoffsetColors}
	buttonParam.color = stringColorToRGBExtra(ALL_PLAYABLE_COLORS[color])
	selfIn.createButton(buttonParam)

	initCommon(selfIn)
end

function initCommon(selfIn)
	local buttonParam = {rotation = {0, 0, rotZ}, font_size = 300 * fontScale}
	local bulletInfo = Global.getTable('bulletInfo')
	local text = Global.getTable('text')

	if sharedHistory then
		buttonParam.function_owner = Global
	else
		buttonParam.function_owner = self
	end

	-- Info
	if selfIn.name == 'backgammon_board' then
		local screen = getObjectFromGUID(privateScreenGUID)
		if screen then
			screen.setName('Private Notes')
		end
	end

	-- Settings
	buttonParam.click_function = 'menuButton'
	buttonParam.label = menu_unicode
	buttonParam.width = 600 * buttonScale
	buttonParam.height = 500 * buttonScale
	buttonParam.position = {posXscale * 7.6, posY, (-7.5 * posZscale) + posZoffsetMenu}
	selfIn.createButton(buttonParam)

	-- Post/Retrieve
	if selfIn.name == 'backgammon_board' and cooperative then
		buttonParam.click_function = 'postButton'
		buttonParam.label = 'Post'
		buttonParam.width = 1500 * buttonScale
		buttonParam.position = {posXscale * -6.25, posY, (-11.6 * posZscale) + posZoffsetPostRetrieve}
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'retrieveButton'
		buttonParam.label = 'Retrieve'
		buttonParam.position = {posXscale * 5, posY, (-11.6 * posZscale) + posZoffsetPostRetrieve}
		selfIn.createButton(buttonParam)
	end

	-- Center
	buttonParam.click_function = 'autoButton'
	buttonParam.label = 'Auto Gov'
	buttonParam.height = 700 * buttonScale
	if selfIn.name ~= 'backgammon_board' or Player[selfIn.getVar('playerNoteTaker')].admin then
		buttonParam.width = 1800 * buttonScale
		buttonParam.position = {posXscale * -2, posY, (-5.25 * posZscale) + posZoffsetCenterButtons}
		selfIn.createButton(buttonParam)

		buttonParam.click_function = 'setPreviousPlacs'
		buttonParam.label = 'Move Prev'
		buttonParam.position = {posXscale * 2, posY, (-5.25 * posZscale) + posZoffsetCenterButtons}
		selfIn.createButton(buttonParam)
	else
		buttonParam.width = 3700 * buttonScale
		buttonParam.position = {posXscale * 0, posY, (-5.25 * posZscale) + posZoffsetCenterButtons}
		selfIn.createButton(buttonParam)
	end

	buttonParam.click_function = 'downvotedButton'
	buttonParam.label = 'Downvoted'
	buttonParam.width = 3700 * buttonScale
	buttonParam.position = {posXscale * 0, posY, (-3.75 * posZscale) + posZoffsetCenterButtons}
	selfIn.createButton(buttonParam)

	-- Left
	buttonParam.click_function = 'examinesButton'
	buttonParam.label = 'Ex Deck'
	buttonParam.width = 1500 * buttonScale
	buttonParam.height = 700 * buttonScale
	buttonParam.position = {posXscale * -6.5, posY, (-0.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'conflictButton'
	buttonParam.label = 'Conflict'
	buttonParam.position = {posXscale * -6.5, posY, (1.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'reshuffleButton'
	buttonParam.label = 'Reshuffle'
	buttonParam.position = {posXscale * -6.5, posY, (2.75 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'hZoneButton'
	buttonParam.label = string.sub(text.hitler, 1, 1) .. ' Zone'
	buttonParam.position = {posXscale * -6.5, posY, (4.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'topdeckButton'
	buttonParam.label = 'Topdeck'
	buttonParam.position = {posXscale * -6.5, posY, (5.75 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'revisedButton'
	buttonParam.label = 'Revised'
	buttonParam.position = {posXscale * -6.5, posY, (7.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	-- Right
	buttonParam.click_function = 'deleteLineButton'
	buttonParam.label = 'Delete Line'
	buttonParam.position = {posXscale * 6.5, posY, (-0.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'insertLineButton'
	buttonParam.label = 'Insert Line'
	buttonParam.position = {posXscale * 6.5, posY, (1.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'topButton'
	buttonParam.label = 'Top'
	buttonParam.position = {posXscale * 6.5, posY, (2.75 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'bottomButton'
	buttonParam.label = 'Bottom'
	buttonParam.position = {posXscale * 6.5, posY, (4.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'upButton'
	buttonParam.label = up_unicode
	buttonParam.width = 700 * buttonScale
	buttonParam.position = {posXscale * 5.75, posY, (5.75 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'rightButton'
	buttonParam.label = right_unicode
	buttonParam.position = {posXscale * 7.25, posY, (6.5 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'downButton'
	buttonParam.label = down_unicode
	buttonParam.position = {posXscale * 5.75, posY, (7.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'leftButton'
	buttonParam.label = left_unicode
	buttonParam.position = {posXscale * 4.25, posY, (6.5 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	-- Policy x3
	buttonParam.click_function = 'QQQ'
	buttonParam.label = '???'
	buttonParam.position = {posXscale * 3.8, posY, (2.75 * posZscale) + posZoffsetOther}
	buttonParam.width = 900 * buttonScale
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'FFF'
	buttonParam.label = text.fascistLetter .. text.fascistLetter .. text.fascistLetter
	if swapLF then
		buttonParam.position = {posXscale * -3.8, posY, (2.75 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * 1.9, posY, (2.75 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'FFL'
	buttonParam.label = text.fascistLetter .. text.fascistLetter .. text.liberalLetter
	if swapLF then
		buttonParam.position = {posXscale * -1.9, posY, (2.75 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * 0.0, posY, (2.75 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'FLL'
	buttonParam.label = text.fascistLetter .. text.liberalLetter .. text.liberalLetter
	if swapLF then
		buttonParam.position = {posXscale * 0.0, posY, (2.75 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * -1.9, posY, (2.75 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'LLL'
	buttonParam.label = text.liberalLetter .. text.liberalLetter .. text.liberalLetter
	if swapLF then
		buttonParam.position = {posXscale * 1.9, posY, (2.75 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * -3.8, posY, (2.75 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	-- Policy x2
	buttonParam.click_function = 'QQ'
	buttonParam.label = '??'
	buttonParam.position = {posXscale * 2.85, posY, (4.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'FF'
	buttonParam.label = text.fascistLetter .. text.fascistLetter
	if swapLF then
		buttonParam.position = {posXscale * -2.85, posY, (4.25 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * 0.95, posY, (4.25 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	-- same if swapLF
	buttonParam.click_function = 'FL'
	buttonParam.label = text.fascistLetter .. text.liberalLetter
	buttonParam.position = {posXscale * -0.95, posY, (4.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'LL'
	buttonParam.label = text.liberalLetter .. text.liberalLetter
	if swapLF then
		buttonParam.position = {posXscale * 0.95, posY, (4.25 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * -2.85, posY, (4.25 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	-- Policy final
	buttonParam.click_function = 'vetoButton'
	buttonParam.label = 'Veto'
	buttonParam.position = {posXscale * 1.9, posY, (5.75 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'F'
	buttonParam.label = text.fascistLetter
	if swapLF then
		buttonParam.position = {posXscale * -1.9, posY, (5.75 * posZscale) + posZoffsetOther}
	else
		buttonParam.position =  {posXscale * 0.0, posY, (5.75 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'L'
	buttonParam.label = text.liberalLetter
	if swapLF then
		buttonParam.position = {posXscale * 0.0, posY, (5.75 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * -1.9, posY, (5.75 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	-- Power buttons
	buttonParam.click_function = 'investigate'
	buttonParam.label = 'Investigates'
	buttonParam.position = {posXscale * -2.9, posY, (-0.25 * posZscale) + posZoffsetOther}
	buttonParam.width = 1800 * buttonScale
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'givesTo'
	buttonParam.label = 'Gives to'
	buttonParam.position = {posXscale * 0.5, posY, (-0.25 * posZscale) + posZoffsetOther}
	buttonParam.width = 1400 * buttonScale
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'shoots'
	buttonParam.label = bulletInfo.action
	buttonParam.position = {posXscale * 3.4, posY, (-0.25 * posZscale) + posZoffsetOther}
	buttonParam.width = 1300 * buttonScale
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'liberal'
	buttonParam.label = text.liberalAbbr
	buttonParam.width = 1500 * buttonScale
	if swapLF then
		buttonParam.position = {posXscale * 0.0, posY, (1.25 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * -3.2, posY, (1.25 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'fascist'
	buttonParam.label = text.fascistAbbr
	if swapLF then
		buttonParam.position = {posXscale * -3.2, posY, (1.25 * posZscale) + posZoffsetOther}
	else
		buttonParam.position = {posXscale * 0.0, posY, (1.25 * posZscale) + posZoffsetOther}
	end
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'noComment'
	buttonParam.label = 'Nothing'
	buttonParam.position = {posXscale * 3.20, posY, (1.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	-- Bottom
	buttonParam.click_function = 'exDiscardButton'
	buttonParam.label = 'Ex Discard'
	buttonParam.width = 1300 * buttonScale
	buttonParam.position = {posXscale * -3.4, posY, (7.25 * posZscale) + posZoffsetOther}
	buttonParam.font_size = 250
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'discardsButton'
	buttonParam.label = 'Discards'
	buttonParam.position = {posXscale * -0.65, posY, (7.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

	buttonParam.click_function = 'addsButton'
	buttonParam.label = 'Adds to\nDeck'
	buttonParam.position = {posXscale * 2.1, posY, (7.25 * posZscale) + posZoffsetOther}
	selfIn.createButton(buttonParam)

end

function spawnScreen(selfIn)
	local params = {
		type = 'Notecard',
		scale = {3.79999614, 3.79999614, 3.79999614},
		position = {-100, 100, -100},
		callback = 'spawnScreenCallback',
		callback_owner = selfIn,
		sound = false
	}
	spawnObject(params)
end

function spawnScreenCallback(objIn, paramsIn)
	privateScreenGUID = objIn.getGUID()
	refreshNotes(self)
	if playerNoteTaker and not (playerNoteTaker == '') then
		if forceMenu then
			forceMenu = false
			menu(self)
		else
			setupBoard(self)
		end
	else
		menu(self)
	end
end

function spawnFogCoroutine()
	local screen = getObjectFromGUID(privateScreenGUID)
	if screen then
		if privateFogGUID ~= HIDDEN_ZONE_GUIDS[playerNoteTaker] then
			destroyObjectByGUID(privateFogGUID)
		end
		local secretZone = getObjectFromGUID(HIDDEN_ZONE_GUIDS[playerNoteTaker])
		local params = {position = {-100, 100, -100}, sound = false}
		local fog
		if secretZone then
			fog = secretZone.clone(params) -- only way I know to set the color
		else
			params.type = 'FogOfWarTrigger'
			fog = spawnObject(params)
		end
		wait(5)
		fog.setPosition(screen.getPosition())
		fog.setRotation(screen.getRotation())
		fog.setScale({26.2, 3.5, 15.8})
		privateFogGUID = fog.getGUID()
	end

	return true
end

function postButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor then
		if nextPost == nil or nextPost < os.clock() then
			nextPost = os.clock() + 30
			Global.setTable('noteTakerNotes', noteTakerNotes)
			Global.setVar('noteTakerCurrLine', noteTakerCurrLine)
			local options = Global.getTable('options')
			if options.scriptedVoting then
				local notesString = noteTakerNotesString(19, false, true)
				Global.setVar('mainNotes', notesString)
				setNotes(Global.getVar('voteNotes') .. '\n\n' .. notesString)
			else
				local notesString = noteTakerNotesString(25, false, true)
				setNotes(notesString)
			end
		else
			broadcastToColor('You can only post once every 30 seconds.', playerNoteTaker, {1, 0, 0})
		end
	end
end

function retrieveButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor then
		noteTakerNotes = Global.getTable('noteTakerNotes')
		noteTakerCurrLine = Global.getVar('noteTakerCurrLine')
		if not noteTakerCurrLine or noteTakerCurrLine == 0 then
			noteTakerNotes = {}
			noteTakerCurrLine = 0
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function addNewLine()
	noteTakerCurrLine = noteTakerCurrLine + 1
	if noteTakerCurrLine > #noteTakerNotes then
		table.insert(noteTakerNotes, defaultLine())
	end
	editMode = true
end

function refreshNotes(selfIn)
	local tempNotes = noteTakerNotesString(maxLines, true, useColor)

	if selfIn and selfIn.name == 'backgammon_board' then
		tempNotes = string.gsub(tempNotes, stringColorToHex('White') .. ']', textColorReplace)
		local screen = getObjectFromGUID(privateScreenGUID)
		if screen then -- save the long version by not using noteTakerSetNotes
			screen.setDescription(tempNotes)
		end
	else
		noteTakerSetNotes(tempNotes)
	end
end

function buttonColor(clickedObject, playerColor, colorClicked)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		local bulletInfo = Global.getTable('bulletInfo')
		if noteTakerNotes[noteTakerCurrLine].color1 == '' or not editMode then
			noteTakerNotes[noteTakerCurrLine].color1 = colorClicked
			noteTakerNotes[noteTakerCurrLine].action = '>'
			prevPresColor = colorClicked
		else
			noteTakerNotes[noteTakerCurrLine].color2 = colorClicked
			prevChanColor = colorClicked
		end
		if (noteTakerNotes[noteTakerCurrLine].action == string.lower(bulletInfo.action)
			 or noteTakerNotes[noteTakerCurrLine].action == string.lower(imprisonInfo.action)
			 or noteTakerNotes[noteTakerCurrLine].action == 'gives pres to')
			 and noteTakerNotes[noteTakerCurrLine].color1 ~= '' and noteTakerNotes[noteTakerCurrLine].color2 ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function White(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'White')
end

function Brown(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Brown')
end

function Red(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Red')
end

function Orange(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Orange')
end

function Yellow(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Yellow')
end

function Green(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Green')
end

function Teal(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Teal')
end

function Blue(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Blue')
end

function Purple(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Purple')
end

function Pink(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Pink')
end

function Tan(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Tan')
end

function Maroon(clickedObject, playerColor)
	buttonColor(clickedObject, playerColor, 'Maroon')
end

-- Top
function autoButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		local tempObj = getObjectFromGUID(PRESIDENT_GUID)
		local pres = closestPlayer(tempObj, MAIN_PLAYABLE_COLORS, 1000)
		tempObj = getObjectFromGUID(CHANCELOR_GUID)
		local chan = closestPlayer(tempObj, MAIN_PLAYABLE_COLORS, 1000)

		if pres then
			noteTakerNotes[noteTakerCurrLine].color1 = pres
			noteTakerNotes[noteTakerCurrLine].action = '>'
			prevPresColor = pres
		end
		if chan then
			noteTakerNotes[noteTakerCurrLine].color2 = chan
			noteTakerNotes[noteTakerCurrLine].action = '>'
			prevChanColor = chan
		end
		refreshNotes(clickedObject)
	end
end

function setPreviousPlacs(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if prevPresColor and prevChanColor then
			local tmpPres = getObjectFromGUID(PREV_PRESIDENT_GUID)
			if tmpPres then giveObjectToPlayer(tmpPres, prevPresColor, {forward = 11, right = 0, up = 0, forceHeight = 1.1}, NO_ROT, false, true) end
			local tmpChan = getObjectFromGUID(PREV_CHANCELOR_GUID)
			if tmpChan then giveObjectToPlayer(tmpChan, prevChanColor, {forward = 11, right = 0, up = 0, forceHeight = 1.1}, NO_ROT, false, true) end
		end
	end
end

function downvotedButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		noteTakerNotes[noteTakerCurrLine].result = '[222222]Downvoted[-]'
		noteTakerNotes[noteTakerCurrLine].action = '>'
		noteTakerNotes[noteTakerCurrLine].claim3 = ''
		noteTakerNotes[noteTakerCurrLine].claim2 = ''
		noteTakerNotes[noteTakerCurrLine].claim1 = ''
		addNewLine()
		refreshNotes(clickedObject)
		incTracker()
	end
end

-- Left
function examinesButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'examines deck:' then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = 'examines deck:'
			noteTakerNotes[noteTakerCurrLine].color2 = ''
		end
		if noteTakerNotes[noteTakerCurrLine].result ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function conflictButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerConflict(noteTakerCurrLine) then
			noteTakerNotes[noteTakerCurrLine].conflict = ''
			noteTakerNotes[noteTakerCurrLine].claim2 = ''
		else
			noteTakerNotes[noteTakerCurrLine].conflict = '(Conflict)'
		end
		refreshNotes(clickedObject)
	end
end

function reshuffleButton(clickedObject, playerColor)
	resultOnly(clickedObject, playerColor, '*Reshuffle*')
end

function hZoneButton(clickedObject, playerColor)
	local text = Global.getTable('text')
	resultOnly(clickedObject, playerColor, '[FF0000]' .. text.hitler .. ' territory![-]')
end

function resultOnly(clickedObject, playerColor, text)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].result == text then
			noteTakerNotes[noteTakerCurrLine].result = ''
		else
			noteTakerNotes[noteTakerCurrLine].conflict = ''
			noteTakerNotes[noteTakerCurrLine].color1 = ''
			noteTakerNotes[noteTakerCurrLine].action = ''
			noteTakerNotes[noteTakerCurrLine].color2 = ''
			noteTakerNotes[noteTakerCurrLine].claim3 = ''
			noteTakerNotes[noteTakerCurrLine].claim2 = ''
			noteTakerNotes[noteTakerCurrLine].claim1 = ''
			noteTakerNotes[noteTakerCurrLine].result = text
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function topdeckButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'Topdeck:' then
			noteTakerNotes[noteTakerCurrLine].action = ''
		else
			noteTakerNotes[noteTakerCurrLine].conflict = ''
			noteTakerNotes[noteTakerCurrLine].color1 = ''
			noteTakerNotes[noteTakerCurrLine].action = 'Topdeck:'
			noteTakerNotes[noteTakerCurrLine].color2 = ''
			noteTakerNotes[noteTakerCurrLine].claim3 = ''
			noteTakerNotes[noteTakerCurrLine].claim2 = ''
			noteTakerNotes[noteTakerCurrLine].claim1 = ''
			if noteTakerNotes[noteTakerCurrLine].result ~= '' then
				addNewLine()
			end
		end
		refreshNotes(clickedObject)
	end
end

function revisedButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerConflict(noteTakerCurrLine) then
			if noteTakerNotes[noteTakerCurrLine].conflict == '(Rev Con)' then
				noteTakerNotes[noteTakerCurrLine].conflict = '(Conflict)'
			else
				noteTakerNotes[noteTakerCurrLine].conflict = '(Rev Con)'
			end
		elseif noteTakerNotes[noteTakerCurrLine].conflict == '(Rev)' then
			noteTakerNotes[noteTakerCurrLine].conflict = ''
		else
			noteTakerNotes[noteTakerCurrLine].conflict = '(Rev)'
		end
		refreshNotes(clickedObject)
	end
end

-- Right
function deleteLineButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerCurrLine == #noteTakerNotes then
			table.remove(noteTakerNotes, noteTakerCurrLine)
			noteTakerCurrLine = noteTakerCurrLine - 1
			addNewLine()
		else
			table.remove(noteTakerNotes, noteTakerCurrLine)
		end
		refreshNotes(clickedObject)
	end
end

function insertLineButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		table.insert(noteTakerNotes, noteTakerCurrLine, defaultLine())
		refreshNotes(clickedObject)
	end
end

function topButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		noteTakerCurrLine = 1
		refreshNotes(clickedObject)
		editMode = true
	end
end

function bottomButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		noteTakerCurrLine = #noteTakerNotes
		refreshNotes(clickedObject)
		editMode = true
	end
end

function upButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerCurrLine - 1 > 0 then
			noteTakerCurrLine = noteTakerCurrLine - 1
		end
		editMode = true
		refreshNotes(clickedObject)
		if noteTakerNotes[noteTakerCurrLine].color1 ~= '' then
			prevPresColor = noteTakerNotes[noteTakerCurrLine].color1
		end
		if noteTakerNotes[noteTakerCurrLine].color2 ~= '' then
			prevChanColor = noteTakerNotes[noteTakerCurrLine].color2
		end
	end
end

function downButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		addNewLine()
		editMode = true
		refreshNotes(clickedObject)
		if noteTakerNotes[noteTakerCurrLine].color1 ~= '' then
			prevPresColor = noteTakerNotes[noteTakerCurrLine].color1
		end
		if noteTakerNotes[noteTakerCurrLine].color2 ~= '' then
			prevChanColor = noteTakerNotes[noteTakerCurrLine].color2
		end
	end
end

function rightButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		editMode = true
		refreshNotes(clickedObject)
	end
end

function leftButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		editMode = false
		refreshNotes(clickedObject)
	end
end

-- Center
function investigate(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'inspects' then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = 'inspects'
		end
		if noteTakerNotes[noteTakerCurrLine].color1 ~= ''
			and noteTakerNotes[noteTakerCurrLine].color2 ~= ''
			and noteTakerNotes[noteTakerCurrLine].result ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function givesTo(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'gives pres to' then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = 'gives pres to'
		end
		if noteTakerNotes[noteTakerCurrLine].color1 ~= ''
			and noteTakerNotes[noteTakerCurrLine].color2 ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function shoots(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		local bulletInfo = Global.getTable('bulletInfo')
		if noteTakerNotes[noteTakerCurrLine].action == string.lower(bulletInfo.action) then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = string.lower(bulletInfo.action)
		end
		if noteTakerNotes[noteTakerCurrLine].color1 ~= ''
			and noteTakerNotes[noteTakerCurrLine].color2 ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function liberal(clickedObject, playerColor)
	local text = Global.getTable('text')
	resultText(clickedObject, playerColor, 'claims [0080F8]' .. text.liberalAbbr .. '[-]')
end

function fascist(clickedObject, playerColor)
	local text = Global.getTable('text')
	resultText(clickedObject, playerColor, 'claims [FF0000]' .. text.fascistAbbr .. '[-]')
end

function noComment(clickedObject, playerColor)
	resultText(clickedObject, playerColor, 'says [i]Nothing[/i]')
end

function resultText(clickedObject, playerColor, text)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].result == text then
			noteTakerNotes[noteTakerCurrLine].result = ''
		else
			noteTakerNotes[noteTakerCurrLine].result = text
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function LLL(clickedObject, playerColor)
	local text = Global.getTable('text')
	XXX(clickedObject, playerColor, '[0080F8]' .. text.liberalLetter .. text.liberalLetter .. text.liberalLetter .. '[-]')
end

function FLL(clickedObject, playerColor)
	local text = Global.getTable('text')
	XXX(clickedObject, playerColor, '[FF0000]' .. text.fascistLetter .. '[-][0080F8]' .. text.liberalLetter .. text.liberalLetter .. '[-]')
end

function FFL(clickedObject, playerColor)
	local text = Global.getTable('text')
	XXX(clickedObject, playerColor, '[FF0000]' .. text.fascistLetter .. text.fascistLetter .. '[-][0080F8]' .. text.liberalLetter .. '[-]')
end

function FFF(clickedObject, playerColor)
	local text = Global.getTable('text')
	XXX(clickedObject, playerColor, '[FF0000]' .. text.fascistLetter .. text.fascistLetter .. text.fascistLetter .. '[-]')
end

function QQQ(clickedObject, playerColor)
	XXX(clickedObject, playerColor, '???')
end

function XXX(clickedObject, playerColor, text)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'examines deck:' then
			if noteTakerNotes[noteTakerCurrLine].result == text then
				noteTakerNotes[noteTakerCurrLine].result = ''
			else
				noteTakerNotes[noteTakerCurrLine].result = text
				addNewLine()
			end
		else
			if noteTakerNotes[noteTakerCurrLine].claim3 == text then
				noteTakerNotes[noteTakerCurrLine].claim3 = ''
			else
				noteTakerNotes[noteTakerCurrLine].claim3 = text
				if noteTakerNotes[noteTakerCurrLine].claim1 ~= ''
						and noteTakerNotes[noteTakerCurrLine].result ~= ''
						and noteTakerCurrLine == #noteTakerNotes then
					addNewLine()
				end
			end
		end
		refreshNotes(clickedObject)
	end
end

function LL(clickedObject, playerColor)
	local text = Global.getTable('text')
	XX(clickedObject, playerColor, '[0080F8]' .. text.liberalLetter .. text.liberalLetter .. '[-]')
end

function FL(clickedObject, playerColor)
	local text = Global.getTable('text')
	XX(clickedObject, playerColor, '[FF0000]' .. text.fascistLetter .. '[-][0080F8]' .. text.liberalLetter .. '[-]')
end

function FF(clickedObject, playerColor)
	local text = Global.getTable('text')
	XX(clickedObject, playerColor, '[FF0000]' .. text.fascistLetter .. text.fascistLetter .. '[-]')
end

function QQ(clickedObject, playerColor)
	XX(clickedObject, playerColor, '??')
end

function XX(clickedObject, playerColor, text)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if not editMode or (noteTakerNotes[noteTakerCurrLine].claim2 == ''
			and noteTakerConflict(noteTakerCurrLine)) then
			if noteTakerNotes[noteTakerCurrLine].claim2 == text then
				noteTakerNotes[noteTakerCurrLine].claim2 = ''
			else
				noteTakerNotes[noteTakerCurrLine].claim2 = text
			end
		else
			if noteTakerNotes[noteTakerCurrLine].claim1 == text then
				noteTakerNotes[noteTakerCurrLine].claim1 = ''
			else
				noteTakerNotes[noteTakerCurrLine].claim1 = text
			end
		end
		refreshNotes(clickedObject)
	end
end

function L(clickedObject, playerColor)
	local text = Global.getTable('text')
	X(clickedObject, playerColor, '[0080F8]' .. text.liberalLetter .. '[-]')
end

function F(clickedObject, playerColor)
	local text = Global.getTable('text')
	X(clickedObject, playerColor, '[FF0000]' .. text.fascistLetter .. '[-]')
end

function X(clickedObject, playerColor, text)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].result == text then
			noteTakerNotes[noteTakerCurrLine].result = ''
		else
			noteTakerNotes[noteTakerCurrLine].result = text
			if noteTakerCurrLine == #noteTakerNotes and
				((noteTakerNotes[noteTakerCurrLine].claim1 ~= ''
				  and noteTakerNotes[noteTakerCurrLine].claim3 ~= '')
				 or noteTakerNotes[noteTakerCurrLine].action == 'Topdeck:'
				 or noteTakerNotes[noteTakerCurrLine].action == 'examines deck:') then
				addNewLine()
			end
			resetTracker()
		end
		refreshNotes(clickedObject)
	end
end

function vetoButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		noteTakerNotes[noteTakerCurrLine].result = 'Veto!'
		addNewLine()
		refreshNotes(clickedObject)
		incTracker()
	end
end

--Bottom
function exDiscardButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'examines discard:' then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = 'examines discard:'
			noteTakerNotes[noteTakerCurrLine].color2 = ''
		end
		if noteTakerNotes[noteTakerCurrLine].result ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function discardsButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'discards:' then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = 'discards:'
			noteTakerNotes[noteTakerCurrLine].color2 = ''
		end
		if noteTakerNotes[noteTakerCurrLine].result ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function addsButton(clickedObject, playerColor)
	if clickedObject.getVar('playerNoteTaker') == playerColor or Player[playerColor].admin then
		if noteTakerNotes[noteTakerCurrLine].action == 'adds to deck:' then
			noteTakerNotes[noteTakerCurrLine].action = '>'
		else
			noteTakerNotes[noteTakerCurrLine].action = 'adds to deck:'
			noteTakerNotes[noteTakerCurrLine].color2 = ''
		end
		if noteTakerNotes[noteTakerCurrLine].result ~= '' then
			addNewLine()
		end
		refreshNotes(clickedObject)
	end
end

function incTracker()
	local tracker = getObjectFromGUID(ELECTION_TRACKER_GUID)
	if moveTracker and tracker then
		tracker.translate({electionTrackerMoveX, 0, 0})
	end
end

function resetTracker()
	local tracker = getObjectFromGUID(ELECTION_TRACKER_GUID)
	if moveTracker and tracker then
		tracker.setPositionSmooth(electionTrackerOrgPos)
		tracker.setRotationSmooth({0, 315, 0})
	end
end

function defaultLine()
	return {conflict = '', color1 = '', action = '', color2 = '', claim3 = '', claim2 = '', claim1 = '', result = ''}
end

function noteTakerNotesString(maxLinesIn, showArrow, useColorIn)
	local stringOut = ''
	local startLine = 1
	local lastLine = #noteTakerNotes

	if maxLinesIn < #noteTakerNotes then
		startLine = #noteTakerNotes - maxLinesIn + 1
	end
	if startLine > noteTakerCurrLine then
		startLine = noteTakerCurrLine
		lastLine = startLine + maxLinesIn - 1
		if lastLine > #noteTakerNotes then
			lastLine = #noteTakerNotes
		end
	end

	for i = startLine, lastLine, 1 do
		if noteTakerCurrLine == i and showArrow then
			if editMode then
				stringOut = stringOut .. right_unicode .. ' '
			else
				stringOut = stringOut .. left_unicode .. ' '
			end
		end
		stringOut = stringOut .. noteTakerNotesLine(i, useColorIn)
	end

	if not useColorIn then
		stringOut = string.gsub(stringOut, '0080F8]', textColorReplace) -- Liberal color
		stringOut = string.gsub(stringOut, 'FF0000]', textColorReplace) -- Fascist color
		stringOut = string.gsub(stringOut, '222222]', textColorReplace) -- Downvote color
	end

	return stringOut
end

function noteTakerNotesLine(lineIn, useColorIn)
	local bulletInfo = Global.getTable('bulletInfo')
	local stringOut = ''

	if noteTakerNotes[lineIn].conflict ~= '' then
		stringOut = stringOut .. noteTakerNotes[lineIn].conflict .. ' '
	end
	if noteTakerNotes[lineIn].color1 ~= '' then
		local text = noteTakerNotes[lineIn].color1
		if useNames then
			local playerObj = nil
			if greyPlayer(noteTakerNotes[lineIn].color1) then
				playerObj = getPlayerObj(noteTakerNotes[lineIn].color1)
			else
				playerObj = Player[noteTakerNotes[lineIn].color1]
			end
			if playerObj then text = string.sub(playerObj.steam_name, 1, 7) end
		end
		if useColorIn then
			text = '[' .. stringColorToHex(noteTakerNotes[lineIn].color1) .. ']' .. text .. '[-]'
		end
		stringOut = stringOut .. '[i]' .. text .. '[/i]' .. ' '
	end
	if noteTakerNotes[lineIn].action ~= '' then
		stringOut = stringOut .. noteTakerNotes[lineIn].action .. ' '
	end
	if noteTakerNotes[lineIn].color2 ~= '' then
		local text = noteTakerNotes[lineIn].color2
		if useNames then
			local playerObj = nil
			if greyPlayer(noteTakerNotes[lineIn].color2) then
				playerObj = getPlayerObj(noteTakerNotes[lineIn].color2)
			else
				playerObj = Player[noteTakerNotes[lineIn].color2]
			end
			if playerObj then text = string.sub(playerObj.steam_name, 1, 7) end
		end
		if useColorIn then
			text = '[' .. stringColorToHex(noteTakerNotes[lineIn].color2) .. ']' .. text .. '[-]'
		end
		stringOut = stringOut .. '[i]' .. text .. '[/i]'
		if noteTakerNotes[lineIn].action ~= 'gives pres to'
			and noteTakerNotes[lineIn].action ~= string.lower(bulletInfo.action)
			and noteTakerNotes[lineIn].action ~= string.lower(imprisonInfo.action) then
			stringOut = stringOut .. ': '
		elseif noteTakerNotes[lineIn].claim3 ~= ''
				or noteTakerNotes[lineIn].claim2 ~= ''
				or noteTakerNotes[lineIn].claim1 ~= ''
				or noteTakerNotes[lineIn].result ~= '' then
			stringOut = stringOut .. ' '
		end
	end
	if noteTakerNotes[lineIn].claim3 ~= '' then
		stringOut = stringOut .. noteTakerNotes[lineIn].claim3 .. ' > '
	end
	if noteTakerNotes[lineIn].claim2 ~= '' then
		stringOut = stringOut .. noteTakerNotes[lineIn].claim2 .. ' > '
	end
	if noteTakerNotes[lineIn].claim1 ~= '' then
		stringOut = stringOut .. noteTakerNotes[lineIn].claim1 .. ' > '
	end
	if noteTakerNotes[lineIn].result ~= '' then
		stringOut = stringOut .. noteTakerNotes[lineIn].result
	end
	stringOut = stringOut .. '\n'

	return stringOut
end

function noteTakerConflict(currLineIn)
	if noteTakerNotes[currLineIn].conflict == '(Conflict)' then
		return true
	elseif noteTakerNotes[currLineIn].conflict == '(Rev Con)' then
		return true
	end

	return false
end

function notateInfo(color1In, actionIn, color2In, resultIn, updateLaterIn)
	local lineSave = noteTakerCurrLine
	noteTakerCurrLine = #noteTakerNotes
	if not noteTakerBlankLine(noteTakerCurrLine) then
		addNewLine()
		noteTakerCurrLine = #noteTakerNotes
	end
	noteTakerNotes[noteTakerCurrLine].color1 = color1In
	noteTakerNotes[noteTakerCurrLine].action = actionIn
	noteTakerNotes[noteTakerCurrLine].color2 = color2In
	noteTakerNotes[noteTakerCurrLine].result = resultIn
	if updateLaterIn then
		notate.line = noteTakerCurrLine
		notate.action = actionIn
	end
	noteTakerCurrLine = lineSave
	refreshNotes(nil)
end

function noteTakerBlankLine(currLineIn)
	if noteTakerNotes[noteTakerCurrLine].conflict == ''
		and noteTakerNotes[noteTakerCurrLine].color1 == ''
		and noteTakerNotes[noteTakerCurrLine].action == ''
		and noteTakerNotes[noteTakerCurrLine].color2 == ''
		and noteTakerNotes[noteTakerCurrLine].claim3 == ''
		and noteTakerNotes[noteTakerCurrLine].claim2 == ''
		and noteTakerNotes[noteTakerCurrLine].claim1 == ''
		and noteTakerNotes[noteTakerCurrLine].result == '' then
			return true
	end

	return false
end

function noteTakerSetNotes(stringIn)
	local options = Global.getTable('options')
	if options.scriptedVoting then
		Global.setVar('mainNotes', stringIn)
		setNotes(Global.getVar('voteNotes') .. '\n\n' .. stringIn)
	else
		setNotes(stringIn)
	end
end

function newNoteTakerLuaScript(playerNoteTakerIn, useColorIn, cooperativeIn, colorMatchIn, useNamesIn, swapLFIn, moveTrackerIn)
	local mainScript = Global.getLuaScript()
	local cutHerePos = string.find(mainScript, '--CUT HERE')

	return 'useColor = ' .. useColorIn .. '\r\n' ..
	'cooperative = ' .. cooperativeIn .. '\r\n' ..
	'colorMatch = ' .. colorMatchIn .. '\r\n' ..
	'useNames = ' .. useNamesIn .. '\r\n' ..
	'playerNoteTaker = \'' .. playerNoteTakerIn .. '\'\r\n' ..
	'privateFogGUID = nil\r\n' ..
	'privateScreenGUID = nil\r\n' ..
	'swapLF = ' .. swapLFIn .. '\r\n' ..
	'moveTracker = ' .. moveTrackerIn .. '\r\n' ..
	'prevPresColor = nil\r\n' ..
	'prevChanColor = nil\r\n' ..
	'nextPost = nil\r\n' ..
	'forceMenu = nil\r\n' ..
	'\r\n' ..
	'function onLoad(saveString)\r\n' ..
	'	noteTakerOnLoad(saveString)\r\n' ..
	'end\r\n' ..
	'\r\n' ..
	'function onSave()\r\n' ..
	'	return notetakerOnSave()\r\n' ..
	'end\r\n' ..
	'\r\n' ..
	'function onDestroy()\r\n' ..
	'	notetakerOnDestroy()\r\n' ..
	'end\r\n' ..
	string.sub(mainScript, cutHerePos, string.len(mainScript))
end

-- Bundled source SecretHitlerCE/notetaker.ttslua
-- Bundled source SecretHitlerCE/common.ttslua
--Static
ALL_PLAYABLE_COLORS = {"White", "Brown", "Red", "Orange", "Yellow", "Green", "Teal", "Blue", "Purple", "Pink", "Tan", "Maroon"}
MAIN_PLAYABLE_COLORS = {"White", "Brown", "Red", "Orange", "Yellow", "Green", "Teal", "Blue", "Purple", "Pink"}

GREY_PLAYABLE_COLORS = {"Tan", "Maroon"}
GREY_PLAYABLE_COLORS_RGB = {Tan = {r = 210/255, g = 180/255, b = 140/255}, Maroon = {r = 128/255, g = 0/255, b = 0/255}}
GREY_AVATAR_POS = {Tan = {29.30, 9.4, -54}, Maroon = {0, 9.4, -54}}
GREY_HAND_ZONE_GUIDS = {Maroon = "b9a8d0", Tan = "409da9"}
GREY_TEXT_GUIDS = {Tan = "37d7b5", Maroon = "13f08c"}
GREY_VOTE_POS = {Tan = {29.30, 1.05, -35.50}, Maroon = {0, 1.05, -35.50}}
-- FIXME don't hardcode GREY_ABILITY_POS
GREY_ABILITY_POS = {Tan = {37, 1.2, -41}, Maroon = {12.60, 1.2, -41}}
GREY_FORWARD = 0
GREY_RIGHT = 0
GREY_UP = 0.3

NO_ROT = {x = 0, y = 0, z = 0}
FACE_UP_ROT = {x = 0, y = 180, z = 0}
FACE_DOWN_ROT = {x = 0, y = 180, z = 180}

function getPlayerPosRotVectors(playerColor)
	local returnVal = {}

	if greyPlayer(playerColor) then
		local ph = getObjectFromGUID(greyPlayerHandGuids[playerColor])
		if ph then
			local pos = ph.getPosition()
			returnVal.pos = {x = pos["x"], y = pos["y"], z = pos["z"] - 2.26}
			returnVal.rot = ph.getRotation()
			returnVal.vForward = ph.getTransformForward()
			returnVal.vRight = ph.getTransformRight()
			returnVal.vUp = ph.getTransformUp()
		end
	else
		local ph = Player[playerColor].getPlayerHand();
		if ph then
			returnVal.pos = {x = ph["pos_x"], y = ph["pos_y"], z = ph["pos_z"]}
			returnVal.rot = {x = ph["rot_x"], y = ph["rot_y"], z = ph["rot_z"]}
			returnVal.vForward = {x = ph["trigger_forward_x"], y = ph["trigger_forward_y"], z = ph["trigger_forward_z"]}
			returnVal.vRight = {x = ph["trigger_right_x"], y = ph["trigger_right_y"], z = ph["trigger_right_z"]}
			returnVal.vUp = {x = ph["trigger_up_x"], y = ph["trigger_up_y"], z = ph["trigger_up_z"]}
		end
	end

	return returnVal
end

--function giveObjectToPlayer(object, playerColor, posAdd, rotAdd, collide, fast)
function giveObjectToPlayer(object, playerColor, posAdd, rotAdd, ...)
	local info = getPlayerPosRotVectors(playerColor)
	if info then
		if rotAdd["exactRot"] then
			object.setRotationSmooth({rotAdd["x"], rotAdd["y"], rotAdd["z"]}, ...)
		else
			object.setRotationSmooth({info.rot["x"] + rotAdd["x"], info.rot["y"] + rotAdd["y"], info.rot["z"] + rotAdd["z"]}, ...)
		end
		if posAdd["forceHeight"] then
			object.setPositionSmooth({info.pos["x"] + info.vForward["x"] * posAdd["forward"] + info.vRight["x"] * posAdd["right"] + info.vUp["x"] * posAdd["up"],
											  posAdd["forceHeight"],
											  info.pos["z"] + info.vForward["z"] * posAdd["forward"] + info.vRight["z"] * posAdd["right"] + info.vUp["z"] * posAdd["up"]}, ...)
		else
			object.setPositionSmooth({info.pos["x"] + info.vForward["x"] * posAdd["forward"] + info.vRight["x"] * posAdd["right"] + info.vUp["x"] * posAdd["up"],
											  info.pos["y"] + info.vForward["y"] * posAdd["forward"] + info.vRight["y"] * posAdd["right"] + info.vUp["y"] * posAdd["up"],
											  info.pos["z"] + info.vForward["z"] * posAdd["forward"] + info.vRight["z"] * posAdd["right"] + info.vUp["z"] * posAdd["up"]}, ...)
		end
	end
end

function forceObjectToPlayer(object, playerColor, posAdd, rotAdd)
	local info = getPlayerPosRotVectors(playerColor)
	if info then
		if rotAdd["exactRot"] then
			object.setRotation({rotAdd["x"], rotAdd["y"], rotAdd["z"]})
		else
			object.setRotation({info.rot["x"] + rotAdd["x"], info.rot["y"] + rotAdd["y"], info.rot["z"] + rotAdd["z"]})
		end
		if posAdd["forceHeight"] then
			object.setPosition({info.pos["x"] + info.vForward["x"] * posAdd["forward"] + info.vRight["x"] * posAdd["right"] + info.vUp["x"] * posAdd["up"],
									  posAdd["forceHeight"],
									  info.pos["z"] + info.vForward["z"] * posAdd["forward"] + info.vRight["z"] * posAdd["right"] + info.vUp["z"] * posAdd["up"]})
		else
			object.setPosition({info.pos["x"] + info.vForward["x"] * posAdd["forward"] + info.vRight["x"] * posAdd["right"] + info.vUp["x"] * posAdd["up"],
									  info.pos["y"] + info.vForward["y"] * posAdd["forward"] + info.vRight["y"] * posAdd["right"] + info.vUp["y"] * posAdd["up"],
									  info.pos["z"] + info.vForward["z"] * posAdd["forward"] + info.vRight["z"] * posAdd["right"] + info.vUp["z"] * posAdd["up"]})
		end
	end
end

--tableIn = {guid = , max = , forward = , height = }
function moveObjectToPlayerByGUID(tableIn)
	local object = getObjectFromGUID(tableIn.guid)
	if object then
		local playerColor = closestPlayer(object, players, tableIn.max)
		if playerColor then
			giveObjectToPlayer(object, playerColor, {forward = tableIn.forward, right = 0, up = 0, forceHeight = tableIn.height}, NO_ROT, false, true)
		end
	end
end

function findDistance(posA, posB)
	return math.sqrt((posA["x"] - posB["x"])^2 +
						  (posA["y"] - posB["y"])^2 +
						  (posA["z"] - posB["z"])^2)
end

function seatHandPosition(color)
	if greyPlayer(color) then
		local hand = getObjectFromGUID(greyPlayerHandGuids[color])
		if not hand then return end
		local pos = hand.getPosition()
		return {x = pos.x, y = pos.y, z = pos.z - 2.26}
	end
	local hand = Player[color].getPlayerHand()
	if hand then return {x = hand.pos_x, y = hand.pos_y, z = hand.pos_z} end
end

function closestPlayer(objectIn, playerListIn, maxIn)
	if not objectIn then return end
	local point = objectIn.getPosition()
	local closest
	for _, color in ipairs(playerListIn) do
		local pos = seatHandPosition(color)
		if pos then
			local distance = findDistance(point, pos)
			if distance < maxIn then closest, maxIn = color, distance end
		end
	end
	return closest
end

function sleep(numSeconds)
	local t0 = os.clock()
	while os.clock() - t0 <= numSeconds do coroutine.yield(0) end
end

function wait(numFrames)
	for i=1,numFrames,1 do coroutine.yield(0) end
end

function destroyObjectByGUID(guidIn)
	local dObject = getObjectFromGUID(guidIn)
	if dObject then destroyObject(dObject) end
end

function rgbToHex(c)
	return string.format("%02x%02x%02x", c["r"] * 255 , c["g"] * 255, c["b"] * 255)
end

function stringColorToHex(color)
	return rgbToHex(stringColorToRGBExtra(color))
end

function stringColorToRGBExtra(color)
	if greyPlayer(color) then
		return GREY_PLAYABLE_COLORS_RGB[color]
	else
		return stringColorToRGB(color)
	end
end

function removeBBCode(stringIn)
	local out = ""
	local formating = false

	for i = 1, string.len(stringIn) do
		local tmpChar = string.sub(stringIn, i, i)
		if tmpChar == "[" then
			formating = true
		elseif tmpChar == "]" then
			formating = false
		else
			if not formating then out = out .. tmpChar end
		end
	end

	return out
end

function getPositionByGUID(guidIn)
	local tmpObj = getObjectFromGUID(guidIn)
	return tmpObj.getPosition()
end

function getPositionByGUIDOffsetZ(guidIn, offsetZ)
	local tmpObj = getObjectFromGUID(guidIn)
	local pos = tmpObj.getPosition()
	pos["z"] = pos["z"] + offsetZ
	return pos
end

function getDeckFromZoneByGUID(guidIn)
	local deck = nil
	local deck_ct = 0
	local zone = getObjectFromGUID(guidIn)
	local object

	if zone then
		local inZone = zone.getObjects()
		for _, object in ipairs(inZone) do
			if object.tag == "Card" then
				deck_ct = 2
			elseif object.tag == "Deck" then
				deck = object
				deck_ct = deck_ct + 1
			end
		end
	end
	if deck_ct == 1 then
		return deck
	end
	return nil
end

function inTable(tableIn, valueIn)
	local value
	if tableIn then
		for _, value in pairs(tableIn) do
			if value == valueIn then
				return true
			end
		end
	end
	return false
end

function smartTableInsert(tableIn, valueIn)
	if not inTable(tableIn, valueIn) then
		table.insert(tableIn, valueIn)
	end
end

function versionInfo()
	local msg

	msg = _VERSION -- Lua info
	if MOD_NAME then
		msg = msg .. "\nMOD_NAME = " .. MOD_NAME
	else
		msg = msg .. "\nMOD_NAME = nil"
	end
	if UPDATE_VERSION then
		msg = msg .. "\nUPDATE_VERSION = " .. UPDATE_VERSION
	else
		msg = msg .. "\nUPDATE_VERSION = nil"
	end
	msg = msg .. "\nGlobal Lua length " .. string.len(Global.getLuaScript())

	return msg
end

function nullFunction()
	--nothing here
end

-- This allows outside objects to call any function from this code.
-- Global.call("callFunction", { fcn = "drawCards", params = {amountToDraw, color} })
function callFunction(packet)
    assert(type(_G[packet.fcn]) == "function", "No function named " .. packet.fcn .. " exists!")
    return table.pack(_G[packet.fcn](unpack(packet.params or {})))
end

function tableToString(tbl, indent)
	if not indent then indent = 0 end
	local out = ""

	for k, v in pairs(tbl) do
   	formatting = string.rep("  ", indent) .. k .. ": "
   	if type(v) == "table" then
      	out = out .. formatting .. "\n" .. tableToString(v, indent + 1)
   	elseif type(v) == "boolean" then
      	out = out .. formatting .. tostring(v) .. "\n"
   	else
			out = out .. formatting .. v .. "\n"
    end
  end

  return out
end

function generateAvatarImageUrl(steamId)
   return string.format("http://steam-tts.bclass.info/avatar/?i=%s&s=l", steamId)
end

function greyPlayer(color)
	if type(color) == "table" then
		color = color[1]
	end
	if inTable(GREY_PLAYABLE_COLORS, color) then
		return true
	else
		return false
	end
end

function getPlayerObj(color)
	if greyPlayer(color) then
		local playerFound = nil
		steamId = greyPlayerSteamIds[color]
		for _, player in ipairs(Player.getSpectators()) do
			if steamId == player.steam_id then
				playerFound = player
				break
			end
		end
		return playerFound
	else
		return Player[color]
	end
end

function getGreyColor(steamId)
	local colorFound = nil
 	for testColor, testSteamId in pairs(greyPlayerSteamIds) do
		if steamId == testSteamId then
			colorFound = testColor
			break
		end
	end
	return colorFound
end

--Returns a simple table with all objects and their container GUIDs
function getObjsFromZone(zoneGUID)
	local zoneObj = getObjectFromGUID(zoneGUID)
	local objs = zoneObj.getObjects()
	local returnTable = {}
	local deckTab = {}
	local deckGUID

	for k1,v1 in pairs(objs) do
		if v1.tag == "Card" then
			table.insert(returnTable, {
				name = v1.getName(),
				description = v1.getDescription(),
				deck_guid = nil,
				index = nil,
				guid = v1.getGUID()
			})
		elseif v1.tag == "Deck" then
			deckGuid = v1.getGUID()
			deckTab = v1.getObjects()
			for k2, v2 in pairs(deckTab) do
				table.insert(returnTable, {
					name = v2.nickname,
					description = v2.description,
					deck_guid = deckGuid,
					index = v2.index,
					guid = v2.guid
				})
			end
		end
	end
	return returnTable
end

function shufflePosition(objects)
	for i = 1, #objects - 1 do
		local j = math.random(i, #objects)
		local posI = objects[i].getPosition()
		local posJ = objects[j].getPosition()
		objects[i].setPosition(posJ)
		objects[j].setPosition(posI)
	end
end

function shuffleTable(tab)
   for i = 1, #tab - 1 do
      local j = math.random(i, #tab)
      tab[j], tab[i] = tab[i], tab[j]
   end
   return tab
end

function string:tokenize(sep)
    local sep, fields = sep or ":", {}
    local pattern = string.format("([^%s]+)", sep)
    self:gsub(pattern, function(c) fields[#fields+1] = c end)
    return fields
end

function string:titlecase()
	return string.upper(string.sub(self, 1, 1)) .. string.lower(string.sub(self, 2))
end

function bigBroadcast(msgIn, playerObjIn)
	local messageTable = string.tokenize(msgIn, "\n")

	for i=#messageTable, 1, -1 do
		playerObjIn:broadcast(messageTable[i])
	end
end

function getPlayerByName(playerName, playerList)
   local amountOfPlayersFound = 0
   local playerToReturn = nil

	if playerName then
	   for index, name in pairs(playerList) do
	   	if string.match(string.lower(playerList[index].steam_name), string.lower(playerName)) then
	         playerToReturn = playerList[index]
				amountOfPlayersFound = amountOfPlayersFound + 1
			end
		end

	   if amountOfPlayersFound == 1 then
			return playerToReturn
		end
	end

	return nil
end

function getPlayerByNameSteamID(playerNameSteamID, playerList)
	if playerNameSteamID then
		local playerFound = getPlayerByName(playerNameSteamID, playerList)
		if playerFound then
			return playerFound
		else
			for _, p in pairs(playerList) do
				if p.steam_id == playerNameSteamID then
					return p
				end
			end
		end
	end

	return nil
end

function smartBroadcastToColor(msg, playerColor, msgColor)
	if greyPlayer(playerColor) then
		local player = getPlayerObj(playerColor)
		if player then
			player.broadcast(msg, msgColor)
		end
	else
		broadcastToColor(msg, playerColor, msgColor)
	end
end

-- Bundled source SecretHitlerCE/common.ttslua
