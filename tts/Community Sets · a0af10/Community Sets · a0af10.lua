-- Community Sets. This object owns the side panel and each seat's private book.
-- No Global HUD replacement, change to the normal deal, or hidden-hand reads.
local ABILITIES, EFFECTS = 'a0f25c', 'c66a7a'
local zoneFor = {[ABILITIES]='eea120', [EFFECTS]='374a16'}
local counterFor = {[ABILITIES]='b525aa', [EFFECTS]='4738c3'}
local config, featured
local books, refs = {}, {}
local busy, locked = false, false
local render, refresh, openBook, closeBook, updateReference

local function setupEnded()
    if locked or Global.getVar('started') or #(Global.getTable('players') or {}) >= 5 then return true end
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

local function count(set)
    local n = 0
    for _,card in ipairs(set.cards) do
        if included(set, card) then n = n + 1 end
    end
    return n
end

-- A dependency shared by several selected cards still has one physical copy.
-- Printed core effects always stay where they were, even if no sets are enabled.
local function selection()
    local result = {[ABILITIES]={}, [EFFECTS]={}}
    local need = {}
    for _,set in ipairs(config.sets) do
        for _,card in ipairs(set.cards) do
            if included(set, card) then
                local print = chosen(card)
                table.insert(result[ABILITIES], print)
                for _,key in ipairs(print.uses or {}) do
                    local piece = config.pieces[key]
                    if not piece.core and not need[key] then
                        need[key] = true
                        table.insert(result[EFFECTS], piece)
                    end
                end
            end
        end
    end
    return result
end

local function sameCards(a, b)
    if #a ~= #b then return false end
    for i,c in ipairs(a) do if c.raw ~= b[i].raw then return false end end
    return true
end

-- Protect manual edits. Even a deck of the right size must have all the expected
-- cards in its home zone. Several original effects share a GUID, so match counts.
local function checkDeck(id, selected)
    local deck = getObjectFromGUID(id)
    local zone = getObjectFromGUID(zoneFor[id])
    if not deck or deck.tag ~= 'Deck' or deck.held_by_color or not zone then return nil end
    local here = false
    for _,object in ipairs(zone.getObjects()) do
        if object == deck then here = true
        elseif object.tag == 'Card' or object.tag == 'Deck' then return nil end
    end
    if not here or deck.getQuantity() ~= #config.base[id] + #selected then return nil end
    local expected = {}
    local function add(guid, name)
        local key = guid..'/'..name
        expected[key] = (expected[key] or 0) + 1
    end
    for _,c in ipairs(config.base[id]) do add(c.guid, c.name) end
    for _,c in ipairs(selected) do add(c.guid, JSON.decode(c.raw).Nickname) end
    for _,c in ipairs(deck.getObjects()) do
        local key = c.guid..'/'..c.name
        if not expected[key] or expected[key] < 1 then return nil end
        expected[key] = expected[key] - 1
    end
    return deck
end

local function prepare(id, deck, before, after)
    local raw = deck.getJSON()
    local data = JSON.decode(raw)
    local managed, cards, ids, sheets = {}, {}, {}, {}
    for _,entry in ipairs(before) do managed[entry.guid] = true end
    local function append(card)
        local sheet = tostring(math.floor(card.CardID / 100))
        assert(card.CustomDeck[sheet], 'Missing sheet')
        table.insert(cards, card)
        table.insert(ids, card.CardID)
        sheets[sheet] = card.CustomDeck[sheet]
    end
    for _,card in ipairs(data.ContainedObjects) do
        if not managed[card.GUID] then append(card) end
    end
    assert(#cards == #config.base[id], 'Unexpected base deck')
    -- Reuse the complete template, including its alternate Play state. TTS may
    -- have reassigned the active face to a new sheet since the previous load.
    for _,entry in ipairs(after) do
        local card = JSON.decode(entry.raw)
        assert(not sheets[tostring(math.floor(card.CardID / 100))], 'Conflicting sheet')
        append(card)
    end
    data.ContainedObjects, data.DeckIDs, data.CustomDeck = cards, ids, sheets
    return {id=id, deck=deck, restore=raw, replacement=JSON.encode(data), size=#ids}
end

local function replaceDeck(change, raw)
    if change.deck then change.deck.destruct() end
    change.deck = nil
    change.deck = spawnObjectJSON({json=raw, sound=false})
    assert(change.deck and change.deck.getGUID() == change.id, 'Could not restore deck ID')
end

local function apply(before, after)
    local changes = {}
    for _,id in ipairs({ABILITIES, EFFECTS}) do
        if not sameCards(before[id], after[id]) then
            local deck = checkDeck(id, before[id])
            if not deck then return false end
            table.insert(changes, prepare(id, deck, before[id], after[id]))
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
    for i,item in ipairs(set.cards) do old[i] = item.out end
    if print then
        card.selected = print ~= card and print.id or nil
    elseif reset then
        set.enabled = true
        for _,item in ipairs(set.cards) do item.out = nil end
    elseif card then
        if set.enabled then
            card.out = not card.out or nil
            if count(set)==0 then set.enabled=false end
        else
            -- A tap on a single card in a disabled set adds just that card.
            set.enabled = true
            for _,item in ipairs(set.cards) do item.out = item ~= card or nil end
        end
    else
        set.enabled = not set.enabled
        if set.enabled and count(set) == 0 then
            for _,item in ipairs(set.cards) do item.out = nil end
        end
    end
    local ok, changed = pcall(apply, before, selection())
    if not ok or not changed then
        set.enabled = enabled
        if card then card.selected = previous end
        for i,item in ipairs(set.cards) do item.out = old[i] end
        if not ok then log(changed, 'Community Sets') end
        hint(player, locked and 'Reload the setup save before dealing.' or
            'Return the complete decks to their setup spots before changing sets.')
    elseif print then
        for _,book in pairs(books) do
            if config.sets[book.setIndex].cards[book.index] == card then
                book.preview,book.link,book.zoom = nil,0,false
            end
        end
        if card.ref then updateReference(card) end
    end
    Wait.frames(function() busy = false end, 4)
    refresh()
end

function onSave()
    if config then
        local tribute = getObjectFromGUID('03b376')
        if tribute then config.marks = JSON.decode(tribute.getJSON()).VectorLines end
        return JSON.encode(config)
    end
    return ''
end


-- The permanent gallery uses the original nine reference tiles. Private pages
-- for other collections never replace anyone else's view or the player tribute.
local function worldPanel()
    self.UI.setXml([=[
<Panel position="0 0 -70" rotation="0 0 180" width="440" height="1000" scale="0.225 0.099 0.1" color="#10372F" outline="#DFC18B" outlineSize="3 -3">
  <Panel width="414" height="974" color="#123D34" outline="#B29561" outlineSize="1 -1" raycastTarget="false"/>
  <Text fontSize="28" offsetXY="0 425" width="410" height="60" fontStyle="Bold" color="#EAC68A" raycastTarget="false">COMMUNITY  SETS</Text>
  <Panel width="312" height="3" color="#A58D58" offsetXY="0 383" raycastTarget="false"/>
  <Panel width="16" height="16" color="#E5BC75" offsetXY="0 383" rotation="0 0 45" raycastTarget="false"/>
  <Text id="featured" fontSize="66" offsetXY="0 305" width="394" height="106" fontStyle="Bold" color="#FFF0CE" raycastTarget="false">Dekko</Text>
  <Text id="picked" fontSize="33" offsetXY="0 232" width="386" height="62" color="#D9E9DB" raycastTarget="false">9 of 9 selected</Text>
  <Button id="open" width="348" height="105" offsetXY="0 107" fontSize="42" fontStyle="Bold" colors="#F1D099|#FFEBBD|#D3A465|#BBAC84" textColor="#18372F" onClick="galleryOpen">Open album</Button>
  <Text fontSize="26" offsetXY="0 8" width="388" height="78" color="#C6D8C8" raycastTarget="false">Private view</Text>
  <Button id="toggle" width="348" height="85" offsetXY="0 -95" fontSize="34" fontStyle="Bold" colors="#216B56|#2D8968|#154B3D|#2A5144" textColor="#FBF1D6" onClick="galleryToggle">Set ON</Button>
  <Text id="permission" fontSize="24" offsetXY="0 -173" width="400" height="58" color="#D3DDC9" raycastTarget="false">Host + promoted</Text>
  <Panel width="338" height="2" color="#A58D58" offsetXY="0 -228" raycastTarget="false"/>
  <Text fontSize="25" fontStyle="Bold" offsetXY="0 -282" width="380" height="60" color="#EAC68A" raycastTarget="false">ABILITY DECK</Text>
  <Text id="total" fontSize="54" fontStyle="Bold" offsetXY="0 -354" width="384" height="94" color="#FFF2CA" raycastTarget="false">69 cards</Text>
  <Text id="breakdown" fontSize="27" offsetXY="0 -433" width="394" height="55" color="#D7E6D8" raycastTarget="false">60 core + 9 added</Text>
</Panel>]=])
end

local function paintBoard()
    local set = config.sets[featured]
    local n = #selection()[ABILITIES]
    local core = #config.base[ABILITIES]
    local editable = not setupEnded()
    if not self.UI.loading then
        self.UI.setValue('featured', set.name)
        self.UI.setValue('picked', count(set)..' of '..#set.cards..' selected')
        self.UI.setAttribute('toggle','text',editable and (set.enabled and 'Set ON' or 'Set OFF') or 'Locked')
        self.UI.setAttribute('toggle','interactable',editable and 'true' or 'false')
        self.UI.setAttribute('toggle', 'colors', set.enabled and '#216B56|#2D8968|#154B3D|#2A5144'
            or '#824435|#9B503E|#653628|#4D3B32')
        self.UI.setValue('permission', editable and 'Host + promoted' or 'Game in progress')
        self.UI.setValue('total', (core + n)..' cards')
        self.UI.setValue('breakdown', core..' core + '..n..' added')
    end
    for _,link in pairs(refs) do
        local tile = getObjectFromGUID(link.card.ref)
        if tile then
            local active = included(link.set, link.card)
            tile.setColorTint(active and {1,1,1} or {0.50,0.51,0.52})
            local label = active and 'IN' or 'OUT'
            local tint = active and {0.05,0.35,0.26,1} or {0.52,0.19,0.13,1}
            local existing = -1
            for _,b in ipairs(tile.getButtons() or {}) do
                if b.click_function == 'galleryCard' then existing = b.index end
            end
            local spec = {
                function_owner=self, click_function='galleryCard', label=label,
                position={0.50,0.26,-0.86}, rotation={0,0,0}, scale={0.25,0.25,0.25},
                width=455, height=242, font_size=164, color=tint,
                font_color={1,0.96,0.80,1}, tooltip=editable and 'Change inclusion or view card' or 'Read in album'
            }
            if existing >= 0 then
                spec.index = existing
                tile.editButton(spec)
            else
                tile.createButton(spec)
            end
        end
    end
end

function galleryOpen(player)
    openBook(player, featured, 1)
end

function galleryToggle(player)
    changeSelection(player, config.sets[featured])
end

function galleryCard(tile, color)
    local ref = refs[tile.getGUID()]
    if not ref then return end
    if color == 'Grey' then return end
    local p = Player[color]
    if editor(p) then changeSelection(p, ref.set, ref.card)
    else openBook(p, ref.setIndex, ref.index) end
end


-- One screen-fit document, with every content change scoped to a seat. All art
-- is from the same hosted faces as the deck. Browsing never spawns a card.
local ink, brown, wine, gilt = '#34241B', '#775532', '#54202A', '#EAC184'
local jade, rust, ivory = '#175740', '#823F31', '#FFF0D0'
local W,H = 1068,650
local function buildBook()
    local root = {component='tts.stack', props={visible=false}, children={},
        style={width=W,height=H,padding=0,background='#481C22',borderWidth=3,
               borderColor='#BC8D4D',radius=14,shadowX=0,shadowY=9,shadowBlur=16,shadowColor='#000000A0'}}
    local nodes = {root=root}
    local function node(kind,id,x,y,w,h,bg,props,style)
        local look = {position='absolute',left=x,top=y,width=w,height=h,padding=0,
                      radius=0,background=bg or '#00000000'}
        for k,v in pairs(style or {}) do look[k] = v end
        nodes[id] = {component='tts.'..kind,style=look,props=props or {}}
        table.insert(root.children,id)
        return nodes[id]
    end
    local function block(id,x,y,w,h,color,radius,edge)
        node('stack',id,x,y,w,h,color,{}, {radius=radius or 0,borderWidth=edge and 1 or 0,
                                            borderColor=edge or color})
    end
    local function text(id,caption,x,y,w,h,size,color,align,font)
        node('text',id,x,y,w,h,nil,{text=caption},{font=font or 'crete-round',
            textAlign=align or 'center',fontSize=size,color=color or ink})
    end
    local function button(id,label,x,y,w,h,size,bg,fg,edge)
        local item = node('button',id,x,y,w,h,bg,{label=label,appearance='custom'},
            {color=fg or ivory,fontSize=size,font='crete-round',textAlign='center',radius=6,
             borderWidth=edge and 1 or 0,borderColor=edge or bg})
        item.events = {activate={callback='albumAction'}}
        return item
    end

    -- Binding, gold tooling and two paper leaves.
    block('trim',6,6,W-18,H-18,'#4C1C24',11,'#946034')
    block('line',26,67,1010,1,'#BF9253')
    text('brand','Set albums',30,10,217,47,33,gilt,'left','berkshire-swash')
    button('prevSet','‹',191,16,32,36,27,'#70333A',ivory,'#A57845')
    text('setTitle','',246,11,229,46,25,ivory)
    for i=1,3 do
        button('tab'..i,'',228+119*(i-1),13,114,43,18,jade,ivory,gilt)
    end
    button('nextSet','›',585,16,32,36,27,'#70333A',ivory,'#A57845')
    text('deckTotal','',621,15,238,39,18,gilt,'right')
    button('close','Close   ×',889,13,144,42,21,'#662731',ivory,'#B7844A')

    block('paperEdge',18,81,1026,544,'#A58150',8,'#5B391E')
    block('pages',18,77,1026,543,'#D9BD8D',7,'#E9C995')
    block('leftLeaf',18,73,420,542,'#F1E2C3',7,'#EAD2A5')
    block('rightLeaf',438,73,606,542,'#F9EDD4',7,'#EED6AF')
    block('leftFrame',26,81,403,526,'#F4E7CD',5,'#CFAC72')
    block('rightFrame',447,81,589,526,'#F7EAD0',5,'#CFAC72')
    block('spineOuter',428,73,20,542,'#C6A679')
    block('spineInner',433,73,10,542,'#A68255')
    block('spine',437,73,3,542,'#6E4B2F')
    for i,y in ipairs({119,221,333,445,546}) do
        block('holeA'..i,419,y,10,12,'#694724',5)
        block('holeB'..i,447,y,10,12,'#694724',5)
        block('loop'..i,421,y+1,34,9,'#A87737',4,'#604223')
        block('shine'..i,423,y+3,30,3,'#F8DA95',2)
    end
    -- Cards remain inspectable when an album or individual cards are out.
    text('indexTitle','',41,87,206,39,20,brown,'left')
    button('setSwitch','',253,89,159,35,18,jade,ivory)
    for i=1,9 do
        local x = 39+123*((i-1)%3)
        local y = 133+144*math.floor((i-1)/3)
        local item = button('face'..i,'',x+16,y,87,116,13,'#1D1513',ivory,'#B08342')
        item.style.backgroundSize='fit'
        item.style.borderWidth=3
        item.style.radius=4
        button('pick'..i,'',x+82,y+1,37,23,13,jade,ivory,'#E3C582')
        text('name'..i,'',x-3,y+115,125,25,16,ink)
    end
    block('footerLine',46,564,363,1,'#C6A56F')
    button('prevPage','‹',48,570,38,30,25,'#E3CCA4',ink)
    text('folio','',91,567,269,36,16,brown)
    button('nextPage','›',366,570,38,30,25,'#E3CCA4',ink)

    button('restoreSet','Include all',141,568,171,34,17,'#E7CDA1',ink,'#C29754')
    -- Reading page. The actual face can also be enlarged without changing the table.
    text('cardTitle','',469,94,312,55,33,wine)
    button('version','',786,101,223,40,18,'#E7CDA1',ink,'#C29754')
    block('headlineRule',484,151,516,1,'#BF9351')
    block('lozenge',735,146,11,11,'#A2743D')
    local cover=button('zoom','',476,179,233,325,16,'#1E1211',ivory,'#AC803F')
    cover.style.backgroundSize='fit'
    cover.style.borderWidth=3
    text('zoomHint','Enlarge face',476,504,233,32,16,brown)
    text('rules','',731,160,280,365,19,ink,'left')
    block('actionsRule',478,539,527,1,'#C6A56F')
    button('links','',476,550,233,44,17,'#E7CDA1',ink,'#C29754')
    text('cardNumber','',476,550,233,44,17,brown)
    button('include','',729,550,281,44,19,jade,ivory)
    button('prevLink','‹',732,477,43,41,28,'#E6D0AC',ink)
    button('nextLink','›',968,477,43,41,28,'#E6D0AC',ink)
    text('linkCount','',777,477,190,41,17,brown)
    button('shade','',0,0,W-6,H-6,22,'#160F11F5',ivory)
    local large=button('large','',315,18,432,605,13,'#0D0B0A',ivory,'#D1A966')
    large.style.backgroundSize='fit'
    button('back','Back to album',787,290,212,53,22,wine,ivory,gilt)
    self.VisualUI.setDocument({format='tts-ui',version=1,id='communitySets',root='root',nodes=nodes},
                              {space='screen-fit',width=W,height=H,x=-106,y=41})
end


local function linkedEntries(card)
    local links = {}
    for _,key in ipairs(card.uses or {}) do
        for _,entry in ipairs(config.pieces[key].entries) do table.insert(links,entry) end
    end
    return links
end

local function currentSet(book) return config.sets[book.setIndex] end
local function firstSlot(book) return math.floor((book.index - 1) / 9) * 9 end

render = function(color)
    local book = books[color]
    if not book then return end
    local set = currentSet(book)
    local card = set.cards[book.index]
    local activePrint = chosen(card)
    local print = book.preview and version(card,book.preview) or activePrint
    local preview = print ~= activePrint
    local links = linkedEntries(print)
    local detail = links[book.link]
    local editing = editor(Player[color])
    local edits, cache = {}, book.cache
    local function put(id,name,value,op)
        local key = id..'.'..name
        if cache[key] == value then return end
        cache[key] = value
        table.insert(edits,{op=op or 'property',id=id,name=name,value=value})
    end
    local function style(id,name,value) put(id,name,value,'style') end
    local function show(id,visible) put(id,'visible',visible) end
    local function caption(id,s) put(id,'text',s) end
    local function label(id,s) put(id,'label',s) end
    show('prevSet',#config.sets>3)
    show('nextSet',#config.sets>3)
    show('setTitle',#config.sets==1)
    for i=1,3 do
        local tab = 'tab'..i
        local group = config.sets[3*math.floor((book.setIndex-1)/3)+i]
        show(tab,#config.sets>1 and group~=nil)
        if group and #config.sets>1 then
            label(tab,group.name)
            style(tab,'fontSize',#group.name>11 and 13 or 17)
            style(tab,'background',group.enabled and jade or '#683C3B')
            style(tab,'borderColor',group==set and '#FAD084' or '#997452')
            style(tab,'borderWidth',group==set and 3 or 1)
        end
    end
    caption('setTitle',set.name)
    style('setTitle','fontSize',#set.name>16 and 17 or 25)
    caption('deckTotal',(#config.base[ABILITIES]+#selection()[ABILITIES])..' abilities   /   '..(setupEnded() and 'Locked' or (editing and 'Editing' or 'View only')))
    caption('indexTitle',count(set)..' of '..#set.cards..' selected')
    label('setSwitch',editing and (set.enabled and 'Disable set' or 'Enable set') or (set.enabled and 'Set on' or 'Set off'))
    style('setSwitch','background',set.enabled and jade or rust)
    put('setSwitch','enabled',editing)
    local first = firstSlot(book)
    for slot=1,9 do
        local index = first + slot
        local row = set.cards[index]
        local face, pick, name = 'face'..slot,'pick'..slot,'name'..slot
        show(face,row~=nil)
        show(pick,row~=nil)
        show(name,row~=nil)
        if row then
            local active = included(set,row)
            style(face,'backgroundImage',chosen(row).art)
            style(face,'borderColor',index==book.index and '#AC4520' or '#AC894A')
            style(face,'opacity',active and 1 or 0.57)
            caption(name,row.name..(row.versions and ('  v'..number(row,chosen(row))) or ''))
            style(name,'color',index==book.index and '#9B381E' or ink)
            label(pick,active and 'IN' or 'OUT')
            style(pick,'background',active and jade or rust)
        end
    end
    local pages = math.ceil(#set.cards/9)
    show('prevPage',pages>1)
    show('nextPage',pages>1)
    local restore = editing and count(set) < #set.cards
    show('restoreSet',restore)
    show('folio',not restore)
    caption('folio',pages>1 and ('Page '..(math.floor(first/9)+1)..' of '..pages) or 'Select a card to read')
    local text = (detail or print).text
    local title = (detail or print).name
    caption('cardTitle',title)
    style('cardTitle','fontSize',#title>16 and 22 or #title>12 and 27 or 33)
    local versionText = 'v'..number(card,print)..'  ·  '..(print.label or '')
    label('version',card.versions and (versionText..'   ›') or 'Version 1')
    put('version','enabled',card.versions~=nil)
    style('version','background',preview and '#F1CC83' or card.versions and '#E7CDA1' or '#F0DEC0')
    style('version','fontSize',#versionText>25 and 14 or 18)
    local art = detail and detail.art or print.art
    caption('zoomHint',preview and ('Preview   /   v'..number(card,activePrint)..' selected') or 'Enlarge face')
    caption('rules',text)
    style('rules','fontSize',#text>395 and 15 or #text>295 and 16 or #text>225 and 18 or 20)
    style('rules','height',detail and #links>1 and 302 or 365)
    style('zoom','backgroundImage',art)
    show('cardNumber',#links==0)
    caption('cardNumber','Card '..book.index..' of '..#set.cards)
    show('links',#links>0)
    if #links>0 then
        local category = #print.uses==1 and config.pieces[print.uses[1]].name or 'Linked effects'
        label('links',detail and ('Back to '..card.name) or (category..'  ›'))
    end
    for _,id in ipairs({'prevLink','nextLink','linkCount'}) do show(id,detail~=nil and #links>1) end
    if detail then caption('linkCount',book.link..' of '..#links) end
    local active = included(set,card)
    label('include', preview and (editing and ('Use '..versionText) or ('Selected   /   '..activePrint.label))
          or editing and ((active and 'Remove ' or 'Add ')..card.name) or (active and 'In the deck' or 'Left out'))
    style('include','fontSize',(#card.name>16 or preview and #versionText>23) and 15 or 19)
    style('include','background',(preview or active) and jade or rust)
    put('include','enabled',editing)
    show('large',book.zoom)
    show('shade',book.zoom)
    show('back',book.zoom)
    if book.zoom then style('large','backgroundImage',art) end
    show('root',true)
    while #edits>0 do
        local batch = {}
        for i=1,math.min(#edits,120) do batch[i]=table.remove(edits,1) end
        self.VisualUI.edit(batch,{player_color=color})
    end
end


refresh = function()
    paintBoard()
    for color in pairs(books) do render(color) end
end

closeBook = function(color)
    if not books[color] then return end
    books[color] = nil
    self.VisualUI.hide('root',{player_color=color})
end

-- Grey is shared by every spectator. Use an individual, explicitly requested
-- reader so one spectator cannot change another spectator's page.
local function spectatorReader(player,setIndex,index,link,preview)
    local set = config.sets[setIndex]
    local card = set.cards[index]
    local print = preview or chosen(card)
    local links = linkedEntries(print)
    local detail = links[link]
    local actions, names = {}, {}
    local function action(label,fn)
        table.insert(names,label)
        table.insert(actions,fn)
    end
    local function browse(i,j,k)
        return function() spectatorReader(player,i,j,k or 0) end
    end
    for i,album in ipairs(config.sets) do
        if i~=setIndex then action('Album  /  '..album.name,browse(i,1)) end
    end
    for i,entry in ipairs(set.cards) do
        action((included(set,entry) and 'In' or 'Out')..'  /  '..entry.name,browse(setIndex,i))
    end
    if card.versions then
        local other=nextVersion(card,print)
        action('Read  /  '..other.label,function() spectatorReader(player,setIndex,index,0,other) end)
    end
    for i,entry in ipairs(links) do
        action('Effect  /  '..entry.name,function() spectatorReader(player,setIndex,index,i,print) end)
    end
    if editor(player) then
        if chosen(card) ~= print then
            action('Use  /  '..print.label,function() changeSelection(player,set,card,nil,print) end)
        end
        action((set.enabled and 'Disable ' or 'Enable ')..set.name,function() changeSelection(player,set) end)
        action((included(set,card) and 'Remove ' or 'Add ')..card.name,function() changeSelection(player,set,card) end)
    end
    local item = detail or print
    local label = print.label and ('  /  '..print.label..(print~=chosen(card) and ' (preview)' or '')) or ''
    player.showOptionsDialog(set.name..'  /  '..item.name..label..'\n'..item.text,names,1,
        function(_,i) if actions[i] and player.color=='Grey' then actions[i]() end end)
end

openBook = function(player,setIndex,index)
    if not player then return end
    if player.color == 'Grey' then
        spectatorReader(player,setIndex,index,0)
        return
    end
    local book = {setIndex=setIndex, index=index, link=0, zoom=false, cache={}, owner=player.steam_id, canEdit=editor(player)}
    books[player.color] = book
    render(player.color)
end

function albumAction(player,event)
    local color = player.color
    local book = books[color]
    if not book then return end
    local id = event.id
    if id == 'close' then closeBook(color) return end
    if book.zoom then
        if id=='large' or id=='back' or id=='shade' then book.zoom=false render(color) end
        return
    end
    local set = currentSet(book)
    local card = set.cards[book.index]
    local print = book.preview and version(card,book.preview) or chosen(card)
    local slot = tonumber(id:match('^face(%d)$') or id:match('^pick(%d)$'))
    if slot then
        local index = firstSlot(book)+slot
        if not set.cards[index] then return end
        if id:sub(1,4)=='pick' and editor(player) then
            changeSelection(player,set,set.cards[index]) return
        end
        book.index,book.link,book.preview = index,0,nil
    elseif id:match('^tab[123]$') then
        local target = 3*math.floor((book.setIndex-1)/3)+tonumber(id:sub(-1))
        if config.sets[target] then book.setIndex,book.index,book.link=target,1,0 end
    elseif id=='prevSet' or id=='nextSet' then
        book.setIndex = 1+(book.setIndex-1+(id=='nextSet' and 1 or -1)) % #config.sets
        book.index,book.link = 1,0
    elseif id=='prevPage' or id=='nextPage' then
        local page = (math.floor((book.index-1)/9)+(id=='nextPage' and 1 or -1))%math.ceil(#set.cards/9)
        book.index,book.link = 9*page+1,0
    elseif id=='version' and card.versions then
        local nextPrint=nextVersion(card,print)
        book.preview,book.link=nextPrint~=chosen(card) and nextPrint.id or nil,0
    elseif id=='setSwitch' then
        changeSelection(player,set) return
    elseif id=='restoreSet' then
        changeSelection(player,set,nil,true) return
    elseif id=='include' then
        if print~=chosen(card) then return changeSelection(player,set,card,nil,print) end
        changeSelection(player,set,card) return
    elseif id=='links' then book.link = book.link>0 and 0 or 1
    elseif id=='nextLink' or id=='prevLink' then
        local n = #linkedEntries(print)
        if n>0 then book.link = 1 + (book.link-1+(id=='nextLink' and 1 or -1)) % n end
    elseif id=='zoom' then book.zoom = true end
    if currentSet(book).cards[book.index]~=card then book.preview=nil end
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

local function hookReference(setIndex,index)
    local set = config.sets[setIndex]
    local card = set.cards[index]
    if not card.ref then return end
    refs[card.ref] = {card=card, set=set, setIndex=setIndex, index=index}
    local tile = getObjectFromGUID(card.ref)
    if tile then
        tile.addContextMenuItem('Read in album',function(color)
            if color ~= 'Grey' then openBook(Player[color],setIndex,index) end
        end)
    end
end

-- Reload only the affected tile, then reattach both of its context actions.
updateReference = function(card)
    local tile,link = getObjectFromGUID(card.ref),refs[card.ref]
    if not tile or not link then return end
    local print = chosen(card)
    local mesh = tile.getCustomObject()
    mesh.image,mesh.image_bottom,mesh.image_secondary=print.art,print.art,print.art
    tile.setDescription(JSON.decode(print.raw).Description)
    tile.setCustomObject(mesh)
    tile.reload()
    Wait.frames(function()
        hookReference(link.setIndex,link.index)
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
    end
    for color,book in pairs(books) do
        local p = Player[color]
        if not p.seated or p.steam_id ~= book.owner then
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
    featured = 1
    keepTribute()
    worldPanel()
    buildBook()
    addContextMenuItem('Community set albums',function(color)
        if color ~= 'Grey' then openBook(Player[color],featured,1) end
    end)
    Wait.frames(function()
        keepTribute(true)
        for i,set in ipairs(config.sets) do
            for j,card in ipairs(set.cards) do
                if card.ref then featured=i end
                hookReference(i,j)
            end
        end
        paintBoard()
        Wait.time(updateLocks,0.6,-1)
    end,10)
end
