# Adding an ability to a local build

For a new creator’s album tab, follow [Create your own set](../sets/CREATING.md). The files in this folder also enter the fixed decks.

This is an implementation folder. The host can describe a card in chat without filling out a form.

The current [nine additions](Playing.md) share their actions in [Global](../tts/Global/global.lua). The cards carry no individual Lua. The Global script recognizes State 2 by the ability name and the `Ability` GM note. This also handles physical copies with fresh GUIDs. The Expansion Tool calls the same actions from Page 2. Each reference tile has its own GUID.

Put one JSON object in a file such as `card-name.json`. An optional matching `card-name.lua` becomes the card’s script when it is a live object.

| Field | Use |
| --- | --- |
| `name` | Unique display name without color markup. |
| `description` | Hover text with bracketed timing and any TTS formatting. Check it against the printed face. |
| `color` | Optional six-digit hex name color without the leading hash. |
| `face_file` or `face_url` | Supply one. A local file is a 750 × 1050 PNG in [assets/abilities](../assets/abilities/). The builder resolves it to a file URI. A URL can point to an accessible HTTPS image for a shared game. The builder never uploads. |
| `symbols` | Printed interaction icons. The renderer supports the green lock, yellow puppet, purple book and red mask. Use an empty list for a card without icons. |
| `reference` | Optional object with an unused six-character `guid` and zero-based `slot`. The nine slots run left to right in three rows of three next to the original grid. |
| `sheet` | New positive integer unused by existing sheets, including alternate states. |
| `guid` | New six-character lowercase hexadecimal object ID. |
| `play_guid` | Optional second unique object ID for State 2. It reuses the face, hidden back and CardID without adding another card to the deck. |

To add a shared action, register its reference in `setupAbilityPlays`’s surrounding `refs` table, handle it in `play` and connect a control on the Expansion Tool’s `abilityPage`. A second state by itself supplies the physical object only. The player chooses when to click. Keep private results brief and use a short public notice for the play. Never require host authorization for a copy or replay.

Run `python tools/expansion.py build --development` and `python tools/expansion.py check --development` to try local images. The builder appends both the CardID and matching contained card, reuses the ability back, and uses that back for private views across the whole mixed deck. The last cell of the original sheet contains Visionary. Uniform hidden backs prevent a player from guessing which cards come from new sheets. The original grid stays intact. See the [TTS custom deck guide](https://kb.tabletopsimulator.com/custom-content/custom-deck/) for hidden images.

The printed PNGs are ready to use. To reprint them on Windows, install the canvas package with `npm install --prefix .local --no-audit --no-fund @napi-rs/canvas@1.2.1`, then run `node tools/render_cards.cjs`. The [renderer](../tools/render_cards.cjs) checks each line against its JSON description. It uses Arial Narrow Bold and Garamond. The renderer uses [640 × 960 portraits](../assets/abilities/art/anime/README.md) for the nine abilities. Both Blackmailer versions share one portrait. The [earlier illustration briefs](../assets/abilities/art/Prompts.md) include the separate Blackmailed effect.

To reprint a subset, run `node tools/render_cards.cjs blackmailer blackmailer-one-vote blackmailed`. Verify the PNGs against the [Steam Cloud manifest](../assets/abilities/steam.json) before building the multiplayer version. The builder sorts additions by sheet number so adding a filename earlier in the alphabet keeps prior cards in place.

For a new version of the same ability, see [the album guide](../sets/README.md#how-another-set-fits). Keep the default print here, alternate rules in [versions](../sets/versions/) and optional effect definitions in [effects](../sets/effects/). Start every print from its original artwork. Use a new filename for a revised face to preserve the earlier copy.

Load the new build separately to test the face, hidden view, reveal, targets and any scripted resolution. The [interaction tests](../tools/test_intrigue.py) use the actual Global script with simulated player hands, ballots and decks. Real artwork and multiplayer behavior need a game test for each new design. Avoid putting a secret card’s name on a button others can see while it is face down.
