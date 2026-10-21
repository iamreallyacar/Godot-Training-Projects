# Movement

## Controls

- `MOV-1` Only the left mouse button is used - [Implemented]
- `MOV-2` Everything can be done with the mouse alone - [High]
- `MOV-3` Optional keyboard shortcuts - [Medium]
- `MOV-4` Movement uses 4 directions (no diagonals) - [Implemented]
- `MOV-14` Clicking your own tile waits one turn, unless there's an item to pick up (see `GRD-3`) - [Implemented]

## Pathfinding and Movement

- `MOV-6` Click a tile to walk there with automatic pathfinding - [Implemented]
- `MOV-7` Clicking outside the map walks to the nearest tile on its edge - [Implemented]
- `MOV-8` Clicking a new tile replaces the current destination - [Implemented]
- `MOV-9` The path is recalculated when the next tile becomes blocked - [Implemented]
- `MOV-10` If the destination can't be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile - [Implemented]
- `MOV-11` If the path becomes blocked mid-walk with no way forward, the character stops without passing time - [Implemented]
- `MOV-12` A move that can't take a single step does nothing and doesn't pass time - [Implemented]
- `MOV-13` Each tile walked costs one turn - [Implemented]

Combat is in [[Features/Combat]].
