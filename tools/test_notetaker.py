"""Exercise the generated board and the shared controls in separate Lua environments."""
import unittest

from test_runoff import LuaRuntime, ROOT


TABLE = """
started,Global,self=true,_G,_G
players={'Red','Green','Purple','Brown','White','Orange','Pink','Teal','Blue','Yellow'}
Player={}
for _,color in ipairs(players) do Player[color]={admin=true,host=true,steam_id='local'} end
function spectators()
    for _,p in pairs(Player) do p.admin,p.host=false,false end
end
function getLuaScript() return source end
function getVar(key) return _G[key] end
getTable=getVar
function call(name,args) return _G[name](args) end
function stringColorToRGB() return {1,1,1} end
function forceObjectToPlayer(o,seat) o.seat=seat end
function getObjectFromGUID() return nil end
function getObjects() return { {getVar=function() end}, board } end
function setNotes() end
noteTakerNotes,noteTakerCurrLine={defaultLine()},1
noteTakerNotes[1].color1='Orange'
spawned=0
function spawnObject(params)
    if params.type=='Notecard' then return end -- private screen
    spawned=spawned+1
    local o={name=params.type,buttons=0}
    o[1]=o -- setupBoard also accepts a one-element argument list from Global.call
    local env=setmetatable({self=o},{__index=_G})
    env._G=env
    function o.getVar(k) return env[k] end
    function o.setVar(k,v) env[k]=v end
    function o.setLock(v) o.locked=v end
    function o.setDescription() end
    function o.clearButtons() o.buttons=0 end
    function o.createButton() o.buttons=o.buttons+1 end
    function o.setCustomObject(t) o.custom=t end
    function o.setLuaScript(s)
        assert(not s:find('setLuaScript'))
        assert(load(s,'board','t',env))()
        env.forceObjectToPlayer=forceObjectToPlayer
        env.onLoad('')
    end
    board=o
    return o
end
"""


@unittest.skipIf(LuaRuntime is None, "Install optional lupa to run Lua simulation")
class NoteTakerTests(unittest.TestCase):
    def setUp(self):
        self.vm = LuaRuntime()
        source = (ROOT / "tts/Global/global.lua").read_text(encoding="utf-8")
        self.vm.globals().source = source
        self.vm.execute(source)
        self.vm.execute(TABLE)

    def test_hotseat_has_one_board_and_reassigns_it_in_place(self):
        self.vm.execute("""
            setupNoteTaker()
            assert(spawned==1 and board.seat=='White' and board.locked and board.buttons>0)
            local first=board
            setupNoteTaker()
            assert(onChat('notetaker blue',Player.White)==false)
            assert(onChat('notetaker Pink',Player.Blue)==false)
            assert(first==board and spawned==1 and board.seat=='Pink' and board.buttons>0)
            assert(board.getVar('playerNoteTaker')=='Pink')
            assert(noteTakerNotes[1].color1=='Orange' and noteTakerCurrLine==1)
        """)

    def test_seated_host_precedes_promoted_seats(self):
        self.vm.execute("""
            spectators()
            Player.White.admin,Player.Red.admin=true,true
            Player.Teal.admin,Player.Teal.host=true,true
            setupNoteTaker()
            assert(spawned==1 and board.seat=='Teal')
            onChat('notetaker Green',Player.Yellow)
            assert(board.seat=='Teal')
            onChat('notetaker Orange',Player.Red)
            assert(spawned==1 and board.seat=='Orange')
        """)

    def test_spectating_host_uses_one_promoted_player(self):
        self.vm.execute("""
            spectators()
            Player.Pink.admin,Player.Yellow.admin=true,true
            setupNoteTaker()
            assert(spawned==1 and board.seat=='Yellow')
        """)

    def test_spectating_host_with_no_admin_does_not_grant_white_control(self):
        self.vm.execute("""
            spectators()
            setupNoteTaker()
            assert(spawned==1 and board.seat=='White' and board.getVar('playerNoteTaker')=='')
            setupBlue(board,'White')
            assert(board.seat=='White')
            onChat('notetaker Red',{admin=true})
            assert(spawned==1 and board.seat=='Red')
        """)

    def test_all_styles_keep_one_board_and_private_modes_stay_private(self):
        self.vm.execute("""
            for mode=1,8 do
                board,spawned,options.noteType=nil,0,mode
                setupNoteTaker()
                setupNoteTaker()
                assert(spawned==1 and board.getVar('sharedHistory')==(mode<7))
                assert(board.getVar('cooperative')==(mode==8))
                if mode==5 then assert(board.custom.image) end
                if mode==6 then assert(board.custom.mesh) end
                if mode>6 then
                    assert(setupNoteTaker('Green') and board.getVar('playerNoteTaker')=='White')
                end
            end
        """)


if __name__ == "__main__":
    unittest.main()
