"""Build the separate, unlinked practice save. Never install or change the normal board."""
import json
import re
import sys
from datetime import datetime
from pathlib import Path
from textwrap import dedent

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent))

from expansion import ABILITIES, CORE, EFFECTS, GALLERY_GUID, POLICY_SHEET, ROOT, assemble, plain, require, top
from gallery import packed

TITLE = "SH Expansion - Solo Sandbox"
OUTPUT = ROOT / "build" / "solo" / "TS_Save_1055700.json"


def section(text, start, end):
    require(text.count(start) == 1 and text.count(end) == 1, f"Review sandbox source near {start}")
    return text[text.index(start):text.index(end, text.index(start))]


def card_data(card, parent=None):
    """Copy only the print. No script, original ID, states, timers or ownership."""
    sheet = str(card["CardID"] // 100)
    deck = parent if parent else card
    return dict(Name="Card", Nickname=plain(card["Nickname"]), Description=card["Description"],
                CardID=card["CardID"], CustomDeck={sheet: deck["CustomDeck"][sheet]},
                Transform=dict(posX=0, posY=1, posZ=0, rotX=0, rotY=180, rotZ=0,
                               scaleX=1.5, scaleY=1, scaleZ=1))


def samples(table):
    album = json.loads(top(table, GALLERY_GUID)["LuaScriptState"])
    group = next(s for s in album["sets"] if s["id"] == "dekko")
    # The sandbox only demonstrates scripted Play buttons. Testament is manual.
    prints = {}
    for entry in group["cards"]:
        play = json.loads(entry["raw"]).get("States", {}).get("2")
        if play:
            prints[entry["name"]] = card_data(play)
    abilities, effects = top(table, ABILITIES), top(table, EFFECTS)
    extras = {plain(c["Nickname"]): card_data(c, effects) for c in effects["ContainedObjects"]}
    core = json.loads((CORE / "cards.json").read_bytes())

    def family(kind):
        return [extras[kind + ": " + row["name"]] for row in core if row["kind"] == kind]

    votes = {}
    for deck in table["ObjectStates"]:
        for card in deck.get("ContainedObjects", []):
            label = {"Ja Card": "Yes", "Nein Card": "No"}.get(card.get("Description"))
            if label and label not in votes:
                votes[label] = card_data(card, deck)
    require(len(votes) == 2 and len(prints) == 9, "Check the ballot and ability templates")
    return dict(prints=prints, votes=votes, artifacts=family("Artifact"), scrolls=family("Enchantment"),
                abilities=[card_data(c, abilities) for c in abilities["ContainedObjects"]],
                blackmailed=card_data(json.loads(album["pieces"]["blackmailed"]["raw"])),
                unpopular=extras["Unpopular"])


def build():
    source = assemble(host=True)
    game = source["LuaScript"]
    # Keep the real policy checks, ordered swap and private preview in sync.
    # The rest of the mod (game setup, networking, scoring, etc.) is absent.
    checks = section(game, "    local function policies()", "    -- The effects pile includes old cards.")
    oracle = section(game, "    local reading\n", "    local function pactmaker(p)")
    card = game.split("function spawnPolicyCard(", 1)[1].split("local card = spawnObjectJSON(params)", 1)[0]
    urls = re.findall(r'https://[^"\\\s]+', card)
    require(len(urls) == 2 and urls[0] == POLICY_SHEET, "Check the policy sheet")
    data = samples(source)
    data["policy"] = dict(FaceURL=POLICY_SHEET, BackURL=urls[1], NumWidth=4, NumHeight=2,
                          BackIsHidden=False, UniqueBack=False)
    script = (HERE / "sandbox.lua").read_text(encoding="utf-8")
    require(script.count("-- @oracle") == 1, "Missing Oracle insertion point")
    script = script.replace("-- @oracle", dedent(checks) + "\n" + dedent(oracle))
    oracle_ui = re.search(r'<Panel id="shxOracle".*?\n</Panel>', source["XmlUI"], re.S)
    require(oracle_ui is not None, "Check the Oracle dialog")
    ui = (HERE / "sandbox.xml").read_text(encoding="utf-8") + "\n" + oracle_ui.group() + "\n"
    # Explicit allowlist. The practice table has its own Global script and no ProjectURL.
    save = {key: source[key] for key in ("VersionNumber", "Gravity", "PlayArea", "Table", "TableURL",
                                         "Sky", "SkyURL", "Lighting", "Hands", "Grid", "CustomUIAssets")}
    seats = [o for o in source["ObjectStates"] if o["Name"] == "HandTrigger"]
    require(len(seats) == 10 and not any(s.get("LuaScript") or s.get("XmlUI") for s in seats), "Check seats")
    now = datetime.now()
    save.update(SaveName=TITLE, GameMode=TITLE, GameType="Game", PlayerCounts=[1, 1],
                Date=f"{now.month}/{now.day}/{now.year} {now.hour % 12 or 12}:{now:%M:%S} {'AM' if now.hour < 12 else 'PM'}",
                EpochTime=int(now.timestamp()), GameComplexity="Low Complexity", PlayingTime=[0, 0],
                ObjectStates=seats, Turns={"Enable": False}, Note="", SnapPoints=[],
                LuaScript=script, XmlUI=ui, LuaScriptState=packed(data))
    return save


if __name__ == "__main__":
    result = build()
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    temp = OUTPUT.with_suffix(".json.new")
    temp.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    require(json.loads(temp.read_bytes()) == result, "Sandbox did not round-trip")
    temp.replace(OUTPUT)
    print(f"Built {TITLE} | {OUTPUT.relative_to(ROOT)}")
