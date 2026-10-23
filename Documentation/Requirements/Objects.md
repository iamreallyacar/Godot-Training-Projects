# Items

- `ITM-1` Eating food gives exp to the food's related attribute (see `PRG-3`) - [Medium]
- `ITM-2` Items have a stack limit between 1 (unstackable) and 999 - [Implemented]

# Inventory

- `INV-1` Inventory is limited only by slots (100 slots, see `GSC-4`), with no weight limit - [Implemented]
- `INV-2` Picking up items merges into matching stacks before using empty slots - [Implemented]
- `INV-3` Moving items between inventory or equipment slots costs 0 turns - [Implemented]

# Ground Items

- `GRD-1` Items on the ground sit on a map tile with a stack count - [Implemented]
- `GRD-2` Walking onto a tile with items picks them up automatically without extra turn cost - [Implemented]
- `GRD-3` Clicking your own tile picks up items on that tile, costing one turn - [Implemented]
- `GRD-4` If inventory is full, as much as fits is picked up and the rest stays on the ground - [Implemented]
- `GRD-5` Dropping an item puts it on the player's tile, costing one turn - [Implemented]
- `GRD-6` Dropping an item onto matching items merges stacks up to the stack limit - [Implemented]

# Production Stations

Used by production skills and the [[Requirements/Settlement#Production Queue|production queue]].

- `PST-1` Production stations exist for Crafting, Carpentry, Stonework, Blacksmithing, and Cooking - [Medium]

# Storage

- `STG-1` Chests store items on settlement maps (see [[Requirements/Settlement#Storage]]) - [Medium]

# Settlement Management

- `SMB-1` The Settlement Management Board is an object used to manage the settlement - [Medium]

# Building Parts

- `BLP-1` Walls block movement and vision - [High]
- `BLP-2` Doors can be open (passable) or closed (blocks movement and vision) - [High]
- `BLP-3` Ladders connect map layers (see [[Requirements/Settlement#Ladders]]) - [Medium]

# Tools

- `TLS-1` Axes chop trees - [High]
- `TLS-2` Pickaxes mine rocks - [High]
- `TLS-3` Shovels dig ground - [Medium]

# Equipment

## Equipment Types

- `EQP-1` Weapon types: Sword, Mace, Spear (melee), Bow (ranged), Shield - [Implemented]
- `EQP-2` Armour types: Helmet, Chestplate, Leggings, Boots - [Medium]
- `EQP-3` Accessory types: Necklace, Ring, Cape - [Low]
- `EQP-4` Equipment gives no bonuses to magic or mystical arts - [Low]

## Equipment Slots

- `EQP-5` Dedicated ranged slot for bows, separate from hand slots - [Implemented]
- `EQP-6` Main hand holds melee weapons only - [Implemented]
- `EQP-7` Off hand holds melee weapons or shields - [Implemented]

## Wielding Styles

Each style has its own skill (see `SKL-14`).

- `EQP-8` Two-handed style applies when one hand has a melee weapon and the other is empty - [Medium]
- `EQP-9` Characters can equip a melee weapon in each hand simultaneously - [Implemented]
- `EQP-10` Any melee weapon can be dual wielded, including two spears - [Implemented]
- `EQP-11` Ranged attacks use the ranged slot without swapping weapons - [Implemented]
- `EQP-12` Dual wield style applies combat bonuses when a melee weapon is in each hand (see `SKL-14`) - [Medium]

# Currency

Quest currencies are in `SQS-9`.

- `CUR-1` Moni is the main currency - [Medium]
- `CUR-2` Merchants trade using Moni - [Medium]
