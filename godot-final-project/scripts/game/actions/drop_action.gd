extends Action
class_name DropAction

# Drops some of an inventory slot onto the actor's own tile. Always takes one turn

const TYPE: String = "drop"

# The inventory slot to drop from (or -1 if dropping directly), how many items to drop, and item id if direct
var slot_index: int
var count: int
var item_id: String


# Makes a drop of count items from an inventory slot, or directly by item id
func _init(new_slot_index: int = 0, new_count: int = 0, new_item_id: String = "") -> void:
	slot_index = new_slot_index
	count = new_count
	item_id = new_item_id


# Drops are sent as "drop"
func get_type() -> String:
	return TYPE


# The drop must have count > 0 and either a valid slot holding enough items or a non-empty item id.
# Nothing can be dropped on the world map
func is_valid(world: World, actor: Character) -> bool:
	if world.is_world_map or count <= 0:
		return false
	if slot_index >= 0:
		return actor.inventory.get_slot_count(slot_index) >= count
	return not item_id.is_empty()


# Takes the items out of the slot (if from slot) and lays them on the actor's tile
func perform(world: World, actor: Character) -> bool:
	var dropped_item_id: String = item_id

	# Read the item from slot before removing it if dropping from inventory
	if slot_index >= 0:
		dropped_item_id = actor.inventory.get_slot_item(slot_index)
		if not actor.inventory.remove_from_slot(slot_index, count):
			push_error("[Actions] Drop passed is_valid but couldn't remove %d from slot %d" % [count, slot_index])
			return true

	# Put the removed items on the ground under the actor
	world.drop_items_at(dropped_item_id, count, actor.grid_pos)
	return true


# Adds the slot, count, and optional item_id to the network Dictionary
func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["slot"] = slot_index
	data["count"] = count
	if not item_id.is_empty():
		data["item_id"] = item_id
	return data


# Reads the slot, count, and optional item_id from the network. Returns false if either is the wrong type
func load_data(data: Dictionary) -> bool:
	# Slot and count come from the network, so check their types before using them
	if not (data.get("slot") is int and data.get("count") is int):
		return false
	slot_index = data["slot"]
	count = data["count"]
	item_id = SaveReader.read_string(data, "item_id", "", "DropAction")
	return true
