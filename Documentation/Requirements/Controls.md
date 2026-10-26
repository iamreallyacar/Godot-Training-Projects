# Movement

## Controls

Everything can be done with the mouse alone.

| ID    | Requirements                                                                                                                                     | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- |
| MOV-1 | Mouse buttons support Left click (move, pick up, attack), Right click (auto-attack, fast equip, gift held item), and Middle click (context menu) | Implemented |
| MOV-2 | Keyboard controls support continuous 4-direction movement (WASD / Arrow keys)                                                                    | Implemented |
| MOV-3 | Movement uses 4 directions (no diagonals)                                                                                                        | Implemented |
| MOV-4 | Clicking your own tile waits one turn, unless there is an item to pick up (see `GRD-3`)                                                          | Implemented |

## Pathfinding and Movement

Combat is in [[Requirements/Combat]].

| ID     | Requirements                                                                                                   | Priority    |
| ------ | -------------------------------------------------------------------------------------------------------------- | ----------- |
| MOV-5  | Click a tile to walk there with automatic pathfinding                                                          | Implemented |
| MOV-6  | Clicking outside the map walks to the nearest tile on its edge                                                 | Implemented |
| MOV-7  | Clicking a new tile replaces the current destination                                                           | Implemented |
| MOV-8  | The path is recalculated when the next tile becomes blocked                                                    | Implemented |
| MOV-9  | If the destination cannot be reached (e.g. an enemy is in the way), the character walks to the closest reachable tile | Implemented |
| MOV-10 | If the path becomes blocked mid-walk with no way forward, the character stops without passing time            | Implemented |
| MOV-11 | A move that cannot take a single step does nothing and does not pass time                                      | Implemented |
| MOV-12 | Each tile walked costs one turn                                                                                | Implemented |

## Contextual Interaction Controls

| ID     | Requirements                                                                                                            | Priority |
| ------ | ----------------------------------------------------------------------------------------------------------------------- | -------- |
| MOV-13 | Hovering over tiles, objects, and characters displays a tooltip showing the action performed by left-click and right-click | Medium   |
| MOV-14 | While holding an item, right-clicking a Friendly or Neutral NPC gifts the item; right-clicking a Hostile enemy auto-attacks | Medium   |
| MOV-15 | Left-clicking an interactive object (crafting stations, quest boards, chests, settlement management boards) pathfinds adjacent and opens its interface | High |
| MOV-16 | While holding an active tool, left-clicking a natural resource pathfinds adjacent and harvests it over 3 turns (see `TLS-9`) | Implemented |
