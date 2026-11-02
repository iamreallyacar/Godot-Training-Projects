# Tools

- Each tool kind is a tag; the tool kinds are Axe, Pickaxe, Shovel, Hoe, Scythe, Fishing Rod and Hammer
- An item with several tool kind tags works as each of them
- Specific tools and harvest outputs are content
- Tools are held from the tool belt or the inventory (see [[Requirements/Inventory#Tool Belt]])
- Holding a tool does not use a hand slot
- Tools have infinite durability
- Tools do not break or degrade from use
- Natural resources are trees, rocks and ore deposits
- Natural resources are objects with the Harvestable and Obstacle tags
- [Provisional] Nothing can stand on the tile of an object with the Obstacle tag
- The Harvestable tag names the tool kind it needs and its output
- Natural resources cannot be picked up by hand
- Natural resources need the matching tool to be harvested
- Harvesting a natural resource takes 3 turns
- Harvesting removes the obstacle
- Harvesting removes the harvested object; the tile stays as it is
- Resources collected with tools go into the player's inventory
- Excess resources drop onto the player's tile

## Farming

- Digging a grass tile with a shovel turns it into a dirt tile
- Digging takes 3 turns
- A hoe can only till dirt tiles
- Tilling takes 3 turns
- A seed can only be planted on tilled ground
- Planting a seed takes 1 turn
- Wild and farmed crops can be harvested with any tool or with no tool
- Harvesting a crop trains the Farming skill
- Harvesting a wild crop with a scythe gives only seeds
- Harvesting a wild crop without a scythe gives the crop and no seeds
- Harvesting a farmed crop with a scythe gives only seeds
- [Provisional] A planted seed becomes a crop 3 days after planting, counted on the world clock even while its map is frozen

## Fishing

- [Provisional] Fishing a water tile takes 3 turns
- [Provisional] Catch Chance is `min(95, 50 + curve(floor(WIL / 3) + Fishing Skill, 50, 25))`
- [Provisional] The action catches something if `rnd(100) < Catch Chance`

## Tool Catalog

The Target and Output columns are content, to be moved to content data.

| Tool | Target | Output | Trained Skill |
| :--- | :--- | :--- | :--- |
| **Axe** | Trees, wooden stumps | Wood logs, branches | Carpentry |
| **Pickaxe** | Rocks, stone walls, ore veins | Stone, ore, minerals | Mining |
| **Shovel** | Soil, mud, sand tiles | Dirt, clay, sand | Digging |
| **Hoe** | Dirt tiles | Tilled ground | Farming |
| **Scythe** | Wild and farmed crops | Seeds | Farming |
| **Fishing Rod** | Water tiles | [?] | Fishing |
| **Hammer** | Placed furniture, walls and doors | Component materials (see [[Requirements/Settlement#Retrieving Structures]]) | None |
