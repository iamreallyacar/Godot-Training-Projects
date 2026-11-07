# Building Parts

- Walls, doors and ladders are built from mechanic tags: Edge Placed, Blocks Movement, Blocks Vision, Door and Ladder
- Specific walls, doors and ladders are content
- An object with the Edge Placed tag is placed on the boundary edge between two adjacent tiles
- [Provisional] Each tile owns the edge along its top and the edge along its left, so every boundary has one owner
- An Edge Placed object does not occupy a full tile
- The Blocks Movement tag blocks movement across the object's tile edge
- The Blocks Vision tag blocks vision across the object's tile edge
- Walls do not block movement along adjacent tiles
- Wall corners join seamlessly
- Horizontal walls render over vertical walls at corners
- Wall corners block passage through the corner
- The Door tag opens automatically when walked through
- The Door tag contributes no Use interaction; left-clicking a door follows click resolution (see [[Requirements/Objects#Click Resolution]])
- A door blocks vision only when closed
- Walking through a door costs no extra turn
- A door shows an open visual when a character is on an adjacent tile
- A door shows a closed visual when no character is on an adjacent tile
- Ladders connect floors (see [[Requirements/Settlement#Ladders]])

## Building Parts Catalog

This table is content, to be moved to content data.

| Structure | Placement | Blocks Movement | Blocks Vision |
| :--- | :--- | :--- | :--- |
| **Wall (Front)** | Horizontal tile edge | Yes | Yes |
| **Wall (Side)** | Vertical tile edge | Yes | Yes |
| **Door (Front)** | Horizontal tile edge | No, opens on pass | Yes when closed |
| **Door (Side)** | Vertical tile edge | No, opens on pass | Yes when closed |
| **Ladder** | Tile surface | No | No |

# Production Stations

Production stations are used by production skills and the production queue (see [[Requirements/Settlement#Production Queue]]).

- The Station tag names its production skill
- Using a production station opens a recipe list for its production skill
- The player crafts at the production station personally from that list
- Crafting at a production station uses and trains the station's production skill (for example the Crafting Station trains Crafting)
- [Provisional] Personal crafting takes 3 turns
- [Provisional] Personal crafting gives 30 raw skill exp, which is 10 per turn (see [[Requirements/Skills#Production Skill Exp]])
- [Provisional] An assigned NPC gets the same 30 raw skill exp for each queue item it completes
- Any object can have the Station tag, including a character
- Production stations exist for Crafting, Carpentry, Stonework, Blacksmithing, Cooking and Alchemy; the stations are content
- A production station can be placed on any map
- A production station does not need to be indoors
- A production station can be picked up into the inventory again
- The Settlement Management Board is its own tag
- The Settlement Management Board can only be used in player settlements

This table is content, to be moved to content data.

| Station | Production Skill |
| :--- | :--- |
| **Crafting Station** | Crafting |
| **Carpentry Station** | Carpentry |
| **Stonework Station** | Stonework |
| **Blacksmith Station** | Blacksmithing |
| **Cooking Station** | Cooking |
| **Alchemy Table** | Alchemy |
