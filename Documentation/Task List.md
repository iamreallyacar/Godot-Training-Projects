# Task List

## Agent Task

1. Guide user to complete answering all the questions
2. Inspect code part by part and remove code that conflicts with requirements
3. Restructure code base for a more sustainable and maintainable architecture in the long run, and update architecture.md

## User Tasks

### Graphics

- This section is managed by the user, ignore this section

1. Figure out art development pipeline
2. Texture for map tiles 48 x 48:
	17. Grass Tile
	18. Dirt Tile
3. Texture for world map tiles 48 x 48:
	19. Field
	20. Forest
	21. Home
4. Draw icons 32 x 32 for:
	22. Sword
5. Draw tree and wood
6. Adjust UI
7. Figure out how cultivation fits into the game
8. Additional local map / biome tiles 48 x 48 (currently using placeholder files in res://assets/tiles/):
	23. Mountain Tile (tile_mountain_placeholder.png)
	24. Cave Tile (tile_cave_placeholder.png)
	25. Beach Tile (tile_beach_placeholder.png)
	26. Ocean / Water Tile (tile_ocean_placeholder.png)
	27. Settlement floor / structure foundation tile (tile_foundation_placeholder.png in home_settlement.tscn)
9. Additional world map tiles 48 x 48:
	28. Mountain
	29. Cave / Dungeon entrance
	30. Beach
	31. Ocean
10. Character & creature sprites (currently all sharing character_test_placeholder.png):
	32. Player character sprite / sprite sheet (directional idle / walk)
	33. Hostile enemy sprites
	34. NPC / Townsfolk sprites
	35. Livestock / Pet sprites (Chicken, Cow, Pets)
11. Draw item & equipment icons 32 x 32 (currently missing icons in res://data/items/ or upcoming):
	36. Weapons & shields: Mace, Spear, Bow, Shield
	37. Tools: Axe (TLS-1), Pickaxe (TLS-2), Shovel (TLS-3)
	38. Armour: Helmet, Chestplate, Leggings, Boots (EQP-2)
	39. Accessories: Necklace, Ring, Cape (EQP-3)
	40. Materials & products: Stone / Ore, Milk (ROL-20), Egg (ROL-20), Land Deed (CLM-2)
12. World object & building part sprites:
	41. Harvestable Rock / Ore deposit (for pickaxe mining)
	42. Walls (blocks movement & vision, front 48x54, side 6x96, BLP-1, BLP-8, BLP-9)
	43. Doors (blocks vision, automatic opening, front 48x54, side 6x96, BLP-2, BLP-8, BLP-9)
	44. Ladders (BLP-3, LAD-1)
	45. Storage Chest (STG-1, SST-1)
	46. Settlement Management Board (SMB-1)

## Development

- This section is managed by the user, ignore this section

1. Review AGENTS.md
2. Review all requirement documents
3. Answer all questions

During the development, due to an agent trying to rush features, it ended up making a lot of assumptions which crashed the project and made newer features all come with bugs. Currently, the requirements have been rewritten in a much more simple and specific manner to avoid another catastrophe. However, the code and tests are still in a mess. This happens to give me a good time to rethink my design, so I did with your help. Currently I am using the atk, def, mys, res type of stats design. I initially chose this because I thought the str, dex, per...etc used in Elin was overcomplicated. However, after a bit of searching i understand why Elin chose that design. In a simplistic design like my one, players can hyper specialize and ignore stats they don't use. That's not exactly what I want, it makes the game too straightforward and boring. I want to consider other design similar to Elin's and the D&D's STR, DEX, CON, INT, WIS, CHA. For reference, Elin uses STR, END, DEX, PER, LER, WIL, MAG, CHA, LUC, SPD. I want you to help me explore my options.

Inspect Questions which has the list of questions the user is about to answer.

Your task is to search requirements in the small chance that any of these questions have actually already been fully answered. If a question is only partially, vaguely, or not answered, leave the question as is.

Items data and specific entity entries should be somehow written outside in a separate area that the agent wouldn't run across to avoid context bloat? Expect hundreds to thousands of entries just for items alone. Due to being mechanically heavy, need to code in a way where old features don't break when new ones are added.
