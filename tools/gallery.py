"""Compile approved sets into the separate gallery save. Never edit the Workshop file."""
from __future__ import annotations

import copy
import hashlib
import json
import re
import struct
from pathlib import Path
from urllib.parse import urlsplit

from expansion import (ABILITIES, CORE, EFFECTS, FACES, GALLERY_GUID, ROOT, VERSION,
                       add_ability, add_reference, hosted_card, local_face, plain, require, top, walk)

SETS = ROOT / "sets"
TITLE = f"Secret Hitler Expansion {VERSION}"
PREVIEW_GRID = dict(x=-83.15, y=1.1, dx=5.84, dz=8.2, scale=3.9)
PIECE_TYPES = {"Artifact": 122400, "Enchantment": 133519, "Effect": 133506, "Drink": 132200}
PLAYERS = "ddc58a"
PLAYER_SHEETS = (15481, 15482)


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


def print_spec(folder, key, hosted=True):
    spec = json.loads((SETS / folder / (ident(key) + ".json")).read_bytes())
    require("face_file" in spec and "face_url" not in spec, "Expected a versioned print")
    if hosted:
        return hosted_card(spec, json.loads((FACES / "steam.json").read_bytes()))
    return local_face(spec)


def manual_print(key):
    """Check the selected print and require its verified Steam Cloud face."""
    folder = SETS / "legacy"
    data = json.loads((folder / (ident(key) + ".json")).read_bytes())
    filename = data["face_file"]
    require(filename == key + ".png", f"Unexpected print for {key}")
    raw = (folder / "prints" / filename).read_bytes()
    digest = hashlib.sha256(raw).hexdigest()
    require(digest == data.pop("print_sha256") and raw.startswith(b"\x89PNG\r\n\x1a\n")
            and struct.unpack(">II", raw[16:24]) == (750, 1050), f"Check the selected print for {key}")
    manifest = json.loads((folder / "steam.json").read_bytes())
    return hosted_card(data, manifest, faces=folder / "prints")


def printed_library(table):
    """Address individual faces on the four existing sheets, preserving their order."""
    sheets = {**top(table, ABILITIES)["CustomDeck"], **top(table, EFFECTS)["CustomDeck"]}
    rows = []
    for card in json.loads((CORE / "cards.json").read_bytes()):
        if card["kind"] == "Joke marker":
            continue
        card_id = card["card_ids"][0]
        sheet, cell = divmod(card_id, 100)
        deck = sheets[str(sheet)]
        cols, height = deck["NumWidth"], deck["NumHeight"]
        require(cell < cols * height, f"Invalid reference for {card['name']}")
        rows.append(dict(id=f"core-{card_id}", name=card["name"], kind=card["kind"],
                         text=card["text"], core=True, copies=len(card["card_ids"]),
                         art=deck["FaceURL"], crop=dict(cols=cols, rows=height, cell=cell)))
    return rows


def album_pools(table, library):
    """Use the original player deck as a reference. Deal distinct copies with
    the standard back so nobody can spot a player card in a face-down hand.
    """
    standard = top(table, ABILITIES)
    cards = {c["CardID"]: c for c in standard["ContainedObjects"]}
    for row in library:
        if row["kind"] == "Ability":
            card = cards[int(row["id"].removeprefix("core-"))]
            require(plain(card["Nickname"]).replace("-", " ") == row["name"],
                    f"Check {row['name']} in the ability deck")
            row.update(pool="standard", guid=card["GUID"], nickname=card["Nickname"], raw=packed(card))
    require(sum(r.get("pool") == "standard" for r in library) == 60, "Expected 60 standard prints")
    back = standard["CustomDeck"]["1324"]["BackURL"]
    occupied = {o.get("GUID") for o in walk(table)}
    used = {int(k) for o in walk(table) for k in o.get("CustomDeck", {})}
    players = []
    for original in sorted(top(table, PLAYERS)["ContainedObjects"], key=lambda c: c["CardID"]):
        card = copy.deepcopy(original)
        cell = card["CardID"] % 100
        for state, face in enumerate([card, card["States"]["2"]], 1):
            sheet, index = divmod(face["CardID"], 100)
            layout = face["CustomDeck"][str(sheet)]
            guid, target = f"e5{cell:02x}{state:02x}", PLAYER_SHEETS[state-1]
            require(guid not in occupied and target not in used and index == cell, "Player card ID conflict")
            occupied.add(guid)
            layout.update(BackURL=back, BackIsHidden=True, UniqueBack=False)
            face.update(GUID=guid, CardID=target * 100 + cell, CustomDeck={str(target): layout})
        front = card["CustomDeck"][str(PLAYER_SHEETS[0])]
        players.append(dict(id=f"player-{cell}", pool="players", core=True, out=True, kind="Ability",
                            name=plain(card["Nickname"]), nickname=card["Nickname"], guid=card["GUID"],
                            text=plain(card["Description"]), art=front["FaceURL"], raw=packed(card),
                            crop=dict(cols=front["NumWidth"], rows=front["NumHeight"], cell=cell)))
    require(len(players) == 45, "Expected 45 player prints")
    return players


def supporting_card(table, spec, *, hosted=True, extra_copy=False):
    """Create one optional piece on a new sheet with the corresponding family back."""
    if set(spec) == {"effect"}:
        spec = print_spec("effects", spec["effect"], hosted)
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
    require((url.scheme == "https" and url.hostname and url.path.strip("/")
             and not url.username and not url.password) or
            (not hosted and url.scheme == "file" and not url.netloc), "Unexpected piece face")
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
    copies = sum(plain(c["Nickname"]).casefold() == (prefix + name).casefold()
                 for c in deck["ContainedObjects"])
    require(copies == int(extra_copy), f"Unexpected number of copies for {name}")
    card.update(GUID=guid, CardID=sheet * 100, Nickname=prefix + name,
                Description=spec["description"], CustomDeck={str(sheet): layout},
                LuaScript="", LuaScriptState="", XmlUI="")
    deck["CustomDeck"][str(sheet)] = copy.deepcopy(layout)
    deck["DeckIDs"].append(card["CardID"])
    deck["ContainedObjects"].append(card)
    return card


def install_fixed_pieces(table, specs, hosted):
    """Fixed builds use the default prints of the additions, regardless of Set OFF."""
    config = json.loads((SETS / "catalog.json").read_bytes())
    installed = {path.stem for path, _ in specs}
    needed = {key for group in config["sets"] for row in group["cards"]
              if row["id"] in installed for key in row.get("uses", [])}
    for key, spec in config["pieces"].items():
        if key in needed and "core" not in spec:
            supporting_card(table, spec, hosted=hosted)
    top(table, "4738c3")["Nickname"] = str(len(top(table, EFFECTS)["DeckIDs"]))


def alternative(card, row, sheets):
    """Another rule set for this slot, independent of the card's Play state."""
    require({"id", "label"} <= row.keys() <= {"id", "label", "uses"}, "Invalid version")
    spec = print_spec("versions", row["id"])
    require(set(spec) == {"name", "sheet", "face_url", "description", "symbols"}
            and spec["name"] == plain(card["Nickname"]) and plain(spec["description"]),
            "Version must describe the same ability")
    sheet = spec["sheet"]
    require(type(sheet) is int and 1 <= sheet <= 999999 and str(sheet) not in sheets,
            "Invalid or duplicate version sheet")
    sheets.add(str(sheet))
    copy_card = copy.deepcopy(card)
    for face in [copy_card, *copy_card.get("States", {}).values()]:
        layout = face["CustomDeck"][str(face["CardID"] // 100)]
        face.update(CardID=sheet*100, Description=spec["description"],
                    CustomDeck={str(sheet): layout | {"FaceURL": spec["face_url"]}})
    return dict(id=row["id"], label=title(row["label"]), name=spec["name"], guid=card["GUID"],
                art=spec["face_url"], text=plain(spec["description"]), raw=packed(copy_card))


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
    library = printed_library(table)
    core = [r for r in library if r["kind"] != "Ability"]
    base = {}
    for guid, count in ((ABILITIES, 60), (EFFECTS, 67)):
        cards = top(table, guid)["ContainedObjects"][:count]
        base[guid] = [{"guid": c["GUID"], "name": c["Nickname"]} for c in cards]
    # On these custom tiles scaleZ is the distance from center to top edge.
    players = top(table, "03b376")["Transform"]
    grid = dict(PREVIEW_GRID, z=players["posZ"] + players["scaleZ"] - PREVIEW_GRID["scale"])
    data = dict(version=1, base=base, sets=[], pieces={}, library=library, grid=grid)
    used = set()
    duplicates = {}
    for key, spec in config["pieces"].items():
        ident(key)
        if "core" in spec:
            require(set(spec) == {"core", "name"}, "Unexpected core link fields")
            links = [c for c in core if spec["core"] in (c["name"], c["kind"])
                     and c["kind"] != "Joke marker"]
            require(links, f"Unknown printed effect {spec['core']}")
            data["pieces"][key] = dict(name=title(spec["name"]), core=True,
                                       entries=[dict(id=c["id"], name=c["name"], text=c["text"]) for c in links])
        else:
            copy_of = spec.get("copy")
            if set(spec) == {"manual"}:
                spec = manual_print(spec["manual"])
                extra = spec.pop("extra", None)
                if extra:
                    duplicates[key] = spec | extra
            elif set(spec) == {"copy"}:
                require(copy_of in duplicates, f"Missing approved duplicate for {key}")
                spec = duplicates.pop(copy_of)
            card = supporting_card(table, spec, extra_copy=bool(copy_of))
            name = plain(card["Nickname"]).removeprefix("Artifact: ").removeprefix("Enchantment: ")
            art = card["CustomDeck"][str(card["CardID"] // 100)]["FaceURL"]
            entry = dict(name=name, text=plain(card["Description"]), art=art)
            piece = dict(name=name, guid=card["GUID"], raw=packed(card), entries=[entry],
                         kind=spec.get("kind", "Effect"))
            if copy_of:
                piece.update(copyOf=copy_of, entries=[])
            data["pieces"][key] = piece
    ids, names, registered, needed, omit = set(), set(), set(), set(), set()
    sheets = {key for node in walk(table) for key in node.get("CustomDeck", {})}
    sheets.update(map(str, PLAYER_SHEETS))
    def link_pieces(info, row):
        links = row.get("uses", [])
        require(isinstance(links, list) and len(links) == len(set(links))
                and set(links) <= data["pieces"].keys(), f"Check linked pieces for {info['id']}")
        if links:
            info["uses"] = links
            used.update(links)

    for entry in config["sets"]:
        require({"id", "name", "enabled", "cards"} <= set(entry) <= {"id", "name", "enabled", "cards", "artifacts"}
                and type(entry["enabled"]) is bool
                and isinstance(entry["cards"], list) and entry["cards"], "Invalid or empty set")
        key, name = ident(entry["id"]), title(entry["name"])
        require(key not in ids and name.casefold() not in names, f"Duplicate set {key}")
        ids.add(key)
        names.add(name.casefold())
        album = dict(id=key, name=name, enabled=entry["enabled"], cards=[])
        data["sets"].append(album)
        linked_core, markers = set(), {}
        for row in entry["cards"]:
            require(set(row) <= {"id", "uses", "label", "versions"} and "id" in row, "Invalid album entry")
            card_key = ident(row["id"])
            require(card_key not in registered, f"Duplicate card {card_key}")
            registered.add(card_key)
            if card_key in source:
                spec = source[card_key]
                card, = (c for c in top(table, ABILITIES)["ContainedObjects"]
                         if c["GUID"] == spec["guid"])
            elif card_key == "testament":
                spec = manual_print(card_key)
                spec["reference"] = {"guid": "a0ae70", "slot": 9}
                require(str(spec["sheet"]) not in sheets, "Duplicate sheet")
                sheets.add(str(spec["sheet"]))
                card = add_ability(table, spec)
                add_reference(table, spec, card)
            else:
                # Community-only additions never leak into the earlier v4 variants.
                path = folder / "abilities" / (card_key + ".json")
                require(path.is_file(), f"Missing approved ability {card_key}")
                spec = json.loads(path.read_bytes())
                require("face_url" in spec and "reference" not in spec and
                        spec["face_url"].startswith("https://"), f"Use a hosted album face for {card_key}")
                lua = path.with_suffix(".lua")
                require(str(spec["sheet"]) not in sheets, "Duplicate sheet")
                sheets.add(str(spec["sheet"]))
                card = add_ability(table, spec, lua.read_text(encoding="utf-8") if lua.exists() else "")
            info = dict(id=card_key, guid=card["GUID"], name=title(spec["name"]), kind="Ability",
                        text=plain(card["Description"]), raw=packed(card),
                        art=card["CustomDeck"][str(spec["sheet"])]["FaceURL"])
            if "reference" in spec:
                info["ref"] = spec["reference"]["guid"]
            link_pieces(info, row)
            if "versions" in row or "label" in row:
                require(isinstance(row.get("versions"), list) and row["versions"] and "label" in row,
                        "Label the default and list alternate prints")
                info.update(label=title(row["label"]), versions=[])
                for other in row["versions"]:
                    variant = alternative(card, other, sheets)
                    require(variant["id"] not in registered, "Duplicate version ID")
                    registered.add(variant["id"])
                    link_pieces(variant, other)
                    info["versions"].append(variant)
            album["cards"].append(info)
            for version in [info, *info.get("versions", [])]:
                for piece_id in version.get("uses", []):
                    piece = data["pieces"][piece_id]
                    if piece.get("core"):
                        linked_core.update(link["id"] for link in piece["entries"])
                    elif piece.get("copyOf"):
                        base_key = piece["copyOf"]
                        require(base_key in version["uses"] and base_key in markers, "Missing primary marker")
                        markers[base_key]["copies"] = 2
                    elif piece["kind"] == "Effect":
                        markers.setdefault(piece_id, dict(id=piece_id, owner=card_key, kind="Effect",
                                                          copies=1, **piece["entries"][0]))
            if entry["enabled"]:
                needed.update(info.get("uses", []))
            else:
                omit.add(card["GUID"])
        if markers:
            album["markers"] = list(markers.values())
        if linked_core:
            album["links"] = [r["id"] for r in library if r["id"] in linked_core]
        for artifact_id in entry.get("artifacts", []):
            piece = data["pieces"].get(ident(artifact_id))
            require(piece and piece.get("kind") == "Artifact" and artifact_id not in registered,
                    f"Invalid artifact {artifact_id}")
            registered.add(artifact_id)
            used.add(artifact_id)
            album.setdefault("artifacts", []).append(dict(id=artifact_id, kind="Artifact",
                                                          uses=[artifact_id], **piece["entries"][0]))
            if entry["enabled"]:
                needed.add(artifact_id)
    require(source.keys() <= {c["id"] for s in data["sets"] for c in s["cards"]},
            "Each installed ability needs an album")
    require(used == data["pieces"].keys(), "Unreferenced piece in catalog")
    require(not any(o.get("GUID") == GALLERY_GUID for o in walk(table)), "Gallery GUID already used")
    # Check the reserved player GUIDs against every creator's cards and states
    # before removing disabled sets from the physical setup decks.
    data["players"] = album_pools(table, library)
    trim_deck(table, ABILITIES, omit)
    trim_deck(table, EFFECTS, {v["guid"] for k, v in data["pieces"].items()
                               if not v.get("core") and k not in needed})
    # Only the first creator is on display on a new table. Additional previews
    # are built on demand without adding permanent objects to the save.
    data["previews"] = dict(shown={s["id"]: i == 0 for i, s in enumerate(data["sets"])},
                            mode="all", page=1, perPage=10)
    if any("ref" not in card for s in data["sets"] for card in s["cards"]):
        tile = copy.deepcopy(top(table, "a0ae61"))
        for key in ("GUID", "Nickname", "Description"):
            tile.pop(key)
        tile["GMNotes"] = "Community preview"
        tile["Transform"].update(scaleX=PREVIEW_GRID["scale"], scaleZ=PREVIEW_GRID["scale"])
        data["previewTile"] = packed(tile)
    return data


def install_gallery(table, path: Path, specs):
    data = compile_catalog(table, json.loads((SETS / "catalog.json").read_bytes()), specs)
    refs = [row["ref"] for group in data["sets"] for row in group["cards"] if row.get("ref")]
    require(len(refs) == 10, "Check the ten permanent ability references")
    grid = data["grid"]
    for slot, guid in enumerate(refs):
        top(table, guid)["Transform"].update(posX=grid["x"]+grid["dx"]*(slot % 5),
                                             posZ=grid["z"]-grid["dz"]*(slot // 5),
                                             scaleX=grid["scale"], scaleZ=grid["scale"])
    # On resuming a dealt game the old reference script may run before this
    # controller and remove itself. The backup is an inert copy of the same image.
    tribute = copy.deepcopy(top(table, "03b376"))
    tribute.update(LuaScript="", LuaScriptState="", XmlUI="", Locked=True, DragSelectable=False)
    data["tribute"] = packed(tribute)
    node = dict(GUID=GALLERY_GUID, Name="BlockSquare", Nickname="Community Sets",
                Description="", GMNotes="Community gallery v1",
                Transform=dict(posX=-71.47, posY=1.13, posZ=grid["z"]-2*grid["dz"], rotX=0.0, rotY=180.0,
                               rotZ=0.0, scaleX=28.8, scaleY=0.18, scaleZ=5.7),
                ColorDiffuse=dict(r=0.05, g=0.13, b=0.12), Locked=True, Grid=False, Snap=False,
                DragSelectable=False, Tooltip=False, Hands=False, Sticky=False,
                LuaScript=path.read_text(encoding="utf-8"), LuaScriptState=packed(data), XmlUI="")
    table["ObjectStates"].append(node)
    table["SaveName"] = TITLE
