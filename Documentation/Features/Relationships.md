# Affinity

- `AFF-1` Each NPC has an affinity towards the player, with no upper or lower limit - [Medium]
- `AFF-2` Only NPCs have affinity - [Medium]

# Karma

- `KRM-1` Karma ranges from -100 to 100 - [Low]

# Humiliation

- `HUM-1` Humiliation ranges from 0 to 100 - [Low]
- `HUM-2` Humiliation drops by 1 every week - [Low]
- `HUM-3` +20 when defeated in a challenge duel against an NPC (such as friendly town adventurers) - [Low]

Dying in standard combat also adds humiliation, see `DTH-5` and `DTH-12`.

# Challenge Duels

Duels against friendly NPCs, such as town adventurers.

- `DUL-1` Losing a challenge duel is not a true death and carries no death penalties - [Low]
- `DUL-2` When a duel ends, both combatants leave the temporary duel arena and return to where they met - [Low]
- `DUL-3` Losing a challenge duel still adds humiliation (see `HUM-3`) and a memory of defeat (see `MOD-1`) - [Low]

# Personality

Personality affects dialogue and how much humiliation is given and received.

- `PER-1` Humble: defeating others gives them less humiliation; being defeated gives you less - [Low]
- `PER-2` Brat: defeating others gives them more humiliation; being defeated gives you more - [Low]

# Memory of Defeat

Players only.

- `MOD-1` Losing a challenge duel to a unique NPC (such as an adventurer in town) adds a memory of defeat against them, up to 5 - [Low]
- `MOD-2` Each memory means 20% less damage dealt to that NPC (100% at 5 memories) - [Low]
- `MOD-5` Each memory means 20% more damage taken from that NPC (100% at 5 memories) - [Low]
- `MOD-3` Losing a 5th challenge duel makes the player that NPC's slave (random hostile encounters never cause enslavement, see [[#Player Slave, NPC Master]]) - [Low]

# Slaves, Pets and Party Members

Pets, slaves and the player's master are on the Friendly team (see `TEM-7`). Party members, slaves and pets count as NPCs of the home settlement (see `HOM-2`).

- `COM-1` Slaves and pets can both join the party - [Low]
- `COM-2` Pets: the player needs high affinity to manage their equipped items - [Low]

## Player Slave, NPC Master

- `COM-4` The master can freely take anything they need from the player's inventory - [Low]
- `COM-5` The player can buy their freedom for an amount the master sets - [Low]

Recruiting a master is in `RCT-3` and `RCT-4`.

## NPC Slave, Player Master

- `COM-7` NPC slaves can be bought from slave traders - [Low]
- `COM-8` The player can always manage an NPC slave's inventory and equipped items - [Low]

# Offspring

- `OFF-1` Mating with the player character starts a [[Features/Minigames#Taiko Drum|taiko drum minigame]] - [Low]
- `OFF-2` Reaching a target score in the minigame produces a fertilized egg - [Low]
- `OFF-3` Minigame performance does not change the child's stats or traits, keeping the minigame lighthearted rather than punitive - [Low]
- `OFF-4` Mating is limited to once per week per NPC, to prevent endless eggs - [Low]
- `OFF-5` The child is one of the parents' races - [Low]
