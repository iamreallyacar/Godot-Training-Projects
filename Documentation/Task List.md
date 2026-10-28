# Task List

## Agent Task

1. List all the uninspected files here below
2. Inspect each file and ensure that the requirements are written clearly and neatly. List of uninspected files:
	1. File 1
	2. File 2
3. Make a table of content for the requirement files and put it somewhere
4. Inspect code part by part to identify code that isn't written as a requirement
5. Simplify code base

## User Tasks

### Graphics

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

1. Story Writing
2. Find out how Skills -> Stats -> Hit in Elin
3. Find out how Class -> Stats in Elin

During the development, due to an agent trying to rush features, it ended up making a lot of assumptions which crashed the project and made newer features all come with bugs. Currently, the requirements are being rewritten in a much more simple and specific manner to avoid another catastrophe. However, the code and tests are still in a mess. The user is considering implementing spec driven development for future workflows and test driven development for testing to ensure accurate and high quality implementation.

Items data and specific entity entries should be somehow written outside in a separate area that the agent wouldn't run across to avoid context bloat? Expect hundreds to thousands of entries just for items alone. Due to being mechanically heavy, need to code in a way where old features don't break when new ones are added.