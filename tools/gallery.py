"""Compile approved sets into the separate gallery save. Never edit the Workshop file."""
from __future__ import annotations

import copy
import json
import re
from pathlib import Path
from urllib.parse import urlsplit

from expansion import (ABILITIES, CORE, EFFECTS, GALLERY_GUID, ROOT, add_ability, plain,
                       require, top, walk)

SETS = ROOT / "sets"
TITLE = "Secret Hitler Expansion v5"
# The left-hand note takers occupy the former v4 tile positions after Start.
# Center the nine originals on the player tribute, above both note boards.
GALLERY_Z = 52.5
PIECE_TYPES = {"Artifact": 122400, "Enchantment": 133519, "Effect": 133506, "Drink": 132200}


def packed(value):
    return json.dumps(value, ensure_ascii=False, separators=(",", ":"))


def ident(value):
    require(isinstance(value, str) and re.fullmatch(r"[a-z][a-z0-9_-]{0,47}", value),
            f"Invalid catalog ID {value!r}")
    return value


def title(value):
    require(isinstance(value, str) and value == value.strip() and 0 < len(value) <= 26 and
            not re.search(r"[\x00-\x1f<>\[\]&]", value), f"Invalid gallery label {value!r}")
    return value


def supporting_card(table, spec):
    """Create one optional piece on a new sheet with the corresponding family back."""
    require(set(spec) == {"name", "description", "kind", "guid", "sheet", "face_url"},
            "Unexpected supporting card fields")
    family = spec["kind"]
    require(family in PIECE_TYPES, f"Unknown effect family {family}")
    name = title(spec["name"])
    require(isinstance(spec["description"], str) and plain(spec["description"]), "Missing effect text")
    guid, sheet = spec["guid"], spec["sheet"]
    require(isinstance(guid, str) and re.fullmatch(r"[0-9a-f]{6}", guid) and guid != GALLERY_GUID,
            "Invalid piece GUID")
    require(type(sheet) is int and 1 <= sheet <= 999999, "Invalid piece sheet")
    url = urlsplit(spec["face_url"])
    require(url.scheme == "https" and url.hostname and url.path.strip("/")
            and not url.username and not url.password, "Expected a hosted piece face")
    for node in walk(table):
        require(node.get("GUID") != guid and str(sheet) not in node.get("CustomDeck", {})
                and node.get("CardID", -100) // 100 != sheet, f"Duplicate GUID or sheet for {name}")
    deck = top(table, EFFECTS)
    original = next(c for c in deck["ContainedObjects"] if c["CardID"] == PIECE_TYPES[family])
    card = copy.deepcopy(original)
    card.pop("States", None)
    layout = copy.deepcopy(deck["CustomDeck"][str(original["CardID"] // 100)])
    layout.update(FaceURL=spec["face_url"], NumWidth=1, NumHeight=1, BackIsHidden=True,
                  UniqueBack=False)
    prefix = family + ": " if family in ("Artifact", "Enchantment") else ""
    require(all(plain(c["Nickname"]).casefold() != (prefix + name).casefold()
                for c in deck["ContainedObjects"]), f"Duplicate effect {name}")
    card.update(GUID=guid, CardID=sheet * 100, Nickname=prefix + name,
                Description=spec["description"], CustomDeck={str(sheet): layout},
                LuaScript="", LuaScriptState="", XmlUI="")
    deck["CustomDeck"][str(sheet)] = copy.deepcopy(layout)
    deck["DeckIDs"].append(card["CardID"])
    deck["ContainedObjects"].append(card)
    return card


def trim_deck(table, guid, omit):
    deck = top(table, guid)
    cards = [c for c in deck["ContainedObjects"] if c["GUID"] not in omit]
    used = {str(c["CardID"] // 100) for c in cards}
    deck.update(ContainedObjects=cards, DeckIDs=[c["CardID"] for c in cards],
                CustomDeck={k: v for k, v in deck["CustomDeck"].items() if k in used})
    top(table, "b525aa" if guid == ABILITIES else "4738c3")["Nickname"] = str(len(cards))


def compile_catalog(table, config, specs, folder=SETS):
    """Record exact templates for changing the live decks even after save/reload.

    The TTS loader can reassign sheet numbers. Use GUIDs for our own cards and
    multisets for the original decks, which include repeated effect GUIDs.
    """
    require(set(config) == {"sets", "pieces"} and config["sets"], "Missing set catalog")
    source = {path.stem: spec for path, spec in specs}
    core = json.loads((CORE / "cards.json").read_bytes())[60:]
    base = {}
    for guid, count in ((ABILITIES, 60), (EFFECTS, 67)):
        cards = top(table, guid)["ContainedObjects"][:count]
        base[guid] = [{"guid": c["GUID"], "name": c["Nickname"]} for c in cards]
    data = dict(version=1, base=base, sets=[], pieces={})
    used = set()
    for key, spec in config["pieces"].items():
        ident(key)
        if "core" in spec:
            require(set(spec) == {"core", "name"}, "Unexpected core link fields")
            links = [c for c in core if spec["core"] in (c["name"], c["kind"])
                     and c["kind"] != "Joke marker"]
            require(links, f"Unknown printed effect {spec['core']}")
            data["pieces"][key] = dict(name=title(spec["name"]), core=True,
                                       entries=[dict(name=c["name"], text=c["text"]) for c in links])
        else:
            card = supporting_card(table, spec)
            data["pieces"][key] = dict(name=spec["name"], guid=card["GUID"], raw=packed(card),
                                       entries=[dict(name=spec["name"], text=plain(spec["description"]))])
    ids, names, registered, needed, omit = set(), set(), set(), set(), set()
    for entry in config["sets"]:
        require(set(entry) == {"id", "name", "enabled", "cards"} and type(entry["enabled"]) is bool
                and isinstance(entry["cards"], list) and entry["cards"], "Invalid or empty set")
        key, name = ident(entry["id"]), title(entry["name"])
        require(key not in ids and name.casefold() not in names, f"Duplicate set {key}")
        ids.add(key)
        names.add(name.casefold())
        album = dict(id=key, name=name, enabled=entry["enabled"], cards=[])
        data["sets"].append(album)
        for row in entry["cards"]:
            require(set(row) <= {"id", "uses"} and "id" in row, "Invalid album entry")
            card_key = ident(row["id"])
            require(card_key not in registered, f"Duplicate card {card_key}")
            registered.add(card_key)
            links = row.get("uses", [])
            require(isinstance(links, list) and len(links) == len(set(links))
                    and set(links) <= data["pieces"].keys(), f"Check linked pieces for {card_key}")
            used.update(links)
            if card_key in source:
                spec = source[card_key]
                card, = (c for c in top(table, ABILITIES)["ContainedObjects"]
                         if c["GUID"] == spec["guid"])
            else:
                # Community-only additions never leak into the earlier v4 variants.
                path = folder / "abilities" / (card_key + ".json")
                require(path.is_file(), f"Missing approved ability {card_key}")
                spec = json.loads(path.read_bytes())
                require("face_url" in spec and "reference" not in spec and
                        spec["face_url"].startswith("https://"), f"Use a hosted album face for {card_key}")
                lua = path.with_suffix(".lua")
                card = add_ability(table, spec, lua.read_text(encoding="utf-8") if lua.exists() else "")
            info = dict(id=card_key, guid=card["GUID"], name=title(spec["name"]),
                        text=plain(card["Description"]), raw=packed(card),
                        art=card["CustomDeck"][str(spec["sheet"])]["FaceURL"])
            if "reference" in spec:
                info["ref"] = spec["reference"]["guid"]
            if links:
                info["uses"] = links
            album["cards"].append(info)
            if entry["enabled"]:
                needed.update(links)
            else:
                omit.add(card["GUID"])
    require(source.keys() <= registered, "Each v4 ability needs an album")
    require(used == data["pieces"].keys(), "Unreferenced piece in catalog")
    require(not any(o.get("GUID") == GALLERY_GUID for o in walk(table)), "Gallery GUID already used")
    trim_deck(table, ABILITIES, omit)
    trim_deck(table, EFFECTS, {v["guid"] for k, v in data["pieces"].items()
                               if not v.get("core") and k not in needed})
    return data


def install_gallery(table, path: Path, specs):
    data = compile_catalog(table, json.loads((SETS / "catalog.json").read_bytes()), specs)
    for _, spec in specs:
        if "reference" in spec:
            ref = spec["reference"]
            top(table, ref["guid"])["Transform"]["posZ"] = GALLERY_Z + (1 - ref["slot"] // 3) * 8.35
    # On resuming a dealt game the old reference script may run before this
    # controller and remove itself. The backup is an inert copy of the same image.
    tribute = copy.deepcopy(top(table, "03b376"))
    tribute.update(LuaScript="", LuaScriptState="", XmlUI="", Locked=True, DragSelectable=False)
    data["tribute"] = packed(tribute)
    node = dict(GUID=GALLERY_GUID, Name="BlockSquare", Nickname="Community Sets",
                Description="", GMNotes="Community gallery v1",
                Transform=dict(posX=-62.45, posY=1.13, posZ=GALLERY_Z, rotX=0.0, rotY=180.0,
                               rotZ=0.0, scaleX=10.9, scaleY=0.18, scaleZ=24.7),
                ColorDiffuse=dict(r=0.05, g=0.13, b=0.12), Locked=True, Grid=False, Snap=False,
                DragSelectable=False, Tooltip=False, Hands=False, Sticky=False,
                LuaScript=path.read_text(encoding="utf-8"), LuaScriptState=packed(data), XmlUI="")
    table["ObjectStates"].append(node)
    table["SaveName"] = TITLE
