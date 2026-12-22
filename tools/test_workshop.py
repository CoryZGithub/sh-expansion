"""Check the public Workshop package without uploading or starting a TTS game."""
import json
import re
import unittest

from expansion import GALLERY_GUID, ROOT, assemble, top
from workshop import REPO, SOURCE_URL, TITLE, build, check


class WorkshopEdition(unittest.TestCase):
    def test_description_links_to_existing_guides_and_credits(self):
        description = (ROOT / "workshop" / "description.txt").read_text(encoding="utf-8")
        self.assertIn(TITLE, description)
        links = re.findall(r"\[url=([^\]]+)\].+?\[/url\]", description)
        self.assertIn(SOURCE_URL, links)
        self.assertIn("https://creativecommons.org/licenses/by-nc-sa/4.0/", links)
        prefix = f"{REPO}/blob/master/"
        guides = [link.removeprefix(prefix) for link in links if link.startswith(prefix)]
        self.assertIn("MAKE_A_SET.md", guides)
        self.assertIn("MAKE_A_SET.md#send-a-set-made-in-tabletop-simulator", guides)
        self.assertIn("sets/CREATING.md", guides)
        self.assertIn("CONTRIBUTING.md#send-changes-back", guides)
        self.assertIn("CONTRIBUTING.md#maintain-your-own-edition", guides)
        for target in guides:
            name, _, anchor = target.partition("#")
            self.assertTrue((ROOT / name).is_file(), name)
            if anchor:
                headings = re.findall(r"^## (.+)$", (ROOT / name).read_text(encoding="utf-8"), re.M)
                self.assertIn(anchor, [heading.lower().replace(" ", "-") for heading in headings])

    def test_public_build_is_standalone_and_preserves_the_playable_table(self):
        host = assemble(host=True)
        game = build()
        self.assertEqual(game["GameMode"], TITLE)
        self.assertEqual(game["PlayerCounts"], [5, 10])
        self.assertNotIn("ProjectURL", game)
        self.assertEqual(game["ObjectStates"], host["ObjectStates"])
        self.assertEqual(game["LuaScriptState"], host["LuaScriptState"])
        self.assertIn("trusted_players = {}", game["LuaScript"])
        pages = {p["title"]: p["body"] for p in game["TabStates"].values()}
        self.assertIn(SOURCE_URL, pages["Community Sets"])
        self.assertIn("Deck check", pages["Community Sets"])
        for page in host["TabStates"].values():
            self.assertIn(page["body"], pages[page["title"]])

    def test_release_check_rejects_private_or_active_sessions(self):
        game = build()
        for field, value in (("ProjectURL", "local"), ("Note", "file:///private.png"),
                             ("LuaScriptState", '{"s":true,"p":["Red"]}')):
            with self.subTest(field=field), self.assertRaises(ValueError):
                check({**game, field: value})
        panel = top(game, GALLERY_GUID)
        album = json.loads(panel["LuaScriptState"])
        album["sets"][0]["enabled"] = True
        panel["LuaScriptState"] = json.dumps(album)
        with self.assertRaisesRegex(ValueError, "fresh album"):
            check(game)
