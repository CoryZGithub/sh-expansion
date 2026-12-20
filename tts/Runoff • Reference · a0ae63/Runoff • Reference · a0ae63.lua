-- Installed only on the Runoff reference in the local Hotseat Practice save.
-- Startup deals a fresh game. Reloading a round already in progress preserves it.
local function localSeats()
    local seats = getSeatedPlayers()
    if #seats ~= 10 or #Player.getPlayers() ~= 10 then return false end
    local id = Player[seats[1]].steam_id
    for _,color in ipairs(seats) do
        if Player[color].steam_id ~= id or not Player[color].host then return false end
    end
    return true
end

local function invoke(name,...)
    return Global.call('callFunction',{fcn=name,params={...}})[1]
end

local function extended()
    return getObjectFromGUID('a0ae66') ~= nil
end

local function nine()
    return getObjectFromGUID('a0ae69') ~= nil
end

-- Only lay out actual ballots. Counting, placards, and tracker changes run
-- through exactly the same election code as a multiplayer vote.
local casting = false
local function testVote(color,pass)
    if not localSeats() or color ~= Turns.turn_color then return end
    if casting or not Global.call('runoffBeforeVoting') then
        return Player[color].broadcast('Wait for ballots or finish the round.')
    end
    if pass and not nine() and not Global.call('runoffRevoting') then
        return Player[color].broadcast('Play Runoff first.')
    end
    local pres,chan = Global.call('getPres'),Global.call('getChan')
    if not pres or not chan then return Player[color].broadcast('Check both placards.') end
    local nominate = pres == chan
    if nominate then chan = Global.call('nextPres',pres) end
    local ballots = {}
    local status = Global.getTable('playerStatus')
    local jaIds,neinIds = Global.getTable('jaCardGuids'),Global.getTable('neinCardGuids')
    for _,seat in ipairs(Global.getTable('players')) do
        local ja,nein = getObjectFromGUID(jaIds[seat]),getObjectFromGUID(neinIds[seat])
        local hand = {}
        for _,card in ipairs(Player[seat].getHandObjects()) do hand[card.getGUID()] = true end
        if not ja or not nein or ja.held_by_color or nein.held_by_color
            or not hand[jaIds[seat]] or not hand[neinIds[seat]] then
            return Player[color].broadcast('Return both ballots to every hand first.')
        end
        if (status[seat] or 1)<=3 then
            -- Put the nominees first so both support their ticket when possible.
            local index = (seat == pres or seat == chan) and 1 or #ballots+1
            table.insert(ballots,index,{seat=seat,ja=ja,nein=nein})
        end
    end
    if #ballots == 0 then return Player[color].broadcast('No eligible voters.') end
    local half = math.floor(#ballots/2)
    local yes = pass and half+1 or math.min(2,half)
    casting = true
    Wait.time(function() casting=false end,1.5)
    if nominate then
        invoke('forceObjectToPlayer',getObjectFromGUID('7dba7e'),chan,
            {forward=11,right=0,up=0,forceHeight=2.5},{x=0,y=0,z=0})
    end
    for i,ballot in ipairs(ballots) do
        invoke('forceObjectToPlayer',i<=yes and ballot.ja or ballot.nein,ballot.seat,{forward=12,right=-6,up=0,forceHeight=2.4},
            {x=0,y=180,z=180})
    end
    Global.call('createVoteWait')
end

function shPracticeFail(_,color) testVote(color,false) end
function shPracticePass(_,color) testVote(color,true) end

-- Local fixtures for the three v4 plays. Neither action spends a card.
function shPracticeTicket(_,color)
    if not localSeats() or color~=Turns.turn_color or not nine() or casting
        or not Global.call('runoffBeforeVoting') or Global.call('runoffRevoting') then return end
    local pres,chan = invoke('nextPres',color),nil
    if not pres then return end
    chan=invoke('nextPres',pres)
    if not chan or chan==color or chan==pres then return end
    Global.call('shxNoPolicy',true)
    invoke('forceObjectToPlayer',getObjectFromGUID('4d3d8f'),pres,{forward=11,right=0,up=0,forceHeight=2.4},{x=0,y=0,z=0})
    invoke('forceObjectToPlayer',getObjectFromGUID('7dba7e'),chan,{forward=11,right=0,up=0,forceHeight=2.4},{x=0,y=0,z=0})
    broadcastToAll(pres..' → '..chan)
end

function shPracticeDeath(_,color)
    if not localSeats() or color~=Turns.turn_color or not nine() or casting or Global.call('shxBlackmailDue') then return end
    local status=Global.getTable('playerStatus')
    if not status.Red then return end
    status.Red = status.Red==5 and 1 or 5
    Global.setTable('playerStatus',status)
    Global.call('refreshStatusButtons')
    broadcastToAll(status.Red==5 and 'Red died.' or 'Red is back.')
end
function shPracticeReceipt(_,color)
    if localSeats() and color == Turns.turn_color then Global.call('shxMyPactmakerDraws',color) end
end

function shPracticeReply(_,color,alt)
    if localSeats() and color == Turns.turn_color then
        Global.call('shxToolAbility',{name=alt and 'Clear' or 'Reply',helper=color})
    end
end

-- Simulate only the election result. The presidential draw uses the live deck
-- and the usual three-card hand. Never run this in a multiplayer session.
local practiceOwner = nil
function shPracticeDeal(_,color)
    if not localSeats() or color ~= Turns.turn_color then return end
    if practiceOwner or casting or not Global.call('runoffBeforeVoting')
        or Global.call('runoffPending') or Global.call('runoffRevoting') then
        return Player[color].broadcast('Finish the current hand or vote first.')
    end
    local deck = invoke('getDeckFromZoneByGUID','6463d3')
    if not deck or deck.getQuantity()<3 then return end
    local pres,chan = getObjectFromGUID('4d3d8f'),getObjectFromGUID('7dba7e')
    local nextSeat = invoke('nextPres',color)
    if not pres or not chan or not nextSeat then return end
    practiceOwner = color
    invoke('forceObjectToPlayer',pres,color,{forward=11,right=0,up=0,forceHeight=2.4},{x=0,y=0,z=0})
    invoke('forceObjectToPlayer',chan,nextSeat,{forward=11,right=0,up=0,forceHeight=2.4},{x=0,y=0,z=0})
    if nine() then Global.call('shxNoPolicy',true) end
    Global.call('shxEndElection')
    Global.setVar('votePassed',true)
    Global.setVar('disableVote',true)
    Global.setVar('blockDraw',false)
    invoke('drawThree',getObjectFromGUID('c09dbd'),color)
end

-- Put the unplayed tiles on the bottom without triggering a shuffle.
-- A stashed policy stays on Smuggler for the next pre-vote window.
function shPracticeFinish(_,color)
    if not localSeats() or color ~= Turns.turn_color then return end
    if color ~= practiceOwner then return Player[color].broadcast('Use Deal 3 as this seat first.') end
    local deck = invoke('getDeckFromZoneByGUID','6463d3')
    if not deck or not deck.is_face_down then return end
    local hand = {}
    for _,o in ipairs(Player[color].getHandObjects()) do
        if invoke('isPolicyCard',o) then table.insert(hand,o) end
    end
    if #hand<2 or #hand>3 then return Player[color].broadcast('Check the policy hand.') end
    if nine() then Global.call('shxNextGovernment') end
    Global.call('shxEndElection')
    for _,tile in ipairs(hand) do
        tile.setRotation({0,180,180})
        deck.putObject(tile,deck.getQuantity())
    end
    Global.setVar('lastDrawCt',deck.getQuantity())
    Global.setVar('votePassed',false)
    Global.setVar('disableVote',false)
    Global.setVar('blockDraw',false)
    practiceOwner = nil
end

local function focusCards(color)
    if localSeats() and color and Turns.turn_color == color then
        if nine() then
            Player[color].lookAt({position={0,1,19.35},distance=21.2,pitch=89,yaw=0})
        elseif extended() then
            Player[color].lookAt({position={0,1,19.14},distance=18.3,pitch=88,yaw=0})
        else
            Player[color].lookAt({position={0,1,20.55},distance=12.7,pitch=85,yaw=0})
        end
    end
end

function onPlayerTurn(player)
    local color = player.color
    Wait.time(function() focusCards(color) end,0.6)
end

function shPracticeTool(_,color)
    local tool = getObjectFromGUID('a44a3c')
    if tool and localSeats() and color == Turns.turn_color then
        Player[color].lookAt({position=tool.getPosition(),distance=28,pitch=88,yaw=(tool.getRotation().y+180)%360})
    end
end

local function controls()
    if not localSeats() then return end
    local panel = getObjectFromGUID('c09dbd')
    local tool = getObjectFromGUID('a44a3c')
    if not panel or not tool then return end
    local six = extended()
    local function add(label,action,x,background,tip)
        panel.createButton({label=label,click_function=action,function_owner=self,
            position=panel.positionToLocal({x,1.06,18}),width=nine() and 1920 or six and 1750 or 2030,height=460,
            tooltip=tip or '',
            font_size=six and 210 or 232,
            scale={0.86,0.86,0.86},color=background,font_color={1,0.96,0.88}})
    end
    if nine() then
        add('Tool','shPracticeTool',16,{0.18,0.21,0.24})
        add('My draws','shPracticeReceipt',12,{0.22,0.19,0.31})
        add('Reply','shPracticeReply',8,{0.08,0.36,0.33})
        add('Deal 3','shPracticeDeal',4,{0.14,0.26,0.43})
        add('Finish hand','shPracticeFinish',0,{0.14,0.26,0.43})
        add('Nominate','shPracticeTicket',-4,{0.35,0.25,0.10},'Seat the next two players so you can play Wager')
        add('Fail vote','shPracticeFail',-8,{0.43,0.15,0.13})
        add('Pass vote','shPracticePass',-12,{0.09,0.32,0.26},'Works on a normal vote or a Runoff')
        add('Red dies','shPracticeDeath',-16,{0.27,0.16,0.31},'Click again to revive Red')
    elseif six then
        add('Tool','shPracticeTool',11.1,{0.18,0.21,0.24})
        add('My draws','shPracticeReceipt',7.4,{0.22,0.19,0.31})
        add('Reply','shPracticeReply',3.7,{0.08,0.36,0.33})
        add('Deal 3','shPracticeDeal',0,{0.14,0.26,0.43})
        add('Finish hand','shPracticeFinish',-3.7,{0.14,0.26,0.43})
        add('Fail vote','shPracticeFail',-7.4,{0.43,0.15,0.13})
        add('Pass revote','shPracticePass',-11.1,{0.09,0.32,0.26})
    else
        add('Tool','shPracticeTool',6.45,{0.18,0.21,0.24})
        add('My draws','shPracticeReceipt',2.15,{0.22,0.19,0.31})
        add('Fail vote','shPracticeFail',-2.15,{0.43,0.15,0.13})
        add('Pass revote','shPracticePass',-6.45,{0.09,0.32,0.26})
    end
    tool.addContextMenuItem('Practice cards',focusCards)
    focusCards(Turns.turn_color)
end

local function startPractice()
    if not localSeats() then return end
    if Global.getVar('started') then return controls() end
    local deck,setup = getObjectFromGUID('a0f25c'),getObjectFromGUID('39d283')
    if not deck or not setup then return end
    local ids = {'a0ac61','a0ac62','a0ac63'}
    if extended() then ids = {'a0ac64','a0ac65','a0ac66','a0ac61','a0ac62','a0ac63'} end
    if nine() then ids = {'a0ac67','a0ac68','a0ac69','a0ac64','a0ac65','a0ac66','a0ac61','a0ac62','a0ac63'} end
    local available = {}
    for _,card in ipairs(deck.getObjects()) do available[card.guid] = true end
    for _,id in ipairs(ids) do if not available[id] then return end end
    for i,id in ipairs(ids) do
        local x = #ids==9 and (i-5)*4 or #ids==6 and (i-3.5)*4.35 or (i-2)*6
        deck.takeObject({guid=id,position={x,2.4,21.75},rotation={0,180,0},smooth=false,
            callback_function=function(card)
                if card.getStateId()==1 then card.setState(2) end
            end})
    end
    Wait.condition(controls,function() return Global.getVar('started') == true end,30)
    invoke('setupStart',setup,Turns.turn_color)
end

function onSave() return practiceOwner or '' end

function onLoad(saved)
    if Global.getVar('shxStaging') then return end
    if saved and saved~='' then practiceOwner = saved end
    -- Assigning all ten seats can take longer than the deal itself.
    Wait.condition(startPractice,function()
        return localSeats() and Turns.turn_color ~= nil and Turns.turn_color ~= ''
            and Global.getTable('options') ~= nil
    end)
end
