extends Action
class_name DropAction

# Drops some of an inventory slot onto the actor's own tile. Always takes one turn

const TYPE: String = "drop"

# The inventory slot to drop from, and how many items to drop
var slot_index: int
var count: int


# Makes a drop of count items from an inventory slot
func _init(new_slot_index: int = 0, new_count: int = 0) -> void:
	slot_index = new_slot_index
	count = new_count


# Drops are sent as "drop"
func get_type() -> String:
	return TYPE


# The slot must hold at least the number of items being dropped. Checked again before each turn, since the slot may change.
# Nothing can be dropped on the world map
func is_valid(world: World, actor: Character) -> bool:
	return not world.is_world_map and count > 0 and actor.inventory.get_slot_count(slot_index) >= count


# Takes the items out of the slot and lays them on the actor's tile
func perform(world: World, actor: Character) -> bool:
	# Read the item before removing it, since an emptied slot forgets what it held
	var item_id: String = actor.inventory.get_slot_item(slot_index)
	if not actor.inventory.remove_from_slot(slot_index, count):
		push_error("[Actions] Drop passed is_valid but couldn't remove %d from slot %d" % [count, slot_index])
		return true

	# Put the removed items on the ground under the actor
	world.drop_items_at(item_id, count, actor.grid_pos)
	return true


# Adds the slot and count to the network Dictionary
func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["slot"] = slot_index
	data["count"] = count
	return data


# Reads the slot and count from the network. Returns false if either is the wrong type
func load_data(data: Dictionary) -> bool:
	# Slot and count come from the network, so check their types before using them
	if not (data.get("slot") is int and data.get("count") is int):
		return false
	slot_index = data["slot"]
	count = data["count"]
	return true
