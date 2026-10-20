extends Node2D
class_name World

# One map and everything on it: the tiles, ground items and characters.
# Keeps every entity in step between the host and the players on this map. Maps creates one per loaded map

# Emitted after a character is added to the world, in spawn order
signal character_spawned(character: Character)
# Emitted just before a character is removed from the world
signal character_removed(character: Character)

# Scenes used to build entities at runtime
const CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/character.tscn")
const GROUND_ITEM_SCENE: PackedScene = preload("res://scenes/items/ground_item.tscn")

# The scene to build for each kind of entity
const ENTITY_SCENES: Dictionary = {
	"character": CHARACTER_SCENE,
	"ground_item": GROUND_ITEM_SCENE,
}

# The entities a new world starts with, written like saved entity data
const STARTING_ENTITIES: Array[Dictionary] = [
	{
		"kind": "character",
		"species": "res://data/species/placeholder_species.tres",
		"class": "res://data/classes/placeholder_class.tres",
		"team": Character.Team.HOSTILE,
		"grid_x": 5,
		"grid_y": 5,
	},
	{
		"kind": "ground_item",
		"item": "res://data/items/wood.tres",
		"count": 5,
		"grid_x": 3,
		"grid_y": 2,
	},
	{
		"kind": "ground_item",
		"item": "res://data/items/sword.tres",
		"count": 1,
		"grid_x": 2,
		"grid_y": 4,
	},
]

# Every entity in the world
var entities: Dictionary[int, Entity] = {}
# Player characters in the world, by slot
var players: Dictionary[int, Character] = {}
# ID for new entities
var next_entity_id: int = 1

# Which map this is. Also the node's name, so network calls reach the same World on every computer
var map_id: String = ""
# The scene the map's tiles come from
var map_scene_path: String = ""
# The map's tiles, from the map scene
var tile_map: TileMapLayer

var pathfinder: Pathfinder

@onready var ground_items_root: Node2D = $GroundItems
@onready var characters_root: Node2D = $Characters


# Builds the map's tiles. Called by Maps before the World enters the scene tree
func setup(new_map_id: String, scene_path: String) -> void:
	map_id = new_map_id
	name = new_map_id
	map_scene_path = scene_path

	# The tiles go first, so they draw under ground items and characters
	tile_map = load(scene_path).instantiate()
	add_child(tile_map)
	move_child(tile_map, 0)
	pathfinder = Pathfinder.new(tile_map)


# ==============================================================================
# Entity Registry & Spawning
# ==============================================================================

# Creates an entity from its data and adds it to the world
func spawn_entity(data: Dictionary, entity_id: int = -1) -> Entity:
	# Pick the scene for this kind of entity
	var kind: String = str(data.get("kind", ""))
	if not ENTITY_SCENES.has(kind):
		push_warning("[Entities] Unknown kind: %s" % kind)
		return null

	# Build the entity from its data before it enters the scene tree
	var entity: Entity = ENTITY_SCENES[kind].instantiate()
	entity.tile_map = tile_map
	entity.entity_id = entity_id
	entity.load_data(data)

	# Items go in their own container so they draw under characters
	var character := entity as Character
	if character:
		characters_root.add_child(character)
	else:
		ground_items_root.add_child(entity)
	_register_entity(entity)

	if character:
		# Send inventory changes to the player who owns it
		if multiplayer.is_server():
			character.inventory.changed.connect(_on_character_inventory_changed.bind(character))
		character_spawned.emit(character)

	# Tell the players on this map to create the same entity
	if multiplayer.is_server():
		_send_to_map_peers("_client_spawn_entity", [entity.save(), entity.entity_id])

	return entity


# Removes an entity from the world and from every lookup table
func despawn_entity(entity_id: int) -> void:
	var entity: Entity = entities.get(entity_id)
	if entity == null:
		return

	# Forget it everywhere before freeing it, so nothing holds a broken reference
	entities.erase(entity_id)
	var character := entity as Character
	if character:
		if character.is_player:
			players.erase(character.slot)
		character_removed.emit(character)

	entity.queue_free()

	# Tell the players on this map to remove it too
	if multiplayer.is_server():
		_send_to_map_peers("_client_despawn_entity", [entity_id])


# Removes every entity, so the world can be rebuilt
func clear() -> void:
	# keys() returns a copy, so despawning inside the loop is safe
	for entity_id in entities.keys():
		despawn_entity(entity_id)
	next_entity_id = 1


# Fills a new world with the starting entities
func spawn_starting_entities() -> void:
	for entity_data in STARTING_ENTITIES:
		spawn_entity(entity_data)


# Adds an entity to the lookup tables. Player characters also join the players table
func _register_entity(entity: Entity) -> void:
	# Assign a new ID if the entity doesn't have one
	if entity.entity_id < 0:
		entity.entity_id = next_entity_id

	# Never hand out an ID that's already taken, including ones restored from a save
	next_entity_id = max(next_entity_id, entity.entity_id + 1)
	entities[entity.entity_id] = entity

	var character := entity as Character
	if character and character.is_player:
		players[character.slot] = character


# Returns every character in the world, in spawn order
func get_characters() -> Array[Character]:
	var found: Array[Character] = []
	for entity in entities.values():
		var character := entity as Character
		if character:
			found.append(character)
	return found


# ==============================================================================
# Movement & Collision Checks
# ==============================================================================

# Returns the path from the actor towards the destination, ending as close as it can get.
# Characters the actor can't share a tile with are in the way
func find_path(actor: Character, destination: Vector2i) -> Array[Vector2i]:
	var blocked_tiles: Array[Vector2i] = []
	for other in get_characters():
		if other != actor and not actor.can_share_tile_with(other):
			blocked_tiles.append(other.grid_pos)
	return pathfinder.find_path(actor.grid_pos, destination, blocked_tiles)


# Checks if a tile is blocked by any character that actor cannot share a tile with
func is_tile_blocked_for(actor: Character, tile: Vector2i) -> bool:
	for other in get_characters():
		if other != actor and other.grid_pos == tile and not actor.can_share_tile_with(other):
			return true
	return false


# Moves the actor one tile along its path, on every computer
func step_along_path(actor: Character) -> void:
	actor.continue_path()
	_send_to_map_peers("_client_move_character", [actor.entity_id, actor.grid_pos])


# ==============================================================================
# Ground Items
# ==============================================================================

# Returns every ground item on a tile
func get_ground_items_at(tile: Vector2i) -> Array[GroundItem]:
	var found: Array[GroundItem] = []
	for entity in entities.values():
		var ground_item := entity as GroundItem
		if ground_item and ground_item.grid_pos == tile:
			found.append(ground_item)
	return found


# Host: moves the items on a tile into the actor's inventory, leaving behind what doesn't fit
func pick_up_items_at(actor: Character, tile: Vector2i) -> void:
	# found is a separate Array, so despawning inside the loop is safe
	for ground_item in get_ground_items_at(tile):
		var left_over: int = actor.inventory.add_item(ground_item.item_path, ground_item.count)
		if left_over == 0:
			despawn_entity(ground_item.entity_id)
		elif left_over < ground_item.count:
			_set_ground_item_count(ground_item, left_over)


# Host: puts items on a tile, adding to a pile of the same item if there is one
func drop_items_at(item_path: String, count: int, tile: Vector2i) -> void:
	for ground_item in get_ground_items_at(tile):
		if ground_item.item_path == item_path:
			_set_ground_item_count(ground_item, ground_item.count + count)
			return

	spawn_entity({
		"kind": "ground_item",
		"item": item_path,
		"count": count,
		"grid_x": tile.x,
		"grid_y": tile.y,
	})


# Host: changes a pile's count here and on every client
func _set_ground_item_count(ground_item: GroundItem, new_count: int) -> void:
	ground_item.set_count(new_count)
	_send_to_map_peers("_client_set_ground_item_count", [ground_item.entity_id, new_count])


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns the map and everything on it. Saves leave out player characters, since Slots saves those
func save(include_players: bool = true) -> Dictionary:
	# Save every entity under its entity ID
	var entity_data: Dictionary = {}
	for entity_id in entities:
		var character := entities[entity_id] as Character
		if character and character.is_player and not include_players:
			continue
		entity_data[str(entity_id)] = entities[entity_id].save()

	return {
		"scene": map_scene_path,
		"next_entity_id": next_entity_id,
		"entities": entity_data,
	}


# Replaces everything on the map with the saved entities. The tiles come from setup
func load_data(data: Dictionary) -> void:
	clear()

	# Recreate entities in ID order, since registration order decides turn order
	var entity_data: Dictionary = data.get("entities", {})
	var entity_ids: Array = entity_data.keys().map(func(id_text): return int(id_text))
	entity_ids.sort()
	for entity_id in entity_ids:
		spawn_entity(entity_data[str(entity_id)], entity_id)

	next_entity_id = max(next_entity_id, int(data.get("next_entity_id", 1)))


# ==============================================================================
# Network Sync
# ==============================================================================

# Host: calls a client method on every other computer whose player is on this map
func _send_to_map_peers(method: String, args: Array) -> void:
	for slot in players:
		var peer_id: int = Network.get_peer_id(slot)
		if peer_id != 0 and peer_id != multiplayer.get_unique_id():
			callv("rpc_id", [peer_id, method] + args)


# Host: sends a player's changed inventory to that player
func _on_character_inventory_changed(character: Character) -> void:
	if not character.is_player:
		return
	# The host's own inventory is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id == 0 or peer_id == multiplayer.get_unique_id():
		return
	_client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())


# Client: creates an entity the host spawned
@rpc("authority", "call_remote", "reliable")
func _client_spawn_entity(data: Dictionary, entity_id: int) -> void:
	spawn_entity(data, entity_id)


# Client: removes an entity the host despawned
@rpc("authority", "call_remote", "reliable")
func _client_despawn_entity(entity_id: int) -> void:
	despawn_entity(entity_id)


# Client: animates a character the host moved
@rpc("authority", "call_remote", "reliable")
func _client_move_character(entity_id: int, tile: Vector2i) -> void:
	var character := entities.get(entity_id) as Character
	if character:
		character.move_to_tile(tile)


# Client: shows a pile's new count after part of it was picked up
@rpc("authority", "call_remote", "reliable")
func _client_set_ground_item_count(entity_id: int, new_count: int) -> void:
	var ground_item := entities.get(entity_id) as GroundItem
	if ground_item:
		ground_item.set_count(new_count)


# Client: replaces a character's inventory with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_inventory(entity_id: int, inventory_data: Array) -> void:
	var character := entities.get(entity_id) as Character
	if character:
		character.inventory.load_data(inventory_data)
