"""Exercise Dekko's Set with the linked controller and simulated TTS decks."""
import copy
import json
import unittest
from collections import Counter

from expansion import ABILITIES, EFFECTS, GALLERY_GUID, SCOREBOARD, assemble, top, plain
from gallery import manual_print, packed
import test_gallery


class AlbumBuild(unittest.TestCase):
    def test_dekko_group_and_original_prints(self):
        game = assemble(host=True)
        config = json.loads(top(game, GALLERY_GUID)["LuaScriptState"])
        group = config["sets"][0]
        self.assertEqual((group["id"], group["name"]), ("dekko", "Dekko's Set"))
        self.assertFalse(group["enabled"])
        self.assertNotIn("ProjectURL", game)
        self.assertEqual(top(game, SCOREBOARD)["GMNotes"], "")
        self.assertEqual(len(group["cards"]), 10)
        self.assertEqual(len(group["links"]), 16)
        self.assertEqual(len(group["artifacts"]), 2)
        self.assertEqual(len(group["markers"]), 2)
        self.assertEqual(group["cards"][-1]["uses"], ["last-will", "last-will-2"])
        self.assertEqual(len({c["ref"] for c in group["cards"]}), 10)
        for card in group["cards"]:
            self.assertEqual(top(game, card["ref"])["CustomImage"]["ImageURL"], card["art"])
        cards = config["library"]
        self.assertEqual(len({(row["art"], row["crop"]["cell"]) for row in cards}), 89)
        self.assertEqual(len({row["art"] for row in cards}), 4)
        self.assertTrue(all(r["art"].startswith("https://") for key in ["cards", "artifacts", "markers"]
                            for r in group[key] + cards))
        self.assertNotIn("Mark of Shame", {r["name"] for r in cards})

    def test_manual_prints_and_mimic_copy(self):
        panel = top(assemble(gallery=True), GALLERY_GUID)
        album = json.loads(panel["LuaScriptState"])
        testament = album["sets"][0]["cards"][-1]
        entries = [testament] + [album["pieces"][k] for k in [
            "last-will", "last-will-2", "deed-of-inheritance", "chalice-of-accord"]]
        cards = [json.loads(o["raw"]) for o in entries]
        self.assertEqual([plain(c["Nickname"]) for c in cards], [
            "Testament", "Last Will", "Last Will", "Artifact: Deed of Inheritance",
            "Artifact: Chalice of Accord"])
        self.assertEqual(len({c["GUID"] for c in cards}), 5)
        self.assertEqual(len({c["CardID"] for c in cards}), 5)
        for card, key in zip(cards, ["testament", "last-will", "last-will",
                                     "deed-of-inheritance", "chalice-of-accord"], strict=True):
            self.assertFalse(any(card.get(k) for k in ("States", "LuaScript", "XmlUI")))
            url = card["CustomDeck"][str(card["CardID"] // 100)]["FaceURL"]
            self.assertEqual(url, manual_print(key)["face_url"])
        self.assertIn("Cannot be revealed if it is on yourself.", cards[-1]["Description"])


@unittest.skipUnless(test_gallery.LuaRuntime, "Local Lua runtime required")
class AlbumRuntime(unittest.TestCase):
    boot = test_gallery.GalleryRuntime.boot
    totals = test_gallery.GalleryRuntime.totals

    def setUp(self):
        self.game = assemble(gallery=True)
        self.panel = top(self.game, GALLERY_GUID)
        self.boot(self.panel["LuaScriptState"])
        self.g.open("White")

    def click(self, *controls):
        for control in controls:
            self.g.press("White", control)

    def view(self, key):
        return self.g.view("White", key)

    def wall(self):
        return [o for o in self.g.getObjects().values() if o.tag == "Tile" and not o.hidden]

    def settings(self):
        return json.loads(self.g.onSave())["previews"]

    def choose_previews(self, *actions):
        self.g.galleryPreviews(self.g.Player.White)
        self.click(*actions, "applyPicker")

    def assert_aligned(self):
        ref = top(self.game, "03b376")["Transform"]
        edge = ref["posZ"] + ref["scaleZ"]
        tiles = self.wall()
        self.assertAlmostEqual(max(t.pos[3] + t.scale[3] for t in tiles), edge)
        self.assertLess(self.g.self.getPosition().z + 2.85, min(t.pos[3] - t.scale[3] for t in tiles))

    def test_two_album_views_and_related_cards(self):
        nodes = self.g.document.nodes
        for key in ("core", "layout3", "ledger", "entry1", "flag1"):
            self.assertIsNone(nodes[key])
        self.assertEqual([nodes[k].props.label for k in ("layout1", "layout2")], ["Card wall", "Field guide"])
        self.assertTrue(self.view("library.visible"))
        self.click("all", "core", "layout3")
        self.assertEqual(self.view("folio.text"), "14 designs")
        self.click("face2", "links")
        self.assertEqual(self.view("folio.text"), "12 designs")
        self.click("all")
        self.assertEqual(self.view("all.label"), "All  14")
        self.click("library")
        self.assertEqual(self.view("all.label"), "All  89")
        self.totals()

    def test_toggle_reuses_templates_and_updates_only_changed_badges(self):
        self.click("setSwitch")
        g = self.g
        g.open("Blue")
        g.press("Blue", "layout2")
        g.press("Blue", "face10")
        # A warm toggle must not parse the live decks or card templates again.
        g.getObjectFromGUID(ABILITIES).getJSON = None
        g.getObjectFromGUID(EFFECTS).getJSON = None
        parsed = []
        decode = g.JSON.decode
        def record(raw):
            parsed.append(json.loads(raw).get("Name"))
            return decode(raw)
        g.JSON.decode = record
        old = {t.getGUID(): t.edits for t in self.wall()}
        self.click("pick10")
        self.totals(69, 70)
        self.assertEqual([t.getGUID() for t in self.wall() if old[t.getGUID()] != t.edits], ["a0ae70"])
        self.assertEqual(self.view("pick10.label"), "OUT")
        self.assertEqual(g.view("Blue", "include.label"), "Add to deck")
        self.assertIn("70 player effects", g.view("Blue", "total.text"))
        g.press("Blue", "include")
        self.totals(70, 72)
        self.assertEqual(self.view("pick10.label"), "IN")
        self.assertEqual(g.view("Blue", "include.label"), "Remove from deck")
        self.assertEqual(g.view("Blue", "cardTitle.text"), "Testament")
        # The simulation uses one JSON read to install each native deck.
        self.assertEqual(parsed, ["Deck"] * 4)

    def test_hide_restore_while_preserving_decks_and_private_albums(self):
        g = self.g
        before = {key: g.deck(key) for key in (ABILITIES, EFFECTS)}
        g.open("Red")
        g.press("Red", "face3")
        g.galleryPreviews(g.Player.White)
        self.click("hideAll")
        self.assertEqual(self.view("summary.text"), "All previews hidden")
        self.assertEqual(len(self.wall()), 10)
        self.click("cancelPicker")
        self.assertTrue(self.settings()["shown"]["dekko"])
        self.choose_previews("check1")
        self.assertEqual(self.wall(), [])
        self.assertEqual(g.view("Red", "cardTitle.text"), "Runoff")
        self.assertFalse(g.getObjectFromGUID("a0ae63").interactable)
        self.assertEqual(len(g.getObjectFromGUID("a0ae63").getButtons()), 0)
        g.tile("White", 3)
        self.assertEqual(before, {key: g.deck(key) for key in before})
        self.boot(g.onSave())
        self.assertEqual(self.wall(), [])
        self.g.open("White")
        self.assertEqual(self.view("folio.text"), "10 designs")
        self.choose_previews("showAll")
        self.assertEqual(len(self.wall()), 10)
        for tile in self.wall():
            self.assertEqual(len(tile.getButtons()), 1)
            self.assertTrue(tile.interactable)
            self.assertAlmostEqual(tile.scale[1], 3.9)
        self.assertEqual(before, {key: self.g.deck(key) for key in before})

    def test_filters_follow_enabled_abilities_but_never_override_them(self):
        g = self.g
        self.choose_previews("mode2")
        self.assertEqual(self.wall(), [])
        g.galleryToggle(g.Player.White)
        self.assertEqual(len(self.wall()), 10)
        g.tile("White", 6)
        self.totals(69, 72)
        self.assertEqual(len(self.wall()), 9)
        self.choose_previews("mode3")
        smuggler, = self.wall()
        self.assertEqual(smuggler.getGUID(), "a0ae66")
        self.assertEqual(smuggler.getButtons()[1].label, "OUT")
        smuggler.read("Red")
        self.assertEqual(g.view("Red", "cardTitle.text"), "Smuggler")
        g.tile("White", 6)
        self.assertEqual(self.wall(), [])
        self.choose_previews("mode1")
        self.assertEqual(len(self.wall()), 10)
        self.totals(70, 72)

    def test_display_permissions_after_start_and_concurrent_edits(self):
        g = self.g
        g.galleryPreviews(g.Player.Red)
        self.assertIsNone(g.view("Red", "picker.visible"))
        g.started = True
        g.tick()
        g.galleryPreviews(g.Player.Blue)
        g.press("Blue", "mode3")
        self.choose_previews("hideAll")
        g.press("Blue", "applyPicker")
        self.assertEqual(self.wall(), [])
        self.assertIn("changed", g.notice)
        g.press("Blue", "showAll")
        g.Player.Blue.admin = False
        g.press("Blue", "applyPicker")
        self.assertEqual(self.wall(), [])
        g.observer.host = True
        g.galleryPreviews(g.observer)
        for option in ("Show all sets", "Apply"):
            index, = [k for k, v in g.grey.options.items() if v == option]
            g.grey.callback("", index)
        self.assertEqual(len(self.wall()), 10)
        self.assertEqual(g.label("toggle.text"), "Locked")
        self.totals()

    def test_preview_page_size_layout_and_save(self):
        state = json.loads(test_gallery.fixture(assemble(multiplayer=True), count=20))
        del state["previews"]["perPage"]  # Older tables default to ten.
        state["grid"]["z"] = 60.25  # Older tables anchored cards to the control strip.
        self.boot(packed(state))
        self.assertEqual(self.settings()["perPage"], 10)
        self.assert_aligned()
        self.assertAlmostEqual(self.g.self.getPosition().z, 60.2)
        before = [self.g.deck(k) for k in (ABILITIES, EFFECTS)]
        self.g.galleryPreviews(self.g.Player.White)
        self.click("check2", "size0")
        self.assertEqual(self.view("summary.text"), "30 cards on 1 page")
        self.assertEqual(len(self.wall()), 10)
        self.click("applyPicker")
        self.assertEqual(self.g.label("paging.active"), "false")
        self.assertEqual(self.g.label("toggle.active"), "false")
        self.assertEqual(len(self.wall()), 30)
        self.assert_aligned()
        self.assertAlmostEqual(self.g.self.getPosition().z, 52.0)
        positions = {(t.pos[1], t.pos[3]) for t in self.wall()}
        self.assertEqual(len(positions), 30)
        self.assertEqual(len({x for x, z in positions}), 10)
        self.assertEqual(len({z for x, z in positions}), 3)
        self.assertTrue(all(t.scale[1] == 3.9 for t in self.wall()))
        self.boot(self.g.onSave())
        self.assertEqual(self.settings()["perPage"], 0)
        self.assertEqual(positions, {(t.pos[1], t.pos[3]) for t in self.wall()})
        self.g.galleryPreviews(self.g.Player.White)
        self.click("size5", "cancelPicker")
        self.assertEqual(len(self.wall()), 30)
        for size, pages in [(5, 6), (10, 3), (15, 2), (20, 2), (30, 1), (40, 1)]:
            self.choose_previews("size" + str(size))
            self.assertEqual(self.g.label("pageNum"), f"1/{pages}")
            self.assertEqual(len(self.wall()), min(size, 30))
            self.assert_aligned()
            strip_z = self.g.self.getPosition().z
            self.g.galleryPage(self.g.Player.White, "", "wallPrev")
            self.assertEqual(len(self.wall()), 30 - (pages - 1) * size)
            self.assert_aligned()
            self.assertEqual(self.g.self.getPosition().z, strip_z)
        self.choose_previews("size0", "mode2")
        self.assertEqual(len(self.wall()), 0)
        self.choose_previews("mode3")
        self.assertEqual(len(self.wall()), 30)
        self.assertEqual(before, [self.g.deck(k) for k in (ABILITIES, EFFECTS)])

    def test_many_creators_share_preview_slots(self):
        state = json.loads(test_gallery.fixture(assemble(multiplayer=True), count=40))
        for i in range(4, 12):
            group = copy.deepcopy(state["sets"][2])
            group.update(id=f"set{i}", name=f"Set {i}")
            group["cards"][0].update(id=f"item{i}", name=f"Extra {i}")
            state["sets"].append(group)
            state["previews"]["shown"][group["id"]] = False
        self.boot(packed(state))
        g = self.g
        self.assertEqual(len(self.wall()), 10)
        self.choose_previews("only2")
        self.assertEqual(g.label("pageNum"), "1/4")
        self.assertEqual(g.label("paging.active"), "true")
        self.assertEqual(g.label("toggle.active"), "false")
        g.galleryPage(g.Player.Red, "", "wallNext")
        self.assertEqual(self.settings()["page"], 1)
        g.galleryPage(g.Player.White, "", "wallPrev")
        self.assertEqual(len(self.wall()), 10)
        self.assertEqual(len({(t.pos[1], t.pos[3]) for t in self.wall()}), 10)
        last, = [t for t in self.wall() if t.name == "Sample 40 • Reference"]
        last.read("Red")
        self.assertEqual(g.view("Red", "cardTitle.text"), "Sample 40")
        g.galleryPage(g.Player.Blue, "", "wallNext")
        self.assertEqual(g.label("pageNum"), "1/4")
        self.choose_previews("setsNext", "only1")
        self.assertEqual([t.name for t in self.wall()], ["Extra 11 • Reference"])
        self.choose_previews("check3")
        self.assertEqual(len(self.wall()), 2)
        self.assertEqual(g.label("toggle.active"), "false")
        g.galleryToggle(g.Player.White)
        self.totals()
        self.choose_previews("showAll")
        self.assertEqual(g.label("pageNum"), "1/6")
        self.choose_previews("size0")
        self.assertEqual(g.label("pageNum"), "1/1")
        self.assertEqual(len({(t.pos[1], t.pos[3]) for t in self.wall()}), 59)
        self.assert_aligned()
        self.assertTrue(all(-86 < t.pos[1] < -27 and 48 < t.pos[3] < 81
                            and 0 < t.scale[1] < 3.9 for t in self.wall()))
        self.choose_previews("only1")
        self.assertTrue(all(t.scale[1] == 3.9 for t in self.wall()))
        self.choose_previews("hideAll")
        self.assertEqual(self.wall(), [])
        self.totals()

    def test_full_set_and_independent_pool(self):
        self.totals()
        self.assertEqual(self.view("all.label"), "All  14")
        self.click("setSwitch")
        self.totals(70, 72)
        def inventory():
            return Counter(plain(c["Nickname"]) for c in json.loads(self.g.deck(EFFECTS))["ContainedObjects"])
        self.assertEqual(inventory()["Last Will"], 2)
        self.assertEqual(sum(n for name, n in inventory().items() if name.startswith("Artifact: ")), 12)
        self.click("pick10")
        self.totals(69, 70)
        self.assertEqual(inventory()["Last Will"], 0)
        self.assertIn("Artifact: Deed of Inheritance", inventory())
        self.click("other", "type1", "pick1")
        self.totals(69, 69)
        self.assertNotIn("Artifact: Deed of Inheritance", inventory())
        self.assertIn("Artifact: Chalice of Accord", inventory())
        self.click("setSwitch")
        for deck in [ABILITIES, EFFECTS]:
            self.assertEqual(json.loads(self.g.deck(deck)), top(self.game, deck))
        self.click("setSwitch")
        self.totals(69, 69)
        self.click("restoreSet")
        self.totals(70, 72)

    def test_reopen_abilities_and_single_click_reader(self):
        self.assertIsNone(self.g.document.nodes.rules)
        self.assertEqual(self.view("folio.text"), "10 designs")
        self.assertEqual(self.view("shelf.width"), 5 * (166 + 2 * self.view("slot1.marginLeft")))
        self.assertEqual(self.view("shelf.height"), 2 * self.view("slot1.height"))
        self.assertEqual(self.view("abilities.background"), self.view("layout1.background"))
        self.click("face1")
        self.assertGreater(self.view("zoom.height"), 600)
        self.assertFalse(self.view("reader.visible"))
        self.assertFalse(self.view("cardTitle.visible"))
        self.click("nextPage", "zoom")
        self.assertEqual(self.view("folio.text"), "10 designs")
        self.click("all", "face14")
        self.assertEqual(self.view("cardTitle.text"), "Last Will ×2")
        self.assertGreater(self.view("zoom.height"), 600)
        self.click("returnGrid", "other", "close")
        self.g.open("White")
        self.assertEqual(self.view("folio.text"), "10 designs")
        self.assertFalse(self.view("slot11.visible"))
        self.click("library", "abilities", "print20", "returnGrid")
        self.assertEqual(self.view("folio.text"), "60 designs   ·   Scroll to browse")
        self.assertFalse(self.view("nextPage.visible"))
        self.totals()

    def test_filters_cards_and_reader_do_not_edit(self):
        self.click("face10")
        self.assertEqual(self.view("cardTitle.text"), "Testament")
        self.click("links")
        self.assertEqual(self.view("cardTitle.text"), "Last Will ×2")
        self.assertFalse(self.view("include.visible"))
        self.assertEqual(self.view("zoom.backgroundImage"), manual_print("last-will")["face_url"])
        self.click("returnGrid", "other", "type2")
        self.assertEqual(self.view("folio.text"), "5 designs")
        self.click("layout2")
        self.assertEqual(self.view("cardTitle.text"), "Clever")
        self.assertTrue(self.view("reader.visible"))
        self.click("zoom")
        self.assertGreater(self.view("zoom.height"), 600)
        self.assertTrue(self.view("zoomClip.visible"))
        self.click("zoom")
        self.assertTrue(self.view("reader.visible"))
        self.click("type1")
        self.assertEqual(self.view("folio.text"), "12 designs")
        self.click("print80", "include")
        self.assertEqual(self.view("cardTitle.text"), "Cursed Crown")
        self.click("other", "type3")
        self.assertEqual(self.view("folio.text"), "2 designs")
        self.click("library", "pick1", "setSwitch", "restoreSet")
        self.assertEqual(self.view("all.label"), "All  89")
        self.click("abilities", "print60")
        self.assertEqual(self.view("cardTitle.text"), "Visionary")
        self.totals()

    def test_private_views_versions_and_reload(self):
        self.g.open("Red")
        self.g.press("Red", "layout2")
        self.g.press("Red", "face4")
        self.g.press("Red", "setSwitch")
        self.totals()
        self.assertFalse(self.view("cardTitle.visible"))
        self.click("setSwitch", "face4", "version", "include")
        self.totals(70, 71)
        self.assertIn("One vote", self.g.view("Red", "family.text"))
        self.click("returnGrid", "all", "pick11")
        self.totals(70, 70)
        current = self.g.onSave()
        self.boot(current, {k: self.g.deck(k) for k in (ABILITIES, EFFECTS)})
        self.g.open("White")
        self.click("layout2", "face4")
        self.assertIn("One vote", self.view("family.text"))
        self.click("version", "include")
        self.totals(70, 71)
        self.g.started = True
        self.g.tick()
        self.click("setSwitch", "restoreSet", "face10", "include")
        self.totals(70, 71)
        self.assertFalse(self.view("setSwitch.enabled"))

    def test_another_creator_with_forty_cards(self):
        data = json.loads(self.panel["LuaScriptState"])
        other = dict(name="Another set", id="sample", enabled=False, cards=[])
        for i in range(40):
            card = copy.deepcopy(data["sets"][0]["cards"][0])
            card.pop("ref")
            card.update(name=f"Sample {i+1}", id=f"example{i+1}")
            other["cards"].append(card)
        data["sets"].insert(1, other)
        self.boot(packed(data))
        self.g.open("White")
        self.click("tab2")
        self.assertGreater(self.view("paper.height"), self.view("browse.height"))
        self.assertTrue(self.view("slot40.visible"))
        self.assertFalse(self.view("nextPage.visible"))
        self.click("face40")
        self.assertEqual(self.view("cardTitle.text"), "Sample 40")
        self.click("returnGrid", "layout2")
        self.assertGreater(self.view("browse.offset"), 0)
        self.assertTrue(self.view("reader.visible"))
        self.click("layout1")
        self.assertEqual(self.view("folio.text"), "40 designs   ·   Scroll to browse")
        self.assertEqual(self.view("name40.text"), "Sample 40")
        self.click("tab1")
        self.assertEqual(self.view("all.label"), "All  14")
        self.totals()

    def test_scroll_library_last_row_and_private_focus(self):
        g = self.g
        g.open("Red")
        self.assertEqual(g.document.nodes.browse.component, "tts.scroll")
        self.assertIn("browse", g.document.nodes.album.children.values())
        self.assertNotIn("zoom", g.document.nodes.shelf.children.values())
        self.click("library", "all", "layout2", "print89")
        self.assertTrue(self.view("core89.visible"))
        self.assertEqual(self.view("cardTitle.text"), "Dagger of Compulsion")
        self.assertFalse(self.view("include.visible"))
        self.assertLessEqual(self.view("selectedFrame.top"), 4096)
        self.assertFalse(self.view("nextPage.visible"))
        self.click("layout1")
        self.assertGreater(self.view("browse.offset"), 2000)
        self.assertEqual(g.view("Red", "browse.offset"), 0)
        self.assertFalse(g.view("Red", "core89.visible"))
        self.click("print89", "prevPage", "returnGrid")
        self.assertGreater(self.view("browse.offset"), 2000)
        self.click("abilities")
        self.assertEqual(self.view("browse.offset"), 0)
        self.assertFalse(self.view("core89.visible"))
        self.click("print89")
        self.assertFalse(self.view("zoom.visible"))
        self.click("print60")
        self.assertEqual(self.view("cardTitle.text"), "Visionary")
        self.click("prevPage")
        self.assertEqual(self.view("folio.text"), "59   /   60")
        self.click("returnGrid")
        self.assertFalse(self.view("prevPage.visible"))
        self.click("close")
        g.open("White")
        self.assertEqual(self.view("browse.offset"), 0)
        self.assertEqual(self.view("folio.text"), "10 designs")
        self.totals()


if __name__ == "__main__":
    unittest.main()
