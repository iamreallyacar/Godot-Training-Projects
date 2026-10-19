> How this is built: [[Implementation/Objects]]

- Food has a related attribute and gives it exp when eaten (see [[Features/Characters#Progression]])
- Items define a maximum stack count (1 for unstackable items, up to 999); adding items fills existing matching stacks before taking new slots
- Inventory is limited by slot count only (50 slots, see [[Features/User Interface#HUD Elements]]), with no weight restrictions
- Ground items exist as physical world entities placed on map tiles, holding an item and a count

- Which item categories exist besides those below: food, potions, materials, seeds, manuals, quest items?
- Do items have durability or quality? Are there extra containers like bags?
- How is food tied to attributes: one attribute per food? What stops a player from eating non-stop to level a stat (hunger limit, diminishing returns)?
- What do world objects like trees, rocks, ore veins and bushes look like, and where do farm plots, crops, seeds and animal pens fit in?
- Are beds and furniture planned? Sleep is a survival stat, so what do beds do?

# Production Stations

Used by production skills and the [[Features/Settlement#Production Queue|production queue]].

- Crafting station
- Carpentry station
- Stonework station
- Blacksmith station
- Cooking station

- What does each station make? Could you list a few example recipes per station?
- Do stations have tiers or quality that limit what can be made?
- How big is a station on the grid, and can more than one NPC use it?

# Storage

- Chest

- How many slots does a chest have? Are there other containers like shelves, barrels or a fridge for food?

# Settlement Management

- Settlement Management Board

- What can the board do: assign residents, show statistics, set policies, set the production queue?
- Can there be more than one, and can every player in multiplayer use it?

# Building Parts

- Wall
- Door
- Ladder (see [[Features/Settlement#Ladders]])

- Are there floors, roofs and windows as separate parts? What are the materials?
- Do walls and doors have HP? Can enemies break them, and can doors be locked?

# Tools

- Axe
- Pickaxe
- Shovel

- Are tools required for Chopping, Mining and Digging, or do they just make them faster? Do they wear out or have quality?
- Is there a fishing rod, hoe or hammer, and are those in the plan?

# Equipment

- Sword
- Shield
- Staff (used for magic spells)
- A weapon type for mystical arts is planned (undecided yet)
- Helmet
- Chest plate
- Leggings
- Boots
- Necklace
- Ring
- Cape

- Where are bows and other ranged weapons, and ammunition? How do weapon slots work: main hand, off hand, two-handed taking both?
- How do the species slots (head, body, legs, feet) match necklace, ring and cape?
- What do equipment pieces give: stats, traits, skills, set bonuses? Do items have rarity, enchantments or random affixes, and do monsters drop loot?
- Do items wear out or break?

# Currency

- Moni

- Where does money come from: selling, quests, loot, settlement income? Who buys and sells, and what are shops like (merchants, slave traders)?
