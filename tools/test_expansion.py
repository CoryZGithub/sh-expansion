"""Offline tests use copies in memory only. No changes to the table or save files."""
import argparse
import copy
import json
import tempfile
import unittest
import xml.etree.ElementTree as ET
from collections import Counter
from pathlib import Path

from expansion import (ABILITIES, CORE, EFFECTS, FACES, GALLERY_OUTPUT, MULTIPLAYER_OUTPUT, OUTPUT, VERSION,
                       PUBLIC_STATS_ONLY, ROOT, SCOREBOARD, TABLE_BUILDS, add_ability, add_table_options,
                       assemble, copy_scripts, hosted_card,
                       load_source, plain, round_export, script_files, top, verify, walk)


def specimen():
    return {
        "name": "Test fixture",
        "description": "[Test only.]",
        "guid": "c0de01",
        "sheet": 9201,
        "face_url": "https://assets.invalid/test-only.jpg",
    }


class TableOptionTests(unittest.TestCase):
    def test_build_and_live_check_default_to_the_linked_album(self):
        for allow_host in (False, True):
            parser = argparse.ArgumentParser()
            add_table_options(parser, allow_host=allow_host)
            for flags in ([], ["--latest"], ["--gallery"]):
                self.assertEqual(TABLE_BUILDS[parser.parse_args(flags).variant], (GALLERY_OUTPUT, {"gallery": True}))
            self.assertEqual(TABLE_BUILDS[parser.parse_args(["--development"]).variant], (OUTPUT, {}))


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

    def test_oracle_ui_starts_private_with_the_board_policy_sheet(self):
        ui = ET.fromstring("<UI>" + self.table["XmlUI"] + "</UI>")
        panel = ui.find(".//Panel[@id='shxOracle']")
        self.assertEqual("false", panel.get("active"))
        self.assertEqual(" ", panel.get("visibility"))
        assets = {row["Name"]: row["URL"] for row in self.table["CustomUIAssets"]}
        policy = self.table["LuaScript"].split("function spawnPolicyCard(", 1)[1].split("local card = ", 1)[0]
        self.assertIn(assets["shxPolicies"], policy)
        self.assertEqual(["shxOracle1", "shxOracle4"], [e.get("id") for e in panel.findall("RawImage")])
        for image in panel.findall("RawImage"):
            self.assertEqual("shxPolicies", image.get("texture"))
            self.assertEqual("0.75 0 0.25 0.5", image.get("uvRect"))
        self.assertEqual({"shxOracleKeep", "shxOracleSwap"},
                         {b.get("id") for b in panel.findall("Button") if b.get("onClick") == "shxOracleChoose"})
        self.table.pop("CustomUIAssets")
        with self.assertRaisesRegex(ValueError, "Oracle"):
            verify(self.table)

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
        effects = copy.deepcopy(top(built, EFFECTS))
        self.assertEqual("68", top(built, "4738c3")["Nickname"])
        new = effects["ContainedObjects"].pop()
        self.assertEqual("Blackmailed", new["Nickname"])
        self.assertEqual(137100, effects["DeckIDs"].pop())
        self.assertEqual(new["CustomDeck"]["1371"], effects["CustomDeck"].pop("1371"))
        self.assertEqual(top(self.original, EFFECTS), effects)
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
            face = json.loads((ROOT / "additions" / f"{name.lower()}.json").read_bytes())["face_file"]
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

    def test_multiplayer_uses_all_nine_current_steam_faces(self):
        local = assemble()
        self.assertEqual(top(local, SCOREBOARD)["GMNotes"], PUBLIC_STATS_ONLY)
        top(local, SCOREBOARD)["GMNotes"] = ""
        self.assertNotEqual(OUTPUT, MULTIPLAYER_OUTPUT)
        self.assertNotEqual("TS_Save_1055667.json", MULTIPLAYER_OUTPUT.name)
        expected = json.dumps(local)
        links = json.loads((FACES / "steam.json").read_bytes())
        revised = {f"{name}-v5-2-4.png" for name in (
            "oracle", "pactmaker", "runoff", "conspirator", "smuggler", "wager", "benefactor")}
        retained = {"blackmailer-v5-2-3.png", "blackmailer-one-vote-v5-2-3.png",
                    "scavenger-v5-2-3.png", "blackmailed-lace-v5-2-1.png"}
        self.assertEqual(revised | retained, set(links))
        self.assertEqual(len({entry["url"] for entry in links.values()}), len(links))
        for filename, entry in links.items():
            uri = (FACES / filename).as_uri()
            copies = {"blackmailed-lace-v5-2-1.png": 2, "blackmailer-one-vote-v5-2-3.png": 0}
            self.assertEqual(expected.count(uri), copies.get(filename, 5))
            self.assertEqual(hosted_card({"face_file": filename}, links)["face_url"], entry["url"])
            expected = expected.replace(uri, entry["url"])
        shared = assemble(multiplayer=True)
        self.assertEqual(f"SH Expansion - Multiplayer {VERSION}", shared["SaveName"])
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
        filename = json.loads((ROOT / "additions" / "oracle.json").read_bytes())["face_file"]
        spec = {"face_file": filename}
        manifest = json.loads((FACES / "steam.json").read_bytes())
        for edit in ({"sha256": "0" * 64}, {"url": "file:///oracle.png"}, {"url": ""}):
            with self.subTest(edit=edit), self.assertRaises(ValueError):
                hosted_card(spec, {filename: manifest[filename] | edit})
        with self.assertRaisesRegex(ValueError, "Missing Steam Cloud"):
            hosted_card(spec, {})
        self.assertEqual({"face_file": filename}, spec)

    def test_scoreboard_keeps_workshop_service_without_saved_players(self):
        board = top(self.table, SCOREBOARD)
        original = top(self.original, SCOREBOARD)
        self.assertTrue(original["LuaScriptState"])
        self.assertEqual("", board["LuaScriptState"])
        for line in original["LuaScript"].splitlines():
            if line.startswith(("baseUrl =", "githubUrl =", "VERSION =")):
                self.assertIn(line, board["LuaScript"].splitlines())
        board["LuaScriptState"] = original["LuaScriptState"]
        with self.assertRaisesRegex(ValueError, "saved scoreboard session"):
            verify(self.table)
        board["LuaScriptState"] = ""
        board["LuaScript"] = board["LuaScript"].replace("shstats.herokuapp.com", "example.invalid")
        with self.assertRaisesRegex(ValueError, "SHStats"):
            verify(self.table)

    def test_scoreboard_uses_the_same_script_on_every_build(self):
        source = script_files()[1][SCOREBOARD].read_text(encoding="utf-8")
        for mode in ("development", "practice", "multiplayer", "gallery", "host"):
            with self.subTest(mode=mode):
                table = assemble() if mode == "development" else assemble(**{mode: True})
                board = top(table, SCOREBOARD)
                self.assertEqual(board["LuaScript"], source)
                self.assertEqual(board["LuaScriptState"], "")
                self.assertEqual(board["GMNotes"], PUBLIC_STATS_ONLY if mode in ("development", "practice") else "")


if __name__ == "__main__":
    unittest.main()
