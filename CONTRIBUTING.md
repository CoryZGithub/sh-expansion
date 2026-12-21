# Improve SH Expansion

Start with [the GitHub project](https://github.com/CoryZGithub/sh-expansion). You can build a playable table from the source and your own Workshop copy. You don’t need anyone’s saved game.

For ideas only, use [the three-step player guide](MAKE_A_SET.md). To implement a new set, start with [the creator guide and AI prompt](sets/CREATING.md). You can propose rules and preview a card before installing the Workshop table. Follow the steps below when you want to test it in the game.

## Get a working copy

1. On GitHub, [fork the project](https://github.com/CoryZGithub/sh-expansion/fork). This gives you a copy under your account.
2. Clone your fork with GitHub Desktop or Git. Create a branch for your change.
3. On Windows, open the [original Workshop table](https://steamcommunity.com/sharedfiles/filedetails/?id=1722851473) once in Tabletop Simulator. This downloads the base table.
4. With Python 3.10 or newer, open a terminal in the cloned folder and run

   ```powershell
   python tools/expansion.py build --host
   python tools/expansion.py check --host
   ```

5. Copy `build/host/TS_Save_1055707.json` into `Documents\My Games\Tabletop Simulator\Saves`. If that number is taken, give the copy an unused `TS_Save_<number>.json` filename.
6. Open **Games → Saved Games → Secret Hitler Expansion v5.4.0**. Click **Set OFF** under the reference cards before starting to enable [Dekko’s Set](sets/README.md).

If the builder reports an unrecognized Workshop revision, share the error with the maintainer so the two revisions can be compared. The [build notes](README.md#commands) explain the source check.

## Make a change

| To change | Start here |
| --- | --- |
| A new creator’s set | [Card design and album registration](sets/CREATING.md) |
| Ability actions or election rules | [Global Lua](tts/Global/global.lua) and the [script guide](core/Scripting.md) |
| A card’s wording, symbols or art | [Ability files and printing](additions/README.md) |
| The set album or available versions | [Set guide](sets/README.md) |

Rebuild and check after editing. Load the fresh JSON to test deck changes. For live script editing and the full offline test suite, follow [Local development](README.md#local-development). Keep playtests local.

## Send changes back

1. Add a short player-facing bullet to [the changelog](CHANGELOG.md) if behavior changed.
2. Commit your source changes and push the branch to your fork. Leave generated saves, local snapshots and session data out of Git.
3. [Open a pull request](https://docs.github.com/en/pull-requests/how-tos/create-pull-requests/creating-a-pull-request-from-a-fork) into **CoryZGithub/sh-expansion → master**. Include what changed and how you tested it.

The maintainer reviews and merges the request. Sync your fork before starting the next change.

## Update a local table

On your local `master` branch, pull the merged changes. Run the two build commands again, copy the new save into a free slot and load it in Tabletop Simulator. A GitHub merge leaves previously installed saves untouched.
