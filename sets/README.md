# Community sets

Open **Games → Saved Games → Secret Hitler Expansion v5.2.3**. Find the green panel beside the player tribute, directly above Yellow’s note board. The tribute, all 60 standard abilities and all three original effect rows stay on display.

The save starts undealt with **Set OFF** and no assigned players. To start with every seat free, open a normal session and choose Grey (spectator). Hotseat creates its own local players independently of the save.

![The nine Dekko prints in v5.2.3](../assets/abilities/community-gallery-v5-2-3.png)

The [table layout](../assets/abilities/community-gallery-v5-2.png) and control screenshots show the earlier v5.2 artwork. The controls work the same way in v5.2.3.

## Read an album

Click **Open album** or right-click empty table space and choose **Community set albums**. Right-clicking a reference tile and choosing **Read in album** goes directly to that card. Select a portrait for the rules, then click the larger face to inspect its artwork. Click the enlarged face again to go back.

Benefactor links to the five enchantments. Use the arrows to read each one. Wager links to Unpopular. Pactmaker shows its own rules, and the ten artifacts remain on the table for play. Changes to the deck always apply to the named ability.

Each seated player browses independently. Passing the turn in Hotseat closes the outgoing player’s view. Spectators share Grey in TTS, so **Open album** offers the requesting spectator a private text menu.

![Blackmailer v2 selected with its link to the Blackmailed effect](../assets/abilities/community-album-v5-2.png)

## Choose a version

1. Select **Blackmailer**. The number underneath the small portrait shows which version the table selected. The top-right button on the reading page shows the version you’re looking at.
2. Click **v2 · Three rounds** to preview **v1 · One vote** privately. Click again to cycle back. You can read both versions even during a game. On v2, click **Blackmailed** to read the effect.
3. Before the game or draft starts, the host or a promoted player can click **Use v1 · One vote** to change the table’s choice. To switch back, preview v2 and click **Use v2 · Three rounds**. This keeps the set’s current on/off setting and any individual exclusions.

![Previewing v1 while v2 remains selected](../assets/abilities/blackmailer-versions-v5-2.png)

Blackmailer currently has two versions. The other eight abilities show **Version 1**. The selected print updates the reference tile, the card in both states and its scripted action. The deck contains at most one Blackmailer. With all nine abilities enabled, v2 has 69 abilities and 68 cards in Player Effects. V1 has 69 and 67. The [play guide](../additions/Playing.md#blackmailer) compares how demands and payment work.

## Choose the deck

Only the host and promoted players can change the deck. Edits take effect immediately for everyone. The v5.2.3 save opens with **Set OFF** and 60 core abilities. Click **Set OFF** to include all nine Dekko cards. The earlier preview still starts with them enabled.

| Action | Result |
| --- | --- |
| Click **Set ON** or **Disable set** | Remove this set from the deal. Dekko alone takes the total from 69 to 60. |
| Click **Set OFF** or **Enable set** | Restore the last selection. If no cards were selected, restore the whole set. |
| Click **IN** or **OUT** on a tile or portrait | Toggle that card. Adding a single card from an inactive set enables just that card. |
| Click the named **Add** or **Remove** button | Change the selected ability while reading it. |
| Click **Include all** | Restore every card in the open set. |

**Start** and **Start Draft** both lock the deck. The books stay available, including cards that were left out. A saved setup remembers the selected versions and exclusions. Reload the original v5.2.3 save to return to the 60-card default. If someone has already moved or dealt from a deck, return it intact before editing the selection.

The official deal, State 2 Play buttons, and Page 2 helper remain available. Exclusions control the cards dealt. An experienced player can still use a manual helper for a copy or a table ruling.

## How another set fits

The [catalog](catalog.json) controls the [gallery build](../tools/gallery.py). It contains only Dekko today. Adding a second approved set makes album tabs appear. The gold edge follows the open album, green tabs indicate enabled sets, and each page holds up to nine cards. Switching tabs leaves the shared deck and the permanent nine reference tiles alone.

- The existing nine IDs refer to [the original addition files](../additions/). For a future album, put each hosted card definition in `sets/abilities/<id>.json` and list its ID under one set. The builder uses the same name, description, sheet, GUID and face URL fields as an existing addition. Omit the physical reference slot. Only catalog entries are included in the gallery.
- Use `enabled` on each set for the default selection. A card can list supporting piece IDs under `uses`. A core link reads the printed text in [the core catalog](../core/cards.json) and leaves existing pieces in place.
- For multiple versions, give the default card a `label` and add a `versions` list ordered from newest alternate to oldest. Each entry has its own `id`, `label` and optional `uses`. See [Blackmailer’s earlier print](versions/blackmailer-one-vote.json). Keep the same ability name, give the alternate its own sheet and hosted print, and let the builder reuse the default card’s GUIDs. State 2 still means **Play** for every version. In Lua, query `galleryVersion` with the base ID to select the matching rule.
- An effect with its own versioned PNG can be registered as `{"effect": "blackmailed"}` under `pieces`. See [the Blackmailed definition](effects/blackmailed.json). It enters the effects deck only while a selected, included ability needs it.
- A new physical piece has a name, description, kind, unique GUID, unique sheet number and hosted `face_url` under `pieces`. The supported families are Artifact, Enchantment, Drink and Effect. The first active ability that needs it adds one copy to Player Effects. The last removal takes it out. Existing artifacts and enchantments stay available. Wager creates a separate Unpopular marker at the start of the next round after a loss.
- The catalog handles selection and display. New scripted interactions and State 2 behavior need their own implementation and tests. No publishing step or automatic contribution import is part of this build.

Run `python tools/expansion.py build --latest` to rebuild v5.2.3. Run `python tools/live_check.py --latest` to verify the linked table. The original `--gallery` flag is an alias for `--latest`. It respects saved exclusions and skips physical deck comparisons once dealing begins.
