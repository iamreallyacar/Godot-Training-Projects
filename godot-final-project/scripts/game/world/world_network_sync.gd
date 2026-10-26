extends RefCounted
class_name WorldNetworkSync

# Handles multiplayer network synchronization, client-host RPC coordination, and item conservation validation for World.

var world: World

# Flag set while loading host data onto a client, to avoid echoing the same data back
var suppress_host_sync: bool = false

# Flag set while host applies client-sent inventory, to avoid echoing back to sender
var applying_client_sync: bool = false


# Initializes the network sync manager with a World reference
func _init(p_world: World) -> void:
	world = p_world


# Host: calls a client RPC on every other computer whose player is on this map
func send_to_map_peers(method: Callable, args: Array) -> void:
	if not (world.is_inside_tree() and world.multiplayer):
		return
	for slot in world.players:
		var peer_id: int = Network.get_peer_id(slot)
		if peer_id != 0 and peer_id != world.multiplayer.get_unique_id():
			method.bindv(args).rpc_id(peer_id)


# Host: calls a client RPC on every computer on this map except the excluded peer and the host
func send_to_map_peers_except(excluded_peer_id: int, method: Callable, args: Array) -> void:
	# Ignore if map is leaving the tree or multiplayer is uninitialized
	if not (world.is_inside_tree() and world.multiplayer):
		return

	# Forward to all map peers other than the sender and the local host
	for slot in world.players:
		var peer_id: int = Network.get_peer_id(slot)
		if peer_id != 0 and peer_id != world.multiplayer.get_unique_id() and peer_id != excluded_peer_id:
			method.bindv(args).rpc_id(peer_id)


# Host: sends a character's new HP to the players on this map
func on_character_hp_changed(hp: int, _max_hp: int, character: Character) -> void:
	send_to_map_peers(world._client_set_hp, [character.entity_id, hp])


# Host: sends a character's active tool to the players on this map
func on_character_active_tool_changed(tool_id: String, character: Character) -> void:
	# Avoid broadcasting echoed changes while applying client sync
	if applying_client_sync:
		return
	send_to_map_peers(world._client_set_active_tool, [character.entity_id, tool_id])


# Host: sends a character's carried furniture to the players on this map
func on_character_carried_furniture_changed(furniture_id: String, character: Character) -> void:
	# Avoid broadcasting echoed changes while applying client sync
	if applying_client_sync:
		return
	send_to_map_peers(world._client_set_carried_furniture, [character.entity_id, furniture_id])


# Host: sends a player's changed inventory to that player
func on_character_inventory_changed(character: Character) -> void:
	if applying_client_sync:
		return
	if not character.is_player:
		return
	# The host's own inventory is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id == 0 or peer_id == world.multiplayer.get_unique_id():
		return
	world._client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())


# Host: sends a player's changed equipment to that player
func on_character_equipment_changed(character: Character) -> void:
	if applying_client_sync:
		return
	if not character.is_player:
		return
	# The host's own equipment is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id == 0 or peer_id == world.multiplayer.get_unique_id():
		return
	world._client_receive_equipment.rpc_id(peer_id, character.entity_id, character.equipment.save())


# Client: creates an entity the host spawned
func client_spawn_entity(data: Dictionary, entity_id: int) -> void:
	# A map that has left the scene tree is being replaced, so the entity would land on a map nobody sees (BUG-6)
	if not world.is_inside_tree():
		push_error("[Sync] Spawn of %s #%d reached map %s after it was removed (players here: %s)" % [
			SaveReader.read_string(data, "kind", "?", "Entity"), entity_id, world.map_id, world.players.keys()])
		return
	world.spawn_entity(data, entity_id)


# Client: removes an entity the host despawned
func client_despawn_entity(entity_id: int) -> void:
	if not world.entities.has(entity_id):
		report_desync(entity_id, "despawn")
		return
	world.despawn_entity(entity_id)


# Client: walks an actor onto a tile to follow the host's move
func client_move_character(entity_id: int, tile: Vector2i, duration: float = -1.0) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "move")
		return
	character.move_to_tile(tile, duration)


# Client: changes a pile's count to match the host
func client_set_ground_item_count(entity_id: int, new_count: int) -> void:
	var ground_item := world._get_entity(entity_id) as GroundItem
	if ground_item == null:
		report_desync(entity_id, "ground item count")
		return
	ground_item.set_count(new_count)


# Client: sets a character's HP to the host's value
func client_set_hp(entity_id: int, hp: int) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "HP")
		return
	character.set_hp(hp)


# Client: replaces a character's inventory with the host's copy
func client_receive_inventory(entity_id: int, inventory_data: Array) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "inventory")
		return

	# Load host inventory data without echoing back to host
	suppress_host_sync = true
	character.inventory.load_data(inventory_data)
	suppress_host_sync = false


# Client: replaces a character's equipment with the host's copy
func client_receive_equipment(entity_id: int, equipment_data: Dictionary) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "equipment")
		return

	# Load host equipment data without echoing back to host
	suppress_host_sync = true
	character.equipment.load_data(equipment_data)
	suppress_host_sync = false


# Client: the host sent an update for an entity this computer doesn't have, so host and client disagree about the map
func report_desync(entity_id: int, update: String) -> void:
	push_error("[Sync] %s update for entity #%d, which isn't on this client's %s" % [update, entity_id, world.map_id])


# Client: sets a character's team to the host's value
func client_set_team(entity_id: int, new_team: int) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "team")
		return

	# Check that the received team is a valid team value
	if not Character.Team.values().has(new_team):
		push_warning("[Sync] Client: unknown team %d received from host" % new_team)
		return

	character.set_team(new_team as Character.Team)


# Client: sets a character's carried furniture to the host's value
func client_set_carried_furniture(entity_id: int, item_id: String) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "carried_furniture")
		return

	# Load host carried furniture data without echoing back to host
	suppress_host_sync = true
	if item_id.is_empty():
		character.clear_carried_furniture()
	else:
		character.carry_furniture(item_id)
	suppress_host_sync = false


# Client: sets a character's active tool to the host's value
func client_set_active_tool(entity_id: int, tool_id: String) -> void:
	var character := world._get_entity(entity_id) as Character
	if character == null:
		report_desync(entity_id, "active_tool")
		return

	# Load host active tool data without echoing back to host
	suppress_host_sync = true
	if tool_id.is_empty():
		character.holster_tool()
	else:
		character.hold_tool(tool_id)
	suppress_host_sync = false


# Client: receives a message logged by the host
func client_log_message(text: String) -> void:
	world.message_logged.emit(text)


# Client: sends local player inventory and equipment to the host
func send_player_inventory_to_host(character: Character) -> void:
	# Only client peers send their inventory to the host
	if not (world.is_inside_tree() and world.multiplayer and not world.multiplayer.is_server()):
		return
	if character == null or not character.is_player or character.slot != Network.local_slot:
		return
	world._host_receive_inventory_and_equipment.rpc_id(
		1,
		character.entity_id,
		character.inventory.save(),
		character.equipment.save(),
		character.get_carried_furniture_id(),
		character.get_active_tool_id()
	)


# Client: triggered when local player inventory changes
func on_local_player_inventory_changed(character: Character) -> void:
	# Skip syncing if currently applying incoming data from host
	if suppress_host_sync:
		return
	send_player_inventory_to_host(character)


# Client: triggered when local player equipment changes
func on_local_player_equipment_changed(character: Character) -> void:
	# Skip syncing if currently applying incoming data from host
	if suppress_host_sync:
		return
	send_player_inventory_to_host(character)


# Client: triggered when local player active tool changes
func on_local_player_active_tool_changed(_new_tool_id: String, character: Character) -> void:
	# Skip syncing if currently applying incoming data from host
	if suppress_host_sync:
		return
	send_player_inventory_to_host(character)


# Client: triggered when local player carried furniture changes
func on_local_player_carried_furniture_changed(_furniture_id: String, character: Character) -> void:
	# Skip syncing if currently applying incoming data from host
	if suppress_host_sync:
		return
	send_player_inventory_to_host(character)


# Returns true if the new inventory and equipment do not exceed the character's currently owned item counts
func validate_item_conservation(
	character: Character,
	new_inventory: Array,
	new_equipment: Dictionary,
	new_carried_furniture: String = "",
	new_active_tool: String = ""
) -> bool:
	# Tally existing items in character's inventory
	var current_counts: Dictionary = character.inventory.get_item_counts()

	# Tally existing items in character's equipment
	for eq_slot: String in character.equipment.get_slots():
		var item_id: String = character.equipment.get_slot_item(eq_slot)
		if not item_id.is_empty():
			current_counts[item_id] = current_counts.get(item_id, 0) + 1

	# Tally existing carried furniture
	if not character.carried_furniture_id.is_empty():
		current_counts[character.carried_furniture_id] = current_counts.get(character.carried_furniture_id, 0) + 1

	# Tally requested items in new inventory
	var new_counts: Dictionary = {}
	for slot_variant: Variant in new_inventory:
		if not slot_variant is Dictionary:
			return false
		var slot_dict: Dictionary = slot_variant
		var item_id: String = SaveReader.read_string(slot_dict, "item", "", "InventorySync")
		var count: int = SaveReader.read_int(slot_dict, "count", 0, "InventorySync")
		if not item_id.is_empty() and count > 0:
			new_counts[item_id] = new_counts.get(item_id, 0) + count

	# Tally requested items in new equipment
	for slot_name: String in character.equipment.get_slots():
		var item_id: String = SaveReader.read_string(new_equipment, slot_name, "", "EquipmentSync")
		if not item_id.is_empty():
			# Ensure the item can actually be equipped in this slot
			if not character.equipment.can_equip(slot_name, item_id):
				return false
			new_counts[item_id] = new_counts.get(item_id, 0) + 1

	# Tally requested carried furniture
	if not new_carried_furniture.is_empty():
		new_counts[new_carried_furniture] = new_counts.get(new_carried_furniture, 0) + 1

	# If an active tool is requested, verify character possesses it in tool belt or inventory
	if not new_active_tool.is_empty():
		var has_tool: bool = character.tool_belt.has(new_active_tool) or new_counts.get(new_active_tool, 0) > 0
		if not has_tool:
			return false

	# New counts cannot exceed existing counts for any item
	for item_id: String in new_counts:
		if new_counts[item_id] > current_counts.get(item_id, 0):
			return false

	return true


# Host: receives updated inventory and equipment from a client player
func host_receive_inventory_and_equipment(
	entity_id: int,
	inventory_data: Array,
	equipment_data: Dictionary,
	carried_furniture_id: String = "",
	active_tool_id: String = ""
) -> void:
	# Only the host processes client inventory updates
	if not (world.is_inside_tree() and world.multiplayer and world.multiplayer.is_server()):
		return

	# Identify the sending peer and verify player slot ownership
	var peer_id: int = world.multiplayer.get_remote_sender_id()
	var slot: int = Network.get_slot(peer_id)
	var character := world._get_entity(entity_id) as Character
	if character == null or not character.is_player or character.slot != slot:
		push_warning("[Sync] Host: rejected inventory sync for entity #%d from peer %d (slot %d)" % [entity_id, peer_id, slot])
		return

	# Validate format
	if not (inventory_data is Array and equipment_data is Dictionary):
		push_warning("[Sync] Host: invalid inventory sync data format from peer %d" % peer_id)
		return

	# Validate item conservation so items cannot be duplicated or invented
	if not validate_item_conservation(character, inventory_data, equipment_data, carried_furniture_id, active_tool_id):
		push_warning("[Sync] Host: item conservation check failed for peer %d" % peer_id)
		world._client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())
		world._client_receive_equipment.rpc_id(peer_id, character.entity_id, character.equipment.save())
		world._client_set_carried_furniture.rpc_id(peer_id, character.entity_id, character.carried_furniture_id)
		world._client_set_active_tool.rpc_id(peer_id, character.entity_id, character.active_tool_id)
		return

	# Apply the client's inventory and equipment changes without re-broadcasting to sender
	applying_client_sync = true
	character.inventory.load_data(inventory_data)
	character.equipment.load_data(equipment_data)
	if character.carried_furniture_id != carried_furniture_id:
		if carried_furniture_id.is_empty():
			character.clear_carried_furniture()
		else:
			character.carry_furniture(carried_furniture_id)
	if character.active_tool_id != active_tool_id:
		if active_tool_id.is_empty():
			character.holster_tool()
		else:
			character.hold_tool(active_tool_id)
	applying_client_sync = false

	# Broadcast carried furniture and active tool updates to other players on this map
	send_to_map_peers_except(peer_id, world._client_set_carried_furniture, [character.entity_id, carried_furniture_id])
	send_to_map_peers_except(peer_id, world._client_set_active_tool, [character.entity_id, active_tool_id])
