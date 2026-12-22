<img src="assets/icon.svg" width="64" height="64" alt="">

# SH Expansion

**Want to play?** [Subscribe to Secret Hitler Expansion - Community Sets Edition](https://steamcommunity.com/sharedfiles/filedetails/?id=3860261061). The host opens **Games → Workshop** in Tabletop Simulator and selects the table. Everyone else joins the lobby. No GitHub account or separate save is needed.

**Want to improve the game?** [Fork the project, build the table and send a change](CONTRIBUTING.md). You can start with this repository and the original Workshop table. No saved game is required.

**Want to keep adding sets independently?** [Maintain your own edition](CONTRIBUTING.md#maintain-your-own-edition) with the existing cards, album and scripts. You can host it privately or publish a separate Workshop item.

**Want your own set?** [Describe your cards in any AI chat](MAKE_A_SET.md) or [send Dekko two Tabletop Simulator saves](MAKE_A_SET.md#send-a-set-made-in-tabletop-simulator) with your cards and scripts. Either way, you can contribute without a GitHub account. Hosts can [review a friend’s set](sets/CREATING.md#when-a-friend-sends-you-a-set).

**Want a local build?** Follow the [Windows setup](#host-on-windows). See [what changed in v5.4.0](CHANGELOG.md).

This project builds on Workshop table `1722851473`, Consolidator Edition 112, expansion 1.12.10. The original Workshop file stays intact.

## Try Community Sets

**Joining a game?** Find the green strip below the two rows of five reference cards and click **Open album**. [Dekko’s Set](sets/README.md) opens on **Abilities**. Choose **All** to see all 14 designs, or **Non-abilities** for artifacts, effects and linked enchantments. Click a card to enlarge its printed face. Click it again to return.

**Hosting?** The table starts with 60 abilities. Before **Start** or **Start Draft**, click **Set OFF** to add all ten abilities, two artifacts and the associated effects. The host and promoted players can use the **IN** and **OUT** badges in **Card Wall** or open a card to change its deck status. Browsing stays private after the deal.

**Building a custom deck?** Open [Standard or Players](sets/README.md#choose-the-deck) to choose among 60 standard abilities and 45 player cards. The left reference sheets stay unchanged. For a deck edited by hand, use **SH Expansion Tool → Page 2 → Deck check ON** to skip the album comparison before a deal or draft.

**Choosing what’s visible?** Use [Show sets](sets/README.md#choose-the-table-previews) to pick creators, filter abilities and set the number of cards per page. The table starts at ten. Choose **All** to see every matching card on one page. The deck and album stay intact.

**Picking a Blackmailer version?** Select **Blackmailer → Other print** to preview [the other version](additions/Playing.md#blackmailer). Click **Use v1** or **Use v2** to change the shared choice. Both prints share one ability slot. The default v2 adds a three-round Blackmailed effect.

## Host on Windows

Build the saved game locally from your copy of the Workshop table. The repository contains the scripts and card faces. It excludes the Workshop save and private sessions.

Guests just join your lobby. When you want a new set from GitHub, [update the host’s save once](CONTRIBUTING.md#how-a-merged-set-reaches-the-table).

1. Load [the original Workshop table](https://steamcommunity.com/sharedfiles/filedetails/?id=1722851473) in Tabletop Simulator so the matching JSON is installed. The builder checks its revision. If the Workshop has changed, see [the source check](#commands) before proceeding.
2. Download or clone this project. With Python 3.10 or later, run both commands from the project folder.

   ```powershell
   python tools/expansion.py build --host
   python tools/expansion.py check --host
   ```

3. Copy `build/host/TS_Save_1055707.json` to `Documents/My Games/Tabletop Simulator/Saves`. If that slot is taken, give the copy another unused `TS_Save_<number>.json` filename. Keep your existing saves.
4. Open **Games → Saved Games → Secret Hitler Expansion v5.4.0** in a normal lobby. To leave every seat open, choose Grey. A Project Folder link is only needed for live script editing.

**Where are the rankings?** The black scoreboard uses [Sionar’s SHStats](https://github.com/sionar/SHStats), the same service as the original Workshop table. Open **Overall Leaderboard**, then click **Show all stats** for the seven columns. See [leaderboard and player stats](#leaderboard-and-player-stats) for filters and recording.

**Did an election stall?** The host or a promoted player can type `roundcheck` in game chat. Only the sender sees the report. It checks the current vote, placards, tracker and policy piles without revealing card faces or changing the round. If a failure persists after the five-second ballot return, capture the reply before moving pieces. See [election checks](core/Scripting.md#election-checks) and the [changelog](CHANGELOG.md), also available in **Notebook → Changelog**.

## Start here

- [Scripted abilities](additions/Playing.md) covers the nine Play buttons. [Manual cards](sets/legacy/README.md) covers Testament, Last Will, Deed of Inheritance and Chalice of Accord.
- [Solo Sandbox](tools/sandbox/README.md) is a separate save for trying the nine scripted cards on your own.
- [Hotseat practice](additions/Playing.md#playtest-scope) walks through private seat changes, practice ballots, a presidential draw and replaying a card.
- [Core cards](core/Cards.md) follows the six ability rows and three effect rows in the host’s screenshot.
- [Effect guide](core/Effects.md) connects each effect to its source, controller, timing and interactions.
- [Expansion rules](core/Rules.md) records the 26 in-game rules as background.
- [Script guide](core/Scripting.md) explains what the seven named ability controls handle and where to add behavior.
- [Card data](core/cards.json) keeps the face text, printed symbols, Tabletop Simulator names, card IDs and confirmed differences from hover text.

The host’s current rulings come first, then the pictured card faces. Old PDFs, alternate art and stale descriptions can disagree. The host confirmed that Hacker includes the election tracker, Enforcer blocks artifacts as well as abilities, and Amulet of Warding grants Aegis without a three-round timer. Mark of Shame is a joke marker for misplays. Keep unused material in the save and outside the working set.

## Propose a card

Describe when the card can be played, who chooses, what others see and what happens next. [The creator guide](sets/CREATING.md) includes a copyable prompt, [example draft](sets/examples/lantern-lookout.json) and steps for adding a separate album tab. Work privately in [inbox](inbox/README.md).

## Leaderboard and player stats

The v5.4.0 album includes the scoreboard in both the linked and standalone host saves. Earlier installations may also have **Secret Hitler Expansion v5.2.2 - Leaderboard** in slot 1055691.

The Workshop defaults are **Expansion**, **10 players**, **Season 2** and **Any** date. Click the player count for other sizes or **Any**. Set the season to **All** to include older games. **Min Games** filters the results. **Starting Rank** chooses the first row of the ten shown.

- **Overall**, **Liberal** and **Fascist** show each ranked player’s games and win rate for that selection. The Fascist ranking includes games as Hitler.
- Click **Show all stats** at the lower left of any leaderboard to see the ranked name, total games and five win rates together. The gold column determines the order. **Fascist + Hitler** combines wins and games across both roles. A dash means the player has no games in that role. **Compact view** restores the three columns. Both layouts keep the same filters and starting rank. **Min Games** applies to the selected ranking.
- In ordinary multiplayer, **Main Stats** shows seated players with overall, Liberal, Fascist plus Hitler, Fascist-only and Hitler-only win rates. **Lookup Player** also shows wins and game counts by role and, for Expansion, Gambler attempts and success rate.
- The multiplayer table sends seated Steam names and IDs to SHStats for player stats. A host or promoted player can record the result and roles with the win buttons. Clicking a different result after confirmation updates that game. The original Gambler control reports guesses during a game.
- Solo, Hotseat, Development and Practice show public rankings and **Misc Stats** only. They send no seat identities, roles, results or Gambler attempts. **Refresh** retries the current view.

If TTS asks for network access, the scoreboard uses `https://shstats.herokuapp.com` for stats and `https://api.github.com` for Sionar’s release check in multiplayer. A failed stats request leaves the controls available. Check the host’s network permissions and select the view again.

## Local development

Open **Games → Saved Games → Secret Hitler Expansion v5.4.0** for the linked table. It starts undealt with **Dekko’s Set** off. All album prints use Steam Cloud. Both Blackmailer versions use the same [portrait](assets/abilities/art/anime/README.md). The [Blackmailed effect](assets/abilities/blackmailed-lace-v5-2-1.png) counts the round of play as the first round.

The [build commands](#commands) generate these files locally. Install one copy per save slot.

| Build option | Output | Use |
| --- | --- | --- |
| Default or `--latest` | `build/TS_Save_1055707.json` | Linked album for editing the table. Click **Set OFF** before Start to enable Dekko’s Set. |
| `--host` | `build/host/TS_Save_1055707.json` | Standalone album for another host. The scripts are embedded. |
| `--multiplayer` | `build/TS_Save_1055710.json` | Fixed 69-card deck with hosted images and no album. |
| `--practice` | `build/TS_Save_1055709.json` | Ten-seat Hotseat test with the nine new cards in State 2. Reload for a new deal. |
| `--development` | `build/TS_Save_1055708.json` | Local development game with all nine additions. |

The three v5.4.0 builds without the album start from a 69-card ability deck with a single playable copy of each addition. State 1 has the plain face. State 2 adds a repeatable **Play** button when the card is public. Page 2 of the Expansion Tool offers the same actions for another seat. **Reply** reopens a private choice or repeats the Blackmailer demand for its target. **My draws** lists your received free abilities and Pactmaker draws. Right-click Runoff for a private shortlist without moving any pieces. The v3.1 multiplayer deck has 66 abilities. The [play guide](additions/Playing.md) shows both control layouts.

The [project manifest](tts/tts-project.json) links Global, its XML interface, 20 normal object scripts, the [practice attachment](tts/Runoff%20%E2%80%A2%20Reference%20%C2%B7%20a0ae63/Runoff%20%E2%80%A2%20Reference%20%C2%B7%20a0ae63.lua) and the [gallery controller](tts/Community%20Sets%20%C2%B7%20a0af10/Community%20Sets%20%C2%B7%20a0af10.lua). Each attachment loads only in its own save. The reserved `.invalid` URL identifies the local project. [Contained scripts](contained/) belong to objects in containers or alternate states. They are assembled into the full JSON separately.

The original development save in slot 1055657 retains the 60-card baseline. Earlier save files remain intact. Use the new saves for State 2, which requires the new physical deck data. The standard policy probability calculator is unchanged.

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
python tools/expansion.py build --development
python tools/expansion.py check --development
python tools/expansion.py build --host
python tools/expansion.py check --host
python -m unittest discover -s tools -v
```

The offline commands rebuild or verify the five v5.4.0 JSON files from the pinned local Workshop snapshot, project files and [new ability definitions](additions/README.md). The tests simulate votes, copies, privacy, manual changes and stale choices.

For a Lua-only change, use the linked Project Folder and Save & Play on the development table. For deck changes, rebuild and load the full JSON. Save & Play restarts the table and cannot install a new deck entry by itself. Rebuilding starts from the pinned setup, so retain any in-game table edits separately.

Running Save & Play after a deal can export that round’s individual ballots, policies and note boards. The builder recognizes those generated scripts and leaves them out of the pregame setup. Edit the generators in [Global](tts/Global/global.lua) to change future rounds.

The [original prints](assets/abilities/steam.json) and [four manual cards](sets/legacy/steam.json) have separate Steam Cloud manifests. Keep these uploads in **SH Expansion** in TTS Cloud Manager so older saves still work. The builder checks local hashes and never uploads artwork. The [renderer](tools/render_cards.cjs) typesets the original cards at 750 × 1050.

Run `python tools/live_check.py` for a read-only check of the default v5.4.0 album. Use `--development` for the local fixed deck, `--multiplayer` for the hosted fixed deck or `--practice` after the Hotseat deal. The bundled TTS CLI checks active sources, the Expansion and Changelog pages, pregame decks and editor diagnostics. Detailed diagnostics go to `.local/diagnostics.json`. Set `TTS_CLI` only if the standard per-user executable is elsewhere.

When staging through the game, start from the last hosted setup. Swapping local and hosted images on the same sheet in one session can cause TTS to renumber only the first state of a card.

The private snapshot in `.local/baseline` and generated files in `build` stay out of Git. If the snapshot is absent, the builder accepts the same verified Workshop revision from the standard Documents path. It stops on a changed revision so that the face rulings and script bindings can be compared deliberately.

## Source and checks

In v5.2.1 the [album](assets/abilities/blackmailed-album-v5-2-1.png) and the live Player Effects deck both displayed the revised Blackmailed text. The first round counts immediately. The other rules and the Lua scripts are unchanged.

In v5.2 the local TTS checks covered both Blackmailer versions, the reference tiles, the effects deck and the default 60-card save. Five-seat Hotseat tests covered private demands on seat changes, two concurrent markers, expiry, early removal, a late Runoff after moving the tracker by hand, a single disputed ballot and the original payment picker. [Offline tests](tools/test_blackmail.py) also cover permissions, a change of seat owner and expired prompts. Separate online clients have yet to be tested.

In v5.1 the local TTS check covered enabling and excluding cards, both states of each addition, the album links and the Steam images. A staged solo session exercised Wager’s payout and delayed penalty, Conspirator’s two distinct offers and empty-hand fallback, and Benefactor’s ownership check across a state change. The Lua tests also cover seats choosing independently, helper actions, saved choices and Runoff targeting.

The installed Expansion notebook credits Sionar and Piggy. The Global headers credit LostGod, Lost Savage, Sionar and contributors. The original credits and license remain in the save. The [Workshop release](workshop/README.md) is a separate item maintained by Dekko.

The initial linked reload kept all 158 top-level objects. The nine reference tiles bring each v4 setup to 167. In five-seat Hotseat, Wager paid out one free ability and one normal card, returned Wager free after a failed vote, and expired its own Unpopular separately from Denouncer’s. Scavenger took a card from a dead seat. Benefactor equipped a scroll on a core ability and rejected a second enchantment. Five-seat Hotseat tests covered Blackmailer’s ballot reveal and payment priority, all Conspirator outcomes, a single discard in a real government, returning a policy on death or shuffle, private receipts, Page 2 and Runoff. TTS reports analyzer warnings, mostly missing type declarations. Earlier checks logged five PhysX mesh-cleaning errors on both the original and linked tables. The Steam URLs were checked from this machine.
