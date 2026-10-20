extends Node2D
class_name Maps

# Every map in the world. Only maps with a player on them are loaded as a World and take turns;
# the rest wait as saved data, frozen until a player enters (host only).
# A client only ever has the map its own player is on

# Emitted after a character is added to any loaded map, in spawn order
signal character_spawned(character: Character)
# Emitted just before a character is removed from any loaded map
signal character_removed(character: Character)
# Emitted after every map is unloaded, before the world is rebuilt (e.g. when loading a save)
signal cleared

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

# The map new characters and new games start on
const HOME_MAP_ID: String = "home_settlement"

# The scene each hand-made map's tiles come from
const MAP_SCENES: Dictionary[String, String] = {
	HOME_MAP_ID: "res://scenes/maps/home_settlement.tscn",
}

# Saved data of maps that aren't loaded, by map ID (host only)
var stored_maps: Dictionary[String, Dictionary] = {}


# ==============================================================================
# Loaded Maps
# ==============================================================================

# Returns a loaded map, or null if it isn't loaded
func get_world(map_id: String) -> World:
	return get_node_or_null(NodePath(map_id)) as World


# Returns every loaded map
func get_worlds() -> Array[World]:
	var worlds: Array[World] = []
	for child in get_children():
		var world := child as World
		if world:
			worlds.append(world)
	return worlds


# Returns the map an entity is on
func world_of(entity: Entity) -> World:
	var node: Node = entity.get_parent()
	while node and not node is World:
		node = node.get_parent()
	return node as World


# Host: loads a map from its saved data, or builds it new if it has never been entered
func load_map(map_id: String) -> World:
	var world: World = get_world(map_id)
	if world:
		return world

	var data: Dictionary = stored_maps.get(map_id, {})
	stored_maps.erase(map_id)
	world = _add_world(map_id, data.get("scene", MAP_SCENES.get(map_id, "")))
	if data.is_empty():
		if map_id == HOME_MAP_ID:
			world.spawn_starting_entities()
	else:
		world.load_data(data)
	return world


# Host: saves a map and unloads it, so it stops taking turns until a player enters again
func unload_map(world: World) -> void:
	stored_maps[world.map_id] = world.save(false)
	_remove_world(world)


# Creates a World for a map, with its tiles but nothing on it yet
func _add_world(map_id: String, scene_path: String) -> World:
	var world: World = WORLD_SCENE.instantiate()
	world.setup(map_id, scene_path)
	world.character_spawned.connect(character_spawned.emit)
	world.character_removed.connect(character_removed.emit)
	add_child(world)
	return world


# Removes a World and everything on it
func _remove_world(world: World) -> void:
	world.clear()
	# Removed straight away, so a new World for the same map can take its name this frame
	remove_child(world)
	world.queue_free()


# Unloads every map and forgets the stored ones
func clear() -> void:
	for world in get_worlds():
		_remove_world(world)
	stored_maps.clear()
	cleared.emit()


# Host: starts a new world
func start_new() -> void:
	clear()
	load_map(HOME_MAP_ID)


# ==============================================================================
# Players
# ==============================================================================

# Returns every player character on any loaded map, by slot
func get_players() -> Dictionary[int, Character]:
	var players: Dictionary[int, Character] = {}
	for world in get_worlds():
		players.merge(world.players)
	return players


# Returns the character a slot is playing, or null if it isn't in the world
func get_player(slot: int) -> Character:
	for world in get_worlds():
		if world.players.has(slot):
			return world.players[slot]
	return null


# Host: puts a player character on the map named in its data, sending that map to the player first
func spawn_player(data: Dictionary) -> Character:
	var world: World = load_map(str(data.get("map", HOME_MAP_ID)))

	# The player's computer gets the map before the character lands on it
	var peer_id: int = Network.get_peer_id(int(data.get("slot", 0)))
	if peer_id != 0 and peer_id != multiplayer.get_unique_id():
		_client_enter_map.rpc_id(peer_id, world.map_id, world.save())

	return world.spawn_entity(data) as Character


# Host: takes a player character out of the world, returning its data with the map it was on.
# A map left with no players is unloaded
func despawn_player(slot: int) -> Dictionary:
	var character: Character = get_player(slot)
	if character == null:
		return {}

	var world: World = world_of(character)
	var data: Dictionary = save_player(character)
	world.despawn_entity(character.entity_id)
	if world.players.is_empty():
		unload_map(world)
	return data


# Returns a player character's data, with the map it is on
func save_player(character: Character) -> Dictionary:
	var data: Dictionary = character.save()
	data["map"] = world_of(character).map_id
	return data


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns every map's part of a save, loaded or not. Player characters are left out, since Slots saves those
func save() -> Dictionary:
	var map_data: Dictionary = stored_maps.duplicate()
	for world in get_worlds():
		map_data[world.map_id] = world.save(false)
	return {"maps": map_data}


# Replaces every map with the ones in a save. Maps load again as players enter them
func load_data(data: Dictionary) -> void:
	clear()
	var map_data: Dictionary = data.get("maps", {})
	for map_id in map_data:
		stored_maps[map_id] = map_data[map_id]


# ==============================================================================
# Network Sync
# ==============================================================================

# Client: this computer's player is entering a map, so replace the current one with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_enter_map(map_id: String, world_data: Dictionary) -> void:
	for world in get_worlds():
		_remove_world(world)
	var world: World = _add_world(map_id, world_data.get("scene", ""))
	world.load_data(world_data)
