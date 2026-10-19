> Player-facing requirements: [[Features/Objects]]

Files: `resources/item_resource.gd`, `data/items/`, `scripts/items/inventory.gd`, `scripts/items/ground_item.gd`, `scenes/items/ground_item.tscn`

# Items

- [x] `ItemResource`: `display_name`, `icon`, `max_stack` (1 means the item doesn't stack)
- [x] Items are `.tres` files in `data/items/`: `wood.tres` (stacks to 99) and `sword.tres` (doesn't stack), both placeholders without icons
- [x] An item's file path is its identity, the same as species and classes, so it can go into saves and network messages as text
- [x] `ItemResource.from_path(path)` loads an item, or returns null if there is no such file
- [ ] Item categories, weight, durability and quality (open questions in [[Features/Objects]])

# Inventory

- [x] `Inventory` is a `RefCounted` class, not a node, so characters and later chests can share it
- [x] 50 slots by default (`DEFAULT_SLOT_COUNT`). Each slot is `{"item": path, "count": n}`, or an empty Dictionary
- [x] Each slot is its own Dictionary, changed in place by reference, which is why `_init` appends a new `{}` per slot
- [x] `add_item(path, count)` tops up existing stacks first, then fills empty slots, and returns how many didn't fit
- [x] `remove_item(path, count)` is all-or-nothing: if there aren't enough, nothing is removed and it returns false
- [x] `count_item(path)` totals an item across slots
- [x] Counts of 0 or less are rejected, since counts will come from player actions
- [x] `changed` is emitted after every change; the host uses it to send the inventory to its owner (see [[Implementation/Multiplayer#Sync]])
- [x] `save()` lists only filled slots as `{"slot", "item", "count"}`; `load_data()` skips entries that are out of range or empty
- [x] New players start with 10 wood and a sword (`NEW_PLAYER_CHARACTER` in `game_scene.gd`)
- [ ] Removing from a specific slot (needed by the drop action)
- [ ] Shared inventory or storage between players (open question in [[Features/Multiplayer]])

# Ground Items

- [x] `GroundItem` extends `Entity` (see [[Implementation/Characters#Identity]]), so it gets an entity ID and is spawned, despawned, saved and synced like a character
- [x] It stores `item_path` and `count`; `get_kind()` returns `"ground_item"`
- [x] Its sprite is the item's icon, or `icon.svg` if the item has none, scaled to `ICON_SIZE` (32 px). It is set in `_ready`, because `load_data` runs before the node is in the tree
- [x] Ground items go in the `GroundItems` container, which is above `Characters` in the tree, so items draw under characters
- [x] They aren't in the turn order, so they never act and never block movement
- [x] A new world starts with 5 wood at (3, 2) and a sword at (2, 4) (`STARTING_ENTITIES`)
- [ ] Picking up and dropping, as new action types (see [[Implementation/Controls#Action pipeline]])
- [ ] Updating the sprite or count of an item that's already spawned (needed when only part of a pile is picked up)

# Storage, Stations, Building Parts, Tools, Equipment, Currency

Not started.
