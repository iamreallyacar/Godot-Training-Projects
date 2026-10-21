# Movement

## Controls

- `MOV-1` Only the left mouse button is used - [Implemented]
- `MOV-2` Everything can be done with the mouse alone
- `MOV-3` Optional keyboard shortcuts
- `MOV-4` Movement uses 4 directions (no diagonals) - [Implemented]
- `MOV-14` Clicking your own tile waits one turn, unless there's an item to pick up (see [[Features/Objects#Ground Items|GRD-3]]) - [Implemented]

## Pathfinding and Movement

- `MOV-6` Click a tile to walk there with automatic pathfinding - [Implemented]
- `MOV-7` Clicking outside the map walks to the nearest tile on its edge - [Implemented]
- `MOV-8` Clicking a new tile replaces the current destination - [Implemented]
- `MOV-9` The path is recalculated when the next tile becomes blocked - [Implemented]
- `MOV-10` If the destination can't be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile - [Implemented]
- `MOV-11` If the path becomes blocked mid-walk with no way forward, the character stops without passing time - [Implemented]
- `MOV-12` A move that can't take a single step does nothing and doesn't pass time - [Implemented]
- `MOV-13` Each tile walked costs one turn - [Implemented]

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
