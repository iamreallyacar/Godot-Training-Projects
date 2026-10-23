# Items

- `ITM-1` Each food has a related attribute (eating it gives that attribute exp, see `PRG-3`) - [Medium]
- `ITM-2` Items define a maximum stack count (1 for unstackable items, up to 999) - [Implemented]

# Inventory

- `INV-1` Inventory is limited by slot count only (100 slots, see `GSC-4`), with no weight restrictions - [Implemented]
- `INV-2` Adding items fills existing matching stacks before taking new slots - [Implemented]
- `INV-3` Moving items between inventory slots or equipment slots costs no turns - [Implemented]

# Ground Items

- `GRD-1` Ground items exist as physical world entities placed on map tiles, holding an item and a count - [Implemented]
- `GRD-2` Walking onto a tile with an item picks it up automatically, at no extra time beyond the step itself - [Implemented]
- `GRD-3` Clicking your own tile picks up the item you're standing on, which costs one turn - [Implemented]
- `GRD-4` If the whole pile doesn't fit in the inventory, what fits is picked up and the rest stays on the ground - [Implemented]
- `GRD-5` Dropping items from an inventory slot puts them on your own tile and costs one turn - [Implemented]
- `GRD-6` Dropped items join a pile of the same item if one is already on the tile - [Implemented]

# Production Stations

Used by production skills and the [[Features/Settlement#Production Queue|production queue]].

- `PST-1` Production stations: Crafting, Carpentry, Stonework, Blacksmith and Cooking - [Medium]

# Storage

- `STG-1` Chest (its settings are in [[Features/Settlement#Storage]]) - [Medium]

# Settlement Management

- `SMB-1` Settlement Management Board - [Medium]

# Building Parts

- `BLP-1` Wall - [High]
- `BLP-2` Door - [High]
- `BLP-3` Ladder (see [[Features/Settlement#Ladders]]) - [Medium]

# Tools

- `TLS-1` Axe - [High]
- `TLS-2` Pickaxe - [High]
- `TLS-3` Shovel - [Medium]

# Equipment

## Equipment Types

- `EQP-1` Weapons: Sword, Mace, Spear (melee), Bow (ranged), Shield - [Implemented]
- `EQP-3` Armour: Helmet, Chest plate, Leggings, Boots - [Medium]
- `EQP-4` Accessories: Necklace, Ring, Cape - [Low]
- `EQP-8` No gear helps with magic for now - [Low]

## Equipment Slots

- `EQP-5` Ranged slot: a dedicated slot, separate from the hands, that holds the ranged weapon (a Bow) - [Implemented]
- `EQP-11` Ranged attacks use the ranged slot, so a character holding two swords can still shoot without swapping gear - [Implemented]
- `EQP-6` Main hand accepts only melee weapons - [Implemented]
- `EQP-7` Off hand accepts melee weapons or a shield - [Implemented]

## Wielding Styles

Each style has its own skill (see `SKL-12`).

- `EQP-9` Two-handed means equipping a melee weapon in one hand and leaving the other hand empty - [Medium]
- `EQP-10` Dual wield means equipping a melee weapon in each hand - [Implemented]
- `EQP-12` Any melee weapon can be dual wielded, including two spears - [Implemented]

# Currency

There are many currencies. Quest currencies are in `SQS-12`.

- `CUR-1` Moni is the general currency - [Medium]
- `CUR-2` Most merchants trade in Moni - [Medium]
