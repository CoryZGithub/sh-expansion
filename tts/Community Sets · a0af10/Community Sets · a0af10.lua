-- Community Sets. This object owns the side panel and each seat's private book.
-- No Global HUD replacement, change to the normal deal, or hidden-hand reads.
local ABILITIES, EFFECTS = 'a0f25c', 'c66a7a'
local zoneFor = {[ABILITIES]='eea120', [EFFECTS]='374a16'}
local counterFor = {[ABILITIES]='b525aa', [EFFECTS]='4738c3'}
local config, featured
local pools = {}
local books, refs = {}, {}
local busy, locked = false, false
local render, refresh, openBook, closeBook, updateReference

local function setupEnded()
    if locked or (config and config.drafted) or Global.getVar('started') or #(Global.getTable('players') or {}) >= 5 then return true end
    local draft = getObjectFromGUID('f6877f')
    return draft and (draft.getVar('draftStarted') or #(draft.getTable('seatedTable') or {}) >= 2) or false
end

local function editor(player)
    return player and (player.host or player.admin) and not setupEnded()
end

local function hint(player, message)
    if player then player.broadcast(message, {0.98,0.83,0.55}) end
end

local function included(set, card)
    return set.enabled and not card.out
end

-- A version is an alternate print in the same slot. Both of its physical
-- states still mean plain face / Play. A reader's preview never enters config.
local function version(card, id)
    if id then
        for _,other in ipairs(card.versions or {}) do
            if other.id==id then return other end
        end
    end
    return card
end

local function chosen(card) return version(card,card.selected) end

local function nextVersion(card, current)
    if current == card then return card.versions[1] end
    for i,other in ipairs(card.versions) do
        if current==other then return card.versions[i+1] or card end
    end
end

local function number(card, print)
    local n = 1 + #(card.versions or {})
    for i,other in ipairs(card.versions or {}) do if other==print then return n-i end end
    return n
end

-- Called by both State 2 and the Expansion Tool. Older albums have no versions.
function galleryVersion(args)
    if not config then return end
    for _,set in ipairs(config.sets) do
        for _,card in ipairs(set.cards) do
            if card.id==args.id and card.versions then return chosen(card).id end
        end
    end
end

function galleryPiece(args)
    local piece = config and config.pieces[args.id]
    return piece and piece.raw
end

-- Artifacts can be in the pool without their set's abilities. Optional effects
-- follow their source print. Core support cards stay in Player Effects.
local function append(a,b)
    for _,v in ipairs(b or {}) do a[#a+1]=v end
    return a
end

local function controls(set)
    return append(append({},set.cards),set.artifacts)
end

local function count(set)
    local n=0
    for _,card in ipairs(controls(set)) do if included(set,card) then n=n+1 end end
    return n
end

local function selection()
    local result,seen={[ABILITIES]={},[EFFECTS]=append({},config.base[EFFECTS])},{}
    if pools.standard then
        for _,pool in ipairs({pools.standard,pools.players}) do
            for _,row in ipairs(pool.cards) do
                if not row.out then table.insert(result[ABILITIES],row) end
            end
        end
    else
        append(result[ABILITIES],config.base[ABILITIES])
    end
    for _,set in ipairs(config.sets) do
        for _,card in ipairs(controls(set)) do
            if included(set,card) then
                local print=chosen(card)
                if card.kind~='Artifact' then table.insert(result[ABILITIES],print) end
                for _,key in ipairs(print.uses or {}) do
                    local piece=config.pieces[key]
                    if not piece.core and not seen[key] then
                        seen[key]=true
                        table.insert(result[EFFECTS],piece)
                    end
                end
            end
        end
    end
    return result
end

local function sameCards(a, b)
    if #a ~= #b then return false end
    for i,c in ipairs(a) do if c ~= b[i] then return false end end
    return true
end

-- Keep templates out of the saved config. Decode each print once, using
-- the numeric sheet and state keys returned by TTS's native getData().
local templates = {}
local function cardData(entry)
    if not templates[entry] then
        local card = JSON.decode(entry.raw)
        local function numericKeys(map)
            local result = {}
            for key,value in pairs(map) do result[tonumber(key)] = value end
            return result
        end
        card.CustomDeck = numericKeys(card.CustomDeck)
        if card.States then
            card.States = numericKeys(card.States)
            for _,state in pairs(card.States) do state.CustomDeck = numericKeys(state.CustomDeck) end
        end
        templates[entry] = card
    end
    return templates[entry]
end

-- Match the physical cards as a multiset. A card's other state carries the
-- original GUID when State 2 is showing. Never accept a name on its own.
local deckNames = {[ABILITIES]='Abilities',[EFFECTS]='Player Effects'}
local function plain(name)
    return ((name or ''):gsub('%[%x%x%x%x%x%x%]',''):gsub('%[%-%]',''))
end

local function setupStack(id)
    local label=deckNames[id]
    local zone=getObjectFromGUID(zoneFor[id])
    local deck,loose
    if not zone then return nil,label..' setup area is missing. Reload the setup save.' end
    for _,o in ipairs(zone.getObjects()) do
        if o.tag=='Card' then loose=o
        elseif o.tag=='Deck' then
            if deck then return nil,'Combine the stacks on the '..label..' spot into one deck.' end
            deck=o
        end
    end
    if loose then
        local name=plain(loose.getName())
        if name=='' then name='A loose card' end
        return nil,name..' is loose on the '..label..' spot. Stack it or move it clear.'
    end
    if not deck or deck.held_by_color then return nil,'Return the '..label..' deck to its setup spot.' end
    if deck.getName()=='Players' then return nil,'Move the blue Players deck off the '..label..' spot.' end
    return deck
end

local function checkDeck(id,selected,drafted)
    local deck,reason=setupStack(id)
    if not deck then return nil,reason end
    local label=deckNames[id]
    local original=deck.getData()
    local expected,seen,order={},{},{}
    for _,row in ipairs(selected) do
        local name=row.nickname or (row.raw and cardData(row).Nickname) or row.name
        local key=row.guid..'/'..name
        expected[key]=expected[key] or {}
        table.insert(expected[key],row)
    end
    local ordered,extra=true,nil
    for i,card in ipairs(original.ContainedObjects) do
        local function match(guid)
            local queue=guid and card.Nickname and expected[guid..'/'..card.Nickname]
            if queue and #queue>0 then return table.remove(queue,1) end
        end
        local row=match(card.GUID)
        if not row then
            for _,other in pairs(card.States or {}) do
                if other.Nickname==card.Nickname then row=match(other.GUID) end
                if row then break end
            end
        end
        if row then
            seen[row]=card
            order[i]=row
            if row~=selected[i] then ordered=false end
        else
            extra=extra or plain(card.Nickname)
        end
    end
    local missing,n=nil,0
    for _,row in ipairs(selected) do
        if not seen[row] and not (drafted and drafted[row.guid]) then
            missing=missing or plain(row.name)
            n=n+1
        end
    end
    if missing then
        if n==1 then return nil,missing..' is missing from '..label..'. Return it to the deck.' end
        return nil,'Return '..missing..' and '..(n-1)..' more cards to '..label..'.'
    end
    if extra then
        if extra=='' then extra='the unnamed card' end
        return nil,'Remove '..extra..' from '..label..'. Use the album to add cards.'
    end
    return {deck=deck,restore=original,seen=seen,order=order,ordered=ordered}
end

-- Page 2 uses the same setup window and permissions as the album. Only a
-- deliberate opt-out is saved, so older tables still check both stacks.
function galleryDeckCheck()
    if config and not setupEnded() then return config.skipDeckCheck and 'OFF' or 'ON' end
end

function galleryToggleDeckCheck(color)
    local player=Player[color]
    if not editor(player) then
        hint(player,setupEnded() and 'The deck is locked for this game.' or 'Only the host or a promoted player can change deck checks.')
        return
    end
    if not config or busy then return hint(player,'Wait for the decks to settle and try again.') end
    config.skipDeckCheck=not config.skipDeckCheck or nil
    hint(player,config.skipDeckCheck and 'Deck check OFF. Start and Start Draft will use the cards in the stack, even if they differ from the album.'
        or 'Deck check ON. Start and Start Draft will check both decks against the album.')
end

-- Start and Start Draft call this before changing seats, settings or zones.
-- Only the caller gets the result. Nothing is taken from a hand or auto-filled.
local draftKeys={}
function galleryValidate(args)
    if not config or busy then return 'Wait for the decks to settle and try again.' end
    if args.draft and setupEnded() then return 'The draft or game has already started.' end
    -- TTS turns the last remaining card into a loose object. Even a manual
    -- deal needs one usable ability stack that will survive all the draws.
    local required=args.draws+2
    if config.skipDeckCheck then
        if args.draws>0 then
            local deck,reason=setupStack(ABILITIES)
            if not deck then return reason end
            if deck.getQuantity()<required then return 'Need '..required..' cards in the Abilities stack for this setup.' end
        end
        return true
    end
    local selected=selection()
    local keys=args.draft and {}
    for _,id in ipairs({ABILITIES,EFFECTS}) do
        local live,reason=checkDeck(id,selected[id],id==ABILITIES and config.drafted)
        if not live then return reason end
        if id==ABILITIES then
            if #live.order<required then
                return 'Need '..required..' abilities for this setup. Include '..(required-#live.order)..' more in the album.'
            end
            if keys then
                for row,card in pairs(live.seen) do keys[card.GUID]=row.guid end
            end
        end
    end
    if keys then draftKeys=keys end
    return true
end

-- The normal Start follows a draft. Only cards actually dealt in that
-- draft are allowed to be absent. A returned card may be in the stack.
function galleryDrafted(guids)
    local draft=getObjectFromGUID('f6877f')
    -- Manual decks have no album keys, but a completed draft still locks setup.
    if not draft or #(draft.getTable('seatedTable') or {})<2 then return end
    if not config.skipDeckCheck and not next(draftKeys) then return end
    config.drafted={}
    for _,guid in ipairs(guids) do
        if draftKeys[guid] then config.drafted[draftKeys[guid]]=true end
    end
    draftKeys={}
end

local function prepare(id, live, after)
    -- Keep exact live states, ordering and scripts. New cards use the saved
    -- print. A shuffled pile retains the relative order of all surviving cards.
    local data, cards, ids, sheets = {}, {}, {}, {}
    for k,v in pairs(live.restore) do data[k]=v end
    local function append(card)
        local sheet=math.floor(card.CardID/100)
        local face=assert(card.CustomDeck[sheet], 'Missing sheet')
        assert(not sheets[sheet] or (sheets[sheet].FaceURL==face.FaceURL and
            sheets[sheet].BackURL==face.BackURL), 'Conflicting sheet')
        cards[#cards+1]=card
        ids[#ids+1]=card.CardID
        sheets[sheet]=face
    end
    if not live.ordered then
        local keep={}
        for _,row in ipairs(after) do keep[row]=true end
        for _,row in ipairs(live.order) do if keep[row] then append(live.seen[row]) end end
    end
    for _,row in ipairs(after) do
        if not live.seen[row] then append(cardData(row))
        elseif live.ordered then append(live.seen[row]) end
    end
    data.ContainedObjects,data.DeckIDs,data.CustomDeck=cards,ids,sheets
    return {id=id,deck=live.deck,restore=live.restore,replacement=data,size=#ids}
end

local function replaceDeck(change, data)
    if change.deck then change.deck.destruct() end
    change.deck = nil
    change.deck = spawnObjectData({data=data, sound=false})
    -- TTS may give a reassembled stack a fresh GUID. Match the actual stack
    -- we just validated, including when restoring it after a failed spawn.
    assert(change.deck and change.deck.getGUID() == data.GUID, 'Could not restore deck ID')
    assert(change.deck.getQuantity() == #data.DeckIDs, 'Unexpected deck size')
end

local function apply(before, after)
    if #after[ABILITIES]<2 then return false,'Keep at least two abilities in the stack so it remains a deck.' end
    local changes = {}
    for _,id in ipairs({ABILITIES, EFFECTS}) do
        if not sameCards(before[id], after[id]) then
            local live,reason = checkDeck(id, before[id])
            if not live then return false,reason end
            table.insert(changes, prepare(id, live, after[id]))
        end
    end
    -- Prepare *both* decks before touching either. If spawning fails, put
    -- back their exact pre-click contents, including order and lock state.
    for i,change in ipairs(changes) do
        local ok = (pcall(replaceDeck, change, change.replacement))
        if not ok then
            for j=i,1,-1 do
                local restored = (pcall(replaceDeck, changes[j], changes[j].restore))
                if not restored then locked = true end
            end
            return false
        end
    end
    for _,change in ipairs(changes) do
        local counter = getObjectFromGUID(counterFor[change.id])
        if counter then counter.setName(tostring(change.size)) end
    end
    return true
end

local function changeSelection(player, set, card, reset, print)
    if not editor(player) then
        hint(player, setupEnded() and 'The deck is locked for this game.' or 'Only the host or a promoted player can edit the deck.')
        return
    end
    if busy then return end
    busy = true
    local before = selection()
    local enabled, old, previous = set.enabled, {}, card and card.selected
    for i,item in ipairs(controls(set)) do old[i] = item.out end
    if set.pool then
        if card then card.out=not card.out or nil
        else
            local exclude=set==pools.players and not reset
            for _,item in ipairs(set.cards) do item.out=exclude or nil end
        end
    elseif print then
        card.selected = print ~= card and print.id or nil
    elseif reset then
        set.enabled = true
        for _,item in ipairs(controls(set)) do item.out = nil end
    elseif card then
        if set.enabled then
            card.out = not card.out or nil
            if count(set)==0 then set.enabled=false end
        else
            -- A tap on a single card in a disabled set adds just that card.
            set.enabled = true
            for _,item in ipairs(controls(set)) do item.out = item ~= card or nil end
        end
    else
        set.enabled = not set.enabled
        if set.enabled and count(set) == 0 then
            for _,item in ipairs(controls(set)) do item.out = nil end
        end
    end
    local after = selection()
    local ok, changed, reason = pcall(apply, before, after)
    if not ok or not changed then
        set.enabled = enabled
        if card then card.selected = previous end
        for i,item in ipairs(controls(set)) do item.out = old[i] end
        if not ok then log(changed, 'Community Sets') end
        hint(player, locked and 'Reload the setup save before dealing.' or
            reason or 'Could not update the decks. Check the setup piles and try again.')
    elseif print then
        for _,book in pairs(books) do
            if config.sets[book.setIndex].cards[book.index] == card then
                book.preview = nil
            end
        end
        if card.ref then updateReference(card) end
    end
    Wait.frames(function() busy = false end, 4)
    if ok and changed and not print then refresh(after) else refresh() end
end

function onSave()
    if config then
        local tribute = getObjectFromGUID('03b376')
        if tribute then config.marks = JSON.decode(tribute.getJSON()).VectorLines end
        return JSON.encode(config)
    end
    return ''
end

-- Table previews are shared. They never change membership of either deck.
local SET_PAGE=10
local pageSizes={5,10,15,20,30,40,0} -- Zero shows every matching ability on one page.
local function pageSize(value)
    for _,size in ipairs(pageSizes) do if value==size then return size end end
    return 10
end
local previewModes={'all','active','inactive'}
local modeLabels={all='All cards',active='Active cards',inactive='Inactive cards'}
local revision=0
local function canDisplay(p) return p and (p.host or p.admin) end

local function previewRows(settings)
    local rows,selected={},{}
    for i,set in ipairs(config.sets) do
        if settings.shown[set.id] then
            selected[#selected+1]=i
            for j,card in ipairs(set.cards) do
                local on=included(set,card)
                if settings.mode=='all' or (settings.mode=='active')==on then
                    rows[#rows+1]={set=set,card=card,setIndex=i,index=j}
                end
            end
        end
    end
    local limit=settings.perPage==0 and math.max(1,#rows) or settings.perPage
    return rows,selected,math.max(1,math.ceil(#rows/limit)),limit
end

local function worldPanel()
    self.UI.setXml([=[
<Panel position="0 0 -70" rotation="0 0 180" width="1080" height="214" scale="0.0917 0.463 0.1" color="#10372F" outline="#DFC18B" outlineSize="3 -3">
  <Panel width="1056" height="190" color="#123D34" outline="#B29561" outlineSize="2 -2" raycastTarget="false"/>
  <Text fontSize="29" offsetXY="-351 32" width="333" height="53" fontStyle="Bold" color="#F0CE95" raycastTarget="false">COMMUNITY SETS</Text>
  <Text id="featured" fontSize="27" offsetXY="-351 -28" width="333" height="58" color="#F9EFDA" raycastTarget="false">Dekko's Set</Text>
  <Button id="open" width="250" height="103" offsetXY="-37 0" fontSize="35" fontStyle="Bold" colors="#F1D099|#FFEBBD|#D3A465|#BBAC84" textColor="#18372F" onClick="galleryOpen">Open album</Button>
  <Button id="showSets" width="213" height="103" offsetXY="205 0" fontSize="33" fontStyle="Bold" colors="#245E52|#347D69|#194438|#224638" textColor="#FFF3DA" onClick="galleryPreviews">Show sets</Button>
  <Button id="toggle" width="175" height="103" offsetXY="411 0" fontSize="31" fontStyle="Bold" colors="#216B56|#2D8968|#154B3D|#2A5144" textColor="#FBF1D6" onClick="galleryToggle">Set OFF</Button>
  <Panel id="paging" active="false" width="175" height="104" offsetXY="411 0">
    <Button id="wallPrev" width="51" height="102" offsetXY="-62 0" fontSize="43" colors="#245E52|#347D69|#194438|#224638" textColor="#F1D099" onClick="galleryPage">‹</Button>
    <Text id="pageNum" width="77" height="78" fontSize="25" color="#FFF3DA" raycastTarget="false">1/1</Text>
    <Button id="wallNext" width="51" height="102" offsetXY="62 0" fontSize="43" colors="#245E52|#347D69|#194438|#224638" textColor="#F1D099" onClick="galleryPage">›</Button>
  </Panel>
</Panel>]=])
end

local function readReference(guid)
    return function(color)
        local link=refs[guid]
        if link and link.visible and color~='Grey' then
            openBook(Player[color],link.setIndex,link.index)
        end
    end
end

local function hookReference(link,guid,tile)
    refs[guid]=link
    if tile then tile.addContextMenuItem('Read in album',readReference(guid)) end
end

-- Align the first row with Player Reference, including on older saves. Move
-- the controls down with the rows and keep them still when turning pages.
local function previewLayout(count)
    local grid=config.grid
    if not grid then return function() return {} end end
    local cols=count<=15 and 5 or 10
    if count>40 then cols=math.ceil(math.sqrt(count*10/4)) end
    local rows=math.ceil(count/cols)
    local scale=math.min(1,10/cols,4/math.max(1,rows))
    local players=getObjectFromGUID('03b376')
    if players then grid.z=players.getPosition().z+players.getScale().z-grid.scale end
    local top=grid.z+grid.scale
    local left=grid.x-grid.dx/2
    local panelZ=top-grid.scale-rows*grid.dz*scale
    local pos=self.getPosition()
    if math.abs(pos.z-panelZ)>0.001 then self.setPosition({pos.x,pos.y,panelZ}) end
    return function(slot)
        local col,row=(slot-1)%cols,math.floor((slot-1)/cols)
        return {x=left+(col+0.5)*grid.dx*scale,
                z=top-(grid.scale+row*grid.dz)*scale,scale=grid.scale*scale}
    end
end

-- Keep all original GUIDs alive: Global and the Expansion Tool use them to
-- detect the supported abilities. Suppress the physical button as well as the art.
local function showReference(link,tile,place,editable)
    local button
    for _,b in ipairs(tile.getButtons() or {}) do
        if b.click_function=='galleryCard' then button=b.index break end
    end
    if not place then
        if button then tile.removeButton(button) end
        if link.visible~=false then
            tile.setInvisibleTo(Player.getColors())
            tile.interactable=false
            tile.tooltip=false
            if config.grid then tile.setScale({0.02,0.02,0.02}) end
        end
        link.visible,link.place=false,nil
        return
    end
    local old=link.place
    if config.grid and (not link.visible or not old or old.x~=place.x or old.z~=place.z or old.scale~=place.scale) then
        tile.setPosition({place.x,config.grid.y,place.z})
        tile.setScale({place.scale,1,place.scale})
    end
    if link.visible~=true then
        tile.setInvisibleTo({})
        tile.interactable=true
        tile.tooltip=true
    end
    link.visible,link.place=true,place
    local active=included(link.set,link.card)
    -- Filtering can move every tile, but only a changed badge needs a
    -- new tint and button. Preserve unrelated context buttons on the tile.
    if button and link.active==active and link.editable==editable then return end
    if not button or link.active~=active then
        tile.setColorTint(active and {1,1,1} or {0.50,0.51,0.52})
    end
    link.active,link.editable=active,editable
    local spec={
        function_owner=self,click_function='galleryCard',label=active and 'IN' or 'OUT',
        position={0.50,0.26,-0.86},rotation={0,0,0},scale={0.25,0.25,0.25},
        width=455,height=242,font_size=164,font_color={1,0.96,0.80,1},
        color=active and {0.05,0.35,0.26,1} or {0.52,0.19,0.13,1},
        tooltip=link.set.name..'  /  '..(editable and 'Change inclusion or view card' or 'Read in album')
    }
    if button then spec.index=button tile.editButton(spec)
    else tile.createButton(spec) end
end

-- Only the visible page needs temporary tiles for the other creators.
local function spawnPreview(link,place)
    local raw=JSON.decode(config.previewTile)
    local print=chosen(link.card)
    raw.Nickname=link.card.name..' • Reference'
    raw.Description=cardData(print).Description
    raw.CustomImage.ImageURL,raw.CustomImage.ImageSecondaryURL=print.art,print.art
    raw.Transform.posX,raw.Transform.posY,raw.Transform.posZ=place.x,config.grid.y,place.z
    raw.Transform.scaleX,raw.Transform.scaleZ=place.scale,place.scale
    local tile=spawnObjectJSON({json=JSON.encode(raw),sound=false})
    if tile then
        link.temporary,link.art=true,print.art
        hookReference(link,tile.getGUID(),tile)
        showReference(link,tile,place,not setupEnded())
    end
end

local function paintBoard()
    local settings=config.previews
    local rows,selected,pages,limit=previewRows(settings)
    settings.page=math.max(1,math.min(settings.page,pages))
    local first=(settings.page-1)*limit+1
    local editable=not setupEnded()
    featured=rows[first] and rows[first].setIndex or selected[1] or 1
    local set=config.sets[featured]
    if not self.UI.loading then
        local title=#selected==0 and 'Previews hidden' or #selected==1 and set.name or #selected..' sets shown'
        if #selected>0 and settings.mode~='all' then
            title=#rows==0 and ('No '..settings.mode..' cards') or title..' · '..settings.mode
        end
        self.UI.setValue('featured',title)
        self.UI.setAttribute('featured','fontSize',#title>23 and '21' or '27')
        -- A single switch must never silently edit one creator on a mixed page.
        local toggle=pages==1 and (#selected==1 or #config.sets==1)
        self.UI.setAttribute('toggle','active',tostring(toggle))
        self.UI.setAttribute('toggle','text',editable and (set.enabled and 'Set ON' or 'Set OFF') or 'Locked')
        self.UI.setAttribute('toggle','interactable',tostring(editable))
        self.UI.setAttribute('toggle','colors',set.enabled and '#216B56|#2D8968|#154B3D|#2A5144'
            or '#824435|#9B503E|#653628|#4D3B32')
        self.UI.setAttribute('paging','active',tostring(pages>1))
        self.UI.setValue('pageNum',settings.page..'/'..pages)
        local wide=not toggle and pages==1
        self.UI.setAttribute('showSets','width',wide and '400' or '213')
        self.UI.setAttribute('showSets','offsetXY',wide and '299 0' or '205 0')
    end
    local last=math.min(first+limit-1,#rows)
    local position=previewLayout(math.min(#rows,limit))
    local pending={}
    for i=first,last do
        local row=rows[i]
        row.place=position(i-first+1)
        pending[row.card.id]=row
    end
    for guid,link in pairs(refs) do
        local tile=getObjectFromGUID(guid)
        local row=pending[link.card.id]
        if link.temporary and (not row or not tile or link.art~=chosen(link.card).art) then
            if tile then tile.destruct() end
            refs[guid]=nil
        else
            if tile then showReference(link,tile,row and row.place,editable) end
            pending[link.card.id]=nil
        end
    end
    for _,row in pairs(pending) do
        if not row.card.ref and config.previewTile and config.grid then spawnPreview(row,row.place) end
    end
end

function galleryOpen(player)
    openBook(player,featured)
end

function galleryPage(player,_,id)
    if not canDisplay(player) then return hint(player,'Only the host or a promoted player can change the table previews.') end
    local _,_,pages=previewRows(config.previews)
    if pages<2 or (id~='wallNext' and id~='wallPrev') then return end
    config.previews.page=(config.previews.page-1+(id=='wallNext' and 1 or -1))%pages+1
    paintBoard()
end

function galleryToggle(player)
    local _,selected,pages=previewRows(config.previews)
    if pages==1 and (#selected==1 or #config.sets==1) then changeSelection(player,config.sets[featured]) end
end

function galleryCard(tile,color)
    local ref=refs[tile.getGUID()]
    if not ref or not ref.visible or color=='Grey' then return end
    local p=Player[color]
    if editor(p) then changeSelection(p,ref.set,ref.card)
    else openBook(p,ref.setIndex,ref.index) end
end

local W,H=1236,712
local SPECTATOR_PAGE=14
local CELL_W,CELL_H,GUIDE_H=166,247,210
local communitySlots=0
local template,seatValues
local function titleOf(row)
    return row.name..((row.copies or 1)>1 and ' ×'..row.copies or '')
end
local function nameSize(name)
    return #name>17 and 14 or #name>13 and 16 or 18
end
-- Nine columns of offset on the ability sheet must fit VisualUI's 4096 limit.
local LARGE_X,LARGE_Y,LARGE_W,LARGE_H=391,20,448,627
local gold,paper,ink,wine,jade,rust='#E9C993','#F9ECD0','#3B261A','#602832','#21604C','#843E30'
local ivory,muted,rim,clear='#FFF3DA','#DDDBCB','#A78957','#00000000'
local styles={
    {'Card wall','#102E28','#193F35','#305544'},
    {'Field guide','#4B2027','#602D31','#79413B'}
}
local types={'Artifact','Enchantment','Effect','Drink'}
local function buildBook()
    -- Keep the tool rail on the left and the table notes and Role button on
    -- the right outside the album. Fit this whole area on smaller displays.
    local root={component='tts.stack',props={visible=false},children={},
        style={position='absolute',left=78,top=44,width=W,height=H,padding=0,background=styles[1][2],borderWidth=3,
            borderColor=rim,radius=13,shadowX=0,shadowY=7,shadowBlur=15,shadowColor='#00000099'}}
    local nodes={root=root}
    template,seatValues=nodes,{}
    local parent=root
    local function node(kind,id,x,y,w,h,bg,props,extra)
        local style={position='absolute',left=x,top=y,width=w,height=h,padding=0,
            radius=0,background=bg or clear}
        for k,v in pairs(extra or {}) do style[k]=v end
        nodes[id]={component='tts.'..kind,style=style,props=props or {}}
        table.insert(parent.children,id)
        return nodes[id]
    end
    local function box(id,x,y,w,h,bg)
        node('stack',id,x,y,w,h,bg,{visible=true},{radius=4})
    end
    local function text(id,s,x,y,w,h,size,color,align)
        node('text',id,x,y,w,h,clear,{text=s},{font='crete-round',fontSize=size,
            color=color or ivory,textAlign=align or 'center'})
    end
    local function button(id,label,x,y,w,h,size,bg,fg,edge)
        local item=node('button',id,x,y,w,h,bg,{label=label,appearance='custom'},
            {font='crete-round',color=fg or ivory,fontSize=size,textAlign='center',radius=6,
             borderWidth=edge and 1 or 0,borderColor=edge or clear})
        item.events={activate={callback='albumAction'}}
        return item
    end
    -- A clipped sheet sits behind a transparent button. This uses the original
    -- four deck URLs on every client, with no extra thumbnails to host.
    local function cardButton(id,x,y,w,h)
        local frame=node('stack',id..'Clip',x,y,w,h,clear,{visible=false},{overflow='hidden',radius=4})
        frame.children={id..'Sheet'}
        nodes[id..'Sheet']={component='tts.image',props={scale='stretch'},
            style={position='absolute',top=0,left=0,width=w,height=h}}
        local face=button(id,'',x,y,w,h,15,clear,ivory,rim)
        face.style.backgroundSize='fit'
    end
    text('brand','Card album',22,11,172,46,26,gold,'left')
    button('prevSet','‹',165,13,32,40,24,clear,gold,rim)
    for i=1,3 do button('tab'..i,'',202+(i-1)*159,12,151,42,20,clear,ivory,rim) end
    button('nextSet','›',679,13,32,40,24,clear,gold,rim)
    button('library',pools.standard and 'Standard' or 'Core library',721,12,139,42,19,clear,ivory,rim)
    button('players','Players',869,12,133,42,19,clear,ivory,rim)
    button('setSwitch','Set OFF',1015,12,134,42,20,jade,ivory,rim)
    button('close','×',1165,12,44,42,27,clear,gold,rim)
    box('line',13,65,1204,1,rim)
    button('all','',22,78,135,40,19)
    button('abilities','',162,78,173,40,19)
    button('other','',340,78,206,40,19)
    for i,view in ipairs(styles) do button('layout'..i,view[1],833+191*(i-1),78,182,40,19,clear,ivory,rim) end
    box('field',12,129,1206,513,styles[1][3])
    button('anyKind','All types',25,135,150,31,16,clear,ivory,rim)
    for i=1,#types do button('type'..i,'',181+(i-1)*199,135,192,31,16,clear,ivory,rim) end
    box('leaf',17,136,548,498,paper)
    box('reader',568,136,644,498,paper)
    for i=1,5 do box('ring'..i,551,175+99*(i-1),30,10,rim) end
    text('indexTitle','',44,145,490,42,22,wine)
    -- The scroll remains client-side. Pre-crop the four core sheets once, then
    -- show just the matching cells. Reuse community slots across all creators.
    local scroll=node('scroll','browse',20,136,1190,500,clear,{direction='column',gap=0})
    scroll.children={'paper'}
    nodes.paper={component='tts.stack',children={'shelf'},style={width=1190,height=500,shrink=0,padding=0,background=clear}}
    local shelf={component='tts.stack',children={},props={direction='row',gap=0},
        style={position='absolute',left=0,top=0,width=1162,height=494,padding=0,originX=0,originY=0,
               wrap='wrap',align='start',alignContent='start',justify='center',background=clear}}
    nodes.shelf=shelf
    parent=shelf
    box('selectedFrame',0,0,154,212,rust)
    -- A single class change shows, hides or resizes a cell on one seat.
    local namedStyles={
        folded={component='tts.stack',style={display='none'}},
        wallCell={component='tts.stack',style={width=CELL_W,height=CELL_H,padding=0,overflow='hidden',background=clear}},
        guideCell={component='tts.stack',style={width=CELL_W,height=GUIDE_H,padding=0,overflow='hidden',background=clear}},
        thumb={component='tts.button',style={position='absolute',left=11,top=6,width=144,height=202,padding=0,
               background=clear,backgroundSize='fit',borderWidth=1,borderColor=rim}},
        crop={component='tts.stack',style={position='absolute',left=11,top=6,width=144,height=202,
              padding=0,background=clear,overflow='hidden',radius=4}},
        caption={component='tts.text',style={position='absolute',left=0,top=209,width=CELL_W,height=37,
                 font='crete-round',textAlign='center',color=ivory,padding=0,background=clear}}
    }
    local linked={}
    local function cell(i,core)
        local key=core and 'core'..i or 'slot'..i
        local face=core and 'print'..i or 'face'..i
        local item={component='tts.stack',children={},classes={'folded'}}
        nodes[key]=item
        shelf.children[#shelf.children+1]=key
        parent=item
        if core then
            local crop=core.crop
            item.children[1]=face..'Clip'
            nodes[face..'Clip']={component='tts.stack',classes={'crop'},children={face..'Sheet'}}
            nodes[face..'Sheet']={component='tts.image',props={scale='stretch',image=core.art},
                style={position='absolute',left=-(crop.cell%crop.cols)*144,top=-math.floor(crop.cell/crop.cols)*202,
                       width=144*crop.cols,height=202*crop.rows}}
        end
        item.children[#item.children+1]=face
        nodes[face]={component='tts.button',props={label='',appearance='custom'},classes={'thumb'},
            events={activate={callback='albumAction'}}}
        local caption=core and titleOf(core) or ''
        local id=core and 'title'..i or 'name'..i
        item.children[#item.children+1]=id
        nodes[id]={component='tts.text',props={text=caption},classes={'caption'},style={fontSize=nameSize(caption)}}
        if not core then
            button('pick'..i,'',110,9,42,23,13,jade,ivory,rim)
        elseif core.pool then
            local tag=button('mark'..i,'IN',109,9,43,24,14,jade,ivory,rim)
            tag.props.visible=false
        elseif linked[core.id] then
            local tag=button('linked'..i,'Core',110,9,42,23,13,styles[1][4],ivory,rim)
            tag.props.visible,tag.props.enabled=false,false
        end
    end
    communitySlots=0
    for _,group in ipairs(config.sets) do
        for _,id in ipairs(group.links or {}) do linked[id]=true end
        communitySlots=math.max(communitySlots,#controls(group)+#(group.markers or {}))
    end
    for i=1,communitySlots do cell(i) end
    for i,row in ipairs(config.library) do cell(i,row) end
    parent=root
    text('total','',26,652,470,43,19,muted,'left')
    button('restoreSet','Include all',510,653,157,40,18,clear,gold,rim)
    text('inCount','',473,650,290,44,19,gold)
    text('folio','',781,650,365,44,18,muted)
    button('prevPage','‹',298,298,60,72,27,clear,ivory,rim)
    button('nextPage','›',872,298,60,72,27,clear,ivory,rim)
    button('returnGrid','‹  Back to album',24,18,209,44,20,clear,gold,rim)
    text('cardTitle','',910,168,280,108,30,wine)
    text('family','',910,278,280,66,18,'#80562C')
    cardButton('zoom',LARGE_X,LARGE_Y,LARGE_W,LARGE_H)
    text('hint','Enlarge face',592,592,308,33,16,'#70472B')
    button('version','',934,380,232,46,18,'#E8C99B',ink,rim)
    button('links','',934,437,232,46,18,'#E8C99B',ink,rim)
    button('include','',934,494,232,46,18,jade,ivory)
    -- Both windows are private to a seat. Only Apply changes the shared wall.
    local cards=root.children
    root.children={}
    local album=node('stack','album',0,0,W-6,H-6,clear,{visible=false})
    album.children=cards
    local picker=node('stack','picker',0,0,1130,660,clear,{visible=false})
    picker.children={}
    parent=picker
    text('pickerTitle','Table previews',28,12,430,47,32,gold,'left')
    text('pickerNote','Choose which abilities everyone sees on the table. The deck stays the same.',30,61,735,34,18,muted,'left')
    button('dismissPicker','×',0,14,44,42,27,clear,gold,rim)
    for i,mode in ipairs(previewModes) do
        button('mode'..i,modeLabels[mode],0,108,230,46,20,clear,ivory,rim)
    end
    text('sizeTitle','Cards per page',29,165,180,41,21,gold,'left')
    for _,size in ipairs(pageSizes) do
        button('size'..size,size==0 and 'All' or tostring(size),0,166,70,40,19,clear,ivory,rim)
    end
    text('setsTitle','Sets on display',29,221,330,39,22,gold,'left')
    button('showAll','Show all',0,220,115,38,17,clear,ivory,rim)
    button('hideAll','Hide all',0,220,115,38,17,clear,ivory,rim)
    for i=1,SET_PAGE do
        box('rowBg'..i,0,0,480,60,'#193F35')
        button('check'..i,'',0,0,34,34,23,clear,ink,rim)
        button('creator'..i,'',0,0,294,42,20,clear,ivory).style.textAlign='left'
        button('state'..i,'',0,0,154,42,17,clear,muted)
        button('only'..i,'Only',0,0,83,36,17,clear,gold,rim)
    end
    button('setsPrev','‹',0,222,41,35,23,clear,gold,rim)
    text('setsPage','',0,222,95,35,18,ivory)
    button('setsNext','›',0,222,41,35,23,clear,gold,rim)
    box('pickerLine',0,0,1,1,rim)
    text('summary','',0,0,410,52,19,muted,'left')
    button('cancelPicker','Cancel',0,0,129,48,19,clear,ivory,rim)
    button('applyPicker','Apply',0,0,148,48,21,gold,ink,rim)
    -- The Lua argument bridge caps nested tables at 10,000 values. A full
    -- library fits the document limit when passed as JSON instead.
    self.VisualUI.setDocument(JSON.encode({format='tts-ui',version=1,id='communitySets',root='root',nodes=nodes,namedStyles=namedStyles}),
        {space='screen-fit',width=1550,height=800,x=0,y=0})
end

local function activeSet(book) return config.sets[book.setIndex] end

local function displayed(book,row)
    return book.preview and version(row,book.preview) or chosen(row)
end

local function member(rows,key)
    for i,row in ipairs(rows) do if row.id==key then return row,i end end
end

local function libraryRows(book)
    return book.library=='players' and config.players or config.library
end

local function sourceRows(book,withLinks)
    if book.library then return libraryRows(book) end
    local set=activeSet(book)
    local list=append(controls(set),set.markers)
    if book.core or withLinks then
        local ids={}
        for _,key in ipairs(set.links or {}) do ids[key]=true end
        for _,row in ipairs(config.library) do if ids[row.id] then table.insert(list,row) end end
    end
    return list
end

local function filtered(book,withLinks)
    local counts={all=0,abilities=0,other=0}
    local list={}
    for _,row in ipairs(sourceRows(book,withLinks)) do
        local group=(row.kind or 'Ability')=='Ability' and 'abilities' or 'other'
        counts.all=counts.all+1
        counts[group]=counts[group]+1
        if row.kind then counts[row.kind]=(counts[row.kind] or 0)+1 end
        if book.filter=='all' or (book.filter==group and (not book.kind or book.kind==row.kind)) then
            table.insert(list,row)
        end
    end
    return list,counts
end

local function present(set,row)
    if row.pool then return not row.out end
    if row.core then return true end
    if not row.owner then return included(set,row) end
    local ability=member(set.cards,row.owner)
    if ability and included(set,ability) then
        for _,key in ipairs(chosen(ability).uses or {}) do if key==row.id then return true end end
    end
    return false
end

local function resetView(book,filter,kind,withLinks)
    book.filter,book.kind=filter or 'all',kind
    book.core=withLinks or false
    book.focus,book.detail=1,false
    book.reveal=true
    book.preview=nil
end

local function focus(book,index)
    book.focus=index
    book.preview=nil
end

local function openRow(book,row)
    book.detail=book.layout~=2
    local list=filtered(book)
    local _,i=member(list,row.id)
    if i then focus(book,i) end
end

local function relation(row,print)
    if row.owner then return 'View '..(row.owner=='testament' and 'Testament' or 'Blackmailer'),row.owner end
    if row.id=='testament' then return 'Last Will ×2','last-will' end
    if row.id=='blackmailer' and print==row then return 'Blackmailed','blackmailed' end
    if row.id=='benefactor' then return 'Enchantments','Enchantment' end
    if row.id=='pactmaker' then return 'Artifacts','Artifact' end
    if row.id=='wager' then return 'Unpopular','core-133506' end
end

-- Each seat has its own layout, scroll position, private print preview and filters.
-- Only selection changes reach the shared deck. Never send a file URI to VisualUI.
render=function(color,deckChange)
    local book=books[color]
    if not book then return end
    local pool=pools[book.library]
    local set=activeSet(book)
    local list,counts=filtered(book)
    local total=#list
    book.focus=math.min(math.max(1,book.focus),math.max(1,total))
    local selected=list[book.focus]
    local _,index=member(set.cards,selected and selected.id)
    book.index=index or 0
    local edit=editor(Player[color]) and (not book.library or pool~=nil)
    local design=styles[book.layout]
    local paperView=book.layout==2 and not book.detail
    local reading=selected~=nil and (book.detail or paperView)
    local grid=not book.detail
    local sub=grid and book.filter=='other'
    -- Per-color values survive closing the album. Send only real differences
    -- from the template and release overrides when a control returns to default.
    local cache=seatValues[color] or {}
    seatValues[color]=cache
    local pending={}
    local function put(id,name,v,op)
        local key=id..'.'..name
        local node=template[id]
        local defaults=op=='style' and node.style or node.props
        local initial=defaults and defaults[name]
        if initial==nil and (name=='visible' or name=='enabled') then initial=true end
        if v==initial then v=nil end
        if cache[key]==v then pending[key]=nil
        else pending[key]={op=op or 'property',id=id,name=name,value=v} end
    end
    local function style(id,name,v) put(id,name,v,'style') end
    local function visible(id,v) put(id,'visible',v and true or false) end
    local function label(id,v) put(id,'label',v) end
    local function caption(id,v) put(id,'text',v) end
    local function place(id,x,y,w,h)
        style(id,'left',x) style(id,'top',y) style(id,'width',w) style(id,'height',h)
    end
    local function highlight(id,on)
        style(id,'background',on and gold or clear)
        style(id,'color',on and ink or ivory)
    end
    local function artwork(id,print,x,y,w,h)
        local frame,image=id..'Clip',id..'Sheet'
        local crop=print.crop
        visible(frame,crop)
        if crop then
            place(frame,x,y,w,h)
            place(image,-(crop.cell%crop.cols)*w,-math.floor(crop.cell/crop.cols)*h,w*crop.cols,h*crop.rows)
            put(image,'image',print.art)
            style(id,'backgroundImage','')
        elseif print.art and print.art:match('^https?://') then
            style(id,'backgroundImage',print.art)
        end
    end
    local function publish()
        visible('root',true)
        -- Release stale seat values before adding new ones. TTS limits each
        -- viewer to 1,024 overrides and a single edit to 128 changes.
        local changes,adds={},{}
        for _,change in pairs(pending) do
            if change.value==nil then changes[#changes+1]=change else adds[#adds+1]=change end
        end
        append(changes,adds)
        for first=1,#changes,128 do
            local batch={}
            for i=first,math.min(#changes,first+127) do batch[#batch+1]=changes[i] end
            self.VisualUI.edit(batch,{player_color=color})
            for _,change in ipairs(batch) do
                if change.op=='classes' then cache[change.id..'.classes']=change.value[1]
                else cache[change.id..'.'..change.name]=change.value end
            end
        end
    end
    local draft=book.picker
    visible('album',not draft)
    visible('picker',draft)
    if draft then
        local n=#config.sets
        local wide=n>5
        local width=wide and 1130 or 798
        local cols=wide and 2 or 1
        local height=365+68*math.min(5,n)
        local span=(width-58-(cols-1)*14)/cols
        place('root',78+(W-width)/2,44+(H-height)/2,width,height)
        place('picker',0,0,width-6,height-6)
        style('root','background',styles[1][2])
        place('dismissPicker',width-74,14,44,42)
        place('showAll',width-273,220,115,38)
        place('hideAll',width-147,220,115,38)
        local pages=math.ceil(n/SET_PAGE)
        for _,id in ipairs({'setsPrev','setsPage','setsNext'}) do visible(id,pages>1) end
        place('setsPrev',width/2-93,222,41,35)
        place('setsPage',width/2-49,222,95,35)
        place('setsNext',width/2+49,222,41,35)
        caption('setsPage',draft.page..' / '..pages)
        local step=(width-46)/3
        for i,mode in ipairs(previewModes) do
            place('mode'..i,27+(i-1)*step,108,step-10,46)
            highlight('mode'..i,draft.mode==mode)
        end
        local sizeStep=(width-216)/#pageSizes
        for i,size in ipairs(pageSizes) do
            place('size'..size,197+(i-1)*sizeStep,166,sizeStep-10,40)
            highlight('size'..size,draft.perPage==size)
        end
        for i=1,SET_PAGE do
            local group=config.sets[(draft.page-1)*SET_PAGE+i]
            for _,prefix in ipairs({'rowBg','check','creator','state','only'}) do
                visible(prefix..i,group and (prefix~='only' or n>1))
            end
            if group then
                local x=26+((i-1)%cols)*(span+14)
                local y=270+math.floor((i-1)/cols)*68
                local shown=draft.shown[group.id]
                local active=0
                for _,card in ipairs(group.cards) do if included(group,card) then active=active+1 end end
                place('rowBg'..i,x,y,span,59)
                style('rowBg'..i,'background',shown and '#225344' or '#193B34')
                place('check'..i,x+14,y+12,34,34)
                style('check'..i,'background',shown and gold or clear)
                label('check'..i,shown and '✓' or '')
                local right=n>1 and 102 or 8
                place('creator'..i,x+62,y+4,span-right-198,51)
                label('creator'..i,group.name)
                style('creator'..i,'fontSize',wide and #group.name>20 and 16 or 20)
                place('state'..i,x+span-right-137,y+4,132,51)
                label('state'..i,active..' / '..#group.cards..' active')
                place('only'..i,x+span-94,y+11,82,37)
            end
        end
        local matches,selected,pageCount=previewRows(draft)
        local summary=#matches..(#matches==1 and ' card' or ' cards')..' on '..pageCount..(pageCount==1 and ' page' or ' pages')
        if #selected==0 then summary='All previews hidden'
        elseif #matches==0 then summary='No '..draft.mode..' cards in the selected sets' end
        place('pickerLine',26,height-92,width-58,1)
        place('summary',29,height-74,width-365,52)
        caption('summary',summary)
        place('cancelPicker',width-321,height-73,129,48)
        place('applyPicker',width-179,height-73,148,48)
        publish()
        return
    end
    -- Include/exclude only changes membership. Reuse the same controls on a
    -- full render, but skip layout, artwork and all core cells on a deck edit.
    local current=deckChange or selection()
    caption('total',#current[ABILITIES]..' abilities      /      '..#current[EFFECTS]..' player effects')
    visible('inCount',grid and pool)
    visible('restoreSet',grid and edit and not book.library and set.enabled and count(set)<#controls(set))
    if pool then
        local n=count(pool)
        local complete=n==#pool.cards
        local clearAll=pool==pools.players and complete
        caption('inCount',n..' of '..#pool.cards..' abilities IN')
        label('setSwitch',clearAll and 'Remove all' or 'Include all')
        put('setSwitch','enabled',edit and (not complete or clearAll))
        style('setSwitch','background',clearAll and rust or complete and design[4] or jade)
        if grid then
            for i,row in ipairs(pool.cards) do
                local id='mark'..i
                visible(id,not paperView)
                if not paperView then
                    label(id,row.out and 'OUT' or 'IN')
                    style(id,'background',row.out and rust or jade)
                    put(id,'enabled',edit)
                end
            end
        end
    else
        label('setSwitch',set.enabled and 'Set ON' or 'Set OFF')
        put('setSwitch','enabled',edit)
        style('setSwitch','background',set.enabled and jade or design[4])
    end
    if grid and not book.library then
        for i,row in ipairs(list) do
            if not row.core then
                local id='pick'..i
                visible(id,set.enabled and not paperView)
                if set.enabled and not paperView then
                    local on=present(set,row)
                    label(id,row.owner and 'Link' or on and 'IN' or 'OUT')
                    style(id,'background',row.owner and design[4] or on and jade or rust)
                    put(id,'enabled',edit and not row.owner or false)
                end
            end
        end
    end
    if reading then
        local print=displayed(book,selected)
        local preview=print~=chosen(selected)
        local on=present(set,selected)
        label('include',preview and ('Use v'..number(selected,print)) or on and 'Remove from deck' or 'Add to deck')
        style('include','background',(preview or not on) and jade or rust)
    end
    if deckChange then publish() return end
    place('root',78,44,W,H)
    style('root','background',grid and design[2] or '#0B1413F2')
    for _,id in ipairs({'brand','line','field','total'}) do visible(id,grid) end
    style('field','background',design[3])
    local offset=3*math.floor((book.setIndex-1)/3)
    visible('prevSet',grid and #config.sets>3)
    visible('nextSet',grid and #config.sets>3)
    for i=1,3 do
        local tab,group='tab'..i,config.sets[offset+i]
        visible(tab,grid and group~=nil)
        if group then
            label(tab,group.name)
            style(tab,'fontSize',#group.name>15 and 13 or #group.name>12 and 16 or 20)
            highlight(tab,not book.library and group==set)
        end
    end
    local start=#config.sets<=3 and 202+159*#config.sets or 721
    style('library','left',start)
    visible('library',grid and #config.library>0)
    highlight('library',book.library=='standard')
    style('players','left',start+148)
    visible('players',grid and pools.players)
    highlight('players',book.library=='players')
    visible('setSwitch',grid and (not book.library or (pool and edit)))
    style('setSwitch','fontSize',pool and 17 or 20)
    for i=1,#styles do
        visible('layout'..i,grid)
        highlight('layout'..i,i==book.layout)
    end
    for id,title in pairs({all='All',abilities='Abilities',other='Non-abilities'}) do
        visible(id,grid and (book.library~='players' or id=='abilities'))
        if id=='abilities' then
            style(id,'left',book.library=='players' and 22 or 162)
            style(id,'width',book.library=='players' and 223 or 173)
        end
        label(id,title..'  '..counts[id])
        highlight(id,id==book.filter)
        put(id,'enabled',counts[id]>0)
    end
    visible('returnGrid',book.detail)
    visible('anyKind',sub)
    highlight('anyKind',not book.kind)
    local _,allCounts=filtered(book,true)
    for i,kind in ipairs(types) do
        local id='type'..i
        local links=not counts[kind] and allCounts[kind]
        visible(id,sub and allCounts[kind])
        label(id,kind..'s  '..(links and '+'..links or tostring(counts[kind] or 0)))
        highlight(id,book.kind==kind)
    end
    local topY=sub and 173 or 136
    local bottom=636
    local left=grid and paperView
    visible('leaf',left)
    visible('reader',paperView)
    visible('indexTitle',left)
    for i=1,5 do visible('ring'..i,left) end
    if left then
        place('leaf',17,topY,548,bottom-topY)
        place('indexTitle',40,topY+3,510,38)
        caption('indexTitle',(pool and pool.name or book.library and 'Core library' or set.name)..'   /   '..total..(total==1 and ' card' or ' cards'))
    end
    local scrolling,offset=false,0
    -- Keep the scroll area laid out while a print is enlarged. Removing it
    -- from layout would discard the local wheel position.
    style('browse','visibility',grid and 'visible' or 'hidden')
    if grid then
        local top=topY+(paperView and 46 or 0)
        -- Reserve a scrollbar gutter in both directions. Unity can otherwise
        -- display both scrollbars even when content exactly fits the viewer.
        local gutter=18
        local viewport=bottom-top-(paperView and 7 or 0)
        local width=paperView and 512 or 1190
        local span=width-gutter
        local cols=math.min(7,math.max(1,total>7 and math.ceil(total/2) or total))
        if paperView then cols=math.min(5,math.max(1,total<=3 and total or math.ceil(total/2))) end
        local rows=math.max(1,math.ceil(total/cols))
        local dy=paperView and GUIDE_H or CELL_H
        local visibleRows=math.min(paperView and 3 or 2,rows)
        scrolling=rows>visibleRows
        local height=viewport-(scrolling and 0 or gutter)
        local scale=math.min(height/(visibleRows*dy),span/(cols*CELL_W),paperView and 1.5 or 1.83)
        local margin=(not paperView and cols<7) and math.max(0,math.min(29,math.floor((span/scale/cols-CELL_W)/2))) or 0
        local across=cols*(CELL_W+2*margin)
        local content=math.max(height,rows*dy*scale)
        local pad=scrolling and 0 or gutter/2
        place('browse',(paperView and 35 or 20)+pad,top+pad,width,viewport)
        style('paper','width',span)
        style('paper','height',content)
        place('shelf',(span-across*scale)/2,(content-rows*dy*scale)/2,across,rows*dy)
        style('shelf','scaleX',scale)
        style('shelf','scaleY',scale)
        local function showCell(id,shown)
            local class=not shown and 'folded' or paperView and 'guideCell' or 'wallCell'
            local key=id..'.classes'
            if (cache[key] or 'folded')~=class then
                pending[key]={op='classes',id=id,value={class}}
            end
            style(id,'marginLeft',shown and margin>0 and margin or nil)
            style(id,'marginRight',shown and margin>0 and margin or nil)
        end
        local active={}
        local n=0
        for i,row in ipairs(list) do
            if row.core then active[row.id]=true
            else
                n=i
                local name=titleOf(row)
                local art=chosen(row).art
                style('face'..i,'backgroundImage',art and art:match('^https?://') and art or '')
                caption('name'..i,name)
                style('name'..i,'fontSize',nameSize(name))
            end
        end
        for i=1,communitySlots do showCell('slot'..i,i<=n) end
        -- Share the existing clipped cells between the standard and player
        -- sheets. Swapping tabs changes only this seat's crops and captions.
        local source=libraryRows(book)
        for i,base in ipairs(config.library) do
            local row=source[i]
            showCell('core'..i,row and active[row.id])
            if i<=#(config.players or {}) then
                local face=row or base
                local crop=face.crop
                local sheet='print'..i..'Sheet'
                put(sheet,'image',face.art)
                place(sheet,-(crop.cell%crop.cols)*144,-math.floor(crop.cell/crop.cols)*202,144*crop.cols,202*crop.rows)
                caption('title'..i,face.name)
                style('title'..i,'fontSize',nameSize(face.name))
            end
            if template['linked'..i] then visible('linked'..i,active[base.id] and not book.library) end
        end
        local line=math.floor((book.focus-1)/cols)
        local inLine=math.min(cols,total-line*cols)
        visible('selectedFrame',paperView and selected)
        if paperView and selected then
            style('selectedFrame','left',6+CELL_W*((book.focus-1)%cols+(cols-inLine)/2))
            style('selectedFrame','top',1+line*dy)
        end
        offset=math.max(0,math.min(content-height,(line+0.5)*dy*scale-height/2))
    end
    local stepping=book.detail and total>1
    local countText=total..(total==1 and ' design' or ' designs')
    caption('folio',stepping and (book.focus..'   /   '..total) or countText..(scrolling and '   ·   Scroll to browse' or ''))
    if grid then place('folio',781,650,365,44)
    else place('folio',490,651,250,42) end
    visible('folio',grid or stepping)
    visible('prevPage',stepping)
    visible('nextPage',stepping)
    put('prevPage','enabled',book.focus>1)
    put('nextPage','enabled',book.focus<total)
    visible('zoom',reading)
    visible('cardTitle',reading and paperView)
    visible('hint',reading and paperView)
    for _,id in ipairs({'family','version','include','links','zoomClip'}) do visible(id,false) end
    put('include','enabled',edit and true or false)
    if reading then
        local row=selected
        local print=displayed(book,row)
        local title=row.name..((row.copies or 1)>1 and ' ×'..row.copies or '')
        local canEdit=edit and not row.owner and (not row.core or (pool and row.pool))
        local preview=print~=chosen(row)
        local link=relation(row,print)
        local family=(row.pool and pools[row.pool].name..'   /   ' or row.core and 'Core   /   ' or '')..(row.kind or 'Ability')
        if row.versions then family='v'..number(row,print)..'   '..print.label..(preview and '   (preview)' or '') end
        caption('family',family)
        caption('cardTitle',title)
        -- The guide keeps a smaller facing page until its face is clicked.
        local x,y,w,h=LARGE_X,LARGE_Y,LARGE_W,LARGE_H
        if paperView then
            place('reader',568,topY,644,bottom-topY)
            h=bottom-topY-66
            w=h/1.4
            x,y=746-w/2,topY+16
            place('hint',x,y+h+3,w,33)
            place('cardTitle',910,topY+39,280,103)
            style('cardTitle','fontSize',#title>19 and 24 or 30)
            place('family',910,topY+146,280,52)
            local actionY=topY+221
            for _,a in ipairs({'version','links','include'}) do
                place(a,934,actionY,232,46)
                if (a=='version' and row.versions) or (a=='links' and link) then actionY=actionY+57 end
            end
        else
            -- Keep all actions clear of the game's lower-left chat panel.
            local actionY=598
            place('include',923,actionY,232,46)
            if canEdit then actionY=actionY-58 end
            place('links',923,actionY,232,46)
            if link then actionY=actionY-58 end
            place('version',923,actionY,232,46)
            place('family',875,actionY-59,328,53)
        end
        place('zoom',x,y,w,h)
        artwork('zoom',print,x,y,w,h)
        visible('family',paperView or row.versions)
        style('family','color',paperView and '#80562C' or ivory)
        visible('version',row.versions)
        visible('links',link)
        visible('include',canEdit)
        label('links',link or '')
        label('version',preview and 'Selected print' or 'Other print')
    end
    publish()
    if grid and book.reveal then
        self.VisualUI.scrollTo('browse',0,offset,{player_color=color})
        book.reveal=nil
    end
end

refresh=function(deckChange)
    paintBoard()
    for color in pairs(books) do render(color,deckChange) end
end

closeBook=function(color)
    if not books[color] then return end
    books[color]=nil
    self.VisualUI.hide('root',{player_color=color})
    seatValues[color]['root.visible']=false
end

local function visit(book,id)
    if id=='Artifact' or id=='Enchantment' then
        resetView(book,'other',id,true)
    else
        resetView(book,'all',nil,id:match('^core%-')~=nil)
        local row=member(sourceRows(book),id)
        if row then openRow(book,row) end
    end
end

-- Spectators share the Grey HUD. A requested native menu keeps their reading private.
local function spectator(player,book)
    local list=filtered(book)
    local set=activeSet(book)
    local row=list[book.focus]
    local print=row and displayed(book,row)
    local names,functions={},{}
    local function action(title,fn)
        names[#names+1]=title
        functions[#functions+1]=fn
    end
    local function section(index)
        return function()
            book.library=type(index)=='string' and index or nil
            if not book.library then book.setIndex=index end
            resetView(book,'abilities')
        end
    end
    for i,group in ipairs(config.sets) do
        if i~=book.setIndex or book.library then action(group.name,section(i)) end
    end
    local pool=pools[book.library]
    if book.library~='standard' then action(pools.standard and 'Standard' or 'Core library',section('standard')) end
    if pools.players and book.library~='players' then action('Players',section('players')) end
    if book.library~='players' then
        action('All cards',function() resetView(book) end)
        action('Abilities',function() resetView(book,'abilities') end)
        action('Non-abilities',function() resetView(book,'other') end)
    end
    local first=math.floor((book.focus-1)/SPECTATOR_PAGE)*SPECTATOR_PAGE+1
    local function read(index) return function() focus(book,index) end end
    if first>1 then action('Previous page',read(first-SPECTATOR_PAGE)) end
    for i=first,math.min(#list,first+SPECTATOR_PAGE-1) do
        local status=list[i].pool and (list[i].out and 'OUT' or 'IN') or list[i].kind or 'Ability'
        action(list[i].name..'   /   '..status,read(i))
    end
    if #list>=first+SPECTATOR_PAGE then action('Next page',read(first+SPECTATOR_PAGE)) end
    if row and not book.library then
        local label,key=relation(row,print)
        if key then action('Related  /  '..label,function() visit(book,key) end) end
    end
    if row and row.versions then
        action('Read other print',function()
            local other=nextVersion(row,print)
            book.preview=other~=chosen(row) and other.id or nil
        end)
    end
    if pool and row and row.pool and editor(player) then
        action((row.out and 'Add ' or 'Remove ')..row.name,function() changeSelection(player,pool,row) end)
    elseif not book.library and editor(player) then
        action((set.enabled and 'Disable ' or 'Enable ')..set.name,function() changeSelection(player,set) end)
        if row and not row.owner and not row.core then
            if print~=chosen(row) then
                action('Use '..print.label,function() changeSelection(player,set,row,nil,print) book.preview=nil end)
            end
            action((included(set,row) and 'Remove ' or 'Add ')..row.name,function() changeSelection(player,set,row) end)
        end
    end
    local heading=pool and pool.name or book.library and 'Core library' or set.name
    local body=print and (heading..'   /   '..row.name..'\n'..print.text) or heading
    player.showOptionsDialog(body,names,1,function(_,i)
        if player.color=='Grey' and functions[i] then functions[i]() spectator(player,book) end
    end)
end

openBook=function(player,setIndex,index)
    if not player then return end
    local book={setIndex=setIndex,layout=1,owner=player.steam_id,canEdit=editor(player)}
    resetView(book,'abilities')
    if index then focus(book,index) book.detail=true end
    if player.color=='Grey' then spectator(player,book) return end
    books[player.color]=book
    render(player.color)
end

local function draftSettings()
    local state=config.previews
    local draft={shown={},mode=state.mode,perPage=state.perPage,page=1,revision=revision}
    for _,set in ipairs(config.sets) do draft.shown[set.id]=state.shown[set.id] or false end
    return draft
end

local function editPreviews(player,book,id)
    local draft=book.picker
    if not canDisplay(player) or id=='cancelPicker' or id=='dismissPicker' then return false end
    if id=='applyPicker' then
        if draft.revision~=revision then
            book.picker=draftSettings()
            hint(player,'The table previews changed. Review the current selection and try again.')
            return true
        end
        config.previews={shown=draft.shown,mode=draft.mode,perPage=draft.perPage,page=1}
        revision=revision+1
        paintBoard()
        return false
    end
    if id=='showAll' or id=='hideAll' then
        for _,set in ipairs(config.sets) do draft.shown[set.id]=id=='showAll' end
    elseif id=='setsNext' or id=='setsPrev' then
        draft.page=1+(draft.page-1+(id=='setsNext' and 1 or -1))%math.ceil(#config.sets/SET_PAGE)
    elseif id:match('^size%d+$') then
        local size=tonumber(id:sub(5))
        if size==pageSize(size) then draft.perPage=size end
    elseif id:match('^mode[123]$') then
        draft.mode=previewModes[tonumber(id:sub(-1))]
    else
        local key,slot=id:match('^(%a+)(%d+)$')
        slot=tonumber(slot)
        if not slot or slot<1 or slot>SET_PAGE then return true end
        local set=config.sets[(draft.page-1)*SET_PAGE+slot]
        if not set then return true end
        if key=='only' then
            for _,other in ipairs(config.sets) do draft.shown[other.id]=other==set end
        elseif key=='creator' or key=='check' or key=='state' then
            draft.shown[set.id]=not draft.shown[set.id]
        end
    end
    return true
end

-- TTS shares the Grey HUD between spectators. Keep a spectator host's draft
-- private using the native options dialog and the same permission checks.
local function spectatorPreviews(player,book)
    local names,actions={},{}
    local function add(name,id)
        names[#names+1]=name
        actions[#actions+1]=id
    end
    local draft=book.picker
    local first=(draft.page-1)*SET_PAGE+1
    for i=first,math.min(first+SET_PAGE-1,#config.sets) do
        local set=config.sets[i]
        add((draft.shown[set.id] and 'Hide ' or 'Show ')..set.name,'check'..(i-first+1))
        if #config.sets>1 then add('Only '..set.name,'only'..(i-first+1)) end
    end
    if #config.sets>SET_PAGE then
        add('Previous sets','setsPrev')
        add('Next sets','setsNext')
    end
    add('Show all sets','showAll')
    add('Hide all sets','hideAll')
    for i,mode in ipairs(previewModes) do add(modeLabels[mode],'mode'..i) end
    for _,size in ipairs(pageSizes) do
        add(size==0 and 'All on one page' or size..' cards per page','size'..size)
    end
    add('Apply','applyPicker')
    add('Cancel','cancelPicker')
    local size=draft.perPage==0 and 'All on one page' or draft.perPage..' per page'
    local title='Table previews   /   '..modeLabels[draft.mode]..'   /   '..#previewRows(draft)..' shown   /   '..size
    player.showOptionsDialog(title,names,1,function(_,i)
        if player.color=='Grey' and actions[i] and editPreviews(player,book,actions[i]) then
            spectatorPreviews(player,book)
        end
    end)
end

function galleryPreviews(player)
    if not canDisplay(player) then
        return hint(player,'Only the host or a promoted player can change table previews. Open album to browse privately.')
    end
    local book={setIndex=featured,layout=1,owner=player.steam_id,canEdit=editor(player),picker=draftSettings()}
    resetView(book,'abilities')
    if player.color=='Grey' then spectatorPreviews(player,book) return end
    books[player.color]=book
    render(player.color)
end

function albumAction(player,event)
    local color=player.color
    local book=books[color]
    if not book or book.owner~=player.steam_id then return end
    local id=event.id
    if id=='close' then closeBook(color) return end
    if book.picker then
        if editPreviews(player,book,id) then render(color) else closeBook(color) end
        return
    end
    local set=activeSet(book)
    local list,counts=filtered(book)
    local row=list[book.focus]
    local control,numberText=id:match('^(%a+)(%d+)$')
    local slot=tonumber(numberText)
    local reading=book.detail or book.layout==2
    local pool=pools[book.library]
    if control=='mark' then
        local entry=pool and pool.cards[slot]
        if not reading and entry and member(list,entry.id) and editor(player) then
            changeSelection(player,pool,entry)
        end
        return
    elseif slot and slot>0 and not book.detail and (control=='face' or control=='pick' or control=='print') then
        local entry
        if control=='print' then
            local core=libraryRows(book)[slot]
            if core then entry=member(list,core.id) end
        elseif list[slot] and not list[slot].core then entry=list[slot] end
        if not entry then return end
        if control=='pick' and not entry.owner and not entry.core and editor(player) then
            changeSelection(player,set,entry) return
        end
        openRow(book,entry)
    elseif control=='layout' and styles[slot] then
        book.layout=tonumber(id:sub(-1))
        book.reveal=true
        book.detail=false
        book.preview=nil
    elseif id=='library' or (id=='players' and pools.players) then
        book.library=id=='library' and 'standard' or 'players'
        resetView(book,'abilities')
    elseif id:match('^tab[123]$') or id=='prevSet' or id=='nextSet' then
        local target=book.setIndex
        if id:match('^tab') then target=3*math.floor((book.setIndex-1)/3)+tonumber(id:sub(-1))
        else target=1+(book.setIndex-1+(id=='nextSet' and 1 or -1))%#config.sets end
        if not config.sets[target] then return end
        book.setIndex,book.library=target,nil
        resetView(book,'abilities')
    elseif id=='all' or id=='abilities' or id=='other' then
        if counts[id]>0 then resetView(book,id) end
    elseif id=='anyKind' then resetView(book,'other')
    elseif id:match('^type[1234]$') then
        local kind=types[tonumber(id:sub(-1))]
        local _,available=filtered(book,true)
        if not available[kind] then return end
        resetView(book,'other',kind,book.core or not counts[kind])
    elseif id=='prevPage' or id=='nextPage' then
        if not book.detail then return end
        book.reveal=true
        local target=book.focus+(id=='nextPage' and 1 or -1)
        if list[target] then focus(book,target) end
    elseif id=='returnGrid' or (id=='zoom' and book.detail) then
        book.detail=false
        if book.layout~=2 then book.preview=nil end
    elseif id=='setSwitch' and pool and not book.detail and editor(player) then
        if count(pool)<#pool.cards then changeSelection(player,pool,nil,true)
        elseif pool==pools.players then changeSelection(player,pool) end
        return
    elseif id=='setSwitch' and not book.library then
        changeSelection(player,set) return
    elseif id=='restoreSet' and not book.library then
        changeSelection(player,set,nil,true) return
    elseif reading and row then
        local print=displayed(book,row)
        if id=='zoom' then book.detail=true
        elseif id=='links' then
            local _,key=relation(row,print)
            if key then visit(book,key) end
        elseif id=='version' and row.versions then
            local other=nextVersion(row,print)
            book.preview=other~=chosen(row) and other.id or nil
        elseif id=='include' and pool and row.pool and editor(player) then
            changeSelection(player,pool,row) return
        elseif id=='include' and not book.library and not row.core and not row.owner then
            if print~=chosen(row) then changeSelection(player,set,row,nil,print)
            else changeSelection(player,set,row) end
            return
        end
    end
    render(color)
end

local function keepTribute(loaded)
    local tribute = getObjectFromGUID('03b376')
    if tribute then
        if not Global.getVar('started') then tribute.setVar('playersEnabled',true) end
    elseif loaded and Global.getVar('started') and config.tribute then
        -- The old Highlight Players script can run first on a mid-game load
        -- and destroy its own tile. At that point its only job is to display art.
        local data = JSON.decode(config.tribute)
        if (Global.getTable('options') or {}).zoneType == 6 then data.Transform.posZ=48.5 end
        if config.marks then data.VectorLines=config.marks end
        spawnObjectJSON({json=JSON.encode(data),sound=false})
    end
end

-- Reload only the affected tile, then reattach both of its context actions.
updateReference = function(card)
    local tile,link = getObjectFromGUID(card.ref),refs[card.ref]
    if not tile or not link then return end
    local print = chosen(card)
    local mesh = tile.getCustomObject()
    mesh.image,mesh.image_bottom,mesh.image_secondary=print.art,print.art,print.art
    tile.setDescription(cardData(print).Description)
    tile.setCustomObject(mesh)
    tile.reload()
    Wait.frames(function()
        link.visible,link.place=nil,nil
        hookReference(link,card.ref,getObjectFromGUID(card.ref))
        Global.call('shxBindReference',{name=card.name})
        paintBoard()
    end,3)
end

-- Seat overrides follow the color in TTS. Clear the previous viewer's book
-- on a Hotseat handoff or a change of occupant, and pick up promotions live.
function onPlayerTurn(player,previous)
    if previous and player and previous.steam_id == player.steam_id then closeBook(previous.color) end
end

function onPlayerChangeColor(color)
    if books[color] then closeBook(color) end
    for seat,book in pairs(books) do
        if not Player[seat].seated or book.owner ~= Player[seat].steam_id then closeBook(seat) end
    end
end

function onPlayerDisconnect(player)
    if player then closeBook(player.color) end
end

local function updateLocks()
    if not locked and setupEnded() then
        locked = true
        refresh()
        local tool=getObjectFromGUID('a44a3c')
        if tool and tool.getVar('state')==16 then tool.call('abilityPage') end
    end
    for color,book in pairs(books) do
        local p = Player[color]
        if not p.seated or p.steam_id ~= book.owner or (book.picker and not canDisplay(p)) then
            closeBook(color)
        elseif book.canEdit ~= editor(p) then
            book.canEdit = editor(p)
            render(color)
        end
    end
end

function onLoad(saved)
    config = JSON.decode(saved)
    if not config or config.version~=1 then return end
    config.library=config.library or {}
    pools={}
    if config.players then
        pools.standard={name='Standard',pool=true,enabled=true,cards={}}
        pools.players={name='Players',pool=true,enabled=true,cards=config.players}
        for _,row in ipairs(config.library) do
            if row.pool=='standard' then table.insert(pools.standard.cards,row) end
        end
    end
    config.previews=config.previews or {mode='all',page=1,shown={[config.sets[1].id]=true}}
    config.previews.perPage=pageSize(config.previews.perPage)
    featured=1
    keepTribute()
    worldPanel()
    buildBook()
    addContextMenuItem('Community set albums',function(color)
        if color ~= 'Grey' then openBook(Player[color],featured) end
    end)
    Wait.frames(function()
        keepTribute(true)
        -- Prepare the cards already in the decks during setup. The first
        -- click then costs the same as later ones, even on a saved table.
        if not setupEnded() then
            for _,stack in pairs(selection()) do
                for _,entry in ipairs(stack) do if entry.raw and not entry.pool then cardData(entry) end end
            end
        end
        -- A saved table may already contain a page of temporary references.
        if config.previewTile then
            for _,tile in ipairs(getObjects()) do
                if tile.tag=='Tile' and tile.getGMNotes()=='Community preview' then tile.destruct() end
            end
        end
        for i,set in ipairs(config.sets) do
            for j,card in ipairs(set.cards) do
                if card.ref then
                    hookReference({set=set,card=card,setIndex=i,index=j},card.ref,getObjectFromGUID(card.ref))
                end
            end
        end
        paintBoard()
        Wait.time(updateLocks,0.6,-1)
    end,10)
end
