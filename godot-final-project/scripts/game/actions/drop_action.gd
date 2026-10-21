extends Action
class_name DropAction

# Drops some of an inventory slot onto the actor's own tile. Always takes one turn

const TYPE: String = "drop"

var slot_index: int
var count: int


func _init(new_slot_index: int = 0, new_count: int = 0) -> void:
	slot_index = new_slot_index
	count = new_count


func get_type() -> String:
	return TYPE


# The slot must hold at least the number of items being dropped. Checked again before each turn, since the slot may change.
# Nothing can be dropped on the world map
func is_valid(world: World, actor: Character) -> bool:
	return not world.is_world_map and count > 0 and actor.inventory.get_slot_count(slot_index) >= count


func perform(world: World, actor: Character) -> bool:
	# Read the item before removing it, since an emptied slot forgets what it held
	var item_path: String = actor.inventory.get_slot_item(slot_index)
	if not actor.inventory.remove_from_slot(slot_index, count):
		push_error("[Actions] Drop passed is_valid but couldn't remove %d from slot %d" % [count, slot_index])
		return true

	world.drop_items_at(item_path, count, actor.grid_pos)
	return true


func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["slot"] = slot_index
	data["count"] = count
	return data


func load_data(data: Dictionary) -> bool:
	# Slot and count come from the network, so check their types before using them
	if not (data.get("slot") is int and data.get("count") is int):
		return false
	slot_index = data["slot"]
	count = data["count"]
	return true
