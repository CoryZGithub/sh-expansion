# Improve SH Expansion

Choose the way you want to contribute.

- **Have an idea?** Use the [three-step player guide](MAKE_A_SET.md).
- **Working in Tabletop Simulator?** Start from [Community Sets Edition](https://steamcommunity.com/sharedfiles/filedetails/?id=3860261061) and [send Dekko your Before and After saves privately](MAKE_A_SET.md#send-a-set-made-in-tabletop-simulator). Dekko can review and integrate the changes. You don’t need a GitHub account, pull request or Workshop upload.
- **Working in GitHub?** Read the [creator guide and AI prompt](sets/CREATING.md), then follow the steps below to build from source and submit a pull request. Keep saved games out of Git.
- **Want to keep the project going independently?** [Maintain your own edition](#maintain-your-own-edition) and choose which sets to include.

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

## How a merged set reaches the table

Everyone in a lobby plays the table the host loads. This project starts from [Sionar’s Workshop table](https://steamcommunity.com/sharedfiles/filedetails/?id=1722851473). GitHub holds the changes. The builder combines them into a [TTS saved game](https://kb.tabletopsimulator.com/getting-started/games-save-load/). Steam Cloud hosts the shared card images.

**Trying a set with friends?** Build your own copy and host it. A merge changes the source on GitHub. It leaves running games, installed saves and the original Workshop item alone.

**After a merge**, do this once per update you want to host.

1. Get the updated `master` from [the main project](https://github.com/CoryZGithub/sh-expansion). If you cloned that project directly, run `git pull --ff-only` on `master`. If you cloned a fork, sync the fork first.
2. Repeat [steps 4–6](#get-a-working-copy) to build, check and load the new save. A new set needs the full save because it adds cards and album entries.
3. Before starting, choose **Open album → the creator’s set → Set OFF** to turn it on. New sets start disabled.

Guests just join the lobby. For a private test, another host can load a copy of the checked `--host` JSON with online artwork.

**For all subscribers**, the maintainer [updates the existing Workshop item](workshop/README.md) after reviewing the set. Subscribers load [Community Sets Edition](https://steamcommunity.com/sharedfiles/filedetails/?id=3860261061) from **Games → Workshop** to see the new tab. Old saved games retain the cards they were built with.

## Maintain your own edition

If Dekko is unavailable or you want to take the project in a different direction, you can keep adding sets to your own copy. You start with the 60 Standard abilities, 45 Players cards, Dekko’s Set, the album and the scripts. No pull request to Dekko is required.

**For a private game**, load [Community Sets Edition](https://steamcommunity.com/sharedfiles/filedetails/?id=3860261061), use **Save Game** to make a separate copy and host it for friends. You can play without publishing anything.

**To add album tabs and release updates**, follow these steps.

1. **Fork the source.** [Create a GitHub fork](https://github.com/CoryZGithub/sh-expansion/fork) and follow [Get a working copy](#get-a-working-copy). The builder uses Sionar and Piggy’s original Workshop table as its base. Your fork supplies the Community Sets changes.
2. **Add your sets.** Follow [the registration guide](sets/CREATING.md#add-an-approved-set) to add each creator to [the catalog](sets/catalog.json). Keep existing entries and start new sets off. Rebuild and check that the new tabs, IN/OUT controls and linked cards work alongside the existing sets.
3. **Check artwork and credits.** The table still loads artwork from the original image links. Verify that images load for another player, keep permitted backups and replace broken links. Preserve the credits and license notices. Confirm you can publish all included content, especially third-party artwork.
4. **Publish under your own name.** [Create a new Workshop item](workshop/README.md#publish-a-separate-edition) with a distinct title, a link back to this edition and a summary of your changes. Keep your source changes in your fork and use your new Workshop ID for future releases.

Your release has its own subscribers. Hosts who want your updates subscribe to your listing and load it from **Games → Workshop**. Guests just join their lobby. Neither edition automatically receives the other’s changes.
