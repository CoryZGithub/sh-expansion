# How the core effects work

The three rows under the 60 abilities are the host’s complete effect reference. They show **29 gameplay positions and one joke marker**. The gold and purple Inspected markers have the same text. Each color has five copies. Each Drink has two copies. This gives 41 physical gameplay pieces and one Mark of Shame in the support deck.

**Mark of Shame** marks a misplay or a misread card as a joke. It has no rules penalty. Keep it out of random effect draws, status checks, ability limits and gameplay statistics.

The optional [Blackmailed effect](../additions/Playing.md#blackmailer) comes from Dekko’s three-round Blackmailer. Its counter and private demands are separate from the three original effect rows. Removing that ability from the deal or selecting its one-vote version leaves the standard effects deck unchanged.

Use the [printed text](Cards.md) and the host’s current rulings. The [notebook](Rules.md) supplies general timing when it agrees. This guide does not import rulings from the old PDF. A missing duration means the face gives no timer. It does not make an effect immune to removal.

## Status effects and markers

| Effect | How it enters play | What matters for resolution |
| --- | --- | --- |
| Banished | Soulmate’s second option targets another player. The user dies. | The target cannot vote, use abilities or use artifacts. Banished outranks Lobbyist and cannot be removed. Peacemaker explicitly leaves it in place. Vengeful specifically permits its enchanted ability while banished. |
| Silenced | Silencer targets another player. | No voting, speaking or using abilities until the round after the next policy reaches a track. Silenced alone still permits revealing artifacts. Record the policy placement before counting the next round. |
| Aegis | Guardian Angel grants it to another player. Amulet of Warding grants it to its bearer. | On gain, clear artifacts and removable effects on the recipient. Other players’ abilities cannot affect them. C2 also protects their abilities from interference. Enforcer and Peacemaker explicitly address Aegis. There is no printed three-round timer. |
| Mighty | Swindler gives it to the newly elected president when they cancel their government, lose the presidency and draw two abilities. | The player may play more than one ability. Ring of Power grants similar permission without naming Mighty. |
| Tracked | Big Brother looks at a target’s abilities and gives them Tracked. | The Big Brother player can see the tracked player’s vote and abilities. They may decide that player’s next vote once per game. Spending the choice does not by itself end the viewing permission. |
| Unpopular | Denouncer targets another player before voting. An incorrect Wager grants a separate temporary copy. | The target is ineligible for government until the round after the next policy reaches a track. This takes priority over Usurper. The policy that lost the wager does not count toward expiry. |
| Ethereal | Spiritualist selects a dead player. | While dead, they vote but cannot speak, use abilities or artifacts, or be in government. The Spiritualist has an explicit exception allowing them to nominate this player as chancellor. |
| Protected | Pacifist’s second option grants it to another player. | Right before the target dies, the Pacifist decides whether they die. Remove Protected after the decision either way. Remember who granted it. |
| Inspected, gold and purple | Detective marks half the other players, rounded up, after Hitler Territory. | The two marker sets distinguish selections. Neither color represents a party. Shuffle the selected memberships, discard one and show the remaining result only to the Detective. |

## Drinks

**Poisoner** targets four other players after Hitler Territory. Place one concealed Drink on each target. Count from the round when Poisoner resolves. Check the start of each subsequent round, including rounds without a new policy. A canceled government without a completed vote does not by itself advance the round under T1.

| When | Drink | What happens |
| --- | --- | --- |
| Start of round +1 | Nauseating | The recipient cannot use abilities for that round. |
| Start of round +3 | Corrosive | Replace a random unused ability with Sloth. Sloth is a dependency of this effect, outside the pictured effect rows. |
| Start of round +5 | Deadly | The recipient dies, subject to applicable responses to death. |
| Start of round +5 | Refreshing | The recipient drinks water. The reveal is part of the concealed set even though it carries no penalty. |

Keep both fifth-round events. A script that stores only one event per round could overwrite one of them.

## Enchantments

**Enchanter** draws two random enchantments, keeps one and gives it to another target player. Equip an enchantment when revealing an ability. The limit is one enchantment per ability.

**Benefactor** equips a random remaining enchantment immediately after someone reveals an unenchanted ability, including the player’s own. An empty pool gives nothing. The enchanted ability’s owner makes Clever’s choice. Indomitable protects as soon as it is equipped. Follow the [declaration order](Rules.md#house-rulings) when Saboteur and Benefactor both want to respond.

| Enchantment | What changes on the equipped ability |
| --- | --- |
| Clever | Increase or decrease one numeric value by one. |
| Indomitable | The ability cannot be copied or affected. |
| Experienced | The ability is free to play. |
| Vengeful | The ability can be played while silenced, banished or dead. |
| Vigorous | After five rounds, it can be revealed and played a second time. |

## Artifacts

Track the **owner** who controls the reveal separately from the **bearer** the artifact sits in front of. The card’s “you” normally refers to the bearer. Several effects explicitly assign an action to the owner.

- **Harbinger** draws four random artifacts when both tracks are empty, or five when both are full. Choose two and place them concealed on two targets.
- **Collector** draws three random artifacts and places one concealed on a target.
- **Specter** lets a dead player choose an artifact and place it concealed in front of a target. That artifact cannot put the Specter player in government or let them play another ability.
- **Knight** can receive an artifact or effect from its target and look at it. If it is an artifact, ownership transfers to the Knight player.

| Artifact | Reveal window | Resolution |
| --- | --- | --- |
| Cursed Crown | Right after the bearer is elected president | The bearer dies. If they die, cancel the government without moving the election tracker. |
| Ring of Power | Right after the bearer is elected president | The bearer can play more than one ability. |
| Amulet of Warding | Anytime | Grant the bearer Aegis. The host confirmed the face, which gives no three-round expiry. |
| Nullification Collar | Right after the bearer plays an ability | Negate that ability. |
| Last Horcrux | Right before the bearer dies | The bearer does not die. |
| Mirror of Kalandra | Anytime, except when placed on the owner | The owner reveals and plays a copy of the bearer’s ability. |
| Staff of Necromancy | Anytime the bearer is dead | The bearer votes this round as the owner decides, then gives the owner an unused ability as a free ability. |
| Sword of Accolades | Before voting | Start a special election with the bearer as president. |
| Forbidden Grimoire | Anytime | Draw three random abilities. Keep one as a free ability. |
| Dagger of Compulsion | Right after the bearer is elected president | The owner takes the presidency. The bearer keeps the presidential power unless Magician was played. |

**Shared interactions.** Enforcer prevents all players, including those with Aegis, from using abilities or artifacts until the next round starts. Peacemaker destroys artifacts and effects in play, including Aegis and excluding Banished. Its face requires both the before-voting window and Hitler Territory. Silenced alone does not prevent artifact reveals. Check the relevant card before applying a general rule.

## What to test when adding an effect

1. Can another player respond after the announcement and before the script reveals private information or changes the table?
2. Does the effect follow a particular person, a seat, an ability or an artifact? Preserve owner and target separately, especially across a Dervish seat swap or a Knight transfer. Ask about unspecified transfer cases before coding them.
3. Does it end on a round boundary, on the round after a policy, on use, on removal, or at a specified reveal? Save enough state to resume without triggering twice.
4. Can the controller cancel a mistaken selection before it becomes public? Keep hidden cards, memberships and unrevealed targets out of public messages and statistics.
