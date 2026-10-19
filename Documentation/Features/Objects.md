> How this is built: [[Implementation/Objects]]

# Items

- `ITM-1` Food has a related attribute and gives it exp when eaten (see [[Features/Characters#Progression]])
- `ITM-2` Items define a maximum stack count (1 for unstackable items, up to 999)

- Which item categories exist besides those below: food, potions, materials, seeds, manuals, quest items?
- Do items have durability or quality? Are there extra containers like bags?
- How is food tied to attributes: one attribute per food? What stops a player from eating non-stop to level a stat (hunger limit, diminishing returns)?
- What do world objects like trees, rocks, ore veins and bushes look like, and where do farm plots, crops, seeds and animal pens fit in?
- Are beds and furniture planned? Sleep is a survival stat, so what do beds do?

# Inventory

- `INV-1` Inventory is limited by slot count only (100 slots, see [[Features/User Interface#HUD Elements]]), with no weight restrictions
- `INV-2` Adding items fills existing matching stacks before taking new slots

# Ground Items

- `GRD-1` Ground items exist as physical world entities placed on map tiles, holding an item and a count
- `GRD-2` Walking onto a tile with an item picks it up automatically, at no extra time beyond the step itself
- `GRD-3` Clicking your own tile picks up the item you're standing on, which costs one turn
- `GRD-4` If the whole pile doesn't fit in the inventory, what fits is picked up and the rest stays on the ground
- `GRD-5` Dropping items from an inventory slot puts them on your own tile and costs one turn. They join a pile of the same item if one is already there

# Production Stations

Used by production skills and the [[Features/Settlement#Production Queue|production queue]].

- `PST-1` Production stations: Crafting, Carpentry, Stonework, Blacksmith and Cooking

- What does each station make? Could you list a few example recipes per station?
- Do stations have tiers or quality that limit what can be made?
- How big is a station on the grid, and can more than one NPC use it?

# Storage

- `STG-1` Chest

- How many slots does a chest have? Are there other containers like shelves, barrels or a fridge for food?

# Settlement Management

- `SMB-1` Settlement Management Board

- What can the board do: assign residents, show statistics, set policies, set the production queue?
- Can there be more than one, and can every player in multiplayer use it?

# Building Parts

- `BLP-1` Wall
- `BLP-2` Door
- `BLP-3` Ladder (see [[Features/Settlement#Ladders]])

- Are there floors, roofs and windows as separate parts? What are the materials?
- Do walls and doors have HP? Can enemies break them, and can doors be locked?

# Tools

- `TLS-1` Axe
- `TLS-2` Pickaxe
- `TLS-3` Shovel

- Are tools required for Chopping, Mining and Digging, or do they just make them faster? Do they wear out or have quality?
- Is there a fishing rod, hoe or hammer, and are those in the plan?

# Equipment

- `EQP-1` Weapons: Sword, Mace, Spear (melee), Bow (ranged), Shield
- `EQP-3` Armour: Helmet, Chest plate, Leggings, Boots
- `EQP-4` Accessories: Necklace, Ring, Cape
- `EQP-5` Ranged slot: a dedicated slot, separate from the hands, that holds the ranged weapon (a Bow). Ranged attacks use it, so a character holding two swords can still shoot without swapping gear
- `EQP-6` Main hand accepts only melee weapons
- `EQP-7` Off hand accepts melee weapons or a shield
- `EQP-8` No gear helps with magic for now
- `EQP-9` Two-handed means equipping a melee weapon in one hand and leaving the other hand empty
- `EQP-10` Dual wield means equipping a melee weapon in each hand. Any melee weapon can be dual wielded, including two spears

- What other ranged weapons are planned?
- How do the species slots (head, body, legs, feet) match necklace, ring, cape and the ranged slot?
- What do equipment pieces give: stats, traits, skills, set bonuses? Do items have rarity, enchantments or random affixes, and do monsters drop loot?
- Do items wear out or break?

# Currency

- `CUR-1` Moni

- Where does money come from: selling, quests, loot, settlement income? Who buys and sells, and what are shops like (merchants, slave traders)?
