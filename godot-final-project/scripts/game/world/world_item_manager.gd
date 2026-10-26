extends RefCounted
class_name WorldItemManager

# Manages ground item tracking, dropping, stack merging, and inventory pickup.

var world: World


# Initializes the item manager with a World reference
func _init(p_world: World) -> void:
	world = p_world


# Returns every ground item on a tile
func get_ground_items_at(tile: Vector2i) -> Array[GroundItem]:
	var found: Array[GroundItem] = []
	# Iterate all world entities to locate ground items on this tile
	for entity: Entity in world.entities.values():
		var ground_item := entity as GroundItem
		if ground_item and ground_item.grid_pos == tile:
			found.append(ground_item)
	return found


# Host: moves the items on a tile into the actor's inventory, leaving behind what doesn't fit
func pick_up_items_at(actor: Character, tile: Vector2i) -> void:
	# found is a separate Array, so despawning inside the loop is safe
	for ground_item in get_ground_items_at(tile):
		var left_over: int = actor.inventory.add_item(ground_item.item_id, ground_item.count)
		if left_over == 0:
			world.despawn_entity(ground_item.entity_id)
		elif left_over < ground_item.count:
			set_ground_item_count(ground_item, left_over)


# Returns how many of an item fit in one ground stack
func get_item_max_stack(item_id: String) -> int:
	var item: ItemResource = GameData.get_item(item_id)
	if item == null:
		push_warning("[World] Unknown item %s, defaulting stack limit to 1" % item_id)
		return 1
	return item.max_stack


# Host: puts items on a tile, merging into matching piles up to the stack limit (GRD-6, ITM-2)
func drop_items_at(item_id: String, count: int, tile: Vector2i) -> void:
	if count <= 0:
		return

	# Look up the stack limit for this item
	var max_stack: int = get_item_max_stack(item_id)
	var remaining: int = count

	# 1. Top up existing ground stacks of this item up to the stack limit
	for ground_item in get_ground_items_at(tile):
		if remaining <= 0:
			break
		if ground_item.item_id == item_id and ground_item.count < max_stack:
			var added: int = mini(remaining, max_stack - ground_item.count)
			set_ground_item_count(ground_item, ground_item.count + added)
			remaining -= added

	# 2. Put any remaining items into new ground stack(s) capped at max_stack
	while remaining > 0:
		var spawn_count: int = mini(remaining, max_stack)
		world.spawn_entity({
			"kind": GroundItem.KIND,
			"item": item_id,
			"count": spawn_count,
			"grid_x": tile.x,
			"grid_y": tile.y,
		})
		remaining -= spawn_count


# Host: changes a pile's count here and on every client
func set_ground_item_count(ground_item: GroundItem, new_count: int) -> void:
	ground_item.set_count(new_count)
	world._send_to_map_peers(world._client_set_ground_item_count, [ground_item.entity_id, new_count])
