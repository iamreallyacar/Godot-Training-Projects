# Task List

## Current Tasks

1. Production Stations & Material Crafting (Phase 5 - Step 3):
	- Add placeable Production Station entities: Crafting, Carpentry, Stonework, Blacksmithing, Cooking (`PST-1`, `BLD-11`, `BLD-12`)
	- Implement recipe data and CraftingManager consuming harvested Wood and Stone (`SKL-5`, `SKL-6`, `SKL-7`)
	- Add Crafting Window UI for adjacent station interaction
	- Award production skill EXP upon recipe completion
	- Create dedicated test scenario `test_crafting_stations.tscn` and unit tests

2. Ladders & Multi-floor Buildings (Phase 5 - Step 4):
	- Add Ladder item and Carpentry crafting recipe (`LAD-1`, `BLP-3`)
	- Room roof platform generation for enclosed ground rooms (`LAD-5`, `LAD-13`)
	- Ladder placement against inside wall and vertical transition between Ground & First Floor (`LAD-6`, `LAD-7`, `LAD-8`)
	- Roof hiding when entering ground room and inter-floor pathfinding (`LAD-10`, `LAD-12`)
	- Create dedicated test scenario `test_ladders_and_roofs.tscn` and unit tests

3. Shovels & Ground Digging (Phase 5 - Step 5):
	- Add Shovel tool item with infinite durability (`TLS-3`, `TLS-5`)
	- Implement 3-turn DigAction yielding dirt/clay and training Digging skill (`TLS-3`, `TLS-8`, `TLS-9`, `SKL-10`)
	- Update `test_tools_and_harvesting.tscn` and unit tests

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
	1. Mountain Tile (`tile_mountain_placeholder.png`)
	2. Cave Tile (`tile_cave_placeholder.png`)
	3. Beach Tile (`tile_beach_placeholder.png`)
	4. Ocean / Water Tile (`tile_ocean_placeholder.png`)
	5. Settlement floor / structure foundation tile (`tile_foundation_placeholder.png` in `home_settlement.tscn`)
9. Additional world map tiles 48 x 48:
	1. Mountain
	2. Cave / Dungeon entrance
	3. Beach
	4. Ocean
10. Character & creature sprites (currently all sharing `character_test_placeholder.png`):
	1. Player character sprite / sprite sheet (directional idle / walk)
	2. Hostile enemy sprites
	3. NPC / Townsfolk sprites
	4. Livestock / Pet sprites (Chicken, Cow, Pets)
11. Draw item & equipment icons 32 x 32 (currently missing icons in `res://data/items/` or upcoming):
	1. Weapons & shields: Mace, Spear, Bow, Shield
	2. Tools: Axe (`TLS-1`), Pickaxe (`TLS-2`), Shovel (`TLS-3`)
	3. Armour: Helmet, Chestplate, Leggings, Boots (`EQP-2`)
	4. Accessories: Necklace, Ring, Cape (`EQP-3`)
	5. Materials & products: Stone / Ore, Milk (`ROL-20`), Egg (`ROL-20`), Land Deed (`CLM-2`)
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
