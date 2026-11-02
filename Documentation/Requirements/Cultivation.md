# Cultivation

- Deferred: not in the first version (see [[README#First-Version Scope]])
- Cultivating passively costs no SP
- Reading a manual costs no SP

# Tiers

- The cultivation tiers are Mortal, Refining and Foundation
- A new player character starts at Mortal
- An NPC can start at a tier above Mortal
- Reaching a tier permanently adds its bonuses
- Tier bonuses add to the bonuses of earlier tiers
- The Potential bonus is a number of points, not a percentage
- The Potential bonus raises the base Potential of every attribute (see [[Requirements/Progression#Potential]])
- The Potential bonus does not raise skill Potential

## Tier Catalog

These values will become named constants so they can be tweaked.

| Tier | Rank | Potential bonus | Spd bonus | Total Potential bonus | Total Spd bonus |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Mortal** | 0 | +0 | +0 | +0 | +0 |
| **Refining** | 1 | +25 | +10 | +25 | +10 |
| **Foundation** | 2 | +25 | +10 | +50 | +20 |

# Map SP

- Each map has its own SP
- Each map has a max SP
- A map's SP regenerates slowly up to its max SP
- Max SP per map: [?]; map SP regeneration rate: [?]
- How meditation works and the SP it restores: [?]

# Breakthrough

- A breakthrough advances a character to the next tier

## Requirements

- A breakthrough requires enough cultivation exp from manuals (see [[Requirements/Cultivation#Manuals]])
- Cultivation exp per tier: [?]; exp per manual: [?]
- A breakthrough requires an elemental breakthrough manual
- The breakthrough manual is consumed when the breakthrough starts
- A breakthrough has no other requirements

## Process

- A breakthrough takes 100 turns (1 in-game hour)
- During a breakthrough the character has the Breaking Through status effect, which stops it moving or acting; it ends when the breakthrough ends
- Allies can defend the character during a breakthrough
- A breakthrough consumes its SP turn by turn over its 100 turns, not at the start
- A breakthrough consumes SP from the map first
- When the map's SP is depleted, the breakthrough consumes the character's SP
- Having enough SP decides whether the breakthrough succeeds
- If an Enemy hits the character during the breakthrough, the breakthrough fails
- If the map's SP and the character's SP are both used up before the 100 turns end, the breakthrough fails
- A successful breakthrough advances the character to the next tier

## Failure Penalties

- A failed breakthrough gives negative status effects lasting several days (see [[Requirements/Status Effects]])
- Failure effects: duration [?], stacking [?], penalty [?]
- A failed breakthrough permanently reduces stats
- Stats reduced and by how much: [?]

# Manuals

- A manual is an item with the Readable tag; reading it applies its effects, as eating applies an Edible item's effects
- Where manuals are obtained: [?]; NPCs can read them: [?]
- A cultivation manual is used up when read
- There is one cultivation manual for each element: Fire, Water, Earth, Metal and Wood
- Reading a cultivation manual gives cultivation exp
- Reading a cultivation manual gives element affinity in its element
- What element affinity is: [?]; gained per reading: [?]
- Every cultivation manual gives the same cultivation exp
- There is one breakthrough manual for each element
- Each breakthrough manual gives a different stat bonus on success
- Breakthrough manual must match the character's element: [?]
