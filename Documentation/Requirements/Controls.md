# Movement

## Controls

Everything can be done with the mouse alone.

- `MOV-1` Only the left mouse button is used - [Implemented] (NOT NECESSARY, REMOVE)
- `MOV-2` Optional keyboard shortcuts - [Medium]
- `MOV-3` Movement uses 4 directions (no diagonals) - [Implemented]
- `MOV-4` Clicking your own tile waits one turn, unless there is an item to pick up (see `GRD-3`) - [Implemented]

## Pathfinding and Movement

- `MOV-5` Click a tile to walk there with automatic pathfinding - [Implemented]
- `MOV-6` Clicking outside the map walks to the nearest tile on its edge - [Implemented]
- `MOV-7` Clicking a new tile replaces the current destination - [Implemented]
- `MOV-8` The path is recalculated when the next tile becomes blocked - [Implemented]
- `MOV-9` If the destination cannot be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile - [Implemented]
- `MOV-10` If the path becomes blocked mid-walk with no way forward, the character stops without passing time - [Implemented]
- `MOV-11` A move that cannot take a single step does nothing and does not pass time - [Implemented]
- `MOV-12` Each tile walked costs one turn - [Implemented]

Combat is in [[Requirements/Combat]].
