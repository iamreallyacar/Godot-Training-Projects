# Affinity

- NPCs have an Affinity score towards the player with no minimum or maximum limit
- Affinity is one-way: NPCs track Affinity towards players; players do not track Affinity towards NPCs
- NPCs have 9 Affinity tiers: 4 tiers below Neutral, Neutral, and 4 tiers above Neutral
- The 9 Affinity tiers are: Nemesis (-4), Hated (-3), Disliked (-2), Distrustful (-1), Neutral (0), Friendly (+1), Trusted (+2), Loved (+3), Devoted (+4)

### Affinity Tiers Catalog

| Tier Level | Numerical Range | Tier Name | Key Unlocked Interactions & Effects | Status |
| :--- | :--- | :--- | :--- | :--- |
| **Tier -4** | -500 or below | Nemesis | Hostile on sight; hunts the player relentlessly | Medium |
| **Tier -3** | -499 to -250 | Hated | Attacks on sight when encountered | Medium |
| **Tier -2** | -249 to -100 | Disliked | Refuses dialogue; severe trade price penalties | Medium |
| **Tier -1** | -99 to -1 | Distrustful | Reluctant dialogue; minor trade price penalty | Medium |
| **Tier 0** | 0 to 99 | Neutral | Standard dialogue and basic commerce | Medium |
| **Tier +1** | 100 to 249 | Friendly | Can recruit to party (`RCT-2`); master tribute takes 375 Moni (`COM-12`) | Medium |
| **Tier +2** | 250 to 499 | Trusted | Can swap pet equipment (`COM-2`); master tribute takes 250 Moni (`COM-12`) | Low |
| **Tier +3** | 500 to 749 | Loved | Intimate dialogue; master tribute takes 125 Moni (`COM-12`) | Low |
| **Tier +4** | 750 or above | Devoted | Master becomes resident (`RCT-6`); master tribute takes 0 Moni (`COM-12`) | Low |

# Karma

- Karma ranges from -100 to +100

# Humiliation

Standard combat deaths also add humiliation (see `DTH-7`, `DTH-8`).

- Humiliation ranges from 0 to 100
- Humiliation drops by 1 at the start of each week
- Defeat in a challenge duel adds +20 Humiliation

## Therapy

- Left-clicking a Therapist NPC opens dialogue with an option to receive treatment (see `NST-7`)
- Treatment cost is calculated as `round(100 × Humiliation × Random(1.0 to 2.5))` Moni
- If the player has sufficient Moni in inventory, the fee is deducted and Humiliation is set to 0
- If the player has insufficient Moni in inventory, no Moni is deducted and Humiliation is set to 100

# Challenge Duels

Challenge duels take place against friendly NPCs, such as town adventurers, in a controlled match.

- Losing a challenge duel is not a character death; no death penalties apply
- When the duel ends, both characters return to where they were in the world
- Losing a duel adds Humiliation (see `HUM-3`) and a Memory of Defeat stack against that opponent (see `MOD-1`)
- Challenge duels can only be initiated with Adventurer NPCs
- Left-clicking an Adventurer NPC opens dialogue with an option to challenge them to a duel
- Challenge duels take place on a temporary duel map
- During a challenge duel, the opponent is temporarily treated as Hostile
- When a challenge duel ends, the opponent reverts to Friendly, and Affinity does not change (see `DUL-2`)

# Personality

- The Humble personality trait inflicts less Humiliation when winning and receives less Humiliation when losing
- The Brat personality trait inflicts more Humiliation when winning and receives more Humiliation when losing

# Memory of Defeat

Memory of defeat applies strictly to player characters.

- Losing a challenge duel to a unique NPC adds 1 stack of Memory of Defeat against that NPC (up to 5 stacks)
- Each stack of Memory of Defeat lowers damage dealt to that NPC by 20% (0 damage at 5 stacks)
- Each stack of Memory of Defeat increases damage taken from that NPC by 20% (+100% damage at 5 stacks)
- Reaching 5 stacks against an NPC makes the player that NPC's slave (see [[#Player Slave, NPC Master]])

# Slaves, Pets and Party Members

Pets, slaves and master NPCs belong to the Friendly team (see `TEM-9`) and resident pets, slaves, and masters count towards home settlement population (see `HOM-2`).

## Pets

- Slaves and pets can be recruited as party members
- Changing a pet's equipment requires reaching the Trusted (+2) Affinity tier or higher (see `AFF-4`)
- Players can buy pets from pet merchants in NPC towns (see [[Requirements/Settlement#NPC Roles|NST-6]])
- Pets and slaves are NPCs with a species, a class, and equipment slots
- Pets and slaves count towards the party companion limit when in the party (see `ROL-1`)
- Removing a pet or slave from a settlement removes their affiliation with the player
- Slaves and pets do not leave a settlement automatically

## NPC Slave, Player Master

- Players can buy slaves from slave merchants in NPC towns (see `RCT-1`)
- The player can freely manage an owned slave's inventory and equipment

## Player Slave, NPC Master

Master party and resident progression is in `RCT-4` through `RCT-6`.

- An NPC master automatically confiscates unequipped items from player inventory in exchange for Affinity gains based on item value (see `INV-10`, `ITM-5`)
- An NPC master automatically equips better equipment found in the player's inventory, which the player cannot unequip
- Confiscated equipment is chosen by superior stats, and replaced old gear is returned to the player's inventory
- An NPC master confiscates unequipped food from the player's inventory when hungry based on food stats
- Daily Moni confiscation at midday scales down by Affinity tier: Neutral (0) or below takes 500, Friendly (+1) takes 375, Trusted (+2) takes 250, Loved (+3) takes 125, Devoted (+4) takes 0
- An NPC master uses Selfish AI in combat, fighting only when directly approached or targeting low-health enemies to take kill blows
- If an NPC master is knocked out in combat, the NPC master loses 50 points of Affinity towards the player
- After the master becomes a resident, the player can pay a standard 1,000,000 Moni compensation sum to remove the master and end enslavement (`CUR-1`)
- An unaffiliated former master returns to their home NPC town

# Offspring

- Mating with an NPC starts the Taiko Drum minigame (see [[Requirements/Minigames#Taiko Drum]])
- Reaching the target score in the minigame gives an egg item
- Minigame score does not change offspring stats, traits, or potential
- Mating can be done at most once per week with each NPC
- Offspring inherit the species of one of the two parents
- Offspring hatched from eggs start with role pet and resident status livestock (see `AFL-4`)
