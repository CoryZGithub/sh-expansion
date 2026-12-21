-- Standalone practice save only. No normal game, player lookup, or score submission.
local source,scene,started
local tag='SHX Solo Sandbox'
local DRAW_ZONE_GUID='practice'
local LIBERALPOLICY_STRING,FASCISTPOLICY_STRING,GREYPOLICY_STRING='Liberal Policy','Fascist Policy','Grey Policy'
local gold={1,0.86,0.55}
local stage
local function hint(text) UI.setValue('soloHint',text) end
local function warn(_,text) hint(text) end

local function alone(p)
    return p and p.host and p.seated and p.color~='Black' and p.color~='Grey' and #Player.getPlayers()==1
end

local function seat(color)
    if not scene or color~=scene.owner then return end
    local p=Player[color]
    if alone(p) and p.steam_id==scene.id then return p end
end

local function owner(p)
    return p and seat(p.color) and p.steam_id==scene.id
end

local function label(text)
    scene.card.editButton({index=0,label=text,width=#text>7 and 1140 or 870})
end

local function action(text,fn)
    label(text)
    scene.next=fn
end

local function ask(color,title,choices,accept)
    scene.prompt={choices=choices,accept=accept}
    UI.setValue('soloWho',color=='Guest' and 'PRACTICE GUEST' or 'YOUR CHOICE')
    UI.setValue('soloPrompt',title)
    for i=1,3 do
        UI.setAttribute('soloPick'..i,'active',tostring(choices[i]~=nil))
        UI.setAttribute('soloPick'..i,'text',choices[i] or '')
    end
    UI.setAttribute('shxSoloChoices','active','true')
end

-- Bind the board's original Oracle code exclusively to this disposable deck.
local function getDeckFromZoneByGUID(id)
    if scene and id==DRAW_ZONE_GUID and scene.deck and not scene.deck.isDestroyed() then return scene.deck end
end
local function receiptSeat() return nil end
local function privateViewers(_,color) return color end
local function greyPlayer() return false end
local function announce() hint('Play again to check the new order.') end
-- @oracle

local function clear()
    clearOracle()
    for _,o in ipairs(getObjectsWithTag(tag)) do o.destruct() end
    started,scene=false,nil
    for _,id in ipairs({'shxSandbox','shxSoloChoices'}) do
        UI.setAttribute(id,'active','false')
        UI.setAttribute(id,'visibility',' ')
    end
    UI.setAttribute('soloHome','active','true')
end

local function piece(row,x,down,z)
    local data={}
    for k,v in pairs(row) do data[k]=v end
    data.Tags,data.Locked,data.Hands,data.Grid,data.Snap={tag},true,false,false,false
    data.DragSelectable,data.Sticky,data.HideWhenFaceDown=false,false,true
    local o=spawnObjectJSON({json=JSON.encode(data),position={x,1.5,z or 0},
        rotation={0,180,down and 180 or 0},sound=false})
    o.interactable=false
    return o
end

local function flip(card,down) card.setRotation({0,180,down and 180 or 0}) end

local function pick(list,n)
    local pool,result={},{}
    for _,item in ipairs(list) do pool[#pool+1]=item end
    for i=1,n do result[i]=table.remove(pool,math.random(#pool)) end
    return result
end

local function chooseAbility(color,prompt,options,done)
    local names={}
    for i,c in ipairs(options) do names[i]=c.Nickname end
    ask(color,prompt,names,function(_,i) done(options[i],i) end)
end

local function policy(id)
    return {Name='Card',CardID=id,CustomDeck={['102']=source.policy},
        Description=id==10200 and LIBERALPOLICY_STRING or FASCISTPOLICY_STRING,
        Transform={posX=0,posY=1,posZ=0,rotX=0,rotY=180,rotZ=0,scaleX=1.5,scaleY=1,scaleZ=1.5}}
end

local function stack(x)
    -- Start with different faces at 1 and 4. Assign IDs before the first draw
    -- so the live swap can verify the full order, including the untouched cards.
    local ids={10200,10201,10201,10201,10200,10200,10201,10201}
    local cards={}
    for i,id in ipairs(ids) do
        cards[i]=policy(id)
        cards[i].GUID=string.format('a0ab%02d',i)
    end
    scene.deck=piece({Name='Deck',Nickname='Practice policies',Transform=cards[1].Transform,
        CustomDeck=cards[1].CustomDeck,DeckIDs=ids,ContainedObjects=cards},x,true)
end

local function peek()
    oracle(scene.owner,scene.owner)
    action('Play',peek)
end

-- Each scene stages the missing situation with real card faces. The host
-- can exercise every outcome without a second connection or a live game.
local trials={}

function trials.Oracle()
    stack(2.4)
    hint('Click Play to compare policies 1 and 4.')
    action('Play',peek)
end

function trials.Pactmaker()
    hint('You and Guest each place a hidden artifact.')
    action('Play',function()
        local cards=pick(source.artifacts,2)
        local a,b=piece(cards[1],0.6,true),piece(cards[2],5.1,true)
        hint('One on you, one on Guest. Reveal to check both.')
        action('Reveal',function()
            flip(a,false) flip(b,false)
            hint('Left is on you. Right is on Guest.')
        end)
    end)
end

function trials.Runoff()
    hint('Alex and Blake lost the vote. The tracker is at 1.')
    action('Play',function()
        ask(scene.owner,'Keep Alex as President. Choose a new Chancellor.',
            {scene.owner,'Casey','Drew'},function(chosen)
                ask(scene.owner,'Alex and '..chosen..'  •  Revote',{'Pass','Fail'},function(result)
                    local won=result=='Pass'
                    piece(source.votes[won and 'Yes' or 'No'],2.4)
                    hint(won and 'Passed. Tracker stays at 1.' or 'Failed. Tracker advances once to 2.')
                end)
            end)
    end)
end

function trials.Blackmailer()
    local effect,ballot
    local function demand(round)
        ask(scene.owner,'Round '..round..' of 3  •  Demand a vote',{'Upvote','Downvote'},function(vote)
            ask('Guest','You were told to '..vote:lower()..'. Choose your vote.',{'Upvote','Downvote'},function(answer)
                if ballot then ballot.destruct() end
                ballot=piece(source.votes[answer=='Upvote' and 'Yes' or 'No'],5.1)
                local result=vote==answer and 'Guest complied.' or 'Guest owes you an ability.'
                if round==3 then
                    effect.destruct()
                    hint(result..' Effect ended.')
                else
                    hint(result..' Click Next for round '..(round+1)..'.')
                    action('Next',function() demand(round+1) end)
                end
            end)
        end)
    end
    hint('Give Guest the three-round Blackmailed effect.')
    action('Play',function()
        effect=piece(source.blackmailed,0.6)
        demand(1)
    end)
end

function trials.Conspirator()
    hint('You control both votes. Place yours first.')
    action('Play',function()
        ask(scene.owner,'Place your vote face down',{'Yes','No'},function(first)
            local a=piece(source.votes[first],0.6,true,2.9)
            ask('Guest','Place the second vote',{'Yes','No'},function(second)
                local b=piece(source.votes[second],5.1,true,2.9)
                action('Reveal',function()
                    flip(a,false) flip(b,false)
                    if first=='No' and second=='No' then
                        return hint('Two No votes. Neither gets a reward.')
                    end
                    local function award(who,options,thenDo)
                        chooseAbility(who,'Keep one free ability',options,function(c)
                            piece(c,who=='Guest' and 5.1 or 0.6,true,-2.9)
                            hint(who..' gets '..c.Nickname..' for free.')
                            if thenDo then thenDo() end
                        end)
                    end
                    if first==second then
                        local four=pick(source.abilities,4)
                        award(scene.owner,{four[1],four[2]},function() award('Guest',{four[3],four[4]}) end)
                    else
                        local winner=first=='No' and scene.owner or 'Guest'
                        ask(winner,'One No vote. Choose your reward.',{'Steal an ability','Draw three'},function(reward)
                            local n=reward=='Draw three' and 3 or 2
                            if n==2 then hint('Choose from the Yes player’s unused abilities.') end
                            award(winner,pick(source.abilities,n))
                        end)
                    end
                end)
                hint('Both votes are down. Click Reveal.')
            end)
        end)
    end)
end

function trials.Smuggler()
    stack(-7.7)
    local hand={}
    for i,id in ipairs({10201,10200,10201}) do hand[i]=piece(policy(id),1.2+(i-1)*4) end
    hint('You are President. Stash a policy from the draw.')
    action('Play',function()
        ask(scene.owner,'Stash one policy',{'1   Fascist','2   Liberal','3   Fascist'},function(_,i)
            local tile=hand[i]
            for j,o in ipairs(hand) do if j~=i then o.destruct() end end
            flip(tile,true)
            tile.setPosition(scene.card.positionToWorld({0,0.2,-0.61}))
            hint('Next vote. Click Release to put it on top.')
            action('Release',function()
                tile.setLock(false)
                tile.interactable=true
                scene.deck.putObject(tile,0)
                hint('Click Check to see the new order with Oracle.')
                action('Check',peek)
            end)
        end)
    end)
end

function trials.Wager()
    local function bet()
        ask(scene.owner,'Bet on the next policy',{'Liberal','Fascist'},function(side)
            ask(scene.owner,'What did the government enact?',{'Liberal','Fascist','No policy'},function(outcome)
                if outcome==side then
                    local pair=pick(source.abilities,2)
                    chooseAbility(scene.owner,'You won. Pick the free card.',pair,function(card,i)
                        piece(card,0.6,true)
                        piece(pair[3-i],5.1)
                        hint(card.Nickname..' is free. The other stays in hand.')
                    end)
                elseif outcome=='No policy' then
                    hint('No policy. Wager is free to play again.')
                    action('Replay',bet)
                else
                    piece(source.unpopular,1.6)
                    hint('Wrong bet. Unpopular starts next round.')
                end
            end)
        end)
    end
    hint('Bet on a policy, then try any outcome.')
    action('Play',bet)
end

function trials.Scavenger()
    local pair=pick(source.abilities,2)
    local cards={piece(pair[1],0.6,true),piece(pair[2],5.1,true)}
    hint('Guest died with two unused abilities. Take one.')
    action('Play',function()
        chooseAbility(scene.owner,'Take one as a free ability',pair,function(card,i)
            cards[3-i].destruct()
            cards[i].setPosition({1,1.5,0})
            hint('You took '..card.Nickname..' as a free ability.')
        end)
    end)
end

function trials.Benefactor()
    local target=pick(source.abilities,1)[1]
    piece(target,0.5)
    hint('Guest revealed '..target.Nickname..'. Add an enchantment.')
    action('Play',function()
        local scroll=pick(source.scrolls,1)[1]
        piece(scroll,5)
        hint('Equipped '..scroll.Nickname:gsub('Enchantment: ','')..' on '..target.Nickname..'.')
    end)
end

stage=function(player,name)
    clear()
    scene={owner=player.color,id=player.steam_id,name=name}
    started=true
    UI.setAttribute('soloHome','active','false')
    UI.setAttribute('shxSandbox','visibility',scene.owner)
    UI.setAttribute('shxSoloChoices','visibility',scene.owner)
    UI.setAttribute('shxSandbox','active','true')
    for key in pairs(trials) do
        UI.setAttribute('solo'..key,'colors',key==name and '#E8C28B|#FFDBA7|#CEA471|#9B896F'
            or '#245148|#356D60|#163831|#1D3934')
        UI.setAttribute('solo'..key,'textColor',key==name and '#201B15' or '#FFF2DB')
    end
    local x=({Oracle=-2.4,Smuggler=-3,Runoff=-2.4})[name] or -4.4
    scene.card=piece(source.prints[name],x)
    scene.card.interactable=true
    scene.card.createButton({function_owner=Global,click_function='shxCardClick',label='Play',
        position={0,0.71,1.34},scale={0.54,0.54,0.54},width=870,height=185,font_size=139,
        color={0.085,0.065,0.10,1},font_color=gold,tooltip='Try '..name})
    trials[name]()
    local distance=({Oracle=9.5,Runoff=9.5,Smuggler=16,Conspirator=14})[name] or 12
    player.lookAt({position={0,1.5,0},distance=distance,pitch=89,yaw=0})
end

function shxCardClick(card,color)
    if not seat(color) or card~=scene.card or scene.prompt then return end
    if not scene.next then return stage(Player[color],scene.name) end
    local nextAction=scene.next
    scene.next=nil
    label('Reset')
    nextAction()
end

function shxSandboxAction(player,_,id)
    if not owner(player) then return end
    if id=='soloExit' then return clear() end
    local name=id:match('^solo(%a+)$')
    if name=='Reset' then name=scene.name end
    if trials[name] then return stage(player,name) end
    local i=tonumber(id:match('^soloPick([123])$'))
    local q=scene.prompt
    if not q or not i or not q.choices[i] then return end
    scene.prompt=nil
    UI.setAttribute('shxSoloChoices','active','false')
    q.accept(q.choices[i],i)
end

function startSolo(player)
    if scene or not player.host then return end
    if #Player.getPlayers()~=1 then
        return player.broadcast('Open this practice save in Singleplayer.',gold)
    end
    if not alone(player) then
        return player.broadcast('Choose a player seat such as White, then click Solo Sandbox.',gold)
    end
    stage(player,'Oracle')
end

function onSave()
    return JSON.encode(source)
end

function onLoad(saved)
    source=JSON.decode(saved)
    clear()
    Wait.time(function()
        if scene and not seat(scene.owner) then clear() end
    end,0.5,-1)
end
