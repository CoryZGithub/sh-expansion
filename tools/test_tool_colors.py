"""Exercise the Expansion Tool and Line Drawer without changing a live table."""
import unittest

from expansion import script_files
from test_runoff import LuaRuntime


FIXTURE = """
options = {zoneType=1}
Global = {getTable=function(key) assert(key=='options') return options end}
Player = {White={admin=true}, Blue={admin=false}}
-- The named Black seat is dark grey. The button background itself uses true black.
local palette = {
    White='ffffff', Brown='713b17', Red='da1a18', Orange='f4641d', Yellow='e7e52c',
    Green='31b32b', Teal='21b19b', Blue='1e87ff', Purple='a020f0', Pink='f570ce', Black='404040'
}
function stringColorToRGB(name)
    local hex=palette[name]
    local function channel(i) return tonumber(hex:sub(i,i+1),16)/255 end
    return {r=channel(1), g=channel(3), b=channel(5)}
end
self = {
    clearInputs=function() inputs={} end,
    createInput=function(field) table.insert(inputs,field) end,
    clearButtons=function() buttons={} ordered={} end,
    createButton=function(b)
        assert(b.function_owner==self and (b.width==0 or _G[b.click_function]))
        local copy={}
        for k,v in pairs(b) do copy[k]=v end
        table.insert(ordered,copy)
        buttons[b.click_function=='nulFunc' and b.label or b.click_function]=copy
    end,
    editButton=function(update)
        local button=assert(ordered[update.index+1])
        for k,v in pairs(update) do button[k]=v end
    end,
    removeButton=function(index)
        local button=table.remove(ordered,index+1)
        buttons[button.click_function=='nulFunc' and button.label or button.click_function]=nil
    end
}
function click(action, who)
    assert(buttons[action], action)
    _G[action](self,who or 'White')
end
local function channels(c) return c.r or c[1], c.g or c[2], c.b or c[3] end
function checkContrast(b)
    local function linear(c) return c<=0.04045 and c/12.92 or ((c+0.055)/1.055)^2.4 end
    local function luminance(c)
        local r,g,b=channels(c)
        return 0.2126*linear(r)+0.7152*linear(g)+0.0722*linear(b)
    end
    local bg,fg=luminance(b.color),luminance(b.font_color)
    assert((math.max(bg,fg)+0.05)/(math.min(bg,fg)+0.05)>=4.5, 'Low contrast for '..b.click_function..' '..b.label)
end
function checkColors(b, name, selected)
    assert(b.label==name, name)
    local r,g,blue=channels(b.color)
    local x,y,z=channels(selected and (RGB or stringColorToRGB)(name) or {0,0,0})
    assert(r==x and g==y and blue==z, 'Wrong background for '..name)
    checkContrast(b)
end
function checkChoice(b, name, selected)
    assert(b.label==name and b.position[1]==0, b.label)
    local mark=assert(buttons['✓'])
    assert((mark.position[3]==b.position[3])==selected)
    assert(mark.width==0 and mark.height==0 and mark.position[1]<-b.width*0.0021/2)
    assert(b.hover_color and b.press_color)
    for _,fill in ipairs({b.color,b.hover_color,b.press_color}) do
        local r,g,blue=channels(fill)
        if name=='Liberal' then assert(blue>1.5*g and blue>2*r) end
        if name=='Fascist' then assert(r>2*g and r>2*blue) end
        checkContrast({color=fill,font_color=b.font_color,click_function=b.click_function,label=name})
    end
    assert(b.hover_color~=b.color and b.press_color~=b.hover_color)
end
-- On these tiles 300 button units cover about 0.63 local units.
function checkSpacing(minimum)
    local function extent(b,axis)
        local size=axis==1 and b.width or b.height
        return size*(b.scale and b.scale[axis] or 1)*0.0021/2
    end
    for i,a in ipairs(ordered) do
        for j=i+1,#ordered do
            local b=ordered[j]
            local dx=math.abs(a.position[1]-b.position[1])-extent(a,1)-extent(b,1)
            local dz=math.abs(a.position[3]-b.position[3])-extent(a,3)-extent(b,3)
            assert(math.max(dx,dz)>=minimum, a.click_function..' touches '..b.click_function)
        end
    end
end
function checkSeat(action, i, selected, width)
    local b=buttons[action..i]
    checkColors(b,COLOR_TABLE[i],selected)
    assert(b.width==(width or (options.zoneType==6 and 200 or 300)) and b.height==100, action..i)
    assert(b.font_size==50 and not b.scale)
end
refreshButtons()
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class ToolColorTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute(script_files()[1]["a44a3c"].read_text(encoding="utf-8"))
        self.vm.execute(FIXTURE)

    def test_main_menu_columns_share_edges_and_even_gaps(self):
        self.vm.execute("""
            local columns={
                {'drawMenu','sdMenu','spyMenu','inspMenu'},
                {'spelunMenu','gambleMenu','fisherMenu','martyrMenu','dervishMenu'},
                {'reshufMenu','abDrawMenu','giveEfMenu','givepMenu'},
                {'shufStart','passedStart','lockStart','randMenu'}
            }
            local function x(b) return b.position[1]*480 end
            local function top(b) return b.position[3]*480-b.height/2 end
            local function bottom(b) return b.position[3]*480+b.height/2 end
            local function same(a,b) assert(math.abs(a-b)<0.01, a..' vs '..b) end
            local first=buttons.drawMenu
            local gap=top(buttons.sdMenu)-bottom(first)
            assert(#ordered==20 and gap>0)
            for c,column in ipairs(columns) do
                local head=buttons[column[1]]
                same(top(head),top(first))
                same(bottom(buttons[column[#column]]),bottom(buttons.inspMenu))
                if c>1 then same(x(head)-x(buttons[columns[c-1][1]])-head.width,gap) end
                for i,name in ipairs(column) do
                    local b=buttons[name]
                    same(x(b),x(head))
                    same(b.width,first.width)
                    same(b.height,head.height)
                    if i>1 then same(top(b)-bottom(buttons[column[i-1]]),gap) end
                    if #column==4 then same(top(b),top(buttons[columns[1][i]])) end
                    checkContrast(b)
                end
            end
            same(x(buttons.abilityPage),x(first))
            same(buttons.abilityPage.width,first.width)
            same(top(buttons.abilityPage),-bottom(buttons.inspMenu))
            for _,b in ipairs({buttons.abilityPage,buttons.promStart,buttons.givetMenu}) do
                same(top(first)-bottom(b),gap)
            end
        """)

    def test_page_navigation_keeps_the_grid_and_permission_indicator(self):
        self.vm.execute("""
            getObjectFromGUID=function(guid) return guid~='a0af10' end
            local original=ordered
            for _,restricted in ipairs({false,true}) do
                promOnly=restricted
                click('abilityPage')
                assert(state==16 and buttons.returnFunc and not buttons.toolDeckCheck)
                click('returnFunc')
                assert(state==0 and #ordered==#original)
                assert(buttons.promStart.label==(restricted and '★' or '☆'))
                for i,b in ipairs(ordered) do
                    local prior=original[i]
                    assert(b.click_function==prior.click_function and b.width==prior.width and b.height==prior.height)
                    assert(b.position[1]==prior.position[1] and b.position[3]==prior.position[3])
                end
            end
        """)

    def test_page_two_deck_check_uses_the_album_and_fits_during_setup(self):
        self.vm.execute("""
            local status='ON'
            local album={call=function(fn,color)
                if fn=='galleryDeckCheck' then return status end
                assert(fn=='galleryToggleDeckCheck' and color=='White')
                status='OFF'
            end}
            getObjectFromGUID=function(guid)
                if guid=='a0af10' then return album end
                return true
            end
            click('abilityPage')
            assert(buttons.toolDeckCheck.label=='Deck check\\nON')
            checkSpacing(0.02)
            checkContrast(buttons.toolDeckCheck)
            click('toolDeckCheck')
            assert(buttons.toolDeckCheck.label=='Deck check\\nOFF')
            checkContrast(buttons.toolDeckCheck)
            click('returnFunc')
            click('abilityPage')
            assert(buttons.toolDeckCheck.label=='Deck check\\nOFF')
            status=nil
            abilityPage()
            assert(not buttons.toolDeckCheck and buttons.toolRecycle.width==490)
            checkSpacing(0.02)
        """)

    def test_ability_buttons_and_handoff_colors_are_separate(self):
        self.vm.execute("""
            checkSpacing(0.02)
            click('givetMenu')
            for i=1,10 do checkColors(buttons['giveTool'..i],COLOR_TABLE[i],true) end
            checkSpacing(0.05)
        """)

    def test_choices_keep_their_order_size_and_selection(self):
        self.vm.execute("""
            for _,case in ipairs({
                {'spelun','Discard','Top Card','Second Card'},
                {'gamble','Guess','Fascist','Liberal'},
                {'martyr','Policy','Liberal','Fascist'}
            }) do
                click(case[1]..'Menu')
                local size=buttons.opt0.font_size
                local initial={buttons.opt0,buttons.opt1}
                assert(option==0 and buttons[case[2]] and size>=80)
                for _,choice in ipairs({0,1,0}) do
                    click('opt'..choice)
                    click('setPlayer6')
                    assert(option==choice and player=='Green')
                    assert(buttons.opt0.width==buttons.opt1.width)
                    for i=0,1 do
                        local b=buttons['opt'..i]
                        local name=case[3+i]
                        local action=buttons[i==0 and case[1]..'Start' or 'returnFunc']
                        checkChoice(b,name,i==choice)
                        local original=initial[i+1]
                        assert(b.width==original.width and b.label==original.label)
                        for k=1,3 do assert(b.position[k]==original.position[k]) end
                        assert(b.position[3]==action.position[3] and b.height==action.height)
                        assert(b.font_size==size)
                    end
                    checkSpacing(0.025)
                end
                click('returnFunc')
                assert(option==0 and player=='' and state==0)
            end
        """)

    def test_all_effect_presets_and_typed_name(self):
        self.vm.execute("""
            local names={'Poisoner','Detective','Artifacts','Enchantments','Desperado','Potions'}
            click('giveEfMenu')
            for i=1,#names do
                click('opt'..(i-1))
                assert(option==i-1 and buttons.giveEfStart)
                for j,name in ipairs(names) do
                    local b=buttons['opt'..(j-1)]
                    checkChoice(b,name,i==j)
                end
                checkSpacing(0.025)
            end
            local input=inputs[1]
            assert(input.position[3]-buttons.opt5.position[3]>(input.height+buttons.opt5.height)*0.0021/2)
            getDeckFromZoneByGUID=function()
                return {getQuantity=function() return 1 end,getObjects=function() return {{name='Aegis'}} end}
            end
            local edit=_G[input.input_function]
            edit(self,'White','Aeg',true)
            assert(option==5)
            edit(self,'White','Aegis',false)
            assert(option==6 and efName=='Aegis' and inputs[1]==input)
            assert(not buttons['✓'])
            for i,name in ipairs(names) do assert(buttons['opt'..(i-1)].label==name) end
            click('setPlayer5')
            assert(option==6 and inputs[1].value=='Aegis')
            click('opt3')
            assert(option==3)
            checkChoice(buttons.opt3,'Enchantments',true)
        """)

    def test_random_selection_actions_align_with_start_and_cancel(self):
        self.vm.execute("""
            click('randMenu')
            local a,b=buttons.randSelAll,buttons.randDeselAll
            assert(a.position[3]==buttons.randStart.position[3] and b.position[3]==buttons.returnFunc.position[3])
            assert(a.font_size==b.font_size and a.height==b.height)
            checkContrast(a)
            checkContrast(b)
            checkSpacing(0.025)
            click('randSelAll')
            for i=1,10 do checkSeat('setTargets',i,true) end
            click('randDeselAll')
            for i=1,10 do checkSeat('setTargets',i,false) end
        """)

    def test_start_and_cancel_have_a_narrow_gap(self):
        self.vm.execute("""
            click('inspMenu')
            click('setPlayer10')
            click('setTargets7')
            click('setTargets8')
            local start,cancel=buttons.inspectStart,buttons.returnFunc
            assert(start.label=='Start' and cancel.label=='Cancel')
            assert(start.position[1]==cancel.position[1] and start.position[3]==-cancel.position[3])
            assert(start.height==300 and cancel.height==300)
            local gap=cancel.position[3]-start.position[3]-(start.height+cancel.height)*0.0021/2
            assert(gap>=0.025 and gap<=0.065, 'Check the Start/Cancel gap')
        """)

    def test_both_draw_counters_have_a_narrow_gap_and_keep_the_count(self):
        self.vm.execute("""
            for _,suffix in ipairs({'Draw','AbDraw'}) do
                click(suffix=='Draw' and 'drawMenu' or 'abDrawMenu')
                local dec,inc='dec'..suffix,'inc'..suffix
                local minus,plus=buttons[dec],buttons[inc]
                assert(minus.label=='-' and plus.label=='+')
                assert(minus.position[1]==-plus.position[1] and minus.position[3]==plus.position[3])
                assert(minus.width==250 and plus.width==250)
                local gap=plus.position[1]-minus.position[1]-(minus.width+plus.width)*0.0021/2
                assert(gap>=0.025 and gap<=0.055, 'Check the draw counter gap')
                click('setPlayer6')
                click(inc)
                assert(drawNum==2 and inputs[1].label==2 and player=='Green')
                click(dec)
                click(dec)
                assert(drawNum==1 and inputs[1].label==1 and player=='Green')
                click('returnFunc')
            end
        """)

    def test_inspector_and_multiple_targets_are_independent(self):
        self.vm.execute("""
            click('inspMenu')
            assert(buttons.Inspector and buttons.Inspected and buttons.inspectStart)
            click('setPlayer10')
            for _,i in ipairs({6,9,5,10}) do click('setTargets'..i) end
            assert(player=='Pink' and numSelected==4)
            checkSeat('setPlayer',10,true)
            for _,i in ipairs({6,9,5,10}) do checkSeat('setTargets',i,true) end
            click('setTargets10')
            click('setPlayer1','Blue')
            assert(player=='Pink' and numSelected==3)
            checkSeat('setPlayer',10,true)
            checkSeat('setTargets',10,false)
            click('returnFunc')
            click('inspMenu')
            assert(player=='' and numSelected==0)
        """)

    def test_all_seats_match_in_both_columns_before_and_after_clicks(self):
        self.vm.execute("""
            for _,size in ipairs({10,12}) do
                options.zoneType=size==12 and 6 or 1
                click('inspMenu')
                assert(not buttons['setPlayer'..(size+1)] and not buttons['setTargets'..(size+1)])
                for i=1,size do
                    checkSeat('setPlayer',i,false)
                    checkSeat('setTargets',i,false)
                    click('setPlayer'..i)
                    click('setTargets'..i)
                    checkSeat('setPlayer',i,true)
                    checkSeat('setTargets',i,true)
                    if i>1 then checkSeat('setPlayer',i-1,false) end
                end
                assert(numSelected==size)
                click('returnFunc')
            end
        """)

    def test_seat_highlights_clear_their_neighbors_in_both_pickers(self):
        self.vm.execute("""
            for _,size in ipairs({10,12}) do
                options.zoneType=size==12 and 6 or 1
                click('inspMenu')
                click('setPlayer6')
                for _,i in ipairs({6,9,5,10}) do click('setTargets'..i) end
                for i=1,size do
                    local a,b=buttons['setPlayer'..i],buttons['setTargets'..i]
                    assert(math.abs(b.position[1]-a.position[1]-1.7)<0.001)
                    assert(a.position[3]==b.position[3] and a.width==b.width and a.height==b.height)
                end
                checkSpacing(0.025)
                click('returnFunc')
            end
        """)

    def test_shared_menus_keep_their_selection_modes(self):
        self.vm.execute("""
            for _,menu in ipairs({'sdMenu','givepMenu','randMenu'}) do
                click(menu)
                click('setTargets6')
                click('setTargets9')
                checkSeat('setTargets',6,true)
                checkSeat('setTargets',9,true)
                assert(numSelected==2)
                click('returnFunc')
            end
            click('dervishMenu')
            click('setSingleTarget1')
            click('setSingleTarget2')
            assert(buttons.Target and numSelected==1)
            checkSeat('setSingleTarget',1,false)
            checkSeat('setSingleTarget',2,true)
        """)


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class LineDrawerTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        self.vm.execute(script_files()[1]["5b518b"].read_text(encoding="utf-8"))
        self.vm.execute(FIXTURE)

    def test_every_seat_is_readable_selected_and_unselected(self):
        self.vm.execute("""
            local seats={}
            for _,action in ipairs({'setPlayer1-','setPlayer2-','setLineColor'}) do
                for i=1,10 do
                    checkSeat(action,i,false,250)
                    click(action..i)
                    checkSeat(action,i,true,250)
                    click(action..i)
                    checkSeat(action,i,false,250)
                    table.insert(seats,buttons[action..i])
                end
            end
            for i,a in ipairs(seats) do
                for j=i+1,#seats do
                    local b=seats[j]
                    if a.position[3]==b.position[3] then
                        assert(math.abs(a.position[1]-b.position[1])-a.width*0.0021>=0.05)
                    end
                end
            end
            click('givetMenu')
            for i,name in ipairs(COLOR_TABLE) do checkColors(buttons['giveTool'..i],name,true) end
        """)

    def test_columns_and_line_ink_are_independent(self):
        self.vm.execute("""
            local lines={}
            Global.getVectorLines=function() return lines end
            Global.setVectorLines=function(v) lines=v end
            click('setPlayer1-6')
            click('setPlayer2-6')
            click('setLineColor5')
            checkSeat('setPlayer1-',6,true,250)
            checkSeat('setPlayer2-',6,true,250)
            checkSeat('setLineColor',5,true,250)
            promOnly=true
            click('setPlayer2-9','Blue')
            assert(player1=='Green' and player2=='Green' and lineColor=='Yellow')
            click('setPlayer2-9')
            click('drawLineFunc')
            assert(#lines>0 and player1=='' and player2=='' and lineColor=='Yellow')
            for _,line in ipairs(lines) do
                assert(line.player1=='Green' and line.player2=='Purple' and line.color=='Yellow')
            end
            checkSeat('setLineColor',5,true,250)
            click('setPlayer1-9')
            click('setPlayer2-6')
            click('remLineFunc')
            assert(#lines==0 and #lineTable==0)
        """)
