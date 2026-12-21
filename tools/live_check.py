"""Read-only checks against the currently linked TTS table. Does not load or save."""
import argparse
import json
import os
import re
import subprocess
import sys
from collections import Counter
from pathlib import Path

from expansion import (ABILITIES, EFFECTS, GALLERY_GUID, PRACTICE_GUID, PROJECT, ROOT, SCOREBOARD, SHSTATS_API,
                       TABLE_BUILDS, add_table_options, assemble, plain, require, script_files, top)


def cli(*args, table=None):
    exe = os.environ.get("TTS_CLI") or str(Path.home()/".tts"/("tts.exe" if os.name == "nt" else "tts"))
    command = [exe, "--json", "--timeout", "60"]
    if table:
        command.extend(["--expect-table", table])
    response = subprocess.run(command + list(args), capture_output=True, timeout=70)
    try:
        result = json.loads(response.stdout)
    except ValueError as exc:
        raise ValueError("Could not read TTS response. Check the game and TTS_CLI.") from exc
    if result.get("state") != "succeeded":
        raise ValueError(result.get("error") or "Incomplete TTS operation")
    return result["result"]


def normalize(source):
    return source.replace("\r\n", "\n").replace("\r", "\n")


def check_scoreboard(read, expected):
    """Inspect the running controls without fetching stats, names, roles or Steam IDs."""
    query = """
    local board = getObjectFromGUID('fb5ce2')
    if not board then return 'missing' end
    local result = {notes=board.getGMNotes(), api=board.getVar('baseUrl'), ranks=0}
    for _,b in ipairs(board.getButtons() or {}) do
        if b.click_function == 'handleChangeViewToLeaderAll' then result.active=true end
        if b.label:match('^%d+%. ') then result.ranks=result.ranks+1 end
        if b.label:find('SHStats unavailable',1,true) then result.unavailable=true end
    end
    return JSON.encode(result)
    """
    value = read("call", "lua.run", "--args", json.dumps({"script": query}))["value"]
    require(value != "missing", "Missing Secret Hitler Scoreboard")
    info = json.loads(value)
    require(info.get("active") and info.get("api") == SHSTATS_API,
            "Sionar’s leaderboard controls are not running")
    require(info["notes"] == top(expected, SCOREBOARD)["GMNotes"], "Unexpected scoreboard mode")
    require(not info.get("unavailable"), "SHStats unavailable. Check TTS network access and retry.")
    print(f"SHStats controls are active with {info['ranks']} ranking rows visible.")


def check_artwork(read, expected):
    guids = [ABILITIES, EFFECTS] + [obj["GUID"] for obj in expected["ObjectStates"]
                           if obj.get("GMNotes") == "Ability reference"]
    query = """
    if started then return 'in_play' end
    local result = {}
    for _, guid in ipairs(JSON.decode([==[OBJECT_IDS]==])) do
        local obj = getObjectFromGUID(guid)
        if not obj then return 'missing object ' .. guid end
        local raw = obj.getJSON()
        if raw:lower():find('file://', 1, true) then return 'local image on ' .. guid end
        local counts = {}
        for url in raw:gmatch('https://steamusercontent%-a%.akamaihd%.net/ugc/%d+/%x+/') do
            counts[url] = (counts[url] or 0) + 1
        end
        local active = {}
        if obj.tag == 'Deck' then
            for _,card in ipairs(obj.getObjects()) do active[card.guid]=true end
        end
        result[guid] = {urls=counts,active=active}
    end
    return JSON.encode(result)
    """.replace("OBJECT_IDS", json.dumps(guids))
    value = read("call", "lua.run", "--args", json.dumps({"script": query}))["value"]
    require(value.startswith("{"), f"Cannot verify multiplayer artwork ({value})")
    counts = json.loads(value)
    for guid in guids:
        obj = top(expected, guid)
        if guid in (ABILITIES, EFFECTS):
            # A State 2 card also registers its sheet at deck level. Both
            # prints still appear on the card, regardless of which is active.
            active = counts[guid]["active"]
            sheets = {}
            for card in obj["ContainedObjects"]:
                face = next((s for s in card.get("States", {}).values() if s["GUID"] in active), card)
                key = str(face["CardID"] // 100)
                sheets[key] = face["CustomDeck"][key]
            obj = dict(obj, CustomDeck=sheets)
        raw = json.dumps(obj)
        links = Counter(re.findall(r"https://steamusercontent-a\.akamaihd\.net/ugc/\d+/[0-9a-fA-F]+/", raw))
        require(links and links == counts[guid]["urls"], f"Unexpected Steam Cloud images on {guid}")
    print("Steam Cloud images match the multiplayer deck and reference tiles.")


def check_gallery(read, expected):
    """Respect saved exclusions while checking the linked scripts and physical decks."""
    # The full catalog with both card states exceeds the CLI's per-call string
    # budget. Let the game's Lua runtime count string offsets for non-ASCII text.
    query = """
    local panel = getObjectFromGUID('a0af10')
    if not panel or not getObjectFromGUID('03b376') then return 'missing gallery or player tribute' end
    local raw = panel.call('onSave')
    local first = START_BYTE
    local last = first + 199999
    while last < #raw and raw:byte(last+1) >= 128 and raw:byte(last+1) < 192 do last=last-1 end
    return tostring(last < #raw and last+1 or 0)..'/'..raw:sub(first,last)
    """
    parts, first = [], 1
    while True:
        script = query.replace("START_BYTE", str(first))
        chunk = read("call", "lua.run", "--args", json.dumps({"script": script}))["value"]
        offset, _, data = (chunk or "").partition("/")
        require(offset.isdigit() and data, "Check the set gallery and player tribute")
        parts.append(data)
        if offset == "0":
            break
        require(int(offset) > first, "Invalid album page")
        first = int(offset)
    actual = json.loads("".join(parts))
    # Optional public Highlight Players markings can differ from the blank setup.
    actual.pop("marks", None)
    require(type(actual.pop("skipDeckCheck", False)) is bool, "Unexpected deck check setting")
    compiled = json.loads(top(expected, GALLERY_GUID)["LuaScriptState"])
    require(len(actual["sets"]) == len(compiled["sets"]), "Unexpected set count")
    # The shared preview filter and page are independent of both deck selections.
    previews = actual.pop("previews", {})
    baseline = compiled.pop("previews")
    require(previews.get("mode") in {"all", "active", "inactive"} and
            previews.get("perPage", 10) in (5, 10, 15, 20, 30, 40, 0) and
            type(previews.get("page")) is int and previews["page"] >= 1 and
            previews.get("shown", {}).keys() == baseline["shown"].keys() and
            all(type(v) is bool for v in previews["shown"].values()), "Unexpected preview settings")
    drafted = actual.pop("drafted", None)
    abilities = []
    for key in ("library", "players"):
        require(key in actual, "Load the updated album save")
        for row in actual[key]:
            if not row.get("pool"):
                continue
            removed = row.pop("out", False)
            require(type(removed) is bool, "Invalid ability selection")
            if not removed:
                abilities.append(json.loads(row["raw"]))
            if key == "players":
                row["out"] = True
    needed, additions = set(), []
    for group, original in zip(actual["sets"], compiled["sets"]):
        enabled = group["enabled"]
        require(type(enabled) is bool, "Invalid album selection")
        group["enabled"] = original["enabled"]
        for artifact in group.get("artifacts", []):
            removed = artifact.pop("out", False)
            require(type(removed) is bool, "Invalid artifact selection")
            if enabled and not removed:
                needed.update(artifact["uses"])
        for card in group["cards"]:
            removed = card.pop("out", False)
            selection = card.pop("selected", None)
            current = card
            if selection is not None:
                current = next((v for v in card.get("versions", []) if v["id"] == selection), None)
                require(current is not None, f"Unknown version for {card['id']}")
                if card.get("ref"):
                    ref = top(expected, card["ref"])
                    ref["CustomImage"].update(ImageURL=current["art"], ImageSecondaryURL=current["art"])
                    ref["Description"] = json.loads(current["raw"])["Description"]
            require(type(removed) is bool, "Invalid card selection")
            if enabled and not removed:
                additions.append(json.loads(current["raw"]))
                needed.update(current.get("uses", []))
    require(actual == compiled, "Set definitions or linked effects changed")
    pieces = [json.loads(piece["raw"]) for key, piece in actual["pieces"].items()
              if key in needed and not piece.get("core")]
    for guid, chosen in ((ABILITIES, abilities + additions), (EFFECTS, pieces)):
        deck = top(expected, guid)
        base = len(compiled["base"][guid]) if guid == EFFECTS else 0
        cards = deck["ContainedObjects"][:base] + chosen
        deck["ContainedObjects"] = cards
        deck["DeckIDs"] = [c["CardID"] for c in cards]
        deck["CustomDeck"] = {str(c["CardID"] // 100): c["CustomDeck"][str(c["CardID"] // 100)]
                              for c in cards}
    print(f"Album has {len(abilities)} standard and player abilities, {len(additions)} additions and {len(pieces)} new effects.")
    return drafted is not None


def check_live(*, multiplayer=False, practice=False, gallery=False):
    expected = assemble(multiplayer=multiplayer, practice=practice, gallery=gallery)
    status = cli("status")
    require(status["ready"] and status["creatorAvailable"], "Open the linked table as host")
    table_id = status["tableId"]

    def read(*args):
        return cli(*args, table=table_id)

    project = read("call", "project.status")
    require(project["linked"] and Path(project["folder"]).resolve() == PROJECT.resolve()
            and project["projectUrl"] == expected["ProjectURL"], "The active project is different")
    _, paths = script_files(practice=practice, gallery=gallery)
    checks = read("scripts", "check", "--source", "saved")
    require(checks["complete"] and all(p["complete"] and p["state"] == "complete"
                                      for p in checks["projects"]), "Lua analysis is incomplete")
    active = {p["guid"] for p in checks["projects"]}
    require((GALLERY_GUID in active) == gallery, "Check the selected save. Use --development for the local fixed deck.")
    require((PRACTICE_GUID in active) == practice, "Check the selected save and --practice flag")
    started = read("call","lua.run","--args",json.dumps({"script": "return started or false"}))["value"]
    if started:
        # Setup removes the drafter and reference templates, then spawns
        # per-player controls and note boards with fresh object IDs.
        missing = set(paths) - active
        require(missing <= {"f6877f", "03b376", "780217"}, f"Missing live scripts: {missing}")
        paths = {guid: path for guid,path in paths.items() if guid in active}
    else:
        require(set(paths) == active, "Unexpected set of active setup scripts")
    for guid in paths:
        obj = expected if guid == "global" else top(expected, guid)
        live = read("scripts", "get", guid)
        for field, source in (("script", "LuaScript"), ("ui", "XmlUI")):
            require(normalize(live[field]) == normalize(obj.get(source, "")),
                    f"Saved {field} differs from project for {guid}")
    print(f"{len(paths)} active Lua sources and their UI match the linked project.")
    # Only inspect the static asset list, never a player's current reading.
    assets = read("call", "lua.run", "--args", json.dumps({
        "script": "return JSON.encode(UI.getCustomAssets())"
    }))["value"]
    actual = {a["name"]: a["url"] for a in json.loads(assets)}
    sheet = next(a["URL"] for a in expected["CustomUIAssets"] if a["Name"] == "shxPolicies")
    require(actual.get("shxPolicies") == sheet, "Missing or changed Oracle policy sheet")
    print("Oracle uses the board's policy images.")
    check_scoreboard(read, expected)

    notebook = read("notebook", "list")["pages"]
    for title in ("Expansion", "Changelog"):
        pages = [page for page in notebook if page["title"] == title]
        require(len(pages) == 1, f"Expected one {title} page in the Notebook")
        body = read("notebook", "get", "--id", str(pages[0]["id"]))["body"]
        require(body.get("nextOffset") is None, f"{title} page was truncated")
        saved = next(page for page in expected["TabStates"].values() if page["title"] == title)
        require(normalize(body["text"]) == normalize(saved["body"]), f"{title} page changed")
    print("Expansion and Changelog pages match the development save.")

    drafted = gallery and check_gallery(read, expected)
    # Only the public setup decks are read. Avoid hands, roles, messages and player IDs.
    query = """
    if started or #(players or {}) >= 5 then return 'in_play' end
    local draft = getObjectFromGUID('f6877f')
    if draft and (draft.getVar('draftStarted') or #(draft.getTable('seatedTable') or {}) >= 2) then
        return 'drafting'
    end
    local summary = {deal = options.expansionAmount, decks = {}}
    for _, guid in ipairs({'a0f25c', 'c66a7a'}) do
        local deck = getObjectFromGUID(guid)
        if not deck then return 'missing_deck' end
        local cards = {}
        for _, card in ipairs(deck.getObjects()) do
            table.insert(cards, {name=card.name, description=card.description})
        end
        summary.decks[guid] = cards
    end
    return JSON.encode(summary)
    """
    value = "drafting" if drafted else read("call", "lua.run", "--args", json.dumps({"script": query}))["value"]
    if value in ("in_play", "drafting"):
        print("Draft or game in progress. Skipping setup deck comparisons.")
    else:
        require(value != "missing_deck", "A setup deck is no longer in place")
        info = json.loads(value)
        for guid, cards in info["decks"].items():
            deck = top(expected, guid)
            saved = Counter((plain(c["Nickname"]), plain(c["Description"])) for c in deck["ContainedObjects"])
            current = Counter((plain(c["name"]), plain(c["description"])) for c in cards)
            require(current == saved, f"Unexpected contents of {deck['Nickname']}")
        print(f"Deck names, card counts and descriptions match. The deal is set to {info['deal']}.")
        if multiplayer or gallery:
            check_artwork(read, expected)

    diagnostics = [{"guid": p["guid"], "file": f["path"], **item}
                   for p in checks["projects"] for f in p["files"] for item in f["diagnostics"]]
    output = ROOT / ".local" / "diagnostics.json"
    output.parent.mkdir(exist_ok=True)
    output.write_text(json.dumps(diagnostics, indent=2), encoding="utf-8")
    counts = Counter(item["severity"] for item in diagnostics)
    print(f"Lua analysis completed with {counts[1]} errors and {counts[2]} warnings.")
    require(counts[1] == 0, "See .local/diagnostics.json for errors")
    if practice:
        seats = read("call", "lua.run", "--args", json.dumps({
            "script": "return #players == 10 and #getSeatedPlayers() == 10 and #Player.getPlayers() == 10"
        }))["value"]
        require(started and seats, "Wait for practice to deal in ten-seat Hotseat")
        controls = read("ui", "list", "--guid", "c09dbd")["controls"]
        require({"Fail vote", "Pass vote", "Nominate", "Red dies", "My draws", "Tool", "Reply", "Deal 3", "Finish hand"} <=
                {c["text"] for c in controls if c["interactable"]}, "Missing practice controls")
        for number in range(1, 10):
            guid = f"a0ad6{number}"
            buttons = read("ui", "list", "--guid", guid)["controls"]
            labels = {"Play", "Release"} if number == 6 else {"Play"}
            require(any(c["text"] in labels and c["interactable"] for c in buttons),
                    f"Missing face-up practice control on {guid}")
        print("Hotseat practice has its practice controls and all nine playable cards.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    add_table_options(parser)
    args = parser.parse_args()
    _, options = TABLE_BUILDS[args.variant]
    try:
        check_live(**options)
    except (OSError, ValueError, KeyError, StopIteration, subprocess.TimeoutExpired) as exc:
        sys.exit(f"Live check failed. {exc or 'Expansion notebook missing'}")
