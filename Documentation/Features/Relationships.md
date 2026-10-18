> How this is built: [[Implementation/Relationships]]

- Do NPCs have relationships with each other, or only with the player?
- In multiplayer, does each player have their own affinity, karma and humiliation with an NPC, or is it shared?
- How much of this is shown to the player: exact numbers, a descriptive stage, hidden?

# Affinity

- Each NPC has an affinity towards the player, with no upper or lower limit
- Only NPCs have affinity.

- What raises and lowers affinity: gifts, talking, fighting together, quests, time? Does it fade?
- Are there named stages (stranger, friend, close friend, lover), and what does each unlock: recruitment, discounts, mating, managing a pet's items?
- With no limit, what stops a player from farming affinity (diminishing returns)?

# Karma

- Karma from -100 to 100

- What changes karma: killing, stealing, helping, slavery, attacking a Neutral (see [[Features/Characters#Teams]]), quests?
- What does karma affect: prices, quests, how NPCs treat you, cultivation, hostile spawns? Does it return to zero over time?

# Humiliation

- Humiliation from 0 to 100
- Drops by 1 every week
- +20 when defeated in combat after challenging an NPC

- Dying also adds "humiliation" in [[Features/Characters#Death]]. Is it this same meter?
- Whose humiliation is this: the player's, NPCs', or both?
- How does the player challenge an NPC, what are the stakes (to death, to defeat, to first blood), and what does the winner get?
- What happens at high humiliation: lower affinity, submission, becoming a slave? What else adds humiliation?
- A drop of 1 a week means 20 humiliation takes 20 weeks to fade. Is that intended?

# Personality

Personality affects dialogue and how much humiliation is given and received.

- Humble: defeating others gives them less humiliation; being defeated gives you less
- Brat: defeating others gives them more humiliation; being defeated gives you more

- What other personalities are planned, and do they also affect job preferences, recruitment or combat behaviour?
- Are they assigned randomly, fixed for unique NPCs, or chosen by the player at creation?
- How is dialogue presented: menus of choices, text lines? Is it unique for unique NPCs or shared by personality?

# Memory of Defeat

Players only.

- Losing to a unique NPC adds a memory of defeat against them, up to 5 times
- Each memory means 20% less damage dealt to that NPC and 20% more damage taken from them (100% at 5 memories)
- Losing again with 5 memories makes the player that NPC's slave (see [[#Player Slave, NPC Master]])

- Does "losing" mean dying, with the death penalty from [[Features/Characters#Death]], or a knockout that skips it?
- At 5 memories the player deals 100% less damage (zero). Is that intended?
- How are memories removed: revenge, time, items, never?

# Slaves, Pets and Party Members

- Slaves and pets can both join the party
- Party members, slaves and pets count as NPCs of the player's home settlement (see [[Features/Settlement#Home Settlement]])
- Pets: the player needs high affinity to manage their equipped items
- Slaves: the player can always manage their inventory and equipped items

- How are these three defined: what makes an NPC a pet, a slave or a party member? How does the player get a pet: taming, buying, born as offspring?
- Can slaves rebel, escape, be freed, killed or sold? Can a slave have a role such as resident?
- Is there content that should be optional or toggled off in settings?

## Player Slave, NPC Master

- The master can freely take anything they need from the player's inventory
- The player can buy their freedom for an amount the master sets

- What can the player do while enslaved? Do they still control their character, and does the master give orders with a penalty for refusing?
- How long does it last, and what if the player can't afford their freedom?
- Does the master keep following the player? What happens to the player's settlement meanwhile?

## NPC Slave, Player Master

- NPC slaves can be bought from slave traders
- The player can freely manage an NPC slave's inventory

- Are slaves only bought, or also gained by defeating NPCs?
- Can slaves refuse orders, and does their affinity matter?

# Offspring

- Mating with the player character starts a [[Features/Minigames#Taiko Drum|taiko drum minigame]]
- The perfect/good/bad/miss percentages decide the chance of conceiving and the affinity change
- Mating always produces an egg
- The child is one of the parents' races
- How are the child's stats, traits and class combined?

- What does the NPC need before mating: affinity, a bed, a compatible species? Can NPCs mate with each other?
- If mating always produces an egg, what does the chance of conceiving mean? Does the taiko result also affect the child?
- How long does an egg take to hatch and the child to grow up? What does the child become: a pet, an NPC resident, a playable heir after the player dies?
- Is the mating shown, or does the game cut away?
