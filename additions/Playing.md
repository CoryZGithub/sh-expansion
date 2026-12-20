# Playing the nine added abilities

For solo or multiplayer, load **Games → Saved Games → Secret Hitler Expansion v5.2.4**. The table starts with 60 abilities. Before starting the game or draft, the host or a promoted player can click **Set OFF** beside Dekko’s cards to add all nine. Each card uses its Steam Cloud face in the album, on the reference tile and in both playable states.

![The nine Dekko abilities in v5.2.4](../assets/abilities/community-gallery-v5-2-4.png)

## Playtest scope

For a separate test, build and install **SH Expansion - Hotseat Practice v5.2.4** using the [local build instructions](../README.md#commands). Use ten-player Hotseat. Load the table before assigning the seats, then use White, Brown, Red, Orange, Yellow, Green, Teal, Blue, Purple and Pink in that order. All nine added cards start in State 2 on the table. Each seat keeps two of the three abilities dealt and returns one to the ability deck before voting. Reload this save between tests for a clean deal.

![Practice controls from v4, before the card revisions](../assets/abilities/practice-cards-v4.png)

- **Wager** — As White, click **Nominate** to make Brown President and Red Chancellor. Click **Play** on Wager and choose a side. **Fail vote** returns Wager face down as a free ability after the usual ballot return. Check **My draws**. Reveal it again to replay it.
- **Wager with a policy** — Start the same way, then click **Pass vote**. Switch to Brown, use **Draw 3** and play out the government. Switch back to White after the policy goes on a track. On a win, choose which of the two abilities goes face down as free. The other goes into White’s hand. On a loss, Unpopular appears at the start of the next round and stays through the next policy.
- **Scavenger** — From White, click **Red dies**, then **Play** on Scavenger. Pick Red, then choose one of Red’s remaining abilities. Click **Red dies** again to restore Red’s status. A reset restores the cards too.
- **Benefactor** — After another player reveals a card such as Oracle, click **Play** on Benefactor and pick that card. Look for the two highlighted cards. Try again and check that Oracle is no longer offered.

- **Blackmailer** — As White, click **Play**, select Red and choose **Downvote**. Use **End Turn** to read Red’s private demand. Try **Fail vote**. If Red upvotes, pass an ability to White by hand. The marker advances to **2 / 3** and White can make the next demand at their seat. Try Runoff to restore the first round. The fixed practice deck uses v2. To test v1, select it before starting a normal game in the album save.
- **Conspirator** — Pick the next seat, vote **Yes** or **No**, then pass to that seat for the second vote. Try one of each. The No voter can steal an ability or draw three and keep one free. Use **Reply** to reopen a choice.
- **Smuggler** — Click **Deal 3** to put the presidency at your seat and draw three real policies. Press **Play** on Smuggler and choose the tile to stash. **Finish hand** puts the other two under the deck and opens the next voting window. Click **Release** on the card. To see the new top tile, click **Play** on Oracle and choose **Keep order**. For a different outcome, repeat and use **Reset stash** on Page 2.
- **Oracle** — Click **Play** to see the first and fourth tiles privately. Choose **Keep order** or **Swap 1st and 4th**. Click **Play** again to check the order. Try it after **Deal 3** as well.
- **Pactmaker** — As White, choose Red. Read White’s draw, then switch to Red with **End Turn** and click **My draws** to see the other one. Each player owns the artifact they drew on the other person.
- **Runoff** — Click **Fail vote** and wait for the tally. Right-click **Play** to see eligible Chancellors. Left-click to choose one and vote again. **Pass vote** keeps the tracker in place. A second **Fail vote** advances it once.
- **Tool** — Zoom to the Expansion Tool. Right-click the tool and select **Practice cards** to return.

The practice controls appear only in the Hotseat save. Both vote buttons need both ballots in every hand. **Pass vote** uses six Ja votes with ten voters and five with nine. **Fail vote** allows five seconds after the tally for the ballots to return. **Deal 3** and **Finish hand** stage a presidential draw and put the remaining policies back for Smuggler practice. Use **Nominate** and **Pass vote** for Wager.

## Playing or copying an ability

Announce a play **face down** and pause for other declarations. For simultaneous requests, start at the President’s left and go around to the right. Reveal one card at a time. Anyone still waiting can withdraw without flipping. See [house rulings](../core/Rules.md#house-rulings).

After revealing, allow responses. Once the group agrees on what happens, hover over the card and use **Change State** (Page Up or Page Down on this setup). State 1 is the plain face. State 2 adds **Play** at the bottom. The button hides while the card is held, face down, in a hand or in a private zone.

Click **Play** as the person using the effect. A short public notice identifies the play. Only the people who need a choice or a private result receive it. The table decides timing, counters, copies, ability limits and physical effects. There is no reaction timer or approval panel.

For **Mimic**, click the copied ability’s **Play** again as the copying player. If the card is already put away, use **Page 2**. Each new play uses the current cards and deck order. Complete or clear an outstanding choice first. Smuggler holds one policy at a time. Release it or shuffle it back before using that help again.

## Helping from Page 2

![Page 2 on the live Expansion Tool](../assets/abilities/tool-page-2-v5-2.png)

Click **Page 2** on the SH Expansion Tool. Pick an ability, choose the player using it, then choose a target if needed. The selected player gets the credit. The people involved make their own secret choices. The existing tool access setting applies to assisted plays. **Page 1** returns to the original controls. The host can also right-click a fixed reference tile beside Harbinger and use **Play as...**.

**Reply** reopens your current choice or shows a private Blackmailer demand again. Right-click it as the caster to cancel a one-vote Blackmailer before the vote or Conspirator before both choices are in. After Conspirator reveals both choices, right-clicking clears only your own unclaimed reward. **My draws** shows your private draw history. Both controls remain available when the tool is restricted to promoted players. In Hotseat, pass to the relevant seat before using them.

### [Wager](../assets/abilities/wager-v5-2-4.png)

A player outside the government bets **Liberal** or **Fascist**. You can bet before or after the vote, even after the draw, until the outcome is known. Leave Wager face up while the bet is open. Interceptor can respond because Wager draws from the ability deck. Once the table settles any response, use **Play** or Page 2 for the bettor.

| Outcome | Resolution |
| --- | --- |
| Correct prediction | Only the bettor sees the two random draws and the prompt “You won your wager. Pick a free card.” The card they select goes face down in front of them as free. The other goes into their hand as an ordinary ability. |
| Wrong prediction | At the start of the next round, the bettor gains a separate Unpopular marker. They cannot be in government until the round after the **next** policy reaches a track. Denouncer’s original stays available or in place. |
| No policy from this government | The bettor takes Wager back as a free ability. This includes a failed election, Cursed Crown, Swindler and Naysayer. A topdeck after a failed election never pays a bet. A Runoff is a new ticket. |

Resolve Decider or Anarchist at the table. Use **Vote Passed** for a failed vote converted to a pass. The script returns Wager after a final failed vote or when Runoff begins. Discarding all three policies from a normal draw also returns it. For a cancellation the script cannot see, right-click **Play** on Wager or click **No policy** on Page 2. This settles the outstanding bets without moving any placard, policy or tracker. For Mimic or an ambiguous physical copy, put the correct card face down by hand.

### [Scavenger](../assets/abilities/scavenger-v5-2-3.png)

Resolve death prevention, substitutions and any prior inheritance first. If the player actually dies, mark them **Dead** on the table. Scavenger works after any cause of death. If The Confirmed dies instead, select The Confirmed. Hero, Last Horcrux or Protected preventing a death leaves no target. The table decides who is still in the immediate response window.

Only Scavenger’s player sees the unused abilities. They take one face down as a free ability. The helper can identify the dead player without seeing their hand. If no unused abilities remain, nothing is drawn. A future Last Will would transfer those abilities before Scavenger checks. Gravekeeper only copies an ability.

### [Benefactor](../assets/abilities/benefactor-v5-2-4.png)

Right after **another player** reveals an ability, select that unenchanted card while it is face up. You cannot enchant your own ability. The script checks the original player even when a helper runs Page 2. If a card was laid out manually and its owner is unknown, the table decides who played it. Benefactor draws from the remaining five kinds of enchantments, places the drawn scroll by the ability and highlights the pair. If the pool is empty the play gives nothing. Put manually equipped scrolls on the ability so the helper can detect them. Resolve the scroll’s wording at the table.

![Benefactor placed Vigorous beside Detective during a local test](../assets/abilities/benefactor-example-v4.png)

Indomitable protects immediately. If it lands first, a player waiting to use Saboteur can withdraw face down. If Saboteur resolves first, the Benefactor player can withdraw instead. The enchanted ability’s owner makes Clever’s numeric choice.

### Blackmailer

Use the [version button in the album](../sets/README.md#choose-a-version) before **Start** or **Start Draft**. Both versions let the target vote normally. The table sees who played Blackmailer on whom. Only the target receives the demand. In Hotseat it appears under **End Turn** on that seat’s turn and clears on handoff. The table settles Lobbyist and other exceptions.

#### [v2 · Three rounds](../assets/abilities/blackmailer-v5-2-3.png)

1. Click **Play**, select another active player’s color, then privately demand **Upvote** or **Downvote**. If a helper chooses the target, the Blackmailer still chooses the demand. The [Blackmailed marker](../assets/abilities/blackmailed-lace-v5-2-1.png) lands beside the target.
2. If the target votes against the demand, they give the Blackmailer an ability from their hand if possible. Do this by hand. The ability stays ordinary, the effect continues, and voting never pauses for payment.
3. The first demand applies immediately. The counter reads **1 / 3** in the round of play. The Blackmailer chooses again in each of the next two rounds. Runoff uses the same demand in the same round. A failed election and its topdeck count once. After the third round the marker goes away.

![The Blackmailed rules and lace artwork in the album](../assets/abilities/blackmailed-album-v5-2-1.png)

**Missed a demand?** Click **Reply** on Page 2. The Blackmailer can also click the marker’s counter to finish a choice or resend the current demand. The target can click it to reread the demand privately. Repeating a play on the same pair keeps the original counter. A copy on a different pair has its own counter.

**Effect removed early?** The Blackmailer, host or a promoted player can right-click the marker’s counter. Right-clicking **Play** on Blackmailer or **Blackmailer** on Page 2 also lets them select which effect to end. Putting the marker back in the effects deck stops its prompts too.

#### [v1 · One vote](../assets/abilities/blackmailer-one-vote-v5-2-3.png)

Before voting, target another player who can vote and privately demand **Upvote** or **Downvote**. If they vote the other way, the script prompts them **immediately after the ballots are revealed**, before Anarchist, Decider or Runoff. They select an unused ability from their hand or tracked free cards. It goes face down in front of the Blackmailer as a **free ability**. A matching vote, no vote or no available ability leaves the ballot free to continue. The demand ends at reveal, including when Runoff follows.

Use **Reply** to reopen a dismissed picker and **My draws** to review what you received. For a physical handoff while payment is pending, give the card face down and have the Blackmailer right-click **Reply** to continue. If scripted voting is off, resolve the handoff at the table.

#### Checking a disputed vote

On the **SH Expansion Tool → Page 2 → Reveal Blackmails**, the host or a promoted player picks one completed ballot. The table sees the players, the demand and the recorded vote for that entry. The list omits pending demands. A fully manual ballot may show **Not recorded**. The log cannot verify a physical card transfer. Keep midgame saves private because they include demand history.

### [Conspirator](../assets/abilities/conspirator-v5-2-4.png)

Each player privately picks **Yes** or **No**. The script places a separate vote card face down for each player and reveals both together. Your regular election ballots stay in hand.

| Result | What happens |
| --- | --- |
| Both Yes | Each player privately chooses one of two random abilities to keep free. The offers use four different cards. The two unchosen cards stay in the deck. |
| One No | The No voter chooses **Steal an ability** or **Draw three** before seeing any cards. Steal one unused ability from the Yes voter, or draw three and choose one. The kept card is free. If there is nothing to steal, draw three. |
| Both No | Neither player gets a reward. |

If a card moves during your selection or there are too few cards for the offer, fix the pile and use **Reply**.

### [Smuggler](../assets/abilities/smuggler-v5-2-4.png)

As President, use **Play** after drawing three policies. Choose your discard privately. The real tile stays face down on Smuggler. Pass the remaining two to the Chancellor as usual. Before a later vote, use **Release** to put the tile on top of the policy deck. Both public notices omit its color.

![A stashed policy leaves the Smuggler title and Release button visible](../assets/abilities/smuggler-release-v3.png)

The helper’s **Smuggler** control can use a revealed card in either state. It uses the Smuggler reference tile if the original is put away. **Release to top** lets the helper carry out the owner’s decision. **Reset stash** shuffles the tile back. Setting the owner’s status to dead or reshuffling the policy deck also returns it. If death was handled entirely by hand, use **Reset stash**.

### [Oracle](../assets/abilities/oracle-v5-2-4.png)

With at least four policies left in the deck, click **Play** to see the first and fourth tiles side by side. Choose **Keep order** or **Swap 1st and 4th**. If the deck changes, the preview closes without a swap.

The Oracle player sees the tiles and decides, even when a helper starts the play. In Hotseat the preview waits for that player’s turn and hides on handoff. **Reply** reopens it. Extra spectator seats get the policy names in a private picker.

![Oracle preview with two example policies](../assets/abilities/oracle-preview-v5-2-4.png)

### [Pactmaker](../assets/abilities/pactmaker-v5-2-4.png)

Pick another player. The script draws two different available core artifacts and places each face down in front of the other person. Each owner receives just the name and location of their draw. The helper sees neither result unless they are one of the two players.

Use **My draws** on Page 2 or right-click the Pactmaker reference to check your original draws. Resolve later ownership changes such as Knight and reveal artifacts by hand.

### [Runoff](../assets/abilities/runoff-v5-2-4.png)

After a failed election, choose a different eligible Chancellor, regardless of how they voted. Keep the same President and vote again. Resolve any Puppeteer redirect before choosing the final target. The second vote cannot trigger another Runoff.

- **Quick lookup** — Right-click **Play** on Runoff or **Runoff** on Page 2. You get a private shortlist. This action leaves every piece alone. It checks the failed ticket, player status and previous-government placards. Check physical restrictions such as Unpopular with the table.
- **Assisted play** — Left-click and select the final target. The script can return the President and undo the failed ballot’s automatic tracker step, even if the pieces have already started moving. It leaves a corrected tracker alone. The ordinary ballot return still runs when nobody plays Runoff.
- **Manual play** — Use **Vote history** or type **h** in game chat to see the recorded ballots. Move the President and election tracker back if needed. **Chancellor** moves just that placard to the selected seat. Vote again as usual. If voting was entirely manual, use the physical ballots.

The lookup follows the current failed election. A later result replaces it. The group can always settle exceptions by hand.
