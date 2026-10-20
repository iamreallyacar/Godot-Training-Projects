> Player-facing requirements: [[Features/Objects]]

Files: `resources/item_resource.gd`, `data/items/`, `scripts/items/inventory.gd`, `scripts/items/ground_item.gd`, `scenes/items/ground_item.tscn`

# Items

- [x] `ITM-2` `ItemResource` with `max_stack`; items are `.tres` files in `data/items/`
- [ ] `ITM-1` Food names the attribute it gives exp to, and grants it when eaten
- [ ] Item categories, weight, durability and quality (see [[Open Questions#Objects]])
- Notes:
  - An item's file path is its identity, like species and classes, so it can go in saves and network messages as text
  - `wood.tres` and `sword.tres` are placeholders without icons

# Inventory

- [x] `INV-1` 100 slots, no weight limit
- [x] `INV-2` `add_item` tops up existing stacks first, then empty slots, and returns how many didn't fit
- [ ] Shared inventory or storage between players (see [[Open Questions#Multiplayer]])
- Notes:
  - `Inventory` is a `RefCounted`, not a node, so characters and chests can share it
  - `remove_item` and `remove_from_slot` are all-or-nothing, and counts of 0 or less are rejected, since counts come from player actions
  - The host sends the inventory to its owner whenever `changed` fires (see [[Implementation/Multiplayer#Sync]])
  - Each slot is its own Dictionary changed in place, so `_init` appends a new `{}` per slot rather than reusing one

# Ground Items

- [x] `GRD-1` `GroundItem` extends `Entity` (see [[Implementation/Characters#Identity]]), so it is spawned, saved and synced like a character. It is not in the turn order
- [x] `GRD-2` After each step of a `MoveAction`, items on the new tile go into the actor's inventory for no extra energy. Only players pick up while walking, so NPCs don't sweep up items
- [x] `GRD-3` `PickUpAction` picks up from the actor's own tile for one turn. It takes no tile, so a client can't pick up from somewhere else
- [x] `GRD-4` The part that doesn't fit stays on the ground; the pile despawns if nothing is left
- [x] `GRD-5` `DropAction` removes `count` from slot `slot_index` and puts it on the actor's own tile for one turn, joining a pile of the same item if there is one. Its `is_valid` runs on submit and again as `can_progress`, so a slot that changed in between ends the action without passing time
- Notes:
  - Several piles can share a tile (dropping a different item), so pickup takes every pile on the tile
  - Piles on the ground have no stack limit
  - The icon never changes after spawning. A new world starts with piles in `STARTING_ENTITIES`
  - Ground items live in the `GroundItems` container before `Characters` in the tree, so items draw under characters

# Production Stations

- [ ] `PST-1` Crafting, Carpentry, Stonework, Blacksmith and Cooking stations

# Storage

- [ ] `STG-1` Chest container that reuses `Inventory`

# Settlement Management

- [ ] `SMB-1` Settlement Management Board object

# Building Parts

- [ ] `BLP-1` Wall
- [ ] `BLP-2` Door
- [ ] `BLP-3` Ladder (see [[Implementation/Settlement#Ladders]])

# Tools

- [ ] `TLS-1` Axe
- [ ] `TLS-2` Pickaxe
- [ ] `TLS-3` Shovel

# Equipment

- [ ] `EQP-1` Sword, Mace, Spear, Shield and Bow
- [ ] `EQP-3` Helmet, Chest plate, Leggings and Boots
- [ ] `EQP-4` Necklace, Ring and Cape
- [ ] `EQP-5` Ranged slot in every species slot list, separate from the hands. Ranged attacks read the weapon in it (see [[Implementation/Controls#Combat]])
- [ ] `EQP-6` Main hand slot that rejects anything but melee weapons
- [ ] `EQP-7` Off hand slot that accepts melee weapons or a shield
- [ ] `EQP-8` No equipment stat bonuses to Mys or SP
- [ ] `EQP-9` Two-handed state when one hand holds a melee weapon and the other is empty
- [ ] `EQP-10` Dual wield state when both hands hold melee weapons, with no restriction on weapon type

# Currency

- [ ] `CUR-1` Moni currency
