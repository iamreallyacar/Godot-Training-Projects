# Movement

## Controls

- The game should be playable with just the mouse alone
- WASD for movements
- Diagonal movements

## Pathfinding and Movement

- Left click on a tile triggers automatic pathfinding
- Performing another interaction interrupts pathfinding
- Performing another interaction interrupts auto combat
- Clicking outside map from far pathfinds to the nearest edge
- Clicking outside map from near exits the map into the world map
- If the destination is unreachable, pathfinding tried to get to the nearest tile
- Pathfinding is recalculated when the next tile becomes blocked
- if the path is blocked mid walk with no way forward, character stops without passing time
- invalid moves don't cost time
- Most interaction costs one turn unless specified otherwise

## Contextual Interaction Controls

+ Cursor hovering over tiles, objects, and characters display a tooltip that shows the interaction for left click, right click, and middle click to open additional interaction menu

# Terminologies

- Pick - Snaps to cursor
- Grab as Furniture
- Grab as Item
- Grab as Character
- Hold as Tool

# Interactions

- If multiple entities exist on a single tile, the entity on the top of the below tables take priority first. Interactions with other lower priority entities on the same tile will all appear in middle click.
- Middle click always open a list of interactions. Perform the interaction by clicking on it in the list.

# Inventory Interactions

| Entity          | Left Click | Right Click       | Middle Click                          |
| --------------- | ---------- | ----------------- | ------------------------------------- |
| Weapons, Armor  | Pick       | Equip             | Grab as Furniture, Grab as Item, Drop |
| Utilities       | Pick       | Use               | Grab as Furniture, Grab as Item, Drop |
| Building Blocks | Pick       | Grab as Furniture | Grab as Item, Drop                    |
| Resource        | Pick       | No Interaction    | Grab as Furniture, Grab as Item, Drop |

# Toolbelt Interactions

| Entity | Left Click | Right Click  | Middle Click |
| ------ | ---------- | ------------ | ------------ |
| Tool   | Pick       | Hold as Tool |              |

# Field Interactions (Near, Empty Handed)

| Entity          | Left Click        | Right Click       | Middle Click |
| --------------- | ----------------- | ----------------- | ------------ |
| Hostile         | Attack            | Auto Combat       |              |
| Neutral         | Attack            | Auto Combat       |              |
| Friendly        | Talk              | Grab as Chatacter |              |
| Items           | Pick              | N/A               |              |
| Utilities       | Use               | Grab as Furniture |              |
| Resource        |                   |                   |              |
| Building Blocks | N/A               | Grab as Furniture |              |
| Self            | Wait              | N/A               |              |
| Tile            | Pathfind          | N/A               |              |
| Outside Map     | Exit to World Map | N/A               |              |

# Field Interactions (Near, Grab as Item)

| Entity   | Left Click | Right Click | Middle Click |
| -------- | ---------- | ----------- | ------------ |
| Hostile  |            | Auto Combat |              |
| Neutral  | Gift       |             |              |
| Friendly | Gift       |             |              |

# Field Interactions (Near, Grab as Furniture)


| Entity | Left Click | Right Click | Middle Click |
| ------ | ---------- | ----------- | ------------ |
|        |            |             |              |


# Field Interactions (Far, Empty Handed)

| Entity   | Left Click | Right Click | Middle Click |
| -------- | ---------- | ----------- | ------------ |
| Hostile  | Pathfind   | Auto Combat | N/A          |
| Neutral  | Pathfind   |             |              |
| Friendly | Pathfind   |             |              |
|          |            |             |              |

# Field Interactions (Far, Grab as Item)

| Entity   | Left Click | Right Click | Middle Click |
| -------- | ---------- | ----------- | ------------ |
| Hostile  | Pathfind   | Throw       |              |
| Neutral  | Pathfind   | Throw       |              |
| Friendly | Pathfind   | Throw       |              |

# Field Interactions (Far, Grab as Furniture)


| Entity | Left Click | Right Click | Middle Click |
| ------ | ---------- | ----------- | ------------ |
|        |            |             |              |
