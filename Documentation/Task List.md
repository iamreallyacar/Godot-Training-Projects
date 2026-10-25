# Task List

## Current Tasks

1. Tools, Tool Belt, and Natural Resource Harvesting (Phase 5 - Step 1):
	- Tool items & properties: Axes (`TLS-1`), Pickaxes (`TLS-2`), infinite durability (`TLS-5`), holding tools in hand without occupying weapon slots (`TLS-4`)
	- Natural resource obstacles: Harvestable Trees and Rocks occupying tiles (`TLS-6`, `TLS-7`)
	- Tool Belt UI: 10-slot bar (`GSC-3`), assigning tools with left-click (`GSC-36`), right-click toggles holding/holstering (`GSC-37`, `GSC-38`, `GSC-39`), right-clicking in inventory directly holds tool (`GSC-40`)
	- Harvesting mechanics: Left-clicking resource from afar pathfinds adjacent; adjacent left-clicking harvests over 3 turns (`MOV-16`, `TLS-9`), converts tile to walkable (`TLS-7`), and deposits drops into inventory or tile if full (`TLS-8`)

2. Edge-Based Boundary Structures, Movement, and Doors (Phase 5 - Step 2):
	- Edge data structure on maps representing boundary edges between adjacent tiles (`BLP-4`, `BLP-5`)
	- Pathfinder update to support edge-based directional barriers between adjacent tiles (`BLP-1`, `BLP-5`, `BLP-6`)
	- Front-facing (48x54 px) and side-facing (6x96 px) wall and door layout dimensions (`BLP-8`, `BLP-9`)
	- Doors with automatic opening visuals when occupied/adjacent and pass-through without turn penalty (`BLP-2`, `BLP-7`)

3. Carried Furniture and Construction Interactions (Phase 5 - Step 3):
	- Grabbing building parts/furniture from inventory as carried furniture displayed above character head (`BLD-5`, `GSC-31`)
	- Placement silhouette preview hovering over tile boundary edges (`BLD-6`), middle-click rotates horizontal/vertical (`BLD-7`)
	- Right-clicking map pathfinds and places structure (`BLD-8`), left-click moves without placing (`BLD-9`), left-clicking player character cancels placement (`BLD-10`)
	- Construction permissions on maps and claimed land (`BLD-1`, `BLD-2`, `BLD-3`, `BLD-4`)
	- Placed structure retrieval: empty hands right-click picks up structure (`BLD-11`); active pickaxe right-click mines and returns item whole (`BLD-12`)
	- Unclaimed map weekly reset structure wipe (`WKC-6`)

## Long Term Plan

1. Phase 1 – Finish equipment
2. Phase 2 – Progression
3. Phase 3 – Map variety and danger
4. Phase 4 – Home settlement
5. Phase 5 – Building and tools

## Graphics

- This section is managed by the user, ignore this section

1. Figure out art development pipeline
2. Texture for map tiles 48 x 48:
	1. Grass Tile
	2. Dirt Tile
3. Texture for world map tiles 48 x 48:
	1. Field
	2. Forest
	3. Home
4. Draw icons 32 x 32 for:
	1. Sword
5. Draw tree and wood
6. Adjust UI
7. Figure out how cultivation fits into the game
8. Additional local map / biome tiles 48 x 48 (currently using placeholder files in `res://assets/tiles/`):
	1. Mountain Tile (`MountainPlaceholderTile.png`)
	2. Cave Tile (`CavePlaceholderTile.png`)
	3. Beach Tile (`BeachPlaceholderTile.png`)
	4. Ocean / Water Tile (`OceanPlaceholderTile.png`)
	5. Settlement floor / structure foundation tile (`Placeholder Tile.png` in `home_settlement.tscn`)
9. Additional world map tiles 48 x 48:
	1. Mountain
	2. Cave / Dungeon entrance
	3. Beach
	4. Ocean
10. Character & creature sprites (currently all sharing `Character Sprite Testing.png`):
	1. Player character sprite / sprite sheet (directional idle / walk)
	2. Hostile enemy sprites
	3. NPC / Townsfolk sprites
	4. Livestock / Pet sprites (Chicken, Cow, Pets)
11. Draw item & equipment icons 32 x 32 (currently missing icons in `res://data/items/` or upcoming):
	1. Weapons & shields: Mace, Spear, Bow, Shield
	2. Tools: Axe (`TLS-1`), Pickaxe (`TLS-2`), Shovel (`TLS-3`)
	3. Armour: Helmet, Chestplate, Leggings, Boots (`EQP-2`)
	4. Accessories: Necklace, Ring, Cape (`EQP-3`)
	5. Materials & products: Stone / Ore, Milk (`ROL-21`), Egg (`ROL-21`), Land Deed (`CLM-2`)
12. World object & building part sprites:
	1. Harvestable Rock / Ore deposit (for pickaxe mining)
	2. Walls (blocks movement & vision, front 48x54, side 6x96, `BLP-1`, `BLP-8`, `BLP-9`)
	3. Doors (blocks vision, automatic opening, front 48x54, side 6x96, `BLP-2`, `BLP-8`, `BLP-9`)
	4. Ladders (`BLP-3`, `LAD-1`)
	5. Storage Chest (`STG-1`, `SST-1`)
	6. Settlement Management Board (`SMB-1`)

## Development

- This section is managed by the user, ignore this section

1. Considering refactoring project code
2. Considering checking test cases, and removing unmeaningful tests
3. Considering answering questions
4. Considering migrating ideas to features
