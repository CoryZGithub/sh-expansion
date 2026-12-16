<img src="assets/icon.svg" width="64" height="64" alt="">

# SH Expansion

Local Tabletop Simulator development project for the host’s version of SH Expansion. The starting point is the installed Workshop table `1722851473`, Consolidator Edition 112, expansion 1.12.10. The original Workshop file is unchanged.

## Try Community Sets

![Dekko’s nine cards and the Community Sets controls](assets/abilities/community-gallery.png)

**Joining a game?** The host loads v5. Find the green panel beside the player tribute and click **Open album** to read cards privately. The table starts with 60 standard abilities. Before **Start** or **Start Draft**, the host or a promoted player can click **Set OFF** to add Dekko’s nine, then click **IN** on any card they want to leave out. You can keep reading the album after the deal.

**Hosting from this repository on Windows?** The saved game is built locally from your copy of the Workshop table. The repository contains the scripts and card faces. It excludes the Workshop save and private sessions.

1. Load [the original Workshop table](https://steamcommunity.com/sharedfiles/filedetails/?id=1722851473) in Tabletop Simulator so the matching JSON is installed. The builder checks its revision. If the Workshop has changed, see [the source check](#commands) before proceeding.
2. Download or clone this project. With Python 3.10 or later, run both commands from the project folder.

   ```powershell
   python tools/expansion.py build --latest
   python tools/expansion.py check --latest
   ```

3. Copy `build/TS_Save_1055674.json` to `Documents/My Games/Tabletop Simulator/Saves`. If that slot is taken, give the copy another unused `TS_Save_<number>.json` filename. Keep your existing saves.
4. Open **Games → Saved Games → Secret Hitler Expansion v5** in a normal lobby. To leave every seat open, choose Grey. A Project Folder link is only needed for live script editing.

**Have a set idea?** Start with one moment at the table. Say when the card can be played, who chooses, and what the other players see. Read [how sets and supporting pieces fit together](sets/README.md#how-another-set-fits), see [a sample card](additions/oracle.json), or explore [all nine plays](additions/Playing.md).

## Start here

- [New abilities and controls](additions/Playing.md) covers Wager, Scavenger, Benefactor and the six earlier additions.
- [Solo Hotseat test](additions/Playing.md#playtest-scope) walks through private seat changes, practice ballots, a presidential draw and replaying a card.
- [Core cards](core/Cards.md) follows the six ability rows and three effect rows in the host’s screenshot.
- [Effect guide](core/Effects.md) connects each effect to its source, controller, timing and interactions.
- [Expansion rules](core/Rules.md) records the 26 in-game rules as background.
- [Script guide](core/Scripting.md) explains what the seven named ability controls handle and where to add behavior.
- [Card data](core/cards.json) keeps the face text, printed symbols, Tabletop Simulator names, card IDs and confirmed differences from hover text.

The host’s current rulings come first, then the pictured card faces. Old PDFs, alternate art and stale descriptions can disagree. The host confirmed that Hacker includes the election tracker, Enforcer blocks artifacts as well as abilities, and Amulet of Warding grants Aegis without a three-round timer. Mark of Shame is a joke marker for misplays. Keep unused material in the save and outside the working set.

## Propose a card

Describe what happens in ordinary language. A name, when it can be played, what it does and which part should happen automatically are enough to start. Mention who chooses the target, who sees the result and how long it lasts if you already know. Art and a finished rulebook can come later. Files can go in [inbox](inbox/README.md).

## Local development

Open **Games → Saved Games → Secret Hitler Expansion v5** for the latest local table. It starts with 60 abilities and Dekko switched off. The nine optional faces are still available in the [set album](sets/README.md) and use the existing Steam Cloud images.

| Save | Use |
| --- | --- |
| [Secret Hitler Expansion v5](build/TS_Save_1055674.json) | Latest personal version. Click **Set OFF** before Start to include all nine Dekko cards. |
| [SH Expansion - Community Sets Preview](build/TS_Save_1055673.json) | Earlier preview with all nine additions enabled by default. |
| [SH Expansion - Multiplayer v4](build/TS_Save_1055672.json) | Host a normal game with friends. All nine added abilities use Steam images in both states and on both sides of each reference tile. |
| [SH Expansion - Hotseat Practice v4](build/TS_Save_1055671.json) | Test alone in five-player Hotseat. All nine playable cards start in State 2. Reload for a new deal. |
| [SH Expansion - Development v4](build/TS_Save_1055670.json) | Start a normal local game with all nine additions, including Wager, Scavenger and Benefactor. |

The v4 tables start from a 69-card ability deck with a single playable copy of each addition. State 1 has the plain face. State 2 adds a repeatable **Play** button when the card is public. Page 2 of the Expansion Tool offers the same actions for another seat. **Reply** reopens a private choice or repeats the Blackmailer demand for its target. **My draws** lists your received free abilities and Pactmaker draws. Right-click Runoff for a private shortlist without moving any pieces. The v3.1 multiplayer deck has 66 abilities. The [play guide](additions/Playing.md) shows both control layouts.

The [project manifest](tts/tts-project.json) links Global, its XML interface, 20 normal object scripts, the [practice attachment](tts/Runoff%20%E2%80%A2%20Reference%20%C2%B7%20a0ae63/Runoff%20%E2%80%A2%20Reference%20%C2%B7%20a0ae63.lua) and the [gallery controller](tts/Community%20Sets%20%C2%B7%20a0af10/Community%20Sets%20%C2%B7%20a0af10.lua). Each attachment loads only in its own save. The reserved `.invalid` URL identifies the local project. [Contained scripts](contained/) belong to objects in containers or alternate states. They are assembled into the full JSON separately.

The [original development save](build/TS_Save_1055657.json) retains the 60-card baseline. Earlier save files remain intact. Use the new saves for State 2, which requires the new physical deck data. Online scoreboard lookups, game uploads and Gambler submissions stay paused. The standard policy probability calculator is unchanged.

![Nine reference tiles on the local v4 table](assets/abilities/table-v4.png)

Practice and development use local PNGs. Keep this workspace in place. Saves with this project URL share linked scripts on this machine, so local Lua edits can take effect when a table restarts. The build commands write only inside the workspace. Use an unused `TS_Save_<number>.json` filename when installing a fresh save. Windows Controlled Folder Access may restrict direct writes. The running game can save a prepared table using its own Save Game control.

### Commands

Run from the project root with Python 3.10 or newer. The build and structural checks use the standard library. The optional Lua simulations use Lupa 2.8. Install it with `python -m pip install --target .local/luatest lupa==2.8` to run all tests.

```powershell
python tools/expansion.py build
python tools/expansion.py check
python tools/expansion.py build --practice
python tools/expansion.py check --practice
python tools/expansion.py build --multiplayer
python tools/expansion.py check --multiplayer
python tools/expansion.py build --latest
python tools/expansion.py check --latest
python -m unittest discover -s tools -v
```

The offline commands rebuild or verify v5 and the three v4 JSON files from the pinned local Workshop snapshot, project files and [new ability definitions](additions/README.md). The tests simulate votes, copies, privacy, manual changes and stale choices.

For a Lua-only change, use the linked Project Folder and Save & Play on the development table. For deck changes, rebuild and load the full JSON. Save & Play restarts the table and cannot install a new deck entry by itself. Rebuilding starts from the pinned setup, so retain any in-game table edits separately.

Running Save & Play after a deal can export that round’s individual ballots, policies and note boards. The builder recognizes those generated scripts and leaves them out of the pregame setup. Edit the generators in [Global](tts/Global/global.lua) to change future rounds.

The [Steam manifest](assets/abilities/steam.json) pairs each of the nine Steam Cloud URLs with the SHA-256 hash of its local PNG. Keep the uploads in **SH Expansion** in TTS Cloud Manager so older saves still work. The builder checks the local hashes and never uploads artwork. The nine downloaded faces matched the original pixels, including Wager’s revised payout.

Use `python tools/live_check.py --latest` to check v5. Use `python tools/live_check.py --multiplayer` for Multiplayer v4. When staging through the game, start from the last hosted setup. Swapping local and hosted images on the same sheet in one session can cause TTS to renumber only the first state of a card.

For a read-only inspection of the linked game, run `python tools/live_check.py` on the development table. Use `--practice` after the practice deal to check the nine local controls and the nine face-up cards. The bundled TTS CLI checks active sources, the Expansion notebook, pregame decks and editor diagnostics. Detailed diagnostics go to `.local/diagnostics.json`. Set `TTS_CLI` only if the standard per-user executable is elsewhere.

The private snapshot in `.local/baseline` and generated files in `build` stay out of Git. If the snapshot is absent, the builder accepts the same verified Workshop revision from the standard Documents path. It stops on a changed revision so that the face rulings and script bindings can be compared deliberately.

## Source and checks

The installed Expansion notebook credits Sionar and Piggy. The Global headers credit LostGod, Lost Savage, Sionar and contributors. The original credits and license remain in the save. This project has not been published.

The initial linked reload kept all 158 top-level objects. The nine reference tiles bring each v4 setup to 167. In five-seat Hotseat, Wager paid out one free ability and one normal card, returned Wager free after a failed vote, and expired its own Unpopular separately from Denouncer’s. Scavenger took a card from a dead seat. Benefactor equipped a scroll on a core ability and rejected a second enchantment. Five-seat Hotseat tests covered Blackmailer’s ballot reveal and payment priority, all Conspirator outcomes, a single discard in a real government, returning a policy on death or shuffle, private receipts, Page 2 and Runoff. TTS reports analyzer warnings, mostly missing type declarations. Earlier checks logged five PhysX mesh-cleaning errors on both the original and linked tables. The Steam URLs were checked from this machine. Asset loading and privacy on separate online clients still need a multiplayer session.
