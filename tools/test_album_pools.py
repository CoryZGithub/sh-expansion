"""Exercise album selections and the real pre-deal checks without dealing to a live lobby."""
import copy
import json
import unittest

from expansion import ABILITIES, EFFECTS, plain, top
from gallery import PLAYERS, packed
import test_dekko
import test_gallery


@unittest.skipUnless(test_gallery.LuaRuntime, "Local Lua runtime required")
class AlbumPools(unittest.TestCase):
    setUp = test_dekko.AlbumRuntime.setUp
    boot = test_dekko.AlbumRuntime.boot
    totals = test_dekko.AlbumRuntime.totals
    click = test_dekko.AlbumRuntime.click
    view = test_dekko.AlbumRuntime.view

    def validate(self, draws=30, draft=False):
        return self.g.galleryValidate(self.lua.table_from(dict(draws=draws, draft=draft)))

    def install_cards(self, cards):
        deck = json.loads(self.g.deck(ABILITIES))
        deck["ContainedObjects"] = cards
        deck["DeckIDs"] = [card["CardID"] for card in cards]
        deck["CustomDeck"] = {k: v for card in cards for k, v in card["CustomDeck"].items()}
        self.g.install(packed(deck))

    def state_two(self):
        cards = json.loads(self.g.deck(ABILITIES))["ContainedObjects"]
        index = next(i for i, c in enumerate(cards) if plain(c["Nickname"]) == "Lobbyist")
        first = cards[index]
        second = first.pop("States")["2"]
        second["States"] = {"1": first}
        cards[index] = second
        return cards

    def test_private_browsing_shared_membership_and_save(self):
        g = self.g
        g.open("Red")
        g.press("Red", "players")
        self.assertFalse(g.view("Red", "mark4.enabled"))
        for button in ("mark4", "setSwitch", "print4", "include"):
            g.press("Red", button)
        self.totals()
        self.click("library", "mark1")
        self.assertEqual(self.view("mark1.label"), "OUT")
        self.assertEqual(self.view("inCount.text"), "59 of 60 abilities IN")
        self.assertEqual(g.view("Red", "cardTitle.text"), "Blooming")
        self.click("players", "layout2", "print4", "include")
        self.assertEqual(self.view("include.label"), "Remove from deck")
        self.assertEqual(self.view("inCount.text"), "1 of 45 abilities IN")
        self.totals()
        self.assertIs(self.validate(), True)
        self.boot(g.onSave(), {k: g.deck(k) for k in (ABILITIES, EFFECTS)})
        self.g.open("White")
        self.click("library")
        self.assertEqual(self.view("mark1.label"), "OUT")
        self.click("players")
        self.assertEqual(self.view("mark4.label"), "IN")
        self.assertIs(self.validate(), True)
        self.g.started = True
        self.g.tick()
        self.click("mark4", "setSwitch", "library", "mark2")
        self.assertFalse(self.view("mark2.enabled"))
        self.totals()
        self.assertIs(self.validate(), True)

    def test_player_copies_keep_faces_states_and_scripts_with_a_common_back(self):
        original = top(self.game, PLAYERS)
        self.g.install(packed(original))
        self.click("players", "setSwitch")
        self.totals(105)
        self.assertEqual(json.loads(self.g.deck(PLAYERS)), original)
        cards = json.loads(self.g.deck(ABILITIES))["ContainedObjects"]
        self.assertEqual(len({c["GUID"] for c in cards}), 105)
        self.assertIs(self.validate(), True)
        back = next(iter(cards[0]["CustomDeck"].values()))["BackURL"]
        originals = {c["Nickname"]: c for c in original["ContainedObjects"]}
        for card in cards[60:]:
            ref = originals[card["Nickname"]]
            for c, source in [(card, ref), (card["States"]["2"], ref["States"]["2"])]:
                face = next(iter(c["CustomDeck"].values()))
                self.assertNotEqual(c["GUID"], source["GUID"])
                self.assertEqual(c["CardID"] % 100, source["CardID"] % 100)
                self.assertEqual(c["LuaScript"], source["LuaScript"])
                self.assertEqual(face["FaceURL"], next(iter(source["CustomDeck"].values()))["FaceURL"])
                self.assertEqual(face["BackURL"], back)
        self.click("setSwitch")
        self.totals()

    def test_shuffled_lobbyist_retains_state_and_order_on_other_edits(self):
        self.click("setSwitch")
        cards = self.state_two()[::-1]
        self.install_cards(cards)
        self.assertIs(self.validate(), True)
        self.click("library", "mark1", "players", "mark4")
        kept = [c for c in cards if plain(c["Nickname"]) != "Mimic"]
        live = json.loads(self.g.deck(ABILITIES))["ContainedObjects"]
        self.assertEqual(live[:-1], kept)
        self.assertEqual(plain(live[-1]["Nickname"]), "Blooming")
        self.assertIs(self.validate(), True)
        self.totals(70, 72)

    def test_missing_wrong_duplicate_loose_or_split_blocks_without_rebuilding(self):
        self.click("setSwitch")
        cards = json.loads(self.g.deck(ABILITIES))["ContainedObjects"]
        scavenger = next(c for c in cards if plain(c["Nickname"]) == "Scavenger")
        short = [c for c in cards if c != scavenger]
        wrong = copy.deepcopy(scavenger)
        wrong["GUID"] = "bad000"
        for replacement in ([], [wrong], [short[0]]):
            self.install_cards(short + replacement)
            original = self.g.deck(ABILITIES)
            self.assertIn("Scavenger is missing", self.validate())
            self.click("library", "mark1")
            self.assertEqual(self.view("mark1.label"), "IN")
            self.assertIn("Scavenger", self.g.notice)
            self.assertEqual(self.g.deck(ABILITIES), original)
        self.install_cards(cards + [cards[0]])
        self.assertIn("Remove Mimic", self.validate())
        self.install_cards(cards)
        self.lua.execute("""
            local lookup = getObjectFromGUID
            function getObjectFromGUID(guid)
                if guid~='eea120' then return lookup(guid) end
                return {getObjects=function() return {lookup('a0f25c'),extra} end}
            end
            extra={tag='Card',getName=function() return 'A stray card' end}
        """)
        self.assertIn("A stray card is loose", self.validate())
        self.lua.execute("extra={tag='Deck'}")
        self.assertIn("Combine the stacks", self.validate())
        self.lua.execute("extra=nil")
        self.assertIs(self.validate(), True)

    def test_deck_check_permissions_save_and_manual_cards(self):
        g = self.g
        self.assertEqual(g.galleryDeckCheck(), "ON")
        g.galleryToggleDeckCheck("Red")
        self.assertIn("Only the host", g.notice)
        self.assertEqual(g.galleryDeckCheck(), "ON")
        self.click("setSwitch")
        cards = json.loads(g.deck(ABILITIES))["ContainedObjects"]
        self.install_cards([c for c in cards if plain(c["Nickname"]) != "Scavenger"])
        g.alter(EFFECTS)
        stacks = {k: g.deck(k) for k in (ABILITIES, EFFECTS)}
        self.assertIn("Scavenger", self.validate())
        g.galleryToggleDeckCheck("Blue")
        self.assertEqual(g.galleryDeckCheck(), "OFF")
        self.assertIs(self.validate(), True)
        self.click("library", "mark1")
        self.assertIn("Scavenger", g.notice)
        self.assertEqual(stacks, {k: g.deck(k) for k in stacks})
        self.boot(g.onSave(), stacks)
        g = self.g
        self.assertEqual(g.galleryDeckCheck(), "OFF")
        self.assertIs(self.validate(), True)
        g.galleryToggleDeckCheck("White")
        self.assertEqual(g.galleryDeckCheck(), "ON")
        self.assertNotIn("skipDeckCheck", json.loads(g.onSave()))
        self.assertIn("Scavenger", self.validate())
        g.started = True
        g.galleryToggleDeckCheck("White")
        self.assertIsNone(g.galleryDeckCheck())
        self.assertIn("locked", g.notice)
        self.assertIn("Scavenger", self.validate())

    def test_manual_draft_needs_a_dealable_stack_and_locks_through_reload(self):
        g = self.g
        g.galleryToggleDeckCheck("White")
        cards = self.state_two()
        self.install_cards(cards[:41])
        self.assertIn("Need 42", self.validate(40, True))
        self.install_cards(cards[:42])
        self.assertIs(self.validate(40, True), True)
        g.drafters = self.lua.table_from(list(range(10)))
        g.galleryDrafted(self.lua.table_from([c["GUID"] for c in cards[:40]]))
        self.install_cards(cards[40:42])
        self.boot(g.onSave(), {k: g.deck(k) for k in (ABILITIES, EFFECTS)})
        self.assertIsNone(self.g.galleryDeckCheck())
        self.g.galleryToggleDeckCheck("Blue")
        self.assertIn("locked", self.g.notice)
        self.assertIn("already started", self.validate(40, True))
        self.assertIs(self.validate(0), True)

    def test_manual_setup_only_needs_a_stack_when_drawing(self):
        self.g.galleryToggleDeckCheck("White")
        self.lua.execute("getObjectFromGUID('c66a7a').destruct()")
        self.assertIs(self.validate(), True)
        self.lua.execute("getObjectFromGUID('a0f25c').destruct()")
        self.assertIn("Return the Abilities deck", self.validate())
        self.assertIs(self.validate(0), True)

    def test_start_and_draft_check_first_and_warn_only_the_caller(self):
        script = self.game["LuaScript"]
        self.lua.execute(script[script.index("function shxReadyForDeal"):script.index("function setupCoroutine()")])
        self.lua.execute("""
            local lookup = getObjectFromGUID
            local objects = {}
            function getObjectFromGUID(guid) return objects[guid] or lookup(guid) end
            objects.a0af10={call=function(fn,args)
                requested=args.draws
                return _G[fn](args)
            end}
            options={zoneType=1,expansionAmount=3,expansionOptionEnabled=8}
            seats={'White','Red','Orange','Yellow','Green','Teal','Blue','Purple','Pink','Brown'}
            getSeatedPlayers=function() return seats end
            broadcastToColor=function(msg,color) warning=msg recipient=color end
            startLuaCoroutine=function(_,fn) coroutineName=fn end
            Global.call=function(fn,args) return _G[fn](args) end
            bit32={band=function(v,mask) return v end}
            liberal_zone_guids={'open'} fascist_zone_guids={'hidden'}
            objects.open={getObjects=function() return {'up'} end}
            objects.hidden={getObjects=function() return {'down'} end}
            function isBoardCardBelowAbility(c) return c=='up' end
            function isBoardCardAboveHiddenAbility(c) return c=='down' end
            function isBoardCardAboveAbility() return false end
            function isBoardCardBelowHiddenAbility() return false end
        """)
        g = self.g
        g.setupStart(None, "White")
        self.assertEqual((g.requested, g.coroutineName), (32, "setupCoroutine"))
        self.lua.execute("coroutineName=nil seats[10]=nil seats[9]=nil")
        g.setupStart(None, "Blue")
        self.assertEqual((g.requested, g.coroutineName), (26, "setupCoroutine"))
        g.coroutineName = None
        g.alter(EFFECTS)
        g.setupStart(None, "Blue")
        self.assertIn("Cannot start.", g.warning)
        self.assertIn("Player Effects", g.warning)
        self.assertEqual(g.recipient, "Blue")
        self.assertIsNone(g.coroutineName)
        g.galleryToggleDeckCheck("White")
        g.setupStart(None, "Blue")
        self.assertEqual(g.coroutineName, "setupCoroutine")
        g.coroutineName = None
        g.galleryToggleDeckCheck("White")
        draft = top(self.game, "f6877f")["LuaScript"]
        self.lua.execute(draft[draft.index("function setupStart("):draft.index("function shufflePlayersCoroutine")])
        g.setupStart(None, "White")
        self.assertEqual(g.requested, 32)
        self.assertIn("Cannot draft.", g.warning)
        self.assertEqual(g.recipient, "White")
        self.assertIsNone(g.coroutineName)
        self.assertEqual(g.options.expansionAmount, 3)
        self.lua.execute("""
            SETUP_BOARD_GUID='board'
            local lookup=getObjectFromGUID
            function getObjectFromGUID(guid)
                if guid=='board' then return {scale=function() end} end
                return lookup(guid)
            end
            function deleteCustomBoardCards() end
            function settingsPannelMakeButtons() end
            function dealAbilityDecks() dealing=true end
            local get=Global.getTable
            Global.getTable=function(k) return k=='options' and options or get(k) end
            Global.setTable=function(k,v) options=v end
        """)
        g.galleryToggleDeckCheck("Blue")
        g.setupStart(None, "White")
        self.assertTrue(g.dealing)
        self.assertEqual(g.options.expansionAmount, 0)

    def test_ten_seat_draft_exempts_only_dealt_cards_even_after_reload(self):
        cards = self.state_two()
        self.install_cards(cards)
        self.assertIn("Need 61 abilities", self.validate(59))
        self.assertIs(self.validate(40, True), True)
        self.g.drafters = self.lua.table_from(list(range(10)))
        self.g.galleryDrafted(self.lua.table_from([c["GUID"] for c in cards[:40]]))
        self.install_cards(cards[40:])
        self.assertIs(self.validate(0), True)
        self.boot(self.g.onSave(), {k: self.g.deck(k) for k in (ABILITIES, EFFECTS)})
        self.assertIs(self.validate(0), True)
        self.install_cards(cards[39:])
        self.assertIs(self.validate(0), True)
        self.install_cards(cards[41:])
        self.assertIn(plain(cards[40]["Nickname"]), self.validate(0))
