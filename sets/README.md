# Community sets

Open **Games → Saved Games → Secret Hitler Expansion v5**. Find the green panel beside the player tribute, directly above Yellow’s note board. The tribute, all 60 standard abilities and all three original effect rows stay on display.

The save starts undealt with **Set OFF** and no assigned players. To start with every seat free, open a normal session and choose Grey (spectator). Hotseat creates its own local players independently of the save.

![Gallery after enabling all nine Dekko cards](../assets/abilities/community-gallery.png)

## Read an album

Click **Open album** or right-click empty table space and choose **Community set albums**. Right-clicking a reference tile and choosing **Read in album** goes directly to that card. Select a portrait for the rules, then click the larger face to inspect its artwork. Click the enlarged face again to go back.

Pactmaker links to the ten artifacts, Benefactor to the five enchantments and Wager to Unpopular. Use the arrows to read the printed effects. The linked effect view keeps the source ability on the left. Changes to the deck always apply to the named ability.

Each seated player browses independently. Passing the turn in Hotseat closes the outgoing player’s view. Spectators share Grey in TTS, so **Open album** offers the requesting spectator a private text menu.

![Pactmaker selected with Smuggler temporarily left out](../assets/abilities/community-album.png)

## Choose the deck

Only the host and promoted players can change the deck. Edits take effect immediately for everyone. The v5 save opens with **Set OFF** and 60 core abilities. Click **Set OFF** to include all nine Dekko cards. The earlier preview still starts with them enabled.

| Action | Result |
| --- | --- |
| Click **Set ON** or **Disable set** | Remove this set from the deal. Dekko alone takes the total from 69 to 60. |
| Click **Set OFF** or **Enable set** | Restore the last selection. If no cards were selected, restore the whole set. |
| Click **IN** or **OUT** on a tile or portrait | Toggle that card. Adding a single card from an inactive set enables just that card. |
| Click the named **Add** or **Remove** button | Change the selected ability while reading it. |
| Click **Include all** | Restore every card in the open set. |

**Start** and **Start Draft** both lock the deck. The books stay available, including cards that were left out. A saved setup remembers the selections. Reload v5 to return to the 60-card default. If someone has already moved or dealt from a deck, return it intact before editing the selection.

The official deal, State 2 Play buttons, and Page 2 helper remain available. Exclusions control the cards dealt. An experienced player can still use a manual helper for a copy or a table ruling.

## How another set fits

The [catalog](catalog.json) controls the [gallery build](../tools/gallery.py). It contains only Dekko today. Adding a second approved set makes album tabs appear. The gold edge follows the open album, green tabs indicate enabled sets, and each page holds up to nine cards. Switching tabs leaves the shared deck and the permanent nine reference tiles alone.

- The existing nine IDs refer to [the original addition files](../additions/). For a future album, put each hosted card definition in `sets/abilities/<id>.json` and list its ID under one set. The builder uses the same name, description, sheet, GUID and face URL fields as an existing addition. Omit the physical reference slot. Only catalog entries are included in the gallery.
- Use `enabled` on each set for the default selection. A card can list supporting piece IDs under `uses`. A core link reads the printed text in [the core catalog](../core/cards.json) and leaves existing pieces in place.
- A new physical piece has a name, description, kind, unique GUID, unique sheet number and hosted `face_url` under `pieces`. The supported families are Artifact, Enchantment, Drink and Effect. The first active ability that needs it adds one copy to Player Effects. The last removal takes it out. Existing artifacts and enchantments stay available. Wager still creates its second Unpopular marker only if needed.
- The catalog handles selection and display. New scripted interactions and State 2 behavior need their own implementation and tests. No publishing step or automatic contribution import is part of this build.

Run `python tools/expansion.py build --latest` to rebuild v5. Run `python tools/live_check.py --latest` to verify the linked table. The original `--gallery` flag is an alias for `--latest`. It respects saved exclusions and skips physical deck comparisons once dealing begins.
