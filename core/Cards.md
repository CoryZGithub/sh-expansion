# Core cards

These nine rows follow the current table from left to right. The host’s rulings and printed card faces take priority over hover text and older documents. The six ability rows hold 60 cards. The three rows below them show **29 gameplay positions and one joke marker**, including two colors of Inspected markers. See [how each effect works](Effects.md) for its source, timing and controller.

**Confirmed face text**

- **Hacker** can respond to an ability affecting the election tracker.
- **Enforcer** blocks both abilities and artifacts until the next round begins, including for players with Aegis.
- **Amulet of Warding** grants Aegis. It has no printed three-round expiration.

Brackets mark timing restrictions. The symbols column records the marks on the card, including the green lock for Hacker and yellow puppet for Puppeteer. A mark on a card with choices does not establish that every choice has the same interaction.

The [card data](cards.json) retains the Tabletop Simulator names, card IDs, alternate IDs, and hover text where it differs. See the [script guide](Scripting.md) for button behavior and the [in-game rules](Rules.md) for the shared timing rules.

## Row 1 · Mimic to Harbinger

| Card | Printed symbols | Card text |
| --- | --- | --- |
| **Mimic** | — | [When revealed, this ability instantly becomes a copy of another player's ability.] |
| **Saboteur** | — | [Right after a player reveals an ability,] negate it. |
| **Puppeteer** | puppet | [Right after a player is targeted with an ability,] target a player. They become the new target. The new target must be a valid target. |
| **Hacker** | lock | [Right after a player reveals an ability that affects policy tiles, artifacts, placards, presidential power tiles or the election tracker,] you reveal and play the ability instead. |
| **Interceptor** | book | [Right after a player reveals an ability that looks at or draws abilities from the ability deck,] you either reveal and play it instead or negate it. |
| **The Confirmed** | — | Cannot be copied or affected.<br>As a fascist, reveal your party membership. Look at the ability deck and take two abilities. You can choose to play an ability before anyone else can.<br>**OR**<br>[Right before a player dies,] reveal their party membership. You can choose to die instead. |
| **Spy** | puppet, mask | [Right after a player gains the inspect power,] gain the inspect power.<br>**OR**<br>As a fascist, target a number of other players up to the number of fascists in the game. Take an unused ability from each of them of their choice. |
| **Martyr** | lock | [Reveal this ability before voting.] Reshuffle the policy deck. Choose and play a policy tile from the deck and use the presidential power. Reshuffle. You die. If you are Hitler, the game does not end. Cannot be used to win the game. |
| **Broker** | puppet, mask | Target two other players. They take all of each other's unused abilities. |
| **Harbinger** | lock, puppet | [When both policy tracks are empty or both tracks are full,] draw four random artifacts. If both tracks are full, draw an additional artifact. Choose two and place them concealed on two target players. You can choose to reveal the artifacts when the conditions are met. |

## Row 2 · Underdog to Soulmate

| Card | Printed symbols | Card text |
| --- | --- | --- |
| **Underdog** | — | Cannot be affected. [When your party has three fewer policies played than the other party,] reveal your party membership and reshuffle the deck. Play a policy matching your party from the deck and use the presidential power. Reshuffle the deck. The election tracker does not move. Look at the ability deck and take one as a free ability. |
| **Swindler** | book | [Right after you are elected as president,] the government is cancelled and the election tracker does not move. You lose your presidency. Draw two random abilities from the ability deck. You gain the Mighty effect. |
| **Desperado** | book | [When the Liberal or Fascist policy track is full,] flip a coin and guess the result. If wrong, you die. If right, draw six random abilities from the ability deck and keep two as free abilities. |
| **Gravekeeper** | — | Investigate each dead player's party membership card.<br>**OR**<br>[When revealed, this ability instantly becomes a copy of a dead player's ability that is not your own.] |
| **Librarian** | book, puppet | [After Hitler Territory,] draw four random abilities from the ability deck. Keep two abilities and give them to two other target players as free abilities. |
| **Esper** | book | Draw a number of abilities from the ability deck equal to the number of policies played. Keep, reveal and play one as a free ability unless you cannot play any of them. |
| **Bandit** | puppet, mask | Target another player. Look at their unused abilities and take one.<br>**OR**<br>[Right after a topdeck or right after a player plays Bandit for a presidential power,] gain the unused presidential power. |
| **Collector** | lock, puppet | Draw three random artifacts. Choose one and place it concealed on a target player. You can choose to reveal the artifact when the conditions are met. |
| **Pariah** | lock, book | [Reveal this ability before voting.] [When the Liberal or Fascist policy track is full and you have not been elected as a president or chancellor,] start a special election and take the president placard. Draw three random abilities from the ability deck and keep one as a free ability. |
| **Soulmate** | puppet | [Right after you die,] target another player. They also die.<br>**OR**<br>Target another player. They gain the Banished effect. You die. If you are Hitler, the game does not end. |

## Row 3 · Enchanter to Peacemaker

| Card | Printed symbols | Card text |
| --- | --- | --- |
| **Enchanter** | puppet | Draw two random enchantments. Keep one and give it to another target player. Enchantments can be equipped on an ability when they are revealed. Abilities cannot have more than one enchantment. |
| **Guardian Angel** | puppet | Target another player. They gain the Aegis effect. |
| **Pacifist** | lock, puppet | For the next policy that is placed on a policy track, the presidential power tile does not activate.<br>**OR**<br>Target another player. That player gains the Protected effect. |
| **Silencer** | puppet | Target another player. They gain the Silenced effect. |
| **Lobbyist** | — | [Reveal this ability before voting.] Your next vote cannot be affected and counts for three votes. This ability cannot be copied while it is active. |
| **Big Brother** | puppet, mask | Target another player. Look at their abilities. They gain the Tracked effect. |
| **Decider** | lock | [Right after an election fails with tied votes,] the election passes instead.<br>**OR**<br>[When the election tracker is at topdeck,] look at the top two tiles of the policy deck and discard one. |
| **Scion** | puppet, mask, book | Target another player. Name an ability, then look at their unused abilities. If they have that ability, take it as a free ability.<br>**OR**<br>Name an ability. Shuffle then reveal one third of the abilities (rounded up) in the ability deck. If the ability is there, take it as a free ability. |
| **Knight** | puppet, lock | Target another player who has an artifact or effect. They give you an artifact or effect. Look at it. If an artifact is chosen, you become the owner of the artifact. |
| **Peacemaker** | lock | [Reveal this ability before voting.] [After Hitler Territory,] destroy all artifacts and effects in play (including Aegis, excluding Banished). |

## Row 4 · Surgeon to Avenger

| Card | Printed symbols | Card text |
| --- | --- | --- |
| **Surgeon** | lock | [After a reshuffle, when there are seven or more tiles in the policy deck,] look at the top six tiles of the policy deck. Discard two tiles then shuffle the deck. |
| **Jester** | lock, mask | Reshuffle the policy deck.<br>**OR**<br>[Right before a player takes or looks at your abilities,] negate the active ability. Look at their abilities and take one as a free ability. |
| **Usurper** | lock | [Reveal this ability before voting.] Start a special election and take the president placard.<br>**OR**<br>During this round, ignore all placard restrictions. Take the chancellor placard. It cannot be moved. |
| **Mentor** | puppet, book | Target a player. They discard their unused abilities and draws the same number of abilities from the ability deck. If you target yourself, you can play another ability as a free ability. |
| **Poisoner** | puppet | [After Hitler Territory,] target four other players. Place four Drink effects concealed on them. At the start of each corresponding round after this round, reveal the effects. |
| **Specter** | puppet | [When you are dead,] choose an artifact from the deck and place it concealed in front of a target player. You can say three words. You can choose to reveal the artifact when the conditions are met. You cannot play any other abilities or be in government by using that artifact. |
| **Spiritualist** | puppet | Target a dead player. They gain the Ethereal effect. |
| **Messiah** | — | [Reveal this ability before voting.] During this round, dead players can talk, vote, use abilities, use artifacts, and be in government.<br>**OR**<br>[When you are dead,] during this round, you can talk, vote, use abilities, use artifacts, and be in government. You can play another ability as a free ability. |
| **Denouncer** | puppet | [Reveal this ability before voting.] Target another player. They gain the Unpopular effect. |
| **Avenger** | puppet, mask | [Right after your presidency is downvoted,] target a player who downvoted you. Look at their unused abilities and take one. That ability is free to play. |

## Row 5 · Gambler to Trader

| Card | Printed symbols | Card text |
| --- | --- | --- |
| **Gambler** | lock, book | Guess the top tile of the policy deck. Reveal the policy then shuffle the deck. If right, gain a random ability from the ability deck as a free ability. You can put it back into the ability deck and replay Gambler. You can only play Gambler once per round. You can replay Gambler until you guessed wrong twice. |
| **Senator** | lock | Move the election tracker left or right by one step.<br>**OR**<br>Move the previously elected president and chancellor placards. |
| **Dervish** | puppet | [Reveal this ability before voting.] [Before Hitler Territory,] target two players. They swap seats, keeping their roles and abilities. They may swap one unused ability with each other. |
| **Hero** | — | [Right before you die,] you do not die until the round after the next policy is placed on a track. You can play another ability as a free ability. |
| **Diplomat** | book | [Reveal this ability before voting.] Each time you are elected as chancellor, right before policies are drawn, gain a random ability from the ability deck. You can play one ability gained with Diplomat as a free ability. |
| **Enforcer** | — | All players (including players with Aegis) cannot use abilities or artifacts until the start of the next round. |
| **Dictator** | lock | [Reveal this ability before voting.] On the next government that passes with four or more policies in the deck, instead of the president drawing tiles, you draw four policy tiles, discard one and give the rest to the president. This ability cannot be copied while it is active. |
| **Anarchist** | — | [Right after an election fails with zero upvotes,] the election passes instead.<br>**OR**<br>[Right after an election passes with zero downvotes,] the election fails instead. |
| **Reporter** | lock, book, puppet | Look at the policy deck then shuffle it. Draw three random abilities from the ability deck. Choose one ability and give it to another target player as a free ability. |
| **Trader** | — | During this round, all players (including dead players) can give their unused abilities to other players, but cannot give abilities given to them with Trader. You can play one ability that is given to you as a free ability. |

## Row 6 · Lunatic to Visionary

| Card | Printed symbols | Card text |
| --- | --- | --- |
| **Lunatic** | — | [Before Hitler Territory,] choose a direction. Each player simultaneously gives an unused ability to the player next to them in that direction. |
| **Fisherman** | lock | [When there are four or more policy tiles in the discard pile,] shuffle and draw three from the discard pile. You can choose to place exactly two tiles into the policy deck then shuffle the policy deck. |
| **Trickster** | lock | [Reveal this ability before voting.] Move an unused presidential power tile to an unoccupied non game-ending spot.<br>**OR**<br>Swap the position of two unused presidential power tiles. |
| **Magician** | — | [Right after a government is elected,] the chancellor draws policy tiles instead of the president. The chancellor gains the presidential power. If Dictator is active, the chancellor draws four tiles and the Dictator receives two. |
| **Naysayer** | — | [As the president or chancellor,] discard all of the policy tiles, ending the round. The election tracker does not move. |
| **Elitist** | — | [When revealed, this ability is free to play.] [Right after you draw policy tiles from the deck or receive policy tiles,] shuffle the policy tiles back into the deck and draw the same number of policy tiles. |
| **Scout** | lock | [Right after a player looks at policies, abilities or artifacts,] you also look at them and everything they discard. Once per game, look at the top tile of the policy deck and choose whether or not to discard it. |
| **Spelunker** | lock | [As the chancellor, after receiving policy tiles,] reveal the top policy of the discard pile and play it. Discard the other policy tiles.<br>**OR**<br>Look at either the first or second policy at the top of the discard pile. |
| **Detective** | puppet | [After Hitler Territory,] target half of the other players, rounded up. Shuffle their party membership cards, discard one, and look at them. |
| **Visionary** | book, mask | [After Hitler Territory,] look at the ability deck. Look at an unused ability from each player (including dead players). Look at every concealed ability, effect and artifact in play. |

## Row 7 · Effects and the gold Inspected marker

| Card | Copies | Card text |
| --- | --- | --- |
| **Mark of Shame** | 1 | You didn't read the card. Reading the card explains the card. **Joke marker only.** |
| **Banished** | 1 | This effect cannot be removed. You cannot vote, use abilities or use artifacts. This effect has priority over Lobbyist. |
| **Silenced** | 1 | You cannot vote, speak, or use abilities until the round after the next policy is placed on a track. |
| **Aegis** | 1 | When you gain this effect, destroy all artifacts and effects on you. You cannot be affected by other players' abilities. |
| **Mighty** | 1 | You can play more than one ability. |
| **Tracked** | 1 | The Big-Brother can look at your vote and abilities. Once per game, they can decide your next vote. |
| **Unpopular** | 1 | You are ineligible for government until the round after the next policy is placed on a track. This effect has priority over Usurper. |
| **Ethereal** | 1 | If you are dead, you vote, but cannot be in government, speak, use abilities or use artifacts. The Spiritualist can nominate you as chancellor. |
| **Protected** | 1 | [Right before you die,] the Pacifist decides whether or not you die. You then lose this effect. |
| **Inspected (gold)** | 5 | You have been chosen by the Detective. |

## Row 8 · Purple Inspected marker, Drinks and enchantments

| Card | Copies | Card text |
| --- | --- | --- |
| **Inspected (purple)** | 5 | You have been chosen by the Detective. |
| **Deadly Drink** | 2 | [At the start of the fifth round after Poisoner was played,] you die. |
| **Corrosive Drink** | 2 | [At the start of the third round after Poisoner was played,] you replace a random unused ability with the Sloth ability. |
| **Nauseating Drink** | 2 | [At the start of the first round after Poisoner was played,] you cannot play any abilities on this round. |
| **Refreshing Drink** | 2 | [At the start of the fifth round after Poisoner was played,] you drink a refreshing glass of water. |
| **Clever** | 1 | Increase or decrease the value of a number by 1. |
| **Indomitable** | 1 | This ability cannot be copied or affected. |
| **Experienced** | 1 | This ability is free to play. |
| **Vengeful** | 1 | You can play this ability even if you are silenced, banished, or dead. |
| **Vigorous** | 1 | After five rounds, you can reveal and play this ability a second time. |

## Row 9 · Artifacts

| Card | Copies | Card text |
| --- | --- | --- |
| **Cursed Crown** | 1 | [Reveal right after the player is elected as president.] You die. If you die, the government is cancelled and the election tracker does not move. |
| **Ring of Power** | 1 | [Reveal right after the player is elected as president.] You can play more than one ability. |
| **Amulet of Warding** | 1 | [Reveal anytime.] You gain the Aegis effect. |
| **Nullification Collar** | 1 | [Reveal right after the player plays an ability.] Your ability is negated. |
| **Last Horcrux** | 1 | [Reveal right before the player dies.] You do not die. |
| **Mirror of Kalandra** | 1 | [Reveal anytime. Cannot be revealed if it is on yourself.] The owner of the artifact reveals and plays a copy of your ability. |
| **Staff of Necromancy** | 1 | [Reveal anytime the player is dead.] You vote this round. The owner of the artifact decides how you vote. You give the owner of the artifact an unused ability as a free ability. |
| **Sword of Accolades** | 1 | [Reveal before voting.] Start a special election where you are the president. |
| **Forbidden Grimoire** | 1 | [Reveal anytime.] Draw three random abilities from the ability deck. Keep one ability as a free ability. |
| **Dagger of Compulsion** | 1 | [Reveal right after the player is elected as president.] The owner of the artifact becomes the president instead of you. You keep the presidential power unless Magician was played. |

## Reading notes

The text follows the pictured faces, with spacing and obvious typos cleaned up. The Enchanter face drops a word in the limit on enchantments. The matching hover text clarifies one enchantment per ability. The Knight face says to look at the item before its artifact ownership clause.

The ability deck contains one playable copy of each ability. The support deck includes five Inspected markers of each color and two copies of each Drink. Corrosive Drink references Sloth, so that dependency remains available outside these nine rows.

The original card text and design belong to the creators of SH Expansion. The source table credits Sionar and Piggy. See the table notebook for full credits and license information.
