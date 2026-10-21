# Items

- `ITM-1` Food has a related attribute and gives it exp when eaten (see [[Features/Characters#Progression]])
- `ITM-2` Items define a maximum stack count (1 for unstackable items, up to 999) - [Implemented]

# Inventory

- `INV-1` Inventory is limited by slot count only (100 slots, see [[Features/User Interface#HUD Elements]]), with no weight restrictions - [Implemented]
- `INV-2` Adding items fills existing matching stacks before taking new slots - [Implemented]

# Ground Items

- `GRD-1` Ground items exist as physical world entities placed on map tiles, holding an item and a count - [Implemented]
- `GRD-2` Walking onto a tile with an item picks it up automatically, at no extra time beyond the step itself - [Implemented]
- `GRD-3` Clicking your own tile picks up the item you're standing on, which costs one turn - [Implemented]
- `GRD-4` If the whole pile doesn't fit in the inventory, what fits is picked up and the rest stays on the ground - [Implemented]
- `GRD-5` Dropping items from an inventory slot puts them on your own tile and costs one turn. They join a pile of the same item if one is already there - [Implemented]

# Production Stations

Used by production skills and the [[Features/Settlement#Production Queue|production queue]].

- `PST-1` Production stations: Crafting, Carpentry, Stonework, Blacksmith and Cooking

# Storage

- `STG-1` Chest

# Settlement Management

- `SMB-1` Settlement Management Board

# Building Parts

- `BLP-1` Wall
- `BLP-2` Door
- `BLP-3` Ladder (see [[Features/Settlement#Ladders]])

# Tools

- `TLS-1` Axe
- `TLS-2` Pickaxe
- `TLS-3` Shovel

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

# Currency

- `CUR-1` Moni
