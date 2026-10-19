> How this is built: [[Implementation/Relationships]]

- Do NPCs have relationships with each other, or only with the player?
- In multiplayer, does each player have their own affinity, karma and humiliation with an NPC, or is it shared?
- How much of this is shown to the player: exact numbers, a descriptive stage, hidden?

# Affinity

- `AFF-1` Each NPC has an affinity towards the player, with no upper or lower limit
- `AFF-2` Only NPCs have affinity

- What raises and lowers affinity: gifts, talking, fighting together, quests, time? Does it fade?
- Are there named stages (stranger, friend, close friend, lover), and what does each unlock: recruitment, discounts, mating, managing a pet's items?
- With no limit, what stops a player from farming affinity (diminishing returns)?

# Karma

- `KRM-1` Karma ranges from -100 to 100

- What changes karma: killing, stealing, helping, slavery, attacking a Neutral (see [[Features/Characters#Hostility]]), quests?
- What does karma affect: prices, quests, how NPCs treat you, cultivation, hostile spawns? Does it return to zero over time?

# Humiliation

- `HUM-1` Humiliation ranges from 0 to 100
- `HUM-2` Humiliation drops by 1 every week
- `HUM-3` +20 when defeated in a challenge battle against an NPC (such as friendly town adventurers)
- `HUM-4` Defeat in a challenge carries no death penalties; both combatants simply exit the temporary duel arena and return to where they met
- `HUM-5` Dying in standard combat also adds to this humiliation meter (+1 to start, increasing slightly with further deaths, see [[Features/Characters#Player Defeat]])

- Whose humiliation is this: the player's, NPCs', or both?
- What happens at high humiliation: lower affinity, submission, becoming a slave? What else adds humiliation?
- A drop of 1 a week means 20 humiliation takes 20 weeks to fade. Is that intended?

# Personality

Personality affects dialogue and how much humiliation is given and received.

- `PER-1` Humble: defeating others gives them less humiliation; being defeated gives you less
- `PER-2` Brat: defeating others gives them more humiliation; being defeated gives you more

- What other personalities are planned, and do they also affect job preferences, recruitment or combat behaviour?
- Are they assigned randomly, fixed for unique NPCs, or chosen by the player at creation?
- How is dialogue presented: menus of choices, text lines? Is it unique for unique NPCs or shared by personality?

# Memory of Defeat

Players only.

- `MOD-1` Losing a challenge duel to a unique NPC (such as an adventurer in town) adds a memory of defeat against them, up to 5 times
- `MOD-2` Each memory means 20% less damage dealt to that NPC and 20% more damage taken from them (100% at 5 memories)
- `MOD-3` Losing a 5th challenge duel makes the player that NPC's slave (random hostile encounters do not cause enslavement, see [[#Player Slave, NPC Master]])
- `MOD-4` Defeat in a duel skips regular death penalties, but still increments memories of defeat and adds humiliation

- At 5 memories the player deals 100% less damage (zero). Is that intended?
- How are memories removed: revenge, time, items, never?

# Slaves, Pets and Party Members

Pets, slaves and the player's master are on the Friendly team (see [[Features/Characters#Friendly Team]]). Party members, slaves and pets count as NPCs of the home settlement (see [[Features/Settlement#Home Settlement]]).

- `COM-1` Slaves and pets can both join the party
- `COM-2` Pets: the player needs high affinity to manage their equipped items
- `COM-3` Slaves: the player can always manage their inventory and equipped items

- How are these three defined: what makes an NPC a pet, a slave or a party member? How does the player get a pet: taming, buying, born as offspring?
- Can slaves rebel, escape, be freed, killed or sold?
- Is there content that should be optional or toggled off in settings?

## Player Slave, NPC Master

- `COM-4` The master can freely take anything they need from the player's inventory
- `COM-5` The player can buy their freedom for an amount the master sets
- `COM-6` The master cannot be recruited into the settlement or party through normal recruitment; recruiting a master requires raising a separate relationship meter (submission or devotion) to a specific threshold (see [[Features/NPC AI#Recruitment]])

- What can the player do while enslaved? Do they still control their character, and does the master give orders with a penalty for refusing?
- How long does it last, and what if the player can't afford their freedom?
- Does the master keep following the player? What happens to the player's settlement meanwhile?

## NPC Slave, Player Master

- `COM-7` NPC slaves can be bought from slave traders
- `COM-8` The player can freely manage an NPC slave's inventory

- Are slaves only bought, or also gained by defeating NPCs?
- Can slaves refuse orders, and does their affinity matter?

# Offspring

- `OFF-1` Mating with the player character starts a [[Features/Minigames#Taiko Drum|taiko drum minigame]]
- `OFF-2` Reaching a target score in the minigame successfully produces a fertilized egg
- `OFF-3` Minigame performance does not alter the child's stats or traits (keeping the minigame lighthearted rather than punitive)
- `OFF-4` Mating is limited to once per week per NPC to prevent infinite egg generation
- `OFF-5` The child is one of the parents' races

- How are the child's stats, traits and class combined?
- What does the NPC need before mating: affinity, a bed, a compatible species? Can NPCs mate with each other?
- How long does an egg take to hatch and the child to grow up? What does the child become: a pet, an NPC resident, a playable heir after the player dies?
- Is the mating shown, or does the game cut away?
