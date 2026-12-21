# Where the core cards are scripted

The [nine additions](../additions/Playing.md) share repeatable actions between the State 2 **Play** buttons and Page 2 of the Expansion Tool. The table handles reactions before anyone clicks. The card and tool handlers live in [Global](../tts/Global/global.lua) above the notetaker section. The notetaker generator copies everything after its cut marker, so keep development ability handlers above that marker.

## Shared controls for the nine additions

- Simultaneous declarations stay face down. The [house order](Rules.md#house-rulings) is resolved by the players. No button opens a response panel. Card, helper and reference actions represent the point when the table has agreed to resolve the revealed play.
- Wager records the bettor and ticket separately from pending private choices. `shxWagerBallot` binds the nomination after any Blackmailer payments. `shxWagerDraw` records the starting discard count even when nobody has bet yet. `wagerOpen` checks the live tracks and discards until resolution. `shxCheckDiscard` detects a three-tile discard before reshuffling. `shxNoPolicy` returns the physical Wager face down as free. Helpers bind only a single unambiguous public Wager. For a copy, return the actual card by hand.
- `shxPolicyPlaced` runs from the existing track detection code. An unrelated topdeck cannot pay a bet. `sampleAbilities` reserves two distinct choices for a winner. `takeFree` moves the chosen card face down, and `giveOrdinary` deals the other to the hand. Only the first is recorded as free. Wager’s Unpopular marker uses a temporary copy of the original effect. The next policy marks it for removal on the following round. Runoff excludes this player while it lasts.
- `checkDeaths` watches the final Dead status, regardless of cause. `startScavenger` asks only for a victim. `scavenge` checks the victim’s seat and death again before showing unused abilities to the caster and again at transfer. The next election clears old deaths. Empty hands never award an extra card. This leaves inheritance and death prevention ahead of Scavenger.
- `startBenefactor` lists face-up public abilities. `equip` rechecks the target, then samples the five named enchantments still in the effects deck and highlights the pair. The association follows a change of card state. A scroll physically laid on a card by Enchanter also blocks another enchantment. The card owner resolves Clever and other enchantment text at the table.

- `setupAbilityPlays` tracks all nine second states on load, spawn and state changes. `shxCardClick` uses the clicking player. On the tool, `abilityPage` and `shxToolAbility` let a helper choose the player using the ability. The shared actions publish short notices and keep results with the owner.
- Both [Blackmailer prints](../additions/Playing.md#blackmailer) send a private demand and leave the ballot to the target. `galleryVersion` resolves the shared selection independently of private previews. Fixed decks and pre-album saves use the reference description. In Hotseat the noninteractive `shxDemand` label follows the active seat and clears on handoff.
- For v2, `blackmail.begin` tracks each pair in `expansionPlays.blackmails`, places the marker and offers a private choice only to the caster. `shxAdvanceBlackmails` advances the counter. `shxRestoreBlackmails` restores the previous demand and counter for a late Runoff. Returning or removing a marker ends that pair’s prompts. The script never checks a hand or holds a ballot for v2.
- `blackmail.revealed` keeps the demand and recorded ballot for both versions in `blackmailLog`. **Reveal Blackmails** lets a host or promoted player publish one completed entry. The callback checks the requesting player and privileges again. Midgame saves are private. Tests for this logic live in [test_blackmail.py](../tools/test_blackmail.py).
- Blackmailer v1 and Conspirator use `beginPair`, `offerChoice` and `shxReply`. A player can participate in one pending choice at a time. Other pairs can continue. `currentRequest` checks both seats again before a secret choice takes effect. Each active Hotseat color receives its own step after a handoff, and **Reply** reopens an unanswered choice.
- In `startVoteCheck`, `flipVotes` reveals the physical ballots. `shxEndElection` compares each v1 demand with that player's vote. A revealed opposite vote with an available ability holds the ticket and tally in `expansionPlays.ballot` until payment. A matching vote or a nonvote incurs no payment. `unused` checks the hand and tracked face-down free abilities. `transfer` rechecks the chosen GUID and name.
- `continueBallot` handles any other payments in play order. `publishBallot` then records the result once and starts the ordinary failed-vote timer if necessary. A transferred Decider, Anarchist or Runoff can be used on that result. A revote gets no carried-over demand. The caster can right-click **Reply** to confirm a physical handoff. The host can clear a payment if a seat disconnected.
- Conspirator places scriptless, face-down copies of each player’s Yes or No ballot so the regular election stays separate. `revealPair` reveals both together. A lone No chooses whether to steal or draw three before seeing any ability names. `sampleAbilities` reserves distinct physical cards across offers. Only the kept card leaves the pile.
- Smuggler records the President, tile and anchor GUIDs. `shxCountStash` includes the tile in the policy totals without putting it in the draw or discard count. The discarded policy can be a single card. `returnPolicy` verifies a top insertion by GUID. Scripted shuffles call `shxBeforeShuffle`, while `onObjectRandomize` catches manual randomization. `maintain` also watches the owner’s status and retries a return if the deck is busy.
- Oracle uses two private `RawImage` views of the same 4 × 2 sheet as `spawnPolicyCard`. The UI starts hidden. `shxOracleChoose` rechecks the controlling seat and deck order. A handoff hides the images and a changed deck cancels the choice.
- Pactmaker picks two different available core artifacts. `savedAbilityPlays` keeps private receipts across a save. Hotseat binds them to the seat because everyone shares a Steam ID.
- `failedVote` records the failed ticket. Either vote can qualify for Runoff. `runoffTargets` applies the previous-government placards and player statuses. Right-clicking Runoff reads that list without moving pieces. `runoffResolve` handles the assisted choice. `undoFailedVote` can reverse the script’s own tracker step and counter changes. A manually corrected tracker stays put. The table checks card effects, with **Vote history** and **Chancellor** available for exceptions.

The 60 pictured abilities contain **no per-card Lua** in either art state. Much of their play is manual. The [SH Expansion Tool](../tts/SH%20Expansion%20Tool%20%C2%B7%20a44a3c/SH%20Expansion%20Tool%20%C2%B7%20a44a3c.lua) has seven named ability controls and shared controls for drawing, shuffling and dealing effects. [Global](../tts/Global/global.lua) handles setup, voting, policy flow and the table’s shared state.

## Seven named controls on Page 1

The functions below live on object `a44a3c`. Start at `mainMenu` for button creation and `refreshButtons` for menu state. Several actions require host or promoted privileges when the tool is locked. These controls assist a play. They do not establish that a play is legal.

| Ability | Entry points | What the control does | What still needs attention |
| --- | --- | --- | --- |
| Spy | `spyMenu`, `spyStart` | Reassigns the inspection controls through Global and optionally records the action. | The ability’s other choice concerns taking unused abilities. That choice is outside this control. |
| Martyr | `martyrMenu`, `martyrStart`, `martyrStart2` | Reshuffles, takes the selected policy type, announces the event, and sets the previous government fields. | The code setting the user’s death status is commented out. Resolve the policy, power and death with the table. Honor the restriction on winning. |
| Gambler | `gambleMenu`, `gambleStart`, `gambleCoroutine` | Compares the guess to the top policy, can return a previous reward, gives an ability on success, reveals the policy and reshuffles. | The stored reward is matched by name. The printed once-per-round and two-wrong-guess limits still need tracking. Only normal multiplayer reports the guess to SHStats. |
| Dervish | `dervishMenu`, `dervishStart`, `swapObjects`, `swapNotes` | Exchanges seats, updates roles and faction references, moves hidden-zone contents except ballots, and updates notes. | Verify which player holds each effect or artifact after the change. The optional one-ability exchange is a separate choice. |
| Fisherman | `fisherMenu`, `fisherStart` | Checks for at least four discards, shuffles them and deals three. | The player chooses whether to put exactly two tiles back. Keep their inspection private. |
| Spelunker | `spelunMenu`, `spelunStart` | Moves the selected first or second discard face down to the player. | Looking and playing are different choices. Account for the chancellor timing and the other policies when playing. |
| Detective | `sdMenu`, `sdStart` | Checks the target count, discards one random membership from the result, announces targets, then sends only the aggregate to the inspector. | Verify eligibility, the exclusion of self and timing. Inspected markers identify targets, never parties. |

## Sionar’s scoreboard

The [scoreboard script](../tts/Secret%20Hitler%20Scoreboard%20%C2%B7%20fb5ce2/Secret%20Hitler%20Scoreboard%20%C2%B7%20fb5ce2.lua) on `fb5ce2` uses the original [SHStats service](https://github.com/sionar/SHStats). Clean builds strip the Workshop session and set the original Expansion filters in Lua. The linked project URL identifies the script folder and has no role in retrieving stats.

The builder marks Development and Practice with `SHStats: public only` in the scoreboard’s GM notes. Solo and shared Steam IDs also use public mode. This permits only the public `users` rankings and `games` summaries. The original `get_stats` request can register players, so keep all player calls and submissions in the [offline simulations](../tools/test_scoreboard.py) during testing.

`handleToggleLeaderboardStats` redraws the current results without another request. `playerColumns` supplies the same five win rates for the seven-column leaderboard and Main Stats. The combined rate divides the sum of Fascist and Hitler wins by the sum of their game counts. `rankedGames` keeps the game threshold tied to the selected ranking.

## Effect cards

The physical effects deck `c66a7a` includes material outside the host’s [core effect set](Effects.md). Use the explicit list in [cards.json](cards.json) for gameplay. The first six rows map to the ability deck `a0f25c`. The final three map to **a subset** of the effects deck.

In the [album](../sets/README.md#choose-the-deck), Standard and Players change the physical ability stack. Player copies use the standard back and retain both original states. The blue source deck stays separate until setup removes it. The [catalog builder](../tools/gallery.py) reserves separate sheet and object IDs for those copies.

Both **Start** and **Start Draft** call `shxReadyForDeal` before changing seats or decks. The album’s `galleryValidate` compares the two stacks with the saved selections, accounting for repeated markers, alternate states and cards already dealt in a draft. It allows for board powers and leaves two cards so TTS keeps a deck object. Only the caller sees a failure. See the [setup tests](../tools/test_album_pools.py).

The host or a promoted player can turn **Deck check** off on Page 2 before setup locks. The album saves `skipDeckCheck` only when disabled. Manual deals bypass both membership checks and still require a usable Abilities stack for any requested draws. Album edits keep their own checks so they can preserve cards and ordering.

- `giveEfMenu`, `giveEfStart` and `giveEFCoroutine` supply the effect controls. The Drink and Inspected options select a numbered group using the cards’ names. The artifact and enchantment options pull matching groups. The individual effect option matches the full stored name. These actions distribute components. Timed effects and ownership require separate handling.
- The setup save reuses some contained GUIDs. Nine artifacts share `6dce28`. Resolve a definition by its deck and CardID, then use a live object reference or current container index for the actual operation. Recheck the container after a shuffle or a take. A runtime GUID can change when an object leaves a container.
- The working reference distinguishes two Inspected sets, four Drink effects with two copies each, five enchantments and ten artifacts. Mark of Shame is a joke. The host excludes it from mechanical effects. Keep Corrosive Drink’s Sloth dependency available.

## Where to connect a new card

| Concern | Starting point |
| --- | --- |
| Starting deal | Global `setupCoroutine` reads `options.expansionAmount`. The installed save uses 3. The optional [drafter](../tts/Ability%20Drafter%20%C2%B7%20f6877f/Ability%20Drafter%20%C2%B7%20f6877f.lua) can set it to zero during a separate draft. |
| Deck access | Ability zone `eea120`, effects zone `374a16`, policy draw zone `6463d3`, discard zone `b9bd6e`. Check for a single remaining card and an empty zone. |
| Voting and tracker | Global `startVoteCheck`, `flipVotes`, `getFinalVoteString`, `incTracker`, `resetTracker`, `topdeckCard`. Wait until any response that can reverse the result is settled. |
| Policies and rounds | Global `drawCards`, `getPolicyCardStatus`, `nextPres`, `movePlacards` and `expansionCounters`. A placard movement alone does not prove that a full round elapsed. |
| Target selection | Expansion Tool `createPlayerButtons`, `createTargetButtons`, `createSingleTargetButtons`. Preserve special handling for Tan and Maroon when applicable. |
| Timing | [Rules](Rules.md) R3–R5, T1–T5, E1–E5 and the printed card. Allow time to respond before irreversible changes. Keep private information private if Hacker, Interceptor, Puppeteer, Saboteur or Jester changes the resolution. |
| Persistence | Global and the Expansion Tool have separate `onSave` and `onLoad` functions. Preserve existing fields. Store pending decisions, source, target, use limits and due rounds where the effect can survive the card returning to a deck. |
| Reference sheets | The pictured grids are image tiles `5de8a9` and `29f926`. Adding a playable card does not redraw either tile. |

For a manual card, the essential data is its face, timing, name, description and deck entry. A scripted card can use its own Lua for a visible button, a shared tool action, or a Global hook for a later event. A card in a deck does not run its own script as a live table object. For event-driven effects, prefer state that survives the card being put away.

## Election checks

On v5.2.2 and later, type `roundcheck` in normal game chat as host or a promoted player. The command returns one private report. It never flips a ballot, moves a piece, starts a timer or sends data outside the game. Capture the reply before correcting the board. Earlier saves lack this command.

- **Voting** needs Scripted voting and one released, face-down ballot per eligible player, outside the hand and more than eight units from its center. Dead and Silenced seats sit out. Vote Only seats can vote but cannot be President. During an incomplete vote one pending check rechecks the remaining seats. It stops when votes resolve or everyone withdraws.
- **Failed votes** have a five-second delay. A pending Blackmailer payment, a Runoff or a manual pass can change the result. Moving either placard or the tracker during the delay cancels the normal advance. Auto notate controls the tracker. After the third failure, use **Topdeck**. The top policy resets the tracker without a second advance.
- **Enactment** uses the government recorded by **Draw 3**. Place the policy face up in the next open space, clear of the **Not Used** marker. Allow both discards to merge. All policy tiles must be accounted for. An inspection can delay the handoff. A special election lets the current President choose the next one.
- [Ten-seat tests](../tools/test_elections.py) cover the ordinary handoff, missed callbacks, changed voter status, manual corrections, late discards, covered markers and private status reports.

## Before a playtest

**One notetaker per table.** Setup gives the board to the seated host, or to the first promoted seat if the host is spectating. In ten-seat Hotseat it goes to White. If no admin is seated, the shared board stays at White under admin control. A host or promoted player can type `notetaker Blue` in chat to move it to Blue without losing the history. Use the board menu for private notes.

The [v4 tests](../tools/test_wager.py) simulate both Wager draws, refund timing, a second Unpopular, concealed declarations, death windows and enchantments. The practice-only **Nominate** selects the next two living seats for Wager. **Pass vote** works for both an ordinary ballot and Runoff. **Red dies** toggles a test seat’s status without affecting a normal game.

The [ten-seat Hotseat procedure](../additions/Playing.md#playtest-scope) stages the nine playable cards and uses the table’s own ballots. Only the practice build attaches the [practice helper](../tts/Runoff%20%E2%80%A2%20Reference%20%C2%B7%20a0ae63/Runoff%20%E2%80%A2%20Reference%20%C2%B7%20a0ae63.lua) to the Runoff reference. It waits for ten local seats and the table’s setup state. **Deal 3** gives the active color the presidency and invokes the real draw. **Finish hand** sends remaining policies to the bottom without a shuffle. Reload the saved practice table to start over. Keep the generated note board free of recursive script installation. Refresh its existing controls in place when changing layouts. TTS stops Global at startup if the generated board can install more scripts.

Check concealment from another seat, timing, copies, dismissed choices, missing targets, the last card in a deck, save and reload during a persistent effect, and round transitions. Exercise only relevant cases for the new mechanic. Test privacy with separate clients when they are available.
