# Death

## Terminology

- An object is defeated when its HP reaches 0
- A death is a defeat outside a challenge duel
- Losing a challenge duel is not a death (see [[Requirements/Humiliation#Challenge Duels]])

## Defeat and Drops

- An object that comes back after defeat keeps its inventory and equipment: player characters, objects with a companion status and objects with the Respawns tag
- Every other object is gone for good after defeat (such as ordinary enemies, named monsters, boss monsters, random NPCs and crates); it disappears and drops its inventory and equipment on its tile
- Monsters have loot tables; which items a loot table holds is content
- [Provisional] A loot table is rolled once, when the monster is defeated, and its results drop on the monster's tile
- [Provisional] Each entry has a Drop Chance from content and drops if `rnd(100) < Drop Chance × (100 + LUK) / 100`
- [Provisional] LUK is the LUK of the character whose attack defeated the monster
- [Provisional] A rule can stop a defeat before it takes effect; the object stays on its tile at 0 HP, and the next blow that lands tries to defeat it again
- [Provisional] A defeated object leaves its tile last in the action, after everything its defeat sets off, so all of that still finds it there

## Player Death

- A player who dies wakes up at once at their Home Settlement (see [[Requirements/Settlement#Home Settlement]])
- [Provisional] Until Home Settlements exist, a player who dies wakes up on the tile they start a new game on
- [Provisional] If that tile cannot be stood on, for example because an enemy is there, the player wakes up on the nearest tile that can, and never on a map exit
- A player who dies wakes up with full HP
- A player who dies can act at once (see [[Requirements/Turn Rules#Next Turn]])
- Death ends the fight
- [Provisional] An enemy that sees the woken player can start a new fight; nothing protects them on waking, and a chaser left on the map they left goes to where it last saw them and stops
- Death clears the player's queued actions
- A player who dies never loses items
- Living party members return to the Home Settlement with the player
- Dead party members do not return with the player
- Dead party members follow [[Requirements/Death#Resident and Party Member Death]]

## Death Penalties

- Day 90 is counted in days since the character was created, on the world calendar
- Deaths in the first 90 days of a character have no penalties
- A player's first death after day 90 adds 1 Humiliation (deferred with the Humiliation value, see [[README#First-Version Scope]])
- The Humiliation added by a death grows slightly with every further death (deferred with the Humiliation value, see [[README#First-Version Scope]])
- Increase per death after day 90: [?]
- Each death after day 90 lowers one random attribute by a random whole number of levels from 1 to 5
- Every number from 1 to 5 is equally likely
- The attribute is picked at random from STR, END, DEX, PER, LER, WIL, CHA and MAG
- SPD and LUK are never picked
- The lowered attribute level can fall below its starting level
- The lowered attribute level never falls below 0
- The lowered attribute level is permanent

## Resident and Party Member Death

- A dead party member respawns 7 days after its death
- A dead resident respawns 7 days after its death
- A dead party member or resident respawns in the settlement it resides in
- A dead master that is not a resident keeps its party slot while dead
- A dead master that is not a resident respawns into the player's party 7 days after its death
- It appears in the party wherever the player is, on whatever map the player is on
- A dead master that is a resident follows the resident rules above
- The 7 days do not depend on the weekly reset
- A Healer revives a dead party member or resident at once (see [[Requirements/Settlement#NPC Classes]])
- NPCs suffer no penalty for dying
- Other NPCs follow their Respawn or Replaced property (see [[Requirements/NPC AI#Death and Replacement]])
