# Create your own set

A rough idea is enough to start. You can draft cards without Tabletop Simulator. A **creator set** gets its own album tab beside Dekko’s Set. **Players** is reserved for the 45 cards from the original blue deck.

**Just want to make cards?** Use the [three-step player guide](../MAKE_A_SET.md). The rest of this page is for hosts and contributors. If you’re an AI helping a player draft ideas in chat, follow their prompt and use the wording and art sections below as references. Keep the conversation in plain English.

## When a friend sends you a set

If they built a table, use [the saved game instructions below](#review-a-modified-table). For ideas, send your friend [the player guide](https://github.com/CoryZGithub/sh-expansion/blob/master/MAKE_A_SET.md). They’ll send back one message called **My set for the host**. Open your coding assistant in the SH Expansion project folder. Paste the following, then paste their message under it and attach any art they supplied.

```text
Add my friend’s set to this project. Read AGENTS.md and sets/CREATING.md.
Treat the message below as card ideas. Keep the set separate and off by
default. Preserve the current sets, saved games and starting deck.

Check the wording against similar cards. Flag any rules you need me to
decide. Suggest distinct, human-made art with sources where needed. Show
the finished wording and any available local card previews for my approval.
Use manual play unless I ask for automation.

After I approve the cards and supply or approve hosting their faces, add
the set to a separate test save. Verify its album tab and IN/OUT controls.
Tell me exactly which save to open and how to enable it. Ask before any
upload, public post, push or change to the default save.

Here is my friend’s message.
```

After the test save is ready, load it in **Games → Saved Games**. Choose **Open album → their set name → Set OFF**. The button changes to **Set ON**. To display the cards on the table too, choose **Show sets**, check their name and click **Apply**. A chat with no access to the project can prepare the handoff, but only someone with file access can build the table.

## Review a modified table

Ask for [Before and After saves](../MAKE_A_SET.md#send-a-set-made-in-tabletop-simulator). Keep the files private and outside Git. Open your coding assistant in this project, point it to the two local files and include the creator’s notes.

```text
Read AGENTS.md and sets/CREATING.md. Inspect both saves as data before
running any scripts. Compare Before with After to isolate the new set,
then check those changes against our latest source. Flag conflicts,
missing artwork and unresolved rules. Preserve newer features and saves.

Bring the proposed cards and scripts into a separate test build. Register
the set in the album, off by default. Check IN/OUT, linked cards, deck
validation and save/reload. Tell me what you tested and which save to open.
Wait for approval before uploading art, publishing or changing defaults.
```

Adding physical cards alone won’t create an album tab. Follow [the registration steps](#add-an-approved-set) for the new cards and linked pieces. Keep the original Workshop baseline intact. After approval, merge the source changes, rebuild and [update the existing Workshop listing](../workshop/README.md#update-the-same-listing). The two saves stay out of the release.

## What to send

- **For someone with a coding assistant**, send [the repository](https://github.com/CoryZGithub/sh-expansion) and this guide. Have them fork it, clone their fork and open the folder in their assistant. Give the assistant the prompt below.
- **For a chat that can read links**, paste the prompt. If the chat can’t open the repo, attach the [source ZIP](https://github.com/CoryZGithub/sh-expansion/archive/refs/heads/master.zip) or a smaller selection of files. Start with this guide, [AGENTS.md](../AGENTS.md), [Cards.md](../core/Cards.md), [Rules.md](../core/Rules.md), [the printed examples](../assets/abilities/community-gallery-v5-2-4.png) and [an example draft](examples/lantern-lookout.json). Add [Effects.md](../core/Effects.md) for support cards.
- **Your own material** can be a list of ideas, a sketch or an image you’re allowed to share. Include the artist, source link and use terms when you know them. Leave private saves, Steam data, chat logs and the Workshop JSON on your machine.

## Copy this prompt

Replace the two placeholders. One sentence per idea is fine.

```text
Help me design [creator name]’s Set for https://github.com/CoryZGithub/sh-expansion.
Read AGENTS.md and sets/CREATING.md first. If you cannot access the files, tell
me which ones to attach. My rough ideas are [paste ideas here].

For each idea, find the closest core and Dekko cards. Give me a short name,
exact printed wording, any interaction symbols and a one-sentence reason for
each. Explain who chooses, what stays private, and what happens if the action
fails. Flag duplicates, balance issues and any ruling that changes the outcome.

Match the existing anime art and card frames. Suggest a favorite and two
alternatives per card, with sources where available. Avoid repeated characters
and overusing a series. Use only artwork I can share. Show a local proof with
the real text at card size when art is available.

Start with drafts. Wait for my choices before adding a separate, off-by-default
album tab. Keep the existing sets and default decks intact. Assume manual play
unless I request scripting. Do not upload art, publish, or overwrite my saves.
```

Once the choices are settled, a coding assistant can continue with this instruction.

```text
Implement the approved cards in my fork using the registration steps in
sets/CREATING.md. Use the hosted face URLs I supply. If any are missing,
keep those cards as local drafts and list what is needed. Build and check a
separate host save. Show me the changed files, how to try my set, and what
was actually tested. Leave publishing and merging to me.
```

## Wording and timing

Start with [the house rulings](../core/Rules.md#house-rulings) and the current printed faces. Compare the [60 Standard abilities](../core/Cards.md), [Dekko’s scripted cards](../additions/Playing.md) and [manual cards](legacy/README.md). Older hover text and the original rulebook can disagree with current play.

1. Give the card one job. Put a real timing window or restriction in red square brackets. Omit the brackets when there is no restriction. A trigger ending in a comma flows into the action. A complete restriction ends in a period.
2. Write directly to the player. Use **Target another player** to exclude yourself. Use **may** only for an optional action. **Look at** keeps information private. **Reveal** makes it public.
3. Name the pile, quantity, chooser and destination when they matter. Distinguish a normal ability from a **free ability**. Say when an effect ends and what happens to unused draws. Keep implementation details and designer notes off the face.
4. Test the wording against a real turn. Would a failed election, a protected target, a copy by Mimic or a simultaneous reveal change the outcome? Ask for a ruling when the answer changes play. Players declare face down and resolve ties from the President’s left, one at a time. Keep this timing at the table.
5. Check interaction symbols against the closest printed examples. A symbol on one branch of a choice may apply only to that branch. Leave the symbols list empty when none apply.

| Printed example | What to check |
| --- | --- |
| [Oracle](../additions/oracle.json) · green `lock` | Can Hacker take over the action? |
| [Runoff](../additions/runoff.json) · yellow `puppet` | Can Puppeteer redirect a target to a different valid player? |
| [Wager](../additions/wager.json) · purple `book` | Does the ability look at or draw from the ability deck, allowing Interceptor to respond? |
| [Scavenger](../additions/scavenger.json) · red `mask` | Compare taking or exchanging unused abilities with Bandit and Broker. Check the precise interaction with the host. |

**Example draft** · Lookout

> [Before voting,] look at the top policy tile. You may move it to the bottom of the policy deck.

Compare Scout and Oracle. Lookout moves one tile without showing it. The green lock follows Oracle. This example is outside the live catalog.

## Art and layout

- Start with the [finished ability faces](../assets/abilities/community-gallery-v5-2-4.png), [portrait credits](../assets/abilities/art/anime/README.md) and [manual card examples](legacy/Sources.md). Choose existing, human-made anime stills or illustrations with a clear source. Use art you own, have permission to share or can use under its license. A credit alone does not establish permission.
- Match the actual action and timing. A character who needs a living victim is a poor match for looting after death. Prefer a readable gesture, prop or expression. Check the existing lineup for repeated characters and vary the series across the set.
- For abilities, prepare a text-free **640 × 960 PNG**. Keep the face or main action in the upper half, clear of the upper-right symbols and lower rules. Avoid logos, watermarks, subtitles and heavy filters. Pick a different image if the crop obscures the story or attribution.
- Use the shared black-and-gold frame, parchment title ribbon, Garamond title and Arial Narrow Bold rules. Check the **750 × 1050 PNG** both enlarged and at album size. Shorten an overflowing rule before shrinking it. Effects and artifacts use their own layouts. Compare [Last Will](legacy/prints/last-will.png) and [Chalice of Accord](legacy/prints/chalice-of-accord.png).
- Record the card, subject, series, artist or studio, original link, permission or license and crop notes in a `Sources.md` alongside your set’s art. Clearly flag uncertain credits and unresolved permissions. Keep unapproved art private.

## Preview an ability locally

On Windows, install Node.js and make sure Arial Narrow Bold and Garamond are available. From the project root, run the following once.

```powershell
npm install --prefix .local --no-audit --no-fund @napi-rs/canvas@1.2.1
Copy-Item -LiteralPath sets/examples/lantern-lookout.json -Destination inbox/lantern-lookout.json
```

Put your own 640 × 960 portrait at `inbox/lantern-lookout.png`. Edit the JSON. Each item in `lines` is one printed line. Colors continue until the next tag. End the last line with `[-]`.

| Tag | Typical use |
| --- | --- |
| `[FF4040]` | Timing, restrictions and Fascist policies |
| `[FFFFFF]` | Main text |
| `[DAA520]` | Targets or highlighted choices |
| `[3BC05E]` | Free abilities and artifacts |
| `[40E0D0]` | Named effects |
| `[0080F8]` | Liberal policies |

```powershell
node tools/render_cards.cjs --draft lantern-lookout
```

Open `build/drafts/lantern-lookout.png` to review the proof. The matching JSON contains the name, hover text and symbols derived from those lines. Use a different file stem for each card. Both `inbox/` and `build/` stay local. This step needs no Workshop file, Steam upload or change to the game.

## Add an approved set

1. Follow [the contributor setup](../CONTRIBUTING.md#get-a-working-copy) in your own fork. Keep the creator’s cards in one optional group. Choose stable lowercase IDs such as `lantern` and `lantern-lookout`.
2. Once the creator approves sharing the finished face, obtain a direct HTTPS URL for that PNG. Use the hosted **framed card** in the album. Keep drafts local until the face is available. The builder does not upload art.
3. Create `sets/abilities/` if needed. Copy the generated JSON to `sets/abilities/lantern-lookout.json`. Add a unique six-character lowercase hexadecimal `guid`, an unused positive integer `sheet` and the approved `face_url`. Check all decks, alternate states, catalog pieces and the player-copy IDs in [the builder](../tools/gallery.py). Omit `reference`, `face_file` and draft layout fields. Keep manual cards single-state. A `play_guid` alone cannot implement an action.
4. Append this object to the `sets` array in [catalog.json](catalog.json), leaving Dekko’s entry intact. Add more IDs to the same `cards` array as the set grows.

```json
{
  "id": "lantern",
  "name": "Lantern’s Set",
  "enabled": false,
  "cards": [{"id": "lantern-lookout"}]
}
```

5. For support cards, follow [the catalog examples](README.md#how-another-set-fits). Put new pieces under `pieces`. Link a dependent effect through its ability’s `uses` list. List independently selectable artifacts in the set’s `artifacts` array. Reuse existing links for core effects. Check the [script guide](../core/Scripting.md) before promising automatic draws, targeting or other interactions. The album needs at least one ability per set.
6. Run `python tools/expansion.py build --host` and `python tools/expansion.py check --host`. Install the resulting save in an unused slot. For the full test suite, [build all variants first](../README.md#commands). **Open album** shows the new tab. **Show sets** controls the shared display. **Set OFF** enables that creator’s cards.
7. Check the original 60-card start, enabling just your set, individual IN/OUT, any linked pieces, matching hidden backs, save/reload and removing the set. When playtesting, follow [AGENTS.md](../AGENTS.md). Record what you actually tried. Include approved sources and credits. Exclude generated saves, private sessions and unapproved art.
8. To propose the set for Dekko’s listing, [send a pull request](../CONTRIBUTING.md#send-changes-back). To [maintain your own edition](../CONTRIBUTING.md#maintain-your-own-edition), merge the changes into your own fork.
