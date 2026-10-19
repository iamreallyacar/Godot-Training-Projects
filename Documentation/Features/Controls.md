> How this is built: [[Implementation/Controls]]

# Movement

## Controls

- `MOV-1` Only the left mouse button is used
- `MOV-2` Everything can be done with the mouse alone
- `MOV-3` Optional keyboard shortcuts
- `MOV-4` Movement uses 4 directions (no diagonals)
- `MOV-14` Clicking your own tile waits one turn, unless there's an item to pick up (see [[Features/Objects#Ground Items|GRD-3]])

## Pathfinding and Movement

- `MOV-6` Click a tile to walk there with automatic pathfinding
- `MOV-7` Clicking outside the map walks to the nearest tile on its edge
- `MOV-8` Clicking a new tile replaces the current destination
- `MOV-9` The path is recalculated when the next tile becomes blocked
- `MOV-10` If the destination can't be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile
- `MOV-11` If the path becomes blocked mid-walk with no way forward, the character stops without passing time
- `MOV-12` A move that can't take a single step does nothing and doesn't pass time
- `MOV-13` Each tile walked costs one turn

- Does the character stop walking automatically when a hostile comes into view?
- Which keyboard shortcuts do you want: WASD, arrow keys, both? Is one key press one tile?
- With only the left mouse button, how are context actions (talk, inspect, use, trade) reached: a default action per target, or a menu after clicking?
- What does clicking an NPC, an enemy, an item or an object do: walk next to it, interact, attack?
- Is there a way to travel to a far away spot you've already visited, like auto-travel?
- Is the game keyboard and mouse only, or do you want controller or touch support one day?

# Combat

Combat is automatic: once a target is chosen, the character fights on its own using the preferences below. Party members fight automatically too (see [[Features/Characters#Character Control]]).

- `ACB-1` Auto combat
- `ACB-2` The target the player clicked is always attacked first, then the targeting preference takes over
- `ACB-3` Targeting preference: Lowest HP, Lowest HP percentage, or Closest
- `ACB-4` Chase preference, for when the target is out of range: Chase the target, Switch to another target, or Stop
- `ACB-5` Attack preference:
	- Melee: always melee
	- Ranged: always ranged, using the weapon in the ranged slot
	- Adaptive: melee when close, ranged when far
	- Spellsword (Spell): melee when close, spells when far
	- Spellsword (Mystical Arts): melee when close, mystical arts when far
	- Spell: always use spells
	- Mystical Arts: always use mystical arts

- Does the fight stop when the target dies, or does the character keep going until no enemy is left?
- Can the player take over at any moment for a single manual attack or move? What interrupts auto combat: low HP, a new enemy appearing, the player clicking elsewhere?
- Does auto combat have safety options, such as flee below X% HP or drink a potion automatically?
- Where are the preferences set: one global setting, per character, per fight? Do party members use their own, and can the player give them orders such as focus fire or hold position?
- For the Spell preference, which spell is cast: is there a spell list or a priority order the player sets?
