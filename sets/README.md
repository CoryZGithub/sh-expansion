# Community sets

Load **Games → Saved Games → Secret Hitler Expansion v5.4.0**. Find the green strip below the ten reference cards beside the player tribute. The table starts undealt with **Set OFF**. Choose Grey to leave all seats open. Hotseat assigns its own local players.

## Choose the table previews

Click **Show sets**. Check the creators you want everyone to see, then click **Apply**. **Only** selects one creator when there are several. **Show all** and **Hide all** change all the checkboxes. **Cancel** keeps the current display.

- **All cards** shows every ability from the selected sets.
- **Active cards** shows only abilities included in the deal. If a set is off, none of its cards appear in this view.
- **Inactive cards** shows excluded abilities and abilities from disabled sets.

Under **Cards per page**, choose **5**, **10** (default), **15**, **20**, **30**, **40** or **All**. **All** fits every matching ability on one page. For example, 30 cards fill three rows of ten. Above 40, the cards shrink to fit. The top row lines up with the player cards. The green strip stays below the grid and shows arrows only when there are multiple pages.

Only the host or a promoted player can change the shared display. These controls work during play and never edit the deck. Saving the table keeps the selected sets, filter, page size and current page.

The album always includes every installed set. When the strip shows several sets or page arrows, use **Open album** and choose the creator’s tab to switch that set on or off.

## Read the album

Click **Open album** or right-click the table and choose **Community set albums**. **Dekko’s Set** opens on **Abilities** every time. Right-click a reference tile and choose **Read in album** to open that face directly.

- **Card wall** scrolls vertically when the cards take up more than two rows. Hover over the cards and use the mouse wheel or drag the scrollbar. Click a face to enlarge it. Click again or choose **Back to album** to return to your spot.
- **Field guide** lets you scroll the thumbnails on the left while the selected print stays on the right. Click a thumbnail to select it or the larger print to enlarge it.

The arrows on an enlarged card step through the filtered list. Switching layouts keeps the selected card in view. Changing the set or filter starts at the top.

**All** shows Dekko’s 14 designs. **Non-abilities** shows the two artifacts and two effects. Last Will has two copies for Mimic. Open Benefactor, Pactmaker or Wager to follow links to enchantments, artifacts or Unpopular. Open **Standard → Non-abilities** to browse the 29 supporting designs. These stay read-only.

Each seated player has a private view. Hotseat closes the outgoing player’s album on a handoff. Spectators share Grey, so **Open album** gives a spectator a private text menu.

## Choose the deck

The host or a promoted player can change the selection before **Start** or **Start Draft**. After that, the album stays open for reading.

**Standard** starts with all 60 abilities IN. **Players** starts with all 45 OUT. Change them in the album. The reference sheets stay as printed. Choosing a player card adds a copy with the normal ability back. Leave the blue Players deck in place. Setup removes it when the game starts.

Shuffling and switching between card states are fine. Before dealing, the table checks both setup piles against the album and counts the cards needed for players and board powers. If you took a card out to read it, return it to its deck and press **Start** again. Only the person who pressed the button gets the warning.

**Using a manual deck?** Before setup, the host or a promoted player can click **SH Expansion Tool → Page 2 → Deck check ON** to switch it **OFF**. Both **Start** and **Start Draft** will skip comparing the Abilities and Player Effects stacks with the album. Cards left out stay out. Keep one usable Abilities stack on its spot with enough cards for the draws plus two left over. Album edits still check the stacks they change. Click **Deck check OFF** to restore checking. A saved setup remembers your choice.

| Action | Result |
| --- | --- |
| **Set OFF** | Enable the set, restoring its last selection. The first click includes all ten abilities and both artifacts. |
| **Set ON** | Remove that creator’s set. Other selections stay intact. |
| **IN** or **OUT** in Card Wall | Toggle one ability or an enabled set’s artifact. |
| **Add to deck** or **Remove from deck** | Change the card you’re viewing. Adding one card while its set is off enables only that card. Linked effects follow their source ability. |
| **Include all** | Restore every excluded card in the current tab. On a full Players tab, **Remove all** clears the player copies. |

Select **Blackmailer → Other print** to preview the alternative privately. **Use v1** or **Use v2** applies the choice to the whole table, keeping exclusions intact. Only v2 adds the Blackmailed effect. Both versions use one ability slot. See [Blackmailer](../additions/Playing.md#blackmailer) for payment and timing.

With the default Standard and Players selections, the deck sizes are as follows.

| Selection | Abilities | Player Effects |
| --- | ---: | ---: |
| Off | 60 | 67 |
| Full set with v2 · Three rounds | 70 | 72 |
| Full set with v1 · One vote | 70 | 71 |

A saved setup remembers versions and exclusions. The [nine scripted abilities](../additions/Playing.md) retain their Play buttons and Page 2 controls. Resolve [Testament, Last Will and both new artifacts](legacy/README.md) by hand.

## How another set fits

Start with the [creator guide and copyable AI prompt](CREATING.md). It covers wording, art, a private print preview and adding an album entry.

The [catalog](catalog.json) controls the [gallery build](../tools/gallery.py). Each creator has one tab. Switching tabs leaves the shared table previews alone. Only the first creator is shown on a fresh table. Other sets share the same display when selected. The two new artifacts have their own entries under `artifacts`. Testament includes both physical Last Will IDs under `uses`.

- The existing nine IDs refer to [the original addition files](../additions/). For a future album, put each hosted card definition in `sets/abilities/<id>.json` and list its ID under one set. The builder uses the same name, description, sheet, GUID and face URL fields as an existing addition. Omit the physical reference slot. Only catalog entries are included in the gallery.
- Use `enabled` on each set for the default selection. A card can list supporting piece IDs under `uses`. A core link reads the printed text in [the core catalog](../core/cards.json) and leaves existing pieces in place.
- For multiple versions, give the default card a `label` and add a `versions` list ordered from newest alternate to oldest. Each entry has its own `id`, `label` and optional `uses`. See [Blackmailer’s earlier print](versions/blackmailer-one-vote.json). Keep the same ability name, give the alternate its own sheet and hosted print, and let the builder reuse the default card’s GUIDs. State 2 still means **Play** for every version. In Lua, query `galleryVersion` with the base ID to select the matching rule.
- An effect with its own versioned PNG can be registered as `{"effect": "blackmailed"}` under `pieces`. See [the Blackmailed definition](effects/blackmailed.json). It enters the effects deck only while a selected, included ability needs it.
- A new physical piece has a name, description, kind, unique GUID, unique sheet number and hosted `face_url` under `pieces`. The supported families are Artifact, Enchantment, Drink and Effect. The first active ability that needs it adds one copy to Player Effects. The last removal takes it out. Existing artifacts and enchantments stay available. Wager creates a separate Unpopular marker at the start of the next round after a loss.
- The catalog handles selection and display. New scripted interactions and State 2 behavior need their own implementation and tests. No publishing step or automatic contribution import is part of this build.

Run `python tools/expansion.py build` to rebuild v5.4.0. Run `python tools/live_check.py` to verify the linked table. Both commands default to the album and still accept `--latest` and `--gallery`. The live check respects saved exclusions and skips physical deck comparisons once dealing begins.
