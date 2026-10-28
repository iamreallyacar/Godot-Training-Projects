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

# Field Interactions

| Entity                | Left Click                    | Right Click            | Middle Click |
| --------------------- | ----------------------------- | ---------------------- | ------------ |
| Grabbing as Character | N/A                           | Throw Character        |              |
| Holding Tool          | N/A                           | Use Tool               |              |
| Grabbing as Item      | Gift                          | Throw (>1), Place (<2) |              |
| Grabbing as Furniture | Gift                          | Throw (>1), Place (<2) |              |
| Hostile               | Attack                        | Auto Combat            |              |
| Neutral               | Talk                          | N/A                    |              |
| Friendly              | Talk                          | Grab as Character (<2) |              |
| Items                 | Pick                          | Grab as item           |              |
| Utilities/Furniture   | Use                           | Grab as Furniture      |              |
| Resource              | N/A                           | Harvest                |              |
| Blocks                | N/A                           | Grab as Furniture      |              |
| Self                  | Wait, Put Away Item/Furniture | N/A                    |              |
| Tile                  | Pathfind                      | N/A                    |              |
| Outside Map           | Exit to World Map             | N/A                    |              |
- When multiple targets are on single tile, prioritize according to the table from top to bottom, use middle scroll to switch targets, use middle click to list all available options for all targets
- Gift is 

Original Branding:
- Mascot: A smug pink hair twintail girl
- World map shaped like a right footprint facing leftonly available if a friendly or neutral target is within 1 tile
- Throw always throws as item
