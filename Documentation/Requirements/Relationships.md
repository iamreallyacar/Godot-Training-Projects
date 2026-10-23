# Affinity

- `AFF-1` NPCs have an Affinity score towards the player with no minimum or maximum limit - [Medium]
- `AFF-2` Affinity is one-way: NPCs track Affinity towards players; players do not track Affinity towards NPCs - [Medium]

# Karma

- `KRM-1` Karma ranges from -100 to +100 - [Low]

# Humiliation

- `HUM-1` Humiliation ranges from 0 to 100 - [Low]
- `HUM-2` Humiliation drops by 1 at the start of each week - [Low]
- `HUM-3` Defeat in a challenge duel adds +20 Humiliation - [Low]

Standard combat deaths also add humiliation (see `DTH-7`, `DTH-8`).

# Challenge Duels

Challenge duels take place against friendly NPCs, such as town adventurers, in a controlled match.

- `DUL-1` Losing a challenge duel is not a character death; no death penalties apply - [Low]
- `DUL-2` When the duel ends, both characters return to where they were in the world - [Low]
- `DUL-3` Losing a duel adds Humiliation (see `HUM-3`) and a Memory of Defeat stack against that opponent (see `MOD-1`) - [Low]

# Personality

- `PER-1` The Humble personality trait gives less Humiliation when winning and takes less Humiliation when losing - [Low]
- `PER-2` The Brat personality trait gives more Humiliation when winning and takes more Humiliation when losing - [Low]

# Memory of Defeat

Memory of defeat applies strictly to player characters.

- `MOD-1` Losing a challenge duel to a unique NPC adds 1 stack of Memory of Defeat against that NPC (up to 5 stacks) - [Low]
- `MOD-2` Each stack of Memory of Defeat lowers damage dealt to that NPC by 20% (0 damage at 5 stacks) - [Low]
- `MOD-3` Each stack of Memory of Defeat increases damage taken from that NPC by 20% (+100% damage at 5 stacks) - [Low]
- `MOD-4` Reaching 5 stacks against an NPC makes the player that NPC's slave (see [[#Player Slave, NPC Master]]) - [Low]

# Slaves, Pets and Party Members

Pets, slaves and master NPCs belong to the Friendly team (see `TEM-9`) and count towards home settlement population (see `HOM-2`).

- `COM-1` Slaves and pets can be recruited as party members - [Low]
- `COM-2` Changing a pet's equipment requires high Affinity with that pet - [Low]

## NPC Slave, Player Master

- `COM-3` Players can buy slaves from slave merchants (see `RCT-1`) - [Low]
- `COM-4` The player can freely manage an owned slave's inventory and equipment - [Low]

## Player Slave, NPC Master

- `COM-5` An NPC master can take items from the player's inventory - [Low]
- `COM-6` An enslaved player can buy their freedom from their master - [Low]

Recruiting an NPC master is in `RCT-3` and `RCT-4`.

# Offspring

- `OFF-1` Mating with an NPC starts the Taiko Drum minigame (see [[Requirements/Minigames#Taiko Drum]]) - [Low]
- `OFF-2` Reaching the target score in the minigame gives an egg item - [Low]
- `OFF-3` Minigame score does not change offspring stats, traits, or potential - [Low]
- `OFF-4` Mating can be done at most once per week with each NPC - [Low]
- `OFF-5` Offspring inherit the species of one of the two parents - [Low]
