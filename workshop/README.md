# Community Sets Edition

[Public Steam Workshop listing](https://steamcommunity.com/sharedfiles/filedetails/?id=3860261061) · **3860261061** · Maintained by Dekko

Share that link with players. The host subscribes and loads **Games → Workshop → Secret Hitler Expansion - Community Sets Edition**. Guests join the lobby. Use **Open album** to select a creator and click **Set OFF** to enable their cards.

For new ideas, share [the three-step card guide](../MAKE_A_SET.md). A friend can send a proposal or [contribute a set through GitHub](../CONTRIBUTING.md). A GitHub merge updates the project. A separate Workshop release delivers it to subscribers.

## Update the same listing

1. Work from the approved project revision. Confirm the new faces are hosted and credited. Run the [build and test commands](../README.md#commands), then run `python tools/workshop.py`.
2. Copy `build/workshop/TS_Save_1055711.json` to an unused slot in the TTS Saves folder. Load that standalone copy. Check the album, the new set, its IN/OUT controls and linked pieces. Reload the clean save before uploading.
3. Verify the game is undealt, all community sets are off, the standard 60 are in, the Players cards are out and Deck check is on. Check that no Project Folder is linked. Leave Sionar’s [original item](https://steamcommunity.com/sharedfiles/filedetails/?id=1722851473) intact.
4. When the release is approved, use **Upload → Workshop Upload → Update Workshop** and choose **3860261061**. Check the title and ID before submitting. Only replace the [cover](cover.jpg) when it changes.
5. Confirm the same public link opens, then load the downloaded copy from **Games → Workshop**. Check the new album tab. Existing subscribers keep their subscriptions. Local saves and games already in progress keep their own decks.

The [builder](../tools/workshop.py) works locally. It preserves the source credits and license, adds the Community Sets notebook page and removes the inherited account exception for player promotion. It never publishes a file.

## Edit the listing

The first in-game upload stripped the links and formatting. To restore them, open the [item’s Steam editor](https://steamcommunity.com/sharedfiles/itemedittext/?id=3860261061) as the owner and paste [description.txt](description.txt) into **Description**. Keep the BBCode, including the `[url]` tags. Save and verify the links under **Create a set** and **Credits**. Editing the description leaves the downloadable table intact.
