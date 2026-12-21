"""Build the standalone Community Sets Edition. This never uploads or opens a game."""
import json
import re

from expansion import (ABILITIES, EFFECTS, GALLERY_GUID, ROOT, SCOREBOARD, VERSION,
                       assemble, require, top, verify)

TITLE = "Secret Hitler Expansion - Community Sets Edition"
OUTPUT = ROOT / "build" / "workshop" / "TS_Save_1055711.json"
SOURCE_URL = "https://steamcommunity.com/sharedfiles/filedetails/?id=1722851473"
REPO = "https://github.com/CoryZGithub/sh-expansion"


def build():
    table = assemble(host=True)
    table.update(SaveName=f"{TITLE} {VERSION}", GameMode=TITLE, PlayerCounts=[5, 10],
                 Tags=["Board Games", "Card Games", "Social Deduction Games", "Party Games",
                       "Scripting", "User Interfaces", "Cards", "Rules", "English"])
    # Public lobbies must never inherit a specific account's promotion privileges.
    lua, count = re.subn(r"^trusted_players = \{[^\n]*\}$", "trusted_players = {}",
                         table["LuaScript"], flags=re.MULTILINE)
    require(count == 1, "Review the upstream promotion rules before publishing")
    heading = f"[F3D39B]Community Sets Edition · {VERSION}[-]"
    notes = "mainNotes = '[FFFF00]Secret Hitler: Consolidator Edition"
    require(lua.count(notes) == 1, "Review the table header")
    table["LuaScript"] = lua.replace(notes, notes.replace("[FFFF00]", heading + r"\n[FFFF00]"))
    table["Note"] = heading + "\n" + table["Note"]
    pages = table["TabStates"]
    number = max(map(int, pages)) + 1
    pages[str(number)] = dict(pages["0"], id=number, title="Community Sets", color="Grey", body=f"""[b]{TITLE} · {VERSION}[/b]

[b]Before Start or Start Draft[/b]
Open the Community Sets album beside the reference cards.
Standard starts with all 60 abilities IN. Players starts with all 45 OUT.
Choose Dekko’s Set and click Set OFF to add 10 abilities, 2 artifacts and their effects. Use IN and OUT to pick individual cards.
For a deck edited by hand, open SH Expansion Tool → Page 2 and switch Deck check OFF. Leave enough cards to deal with two left over.

[b]At the table[/b]
After a normal three-ability deal, keep two and return one before voting.
Declare abilities face down. Give others a moment to declare. Resolve ties from the President’s left and reveal one card at a time.
Use State 2 → Play or the tool’s Page 2 for the nine scripted additions. Resolve Testament, Last Will and the two new artifacts by hand.

[b]Credits[/b]
Community fork of Sionar and Piggy’s expansion for Lost Savage’s Consolidator Edition.
{SOURCE_URL}
See Credits and License for the original designers, contributors and CC BY-NC-SA 4.0 terms.
Card art credits
{REPO}/blob/master/assets/abilities/art/anime/README.md
{REPO}/blob/master/sets/legacy/Sources.md""")
    changelog, = (page for page in pages.values() if page["title"] == "Changelog")
    changelog["body"] = ("[b]Community Sets Edition · Workshop[/b]\n"
                         "- Turn deck checks on or off on Page 2 before setup.\n\n" + changelog["body"])
    check(table)
    return table


def check(table):
    verify(table)
    raw = json.dumps(table, ensure_ascii=False)
    require("ProjectURL" not in table and not re.search(
        r"file:/|[a-z]:[\\/]+users[\\/]|localhost|127\.0\.0\.1|7656119\d{10}|bloop", raw, re.I),
        "Review local assets, account IDs or test content before publishing")
    state = json.loads(table["LuaScriptState"])
    require(not state.get("s") and not state["p"] and not table["Turns"]["Enable"]
            and not top(table, SCOREBOARD)["LuaScriptState"], "Expected an undealt setup")
    album = json.loads(top(table, GALLERY_GUID)["LuaScriptState"])
    require(not album.get("skipDeckCheck") and not album.get("drafted")
            and not any(group["enabled"] for group in album["sets"]),
            "Expected a fresh album with deck checks enabled")
    require([len(top(table, guid)["DeckIDs"]) for guid in (ABILITIES, EFFECTS, "ddc58a")] == [60, 67, 45],
            "Check Standard, Player Effects and the blue Players stack")
    require("trusted_players = {}" in table["LuaScript"], "Unexpected trusted accounts")


if __name__ == "__main__":
    game = build()
    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    temporary = OUTPUT.with_suffix(".json.new")
    temporary.write_text(json.dumps(game, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    require(json.loads(temporary.read_bytes()) == game, "Workshop save did not round-trip")
    temporary.replace(OUTPUT)
    print(OUTPUT)
