"""Build the linked album by default. Requires Python 3.10+, no packages."""
from __future__ import annotations

import argparse
import copy
import hashlib
import json
import re
import sys
from collections import Counter
from functools import lru_cache
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[1]
PROJECT = ROOT / "tts"
CORE = ROOT / "core"
# Each release has its own slots. Do not replace installed games on build.
GALLERY_OUTPUT = ROOT / "build" / "TS_Save_1055703.json"
OUTPUT = ROOT / "build" / "TS_Save_1055697.json"
PRACTICE_OUTPUT = ROOT / "build" / "TS_Save_1055698.json"
MULTIPLAYER_OUTPUT = ROOT / "build" / "TS_Save_1055699.json"
HOST_OUTPUT = ROOT / "build" / "host" / GALLERY_OUTPUT.name
GALLERY_GUID = "a0af10"
VERSION = "v5.3.0"
CHANGELOG = ROOT / "CHANGELOG.md"
FACES = ROOT / "assets" / "abilities"
SOURCE = ROOT / ".local" / "baseline" / "1722851473.json"
WORKSHOP = Path.home() / "Documents/My Games/Tabletop Simulator/Mods/Workshop" / SOURCE.name
SHA256 = "c2f14f80e414252e38b8897082f979fe504ef32593ffc3a77ea5e7fb4ca05d05"
ABILITIES, EFFECTS, SCOREBOARD = "a0f25c", "c66a7a", "fb5ce2"
PUBLIC_STATS_ONLY = "SHStats: public only"
SHSTATS_API = "https://shstats.herokuapp.com/api/"
PRACTICE_GUID = "a0ae63"
# Use the same 4-by-2 sheet as spawnPolicyCard. Loading it once keeps every
# Oracle reading local to the UI, with no requests for individual faces.
POLICY_SHEET = "https://steamusercontent-a.akamaihd.net/ugc/968725783513761884/D20A41E646CE901CA81FC067E81072BBDA9313C4/"


def require(condition, message):
    if not condition:
        raise ValueError(message)


def load_source():
    path = SOURCE if SOURCE.is_file() else WORKSHOP
    raw = path.read_bytes()
    require(hashlib.sha256(raw).hexdigest() == SHA256,
            f"Unrecognized Workshop revision in {path}. Compare before rebasing.")
    return json.loads(raw)


def walk(node):
    yield node
    for child in node.get("ObjectStates", []):
        yield from walk(child)
    for child in node.get("ContainedObjects", []):
        yield from walk(child)
    for child in node.get("States", {}).values():
        yield from walk(child)


def top(table, guid):
    matches = [obj for obj in table["ObjectStates"] if obj["GUID"] == guid]
    require(len(matches) == 1, f"Expected one top-level object {guid}")
    return matches[0]


def plain(value):
    # Only color tags are presentation. Brackets around timing restrictions matter.
    return re.sub(r"\[(?:[0-9a-fA-F]{6}(?:[0-9a-fA-F]{2})?|-)\]", "", value).replace("\r", "").strip()


@lru_cache(maxsize=1)
def setup_guids():
    return frozenset(obj["GUID"] for obj in load_source()["ObjectStates"])


def round_export(guid, path):
    """Save & Play during a deal exports generated ballots, policies and note boards."""
    if not re.fullmatch(r"[a-f0-9]{6}", guid) or path.stem not in (
            f"Card · {guid}", f"Chess Board · {guid}"):
        return False
    if guid in setup_guids():
        return False
    # TTS can rewrite the cached manifest even after round files are archived.
    # A stale runtime reference cannot replace an original setup script.
    if not path.exists():
        return True
    src = path.read_text(encoding="utf-8")
    if path.stem.startswith("Card "):
        return ("-- workaround for rewind error" in src
                and any(action in src for action in ("'addJaCard'", "'addNeinCard'", "'createPolicyCardWait'")))
    return "playerNoteTaker = " in src and "noteTakerOnLoad(saveString)" in src


def script_files(*, practice=False, gallery=False):
    manifest = json.loads((PROJECT / "tts-project.json").read_bytes())
    result = {}
    for guid, folder in manifest["scripts"].items():
        # The linked folder holds two attachments specific to individual saves.
        if (guid == PRACTICE_GUID and not practice) or (guid == GALLERY_GUID and not gallery):
            continue
        stem = "global" if guid == "global" else Path(folder).name
        path = PROJECT / folder / (stem + ".lua")
        require(path.resolve().is_relative_to(PROJECT.resolve()), "Unexpected script path")
        # These GUIDs are new each round. Bind the source that creates them,
        # never an individual player's generated script to the pregame table.
        if round_export(guid, path):
            continue
        result[guid] = path
    return manifest["projectUrl"], result


def add_changelog(table):
    """Keep the public Notebook page in sync with the repository's release notes."""
    notes = CHANGELOG.read_text(encoding="utf-8").strip()
    require(notes.startswith(f"# SH Expansion changelog\n\n## {VERSION}"), "Update the changelog for this build")
    body = notes.split("\n\n", 1)[1]
    body = re.sub(r"^## (.+)$", r"[b]\1[/b]", body, flags=re.MULTILINE)
    body = re.sub(r"\*\*(.+?)\*\*", r"[b]\1[/b]", body)
    pages = table["TabStates"]
    page_id = max(map(int, pages)) + 1
    pages[str(page_id)] = dict(id=page_id, title="Changelog", body=body, color="Grey",
                               visibleColor={"r": 0.5, "g": 0.5, "b": 0.5})


def copy_scripts(table):
    project_url, files = script_files()
    table["ProjectURL"] = project_url
    table["SaveName"] = "SH Expansion - Development"
    table["XmlUI"] = (PROJECT / "Global/global.xml").read_text(encoding="utf-8")
    table.setdefault("CustomUIAssets", []).append({"Name": "shxPolicies", "URL": POLICY_SHEET})
    for guid, path in files.items():
        node = table if guid == "global" else top(table, guid)
        node["LuaScript"] = path.read_text(encoding="utf-8")
    nested = {path.stem: path for path in (ROOT / "contained").glob("*.lua")}
    # Container GUIDs can repeat. Only bind a script to a unique existing object.
    for guid, path in nested.items():
        matches = [obj for obj in walk(table) if obj.get("GUID") == guid]
        require(guid not in files and len(matches) == 1, f"Ambiguous contained script {guid}")
        matches[0]["LuaScript"] = path.read_text(encoding="utf-8")
    # The original scoreboard state includes identities from an earlier session.
    top(table, SCOREBOARD)["LuaScriptState"] = ""
    for obj in walk(table):
        script = obj.get("LuaScript", "")
        if script:
            guid = obj.get("GUID", "global")
            require(guid in files or guid in nested, f"Missing script binding for {guid}")
            require(not re.search(r"(?m)^----#include\s+\\", script),
                    f"Rooted legacy include in {guid}")


def local_face(spec):
    """Resolve one original print for a local-only ability or effect."""
    face = (FACES / spec["face_file"]).resolve()
    require(face.parent == FACES.resolve() and face.suffix == ".png" and face.is_file(),
            f"Missing or unexpected local face {face.name}")
    data = face.read_bytes()
    require(data[:8] == b"\x89PNG\r\n\x1a\n" and
            (int.from_bytes(data[16:20]), int.from_bytes(data[20:24])) == (750, 1050),
            f"Expected a 750 by 1050 PNG for {face.name}")
    resolved = spec.copy()
    del resolved["face_file"]
    return resolved | {"face_url": face.as_uri()}


def add_ability(table, spec, script=""):
    """Add one illustrated ability on a new sheet. No live table or disk writes."""
    require(isinstance(spec, dict), "An ability must be a JSON object")
    required = {"name", "description", "sheet", "guid"}
    require(required <= spec.keys() <= required | {"color", "face_file", "face_url", "reference", "symbols", "play_guid"},
            "Check the ability fields")
    require(("face_file" in spec) != ("face_url" in spec), "Supply exactly one face source")
    if "face_file" in spec:
        spec = local_face(spec)
    for key in ("name", "description", "face_url", "guid"):
        require(isinstance(spec[key], str) and spec[key].strip(), f"Missing {key}")
    require(re.fullmatch(r"[0-9a-f]{6}", spec["guid"]), "Use a six-digit lowercase hex GUID")
    require(type(spec["sheet"]) is int and 1 <= spec["sheet"] <= 999999,
            "Use a positive integer for sheet")
    url = urlsplit(spec["face_url"])
    require((url.scheme == "https" and url.hostname and url.path.strip("/"))
            or (url.scheme == "file" and not url.netloc and url.path.startswith("/") and len(url.path) > 1),
            "Use a full image URL or a local file URI")
    require(not url.username and not url.password, "Do not embed credentials in the save")
    require(isinstance(script, str), "Lua source must be text")
    require("[" not in spec["name"] and "]" not in spec["name"], "Use the color field for markup")
    color = spec.get("color", "-")
    require(re.fullmatch(r"[0-9A-Fa-f]{6}|-", color), "Bad name color")
    deck = top(table, ABILITIES)
    sheet = str(spec["sheet"])
    for obj in walk(table):
        require(obj.get("GUID") != spec["guid"], f"GUID {spec['guid']} already used")
        require(sheet not in obj.get("CustomDeck", {}), f"Sheet {sheet} already used")
        require(obj.get("CardID", -100) // 100 != spec["sheet"], f"Sheet {sheet} already used")
    require(all(plain(c["Nickname"]).casefold() != plain(spec["name"]).casefold()
                for c in deck["ContainedObjects"]), "Duplicate ability name")
    # Start with the original deck's physical settings and common hidden back.
    template = deck["ContainedObjects"][0]
    card = copy.deepcopy(template)
    card.pop("States", None)  # the template's alternate art belongs to the template
    layout = copy.deepcopy(deck["CustomDeck"][str(template["CardID"] // 100)])
    # A one-cell sheet has no spare hidden face. Show the shared back instead.
    layout.update(FaceURL=spec["face_url"], NumWidth=1, NumHeight=1, UniqueBack=False,
                  BackIsHidden=True)
    card.update(GUID=spec["guid"], CardID=spec["sheet"] * 100,
                Nickname=f"[{color}]{spec['name']}[-]", Description=spec["description"],
                GMNotes="Ability", CustomDeck={sheet: layout}, LuaScript=script,
                LuaScriptState="", XmlUI="")
    if "play_guid" in spec:
        alt = spec["play_guid"]
        require(isinstance(alt, str) and re.fullmatch("[0-9a-f]{6}", alt)
                and alt != spec["guid"] and all(o.get("GUID") != alt for o in walk(table)),
                "Invalid or duplicate Play state GUID")
        # One deck entry. Both states share the face, hidden back and CardID.
        card["States"] = {"2": copy.deepcopy(card) | {"GUID": alt}}
    deck["CustomDeck"][sheet] = copy.deepcopy(layout)
    deck["DeckIDs"].append(card["CardID"])
    deck["ContainedObjects"].append(card)
    return card


def add_reference(table, spec, card):
    """An inert reference tile beside the original grid, never a second playable copy."""
    ref = spec["reference"]
    require(type(ref["slot"]) is int and 0 <= ref["slot"] < 10, "Reference slot is outside the grid")
    require(re.fullmatch("[0-9a-f]{6}", ref["guid"]) and
            all(o.get("GUID") != ref["guid"] for o in walk(table)), "Reference GUID already used")
    tile = copy.deepcopy(top(table, "5de8a9"))
    tile.pop("States", None)
    row, column = divmod(ref["slot"], 3)
    tile["Transform"].update(posX=-83.05 + 5.95 * column, posY=1.1, posZ=20.0 - 8.35 * row,
                             rotX=0.0, rotY=180.0, rotZ=0.0, scaleX=4, scaleY=1, scaleZ=4)
    face = card["CustomDeck"][str(spec["sheet"])]["FaceURL"]
    tile["CustomImage"].update(ImageURL=face, ImageSecondaryURL=face)
    tile.update(GUID=ref["guid"], Nickname=spec["name"] + " • Reference",
                Description=spec["description"], GMNotes="Ability reference",
                Locked=True, DragSelectable=False, Grid=False, Snap=False, Hands=False,
                LuaScript="", LuaScriptState="", XmlUI="")
    table["ObjectStates"].append(tile)


def verify(table):
    sheets = [row["URL"] for row in table.get("CustomUIAssets", []) if row["Name"] == "shxPolicies"]
    require(sheets == [POLICY_SHEET] and POLICY_SHEET in table["LuaScript"],
            "Oracle needs the board's policy sheet")
    for guid in (ABILITIES, EFFECTS):
        deck = top(table, guid)
        require(deck["DeckIDs"] == [c["CardID"] for c in deck["ContainedObjects"]],
                f"{guid} deck and card order differ")
        for c in deck["ContainedObjects"]:
            sheet, cell = divmod(c["CardID"], 100)
            definition = deck["CustomDeck"][str(sheet)]
            require(cell < definition["NumWidth"] * definition["NumHeight"],
                    f"Card {c['CardID']} is outside its sheet")
            require(c["CustomDeck"].get(str(sheet)) == definition,
                    f"Sheet mismatch for {c['CardID']}")
            if guid == ABILITIES:
                require(c["GMNotes"] == "Ability", f"Missing Ability marker on {c['Nickname']}")
    # The 60 original cards use alternate art. Added Play states share one sheet.
    # TTS can renumber the primary sheet alone when replacing local images in play.
    for card in top(table, ABILITIES)["ContainedObjects"][60:]:
        play = card.get("States", {}).get("2")
        if play is not None:
            require(play["CardID"] == card["CardID"] and play["CustomDeck"] == card["CustomDeck"],
                    f"Play state sheet mismatch for {card['Nickname']}")
    board = top(table, SCOREBOARD)
    require(f"baseUrl = '{SHSTATS_API}'" in board["LuaScript"] and
            "githubUrl = 'https://api.github.com/repos/sionar/shstats/releases/latest'" in board["LuaScript"] and
            "DEVELOPMENT_MODE" not in board["LuaScript"], "Expected the original Sionar SHStats connection")
    require(not board["LuaScriptState"], "Found a saved scoreboard session")
    validate_core(table)


def validate_core(table):
    cards = json.loads((CORE / "cards.json").read_bytes())
    expected_kinds = {"Ability": 60, "Joke marker": 1, "Effect": 10, "Drink": 4,
                      "Enchantment": 5, "Artifact": 10}
    require(Counter(c["kind"] for c in cards) == expected_kinds,
            "The pictured set must contain 60 abilities, 29 effect positions and one joke marker")
    abilities = {c["name"] for c in cards if c["kind"] == "Ability"}
    require(len(abilities) == 60, "Check for duplicate ability names")
    tool = top(table, "a44a3c")["LuaScript"]
    seen = set()
    for index, row in enumerate(cards):
        if row["kind"] == "Joke marker":
            require(row["name"] == "Mark of Shame" and not row.get("source_abilities"),
                    "Mark of Shame is a joke marker only")
        elif row["kind"] != "Ability":
            require(bool(row.get("source_abilities")) and set(row["source_abilities"]) <= abilities,
                    f"Check source abilities for {row['name']}")
        for func in row.get("tool_functions", []):
            require(f"function {func}(" in tool, f"Missing Expansion Tool helper {func}")
        deck = top(table, ABILITIES if index < 60 else EFFECTS)
        require(row["position"] == [index // 10 + 1, index % 10 + 1], "Wrong grid order")
        for card_id in row["card_ids"]:
            require(card_id not in seen, f"Duplicate core card {card_id}")
            seen.add(card_id)
            matches = [c for c in deck["ContainedObjects"] if c["CardID"] == card_id]
            require(len(matches) == 1, f"Missing or duplicated core card {card_id}")
            card = matches[0]
            require(plain(card["Nickname"]) in row["tts_names"], f"Wrong card at {card_id}")
            require(plain(card["Description"]) == row.get("hover_text", row["text"]),
                    f"Check face and hover text at {card_id} before updating this reference")
            if index < 60:
                require(card["States"]["2"]["CardID"] == row["alternate_id"],
                        f"Unexpected alternate for {card_id}")
    require(len(seen) == 102, "Expected 60 ability cards and 42 supporting pieces")


def hosted_card(spec, manifest, *, faces=FACES):
    """Use a verified Steam face for both the card and its reference, without any uploads."""
    if "face_file" not in spec:
        return spec
    filename = spec["face_file"]
    require(Path(filename).name == filename and filename.endswith(".png"), "Bad face filename")
    entry = manifest.get(filename)
    require(entry is not None, f"Missing Steam Cloud URL for {filename}")
    require(hashlib.sha256((faces / filename).read_bytes()).hexdigest() == entry["sha256"],
            f"{filename} changed since upload. Check the Steam Cloud version before building.")
    require(re.fullmatch(r"https://steamusercontent-a\.akamaihd\.net/ugc/\d+/[0-9A-Fa-f]{40}/", entry["url"]),
            f"Unexpected Steam Cloud URL for {filename}")
    hosted = spec.copy()
    del hosted["face_file"]
    hosted["face_url"] = entry["url"]
    return hosted


def assemble(*, multiplayer=False, practice=False, gallery=False, host=False):
    require(sum((multiplayer, practice, gallery, host)) <= 1, "Select just one build variant")
    gallery = gallery or host
    multiplayer = multiplayer or gallery
    table = load_source()
    copy_scripts(table)
    # All linked saves use one Lua file. Mark the local builds on the object
    # so refreshing the project cannot enable player submissions in practice.
    if not multiplayer:
        top(table, SCOREBOARD)["GMNotes"] = PUBLIC_STATS_ONLY
    add_changelog(table)
    additions = ROOT / "additions"
    if multiplayer:
        manifest = json.loads((FACES / "steam.json").read_bytes())
    for lua in additions.glob("*.lua"):
        require(lua.with_suffix(".json").exists(), f"Missing card definition for {lua.name}")
    slots = set()
    # Preserve the deck order of older saves when adding new names.
    specs = [(path, json.loads(path.read_bytes())) for path in additions.glob("*.json")]
    for path, spec in sorted(specs, key=lambda pair: pair[1]["sheet"]):
        lua = path.with_suffix(".lua")
        if multiplayer:
            spec = hosted_card(spec, manifest)
        card = add_ability(table, spec, lua.read_text(encoding="utf-8") if lua.exists() else "")
        if "reference" in spec:
            slot = spec["reference"]["slot"]
            require(slot not in slots, "Duplicate reference slot")
            slots.add(slot)
            add_reference(table, spec, card)
    if slots:
        table["SaveName"] = f"SH Expansion - Development {VERSION}"
        abilities = top(table, ABILITIES)
        top(table, "b525aa")["Nickname"] = str(len(abilities["DeckIDs"]))
        # Core sheet 1324 ends with an actual ability (Visionary). A mixed deck
        # must use the same back for all hand-zone previews, including alternate art.
        for obj in walk(abilities):
            for sheet in obj.get("CustomDeck", {}).values():
                sheet["BackIsHidden"] = True
    if not gallery:
        from gallery import install_fixed_pieces
        install_fixed_pieces(table, specs, multiplayer)
    if multiplayer:
        table["SaveName"] = f"SH Expansion - Multiplayer {VERSION}"
        require("file://" not in json.dumps(table).lower(), "Local asset in multiplayer build")
    if practice:
        table["SaveName"] = f"SH Expansion - Hotseat Practice {VERSION}"
        source = script_files(practice=True)[1][PRACTICE_GUID]
        top(table, PRACTICE_GUID)["LuaScript"] = source.read_text(encoding="utf-8")
    if gallery:
        from gallery import install_gallery
        install_gallery(table, script_files(gallery=True)[1][GALLERY_GUID], specs)
        require("file://" not in json.dumps(table).lower(), "Local asset in gallery build")
    if host:
        # A host's linked folder must not override the embedded scripts on restart.
        table.pop("ProjectURL")
    verify(table)
    return table


TABLE_BUILDS = {
    "gallery": (GALLERY_OUTPUT, {"gallery": True}),
    "development": (OUTPUT, {}),
    "multiplayer": (MULTIPLAYER_OUTPUT, {"multiplayer": True}),
    "practice": (PRACTICE_OUTPUT, {"practice": True}),
    "host": (HOST_OUTPUT, {"host": True}),
}


def add_table_options(parser, *, allow_host=False):
    """Keep the builder and read-only live check on the same default table."""
    variant = parser.add_mutually_exclusive_group()
    parser.set_defaults(variant="gallery")
    variant.add_argument("--latest", "--gallery", dest="variant", action="store_const", const="gallery",
                         help="Linked album with saved set defaults (default).")
    variant.add_argument("--development", dest="variant", action="store_const", const="development",
                         help="Fixed development deck with local images.")
    variant.add_argument("--multiplayer", dest="variant", action="store_const", const="multiplayer",
                         help="Fixed multiplayer deck with Steam Cloud images.")
    variant.add_argument("--practice", dest="variant", action="store_const", const="practice",
                         help="Ten-seat Hotseat practice.")
    if allow_host:
        variant.add_argument("--host", dest="variant", action="store_const", const="host",
                             help="Standalone album without a project link.")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["build", "check"], default="check", nargs="?")
    add_table_options(parser, allow_host=True)
    args = parser.parse_args()
    output, options = TABLE_BUILDS[args.variant]
    table = assemble(**options)
    if args.action == "build":
        output.parent.mkdir(parents=True, exist_ok=True)
        temporary = output.with_suffix(".json.new")
        raw = (json.dumps(table, ensure_ascii=False, indent=2) + "\n").encode("utf-8")
        temporary.write_bytes(raw)
        require(json.loads(temporary.read_bytes()) == table, "Output did not round-trip")
        temporary.replace(output)
    require(json.loads(output.read_bytes()) == table, f"Rebuild {output.name}")
    count = len(top(table, ABILITIES)["DeckIDs"])
    print(f"Verified {output.relative_to(ROOT)} | {count} abilities | 90 core reference positions | "
          f"{len(table['ObjectStates'])} top-level objects")


if __name__ == "__main__":
    try:
        main()
    except (OSError, KeyError, ValueError) as exc:
        sys.exit(f"Cannot prepare the table: {exc}")
