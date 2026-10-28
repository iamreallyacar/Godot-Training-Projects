# Building Parts

- Walls and doors are placed on the boundary edge between two adjacent tiles
- Walls and doors do not occupy a full tile
- Walls block movement across their tile edge
- Walls block vision across their tile edge
- Walls do not block movement along adjacent tiles
- Wall corners join seamlessly
- Horizontal walls render over vertical walls at corners
- Wall corners block passage through the corner
- Closed doors block vision
- Doors open automatically when walked through
- Walking through a door costs no extra turn
- A door shows an open visual when a character is on an adjacent tile
- A door shows a closed visual when no character is on an adjacent tile
- Ladders connect floors (see [[Requirements/Settlement#Ladders]])
- Front-facing wall and door sprites are 48 px wide and 54 px tall
- Side-facing wall and door sprites are 6 px wide and 96 px tall

## Building Parts Catalog

| Structure | Placement | Blocks Movement | Blocks Vision | Sprite Size |
| :--- | :--- | :--- | :--- | :--- |
| **Wall (Front)** | Horizontal tile edge | Yes | Yes | 48 x 54 px |
| **Wall (Side)** | Vertical tile edge | Yes | Yes | 6 x 96 px |
| **Door (Front)** | Horizontal tile edge | No, opens on pass | Yes when closed | 48 x 54 px |
| **Door (Side)** | Vertical tile edge | No, opens on pass | Yes when closed | 6 x 96 px |
| **Ladder** | Tile surface | No | No | 48 x 48 px |

# Production Stations

Production stations are used by production skills and the production queue (see [[Requirements/Settlement#Production Queue]]).

- Production stations exist for Crafting, Carpentry, Stonework, Blacksmithing and Cooking
- A production station can be placed on any map
- A production station does not need to be indoors
- A production station can be picked up into the inventory again
- The Settlement Management Board can only be used in player settlements

| Station | Production Skill |
| :--- | :--- |
| **Crafting Station** | Crafting |
| **Carpentry Station** | Carpentry |
| **Stonework Station** | Stonework |
| **Blacksmith Station** | Blacksmithing |
| **Cooking Station** | Cooking |
