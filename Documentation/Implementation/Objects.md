> Player-facing requirements: [[Features/Objects]]

Files: `resources/item_resource.gd`, `data/items/`, `scripts/items/inventory.gd`, `scripts/items/ground_item.gd`, `scenes/items/ground_item.tscn`

# Items

- [x] `ItemResource`: `display_name`, `icon`, `max_stack` (1 means the item doesn't stack)
- [x] Items are `.tres` files in `data/items/`: `wood.tres` (stacks to 999) and `sword.tres` (doesn't stack), both placeholders without icons
- [x] An item's file path is its identity, the same as species and classes, so it can go into saves and network messages as text
- [x] `ItemResource.from_path(path)` loads an item, or returns null if there is no such file
- [ ] `ITM-1` Food names the attribute it gives exp to, and grants it when eaten
- [x] `ITM-2` `max_stack` per item
- [ ] Item categories, weight, durability and quality (open questions in [[Features/Objects]])

# Inventory

- [x] `INV-1` 100 slots by default (`DEFAULT_SLOT_COUNT`) with no weight limit. Each slot is `{"item": path, "count": n}`, or an empty Dictionary
- [x] `INV-2` `add_item(path, count)` tops up existing stacks first, then fills empty slots, and returns how many didn't fit
- [x] `Inventory` is a `RefCounted` class, not a node, so characters and later chests can share it
- [x] Each slot is its own Dictionary, changed in place by reference, which is why `_init` appends a new `{}` per slot
- [x] `remove_item(path, count)` is all-or-nothing: if there aren't enough, nothing is removed and it returns false
- [x] `count_item(path)` totals an item across slots
- [x] Counts of 0 or less are rejected, since counts will come from player actions
- [x] `changed` is emitted after every change; the host uses it to send the inventory to its owner (see [[Implementation/Multiplayer#Sync]])
- [x] `save()` lists only filled slots as `{"slot", "item", "count"}`; `load_data()` skips entries that are out of range or empty
- [x] New players start with 10 wood and a sword (`NEW_PLAYER_CHARACTER` in `game_scene.gd`)
- [x] `remove_from_slot(index, count)` is all-or-nothing like `remove_item`, and empties the slot when it reaches 0
- [x] `get_slot_item(index)` and `get_slot_count(index)` read one slot, returning `""` and 0 for an empty or out-of-range slot
- [ ] Shared inventory or storage between players (open question in [[Features/Multiplayer]])

# Ground Items

- [x] `GRD-1` `GroundItem` extends `Entity` (see [[Implementation/Characters#Identity]]), so it gets an entity ID and is spawned, despawned, saved and synced like a character
- [x] It stores `item_path` and `count`; `get_kind()` returns `"ground_item"`
- [x] Its sprite is `ItemResource.get_display_icon()`: the item's icon, or `icon.svg` if it has none, scaled to `ICON_SIZE` (32 px). It is set in `_ready`, because `load_data` runs before the node is in the tree
- [x] Ground items go in the `GroundItems` container, which is above `Characters` in the tree, so items draw under characters
- [x] They aren't in the turn order, so they never act and never block movement
- [x] A new world starts with 5 wood at (3, 2) and a sword at (2, 4) (`STARTING_ENTITIES`)
- [x] `GRD-2` After each step in `_perform_move`, items on the new tile are added to the actor's inventory without consuming extra energy. Only players pick up while walking, so NPCs don't sweep up items
- [x] `GRD-3` `Actions.PICK_UP` (`_perform_pick_up`) picks up from the actor's own tile, consuming one action's worth of energy. It takes no tile, so a client can't pick up from somewhere else (see [[Implementation/Controls#Action pipeline]])
- [x] `GRD-4` `add_item` returns what didn't fit; the ground item keeps that count, or despawns if it's 0. If nothing fits, the pile is left unchanged
- [x] `_pick_up_items_at(actor, tile)` is shared by both ways of picking up. It picks up every pile on the tile (`_get_ground_items_at`), since dropping can put several on one tile
- [x] `set_count()` changes the count of a spawned item; the host calls it through `_set_ground_item_count`, which also tells clients. The icon never changes
- [x] `CountLabel` shows the count when it's above 1. `set_count` only updates it once the node is ready; `_ready` shows the count loaded before that
- [x] `GRD-5` `Actions.DROP` (`_perform_drop`) removes `count` items from inventory slot `slot` and puts them on the actor's own tile, consuming one action's worth of energy. Like picking up, it takes no tile
- [x] `_drop_items_at(item_path, count, tile)` adds to a pile of the same item on the tile through `_set_ground_item_count`, or spawns a new pile. Piles on the ground have no stack limit
- [x] `_can_drop` checks the slot holds at least `count`. It runs on submit and again in `_can_progress`, so a slot that changed before the turn ends the action without passing time
- [x] The inventory window sends drop actions (see [[Implementation/User Interface#HUD Elements]])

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
