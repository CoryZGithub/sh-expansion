"""Offline tests use copies in memory only. No changes to the table or save files."""
import copy
import json
import tempfile
import unittest
from collections import Counter
from pathlib import Path

from expansion import (ABILITIES, CORE, EFFECTS, FACES, MULTIPLAYER_OUTPUT, OUTPUT,
                       SCOREBOARD, add_ability, assemble, copy_scripts, hosted_card,
                       load_source, plain, round_export, script_files, top, verify, walk)


def specimen():
    return {
        "name": "Test fixture",
        "description": "[Test only.]",
        "guid": "c0de01",
        "sheet": 9201,
        "face_url": "https://assets.invalid/test-only.jpg",
    }


class ExpansionTests(unittest.TestCase):
    def setUp(self):
        self.original = load_source()
        self.table = copy.deepcopy(self.original)
        copy_scripts(self.table)
        self.rows = json.loads((CORE / "cards.json").read_bytes())

    def test_project_and_cards(self):
        verify(self.table)
        self.assertEqual(21, len(script_files()[1]))
        self.assertEqual(29, sum(bool(o.get("LuaScript")) for o in walk(self.table)))
        for guid in (ABILITIES, EFFECTS):
            self.assertEqual(top(self.table, guid), top(self.original, guid))
        self.assertEqual(3, json.loads(self.table["LuaScriptState"])["o"]["expansionAmount"])

    def test_midgame_exports_are_distinct_from_custom_project_objects(self):
        with tempfile.TemporaryDirectory() as directory:
            card = Path(directory) / "Card · abcdef.lua"
            self.assertTrue(round_export("abcdef", card))
            self.assertFalse(round_export("a44a3c", Path(directory) / "Card · a44a3c.lua"))
            self.assertFalse(round_export("abcdef", Path(directory) / "Other · abcdef.lua"))
            card.write_text("function onDrop() end", encoding="utf-8")
            self.assertFalse(round_export("abcdef", card))
            for routine in ("addJaCard", "addNeinCard", "createPolicyCardWait"):
                card.write_text(f"-- workaround for rewind error\nGlobal.call('{routine}')", encoding="utf-8")
                self.assertTrue(round_export("abcdef", card))
                self.assertFalse(round_export("123456", card))
            board = Path(directory) / "Chess Board · abcdef.lua"
            board.write_text("playerNoteTaker = 'White'\nnoteTakerOnLoad(saveString)", encoding="utf-8")
            self.assertTrue(round_export("abcdef", board))

    def test_effects_and_joke(self):
        effects = [c for c in self.rows if c.get("source_abilities")]
        self.assertEqual(29, len(effects))
        self.assertEqual(41, sum(len(c["card_ids"]) for c in effects))
        self.assertNotIn("Mark of Shame", {c["name"] for c in effects})
        self.assertEqual(Counter({1: 1, 3: 1, 5: 2}),
                         Counter(c["round_offset"] for c in effects if c["kind"] == "Drink"))
        self.assertEqual(["Detective"], self.rows[69]["source_abilities"])
        self.assertEqual(["Detective"], self.rows[70]["source_abilities"])
        self.assertTrue(all(len(self.rows[i]["card_ids"]) == 5 for i in (69, 70)))

    def test_printed_face_rulings(self):
        rules = {c["name"]: c for c in self.rows}
        self.assertIn("election tracker", rules["Hacker"]["text"])
        self.assertIn("abilities or artifacts", rules["Enforcer"]["text"])
        self.assertNotIn("three rounds", rules["Amulet of Warding"]["text"])
        self.assertIn("three rounds", rules["Amulet of Warding"]["hover_text"])
        self.assertEqual("[After voting,] check.", plain("[FFFFFF][After voting,] check.[-]"))

    def test_plain_and_scripted_additions(self):
        original = top(self.original, ABILITIES)
        for script in ("", "function onLoad() end\n"):
            with self.subTest(script=bool(script)):
                table = copy.deepcopy(self.table)
                card = add_ability(table, specimen(), script)
                verify(table)
                deck = top(table, ABILITIES)
                self.assertEqual(61, len(deck["DeckIDs"]))
                self.assertEqual(original["ContainedObjects"], deck["ContainedObjects"][:-1])
                self.assertEqual(original["DeckIDs"], deck["DeckIDs"][:-1])
                self.assertEqual(920100, deck["DeckIDs"][-1])
                self.assertEqual("Ability", card["GMNotes"])
                self.assertEqual(script, card["LuaScript"])
                self.assertNotIn("States", card)
                self.assertTrue(card["CustomDeck"]["9201"]["BackIsHidden"])
                self.assertTrue(card["HideWhenFaceDown"])
                self.assertEqual(original["CustomDeck"]["1324"]["BackURL"],
                                 card["CustomDeck"]["9201"]["BackURL"])
                self.assertEqual(table, json.loads(json.dumps(table)))

    def test_collisions_and_malformed_definitions(self):
        for patch in ({"guid": "a0f25c"}, {"guid": "dadca5"}, {"sheet": 1324}, {"sheet": 1210},
                      {"name": "mIMIC"}, {"guid": "oops"}, {"face_url": "https://"},
                      {"face_url": "https://user:pass@assets.invalid/test"}, {"sheet": 1.1}):
            with self.subTest(patch=patch), self.assertRaises(ValueError):
                add_ability(self.table, specimen() | patch)
        self.assertEqual(top(self.original, ABILITIES), top(self.table, ABILITIES))

    def test_wrong_card_order_fails(self):
        top(self.table, ABILITIES)["DeckIDs"].reverse()
        with self.assertRaisesRegex(ValueError, "order"):
            verify(self.table)

    def test_installed_additions_and_unchanged_core(self):
        built = assemble()
        original = top(self.original, ABILITIES)
        deck = top(built, ABILITIES)
        self.assertEqual(69, len(deck["DeckIDs"]))
        self.assertEqual(original["DeckIDs"], deck["DeckIDs"][:60])
        self.assertEqual(top(self.original, EFFECTS), top(built, EFFECTS))
        self.assertEqual("69", top(built, "b525aa")["Nickname"])
        for original_card, installed in zip(original["ContainedObjects"], deck["ContainedObjects"]):
            old = copy.deepcopy(original_card)
            for item in walk(old):
                for sheet in item.get("CustomDeck", {}).values():
                    sheet["BackIsHidden"] = True
            self.assertEqual(old, installed)
        back = original["CustomDeck"]["1324"]["BackURL"]
        for node in walk(deck):
            for sheet in node.get("CustomDeck", {}).values():
                self.assertTrue(sheet["BackIsHidden"])
                self.assertEqual(back, sheet["BackURL"])
        positions = set()
        for n, name in enumerate(("Oracle", "Pactmaker", "Runoff", "Blackmailer", "Conspirator", "Smuggler",
                                  "Wager", "Scavenger", "Benefactor"), 61):
            card = deck["ContainedObjects"][n-1]
            ref = top(built, f"a0ae{n}")
            self.assertEqual(f"a0ac{n}", card["GUID"])
            self.assertEqual(plain(card["Nickname"]), name)
            self.assertEqual(card["Description"], ref["Description"])
            alt = card["States"]["2"]
            self.assertEqual(alt["GUID"], f"a0ad{n}")
            self.assertEqual(alt, {k:v for k,v in card.items() if k != "States"} | {"GUID": f"a0ad{n}"})
            self.assertEqual(sum(item.get("GUID") == alt["GUID"] for item in walk(built)), 1)
            self.assertTrue(card["HideWhenFaceDown"] and ref["Locked"])
            self.assertEqual("Custom_Tile", ref["Name"])
            self.assertNotIn("States", ref)
            self.assertNotIn("CardID", ref)
            face = "blackmailer-v3-1.png" if name == "Blackmailer" else f"{name.lower()}.png"
            self.assertEqual(ref["CustomImage"]["ImageURL"], (FACES / face).as_uri())
            self.assertEqual(ref["CustomImage"]["ImageURL"], deck["CustomDeck"][str(n+1300)]["FaceURL"])
            positions.add((ref["Transform"]["posX"],ref["Transform"]["posZ"]))
        self.assertEqual(len(positions), 9)

    def test_local_card_faces_are_bound_to_project(self):
        spec = specimen()
        spec.pop("face_url")
        for filename in ("../README.md", "absent.png", "art/oracle.png"):
            with self.assertRaises(ValueError):
                add_ability(self.table, spec | {"face_file": filename})

    def test_multiplayer_v4_uses_all_nine_steam_faces(self):
        local = assemble()
        self.assertNotEqual(OUTPUT, MULTIPLAYER_OUTPUT)
        self.assertNotEqual("TS_Save_1055667.json", MULTIPLAYER_OUTPUT.name)
        expected = json.dumps(local)
        links = json.loads((FACES / "steam.json").read_bytes())
        self.assertEqual({"oracle.png", "pactmaker.png", "runoff.png",
                          "blackmailer-v3-1.png", "conspirator.png", "smuggler.png",
                          "wager.png", "scavenger.png", "benefactor.png"}, set(links))
        self.assertEqual(len({entry["url"] for entry in links.values()}), len(links))
        for filename, entry in links.items():
            uri = (FACES / filename).as_uri()
            self.assertEqual(expected.count(uri), 5)
            self.assertEqual(hosted_card({"face_file": filename}, links)["face_url"], entry["url"])
            expected = expected.replace(uri, entry["url"])
        shared = assemble(multiplayer=True)
        self.assertEqual("SH Expansion - Multiplayer v4", shared["SaveName"])
        self.assertNotIn("file://", json.dumps(shared).lower())
        self.assertEqual(json.loads(expected) | {"SaveName": shared["SaveName"]}, shared)

    def test_multiplayer_rejects_a_remapped_play_state(self):
        shared = assemble(multiplayer=True)
        deck = top(shared, ABILITIES)
        play = deck["ContainedObjects"][-1]["States"]["2"]
        play["CardID"] += 100
        with self.assertRaisesRegex(ValueError, "Play state sheet mismatch"):
            verify(shared)
        play["CardID"] -= 100
        sheet = str(play["CardID"] // 100)
        play["CustomDeck"][sheet]["FaceURL"] = "file:///wrong-face.png"
        with self.assertRaisesRegex(ValueError, "Play state sheet mismatch"):
            verify(shared)

    def test_only_practice_gets_the_local_buttons_and_no_old_response_panel(self):
        game = assemble(practice=True)
        script = top(game, "a0ae63")["LuaScript"]
        self.assertNotIn("a0ae63", script_files()[1])
        self.assertEqual(script_files(practice=True)[1]["a0ae63"].read_text(encoding="utf-8"), script)
        self.assertIn("function onLoad(saved)", script)
        for label in ("Reply", "Deal 3", "Finish hand"):
            self.assertIn(f"add('{label}'", script)
        self.assertIn("shPracticeFail", script)
        self.assertIn("card.setState(2)", script)
        for variant in (assemble(),):
            self.assertNotIn("shPracticeFail", json.dumps(variant))
            self.assertNotIn("shxPlay", variant["XmlUI"])
            self.assertNotIn("shxVote", variant["XmlUI"])
            self.assertNotIn("Allow responses", variant["LuaScript"])
            self.assertNotIn("shxResolve", variant["LuaScript"])
            self.assertIn("function abilityPage()", top(variant,"a44a3c")["LuaScript"])
        with self.assertRaises(ValueError):
            assemble(practice=True, multiplayer=True)

    def test_invalid_play_state_ids_are_rejected(self):
        for guid in ("c0de01", "a44a3c", "abcdefg", "dadca5"):
            with self.subTest(guid=guid), self.assertRaises(ValueError):
                add_ability(self.table, specimen() | {"play_guid": guid})

    def test_hosted_art_never_silently_falls_back(self):
        spec = {"face_file": "oracle.png"}
        manifest = json.loads((FACES / "steam.json").read_bytes())
        for edit in ({"sha256": "0" * 64}, {"url": "file:///oracle.png"}, {"url": ""}):
            with self.subTest(edit=edit), self.assertRaises(ValueError):
                hosted_card(spec, {"oracle.png": manifest["oracle.png"] | edit})
        with self.assertRaisesRegex(ValueError, "Missing Steam Cloud"):
            hosted_card(spec, {})
        self.assertEqual({"face_file": "oracle.png"}, spec)

    def test_scoreboard_stays_offline(self):
        board = top(self.table, SCOREBOARD)
        self.assertEqual("", board["LuaScriptState"])
        self.assertIn("local DEVELOPMENT_MODE = true", board["LuaScript"])
        function = ""
        guarded = False
        for line in board["LuaScript"].splitlines():
            if line.startswith("function "):
                function, guarded = line, False
            if "if DEVELOPMENT_MODE then return" in line:
                guarded = True
            if "WebRequest." in line:
                self.assertTrue(guarded, function)


if __name__ == "__main__":
    unittest.main()
