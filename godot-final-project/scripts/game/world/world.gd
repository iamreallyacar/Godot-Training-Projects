extends Node2D
class_name World

# One map and everything on it: the tiles, ground items and characters.
# Keeps every entity in step between the host and the players on this map. Maps creates one per loaded map

# Emitted after a character is added to the world, in spawn order
signal character_spawned(character: Character)
# Emitted just before a character is removed from the world
signal character_removed(character: Character)
# Emitted on the host when a player steps off the edge of the map, with the side it left by
signal edge_exited(character: Character, side: Vector2i)
# Emitted on the host when a player on the world map enters the map of the tile it stands on
signal enter_requested(character: Character)
# Emitted on the host when a player's HP reaches 0
signal player_defeated(character: Character)

# Scenes used to build entities at runtime
const CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/character.tscn")
const GROUND_ITEM_SCENE: PackedScene = preload("res://scenes/items/ground_item.tscn")

# The scene to build for each kind of entity
const ENTITY_SCENES: Dictionary = {
	"character": CHARACTER_SCENE,
	"ground_item": GROUND_ITEM_SCENE,
}

# Generated maps are this many tiles across
const GENERATED_MAP_SIZE: int = 50

# The tile each generated map type is filled with: its source ID in generated_map.tscn's TileSet
const GENERATED_TILE_SOURCES: Dictionary[String, int] = {
	"forest": 4,
	"plains": 5,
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
# A generated map's type, which decides its tiles. Empty for hand-made maps
var map_type: String = ""
# The world-map tile this map belongs to
var world_tile: Vector2i = Vector2i.ZERO
# True for the world map, which has no edges to leave by and enters maps instead
var is_world_map: bool = false
# How many turns one step takes here
var turns_per_step: int = 1
# True when the weekly reset came while players were on this generated map, so it resets once they all leave
var reset_due: bool = false
# The map's tiles, from the map scene
var tile_map: TileMapLayer

var pathfinder: Pathfinder

@onready var ground_items_root: Node2D = $GroundItems
@onready var characters_root: Node2D = $Characters


# Builds the map's tiles. Called by Maps before the World enters the scene tree
func setup(new_map_id: String, scene_path: String, new_map_type: String, new_world_tile: Vector2i) -> void:
	map_id = new_map_id
	name = new_map_id
	map_scene_path = scene_path
	map_type = new_map_type
	world_tile = new_world_tile

	# The tiles go first, so they draw under ground items and characters
	tile_map = load(scene_path).instantiate()
	add_child(tile_map)
	move_child(tile_map, 0)
	if GENERATED_TILE_SOURCES.has(map_type):
		_fill_generated_tiles()
	elif not map_type.is_empty():
		push_warning("[Save] Map %s: unknown map type %s, so it has no tiles" % [map_id, map_type])
	pathfinder = Pathfinder.new(tile_map)


# Fills a generated map with its type's tile. The same type always gives the same tiles, so every computer builds the same map
func _fill_generated_tiles() -> void:
	for x in GENERATED_MAP_SIZE:
		for y in GENERATED_MAP_SIZE:
			tile_map.set_cell(Vector2i(x, y), GENERATED_TILE_SOURCES[map_type], Vector2i.ZERO)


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
			# Send HP changes to the players on this map
			character.hp_changed.connect(_on_character_hp_changed.bind(character))
		character_spawned.emit(character)

	# Tell the players on this map to create the same entity
	if multiplayer.is_server():
		_send_to_map_peers(_client_spawn_entity, [entity.save(), entity.entity_id])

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
		_send_to_map_peers(_client_despawn_entity, [entity_id])


# Host: a character's HP reached 0. Defeated NPCs leave the map; defeated players wake up at home (see DTH-1)
func defeat_character(character: Character) -> void:
	if character.is_player:
		player_defeated.emit(character)
	else:
		despawn_entity(character.entity_id)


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

# Returns every character standing on a tile
func get_characters_at(tile: Vector2i) -> Array[Character]:
	var found: Array[Character] = []
	for character in get_characters():
		if character.grid_pos == tile:
			found.append(character)
	return found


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


# Moves the actor one step onto a neighbouring tile, on every computer
func step_to(actor: Character, tile: Vector2i) -> void:
	# On the world map, remember the side the actor came from, since it enters the next map on that edge
	var from_tile: Vector2i = actor.grid_pos
	actor.move_to_tile(tile)
	if is_world_map:
		actor.entry_side = from_tile - actor.grid_pos
	_send_to_map_peers(_client_move_character, [actor.entity_id, actor.grid_pos])


# Returns the side of the map the actor would step off by walking towards the destination, or zero if it wouldn't.
# Only an actor already on the edge, heading past it, steps off; anyone else walks to the edge first
func get_exit_side(actor: Character, destination: Vector2i) -> Vector2i:
	var edge_tile: Vector2i = pathfinder.clamp_to_map(destination)
	if is_world_map or edge_tile == destination or actor.grid_pos != edge_tile:
		return Vector2i.ZERO

	var offset: Vector2i = destination - edge_tile
	if offset.x != 0:
		return Vector2i(signi(offset.x), 0)
	return Vector2i(0, signi(offset.y))


# Host: a player steps off the edge of the map
func exit_by_edge(actor: Character, side: Vector2i) -> void:
	edge_exited.emit(actor, side)


# Host: a player on the world map enters the map of its tile
func enter_map(actor: Character) -> void:
	enter_requested.emit(actor)


# Returns the tile a character entering from a side lands on: the middle of that edge, or the centre of the map
func get_entry_tile(side: Vector2i) -> Vector2i:
	var rect: Rect2i = tile_map.get_used_rect()
	@warning_ignore("integer_division")
	var centre: Vector2i = rect.position + rect.size / 2
	if side.x < 0:
		return Vector2i(rect.position.x, centre.y)
	if side.x > 0:
		return Vector2i(rect.end.x - 1, centre.y)
	if side.y < 0:
		return Vector2i(centre.x, rect.position.y)
	if side.y > 0:
		return Vector2i(centre.x, rect.end.y - 1)
	return centre


# Returns the type of map a world-map tile leads to, or "" if it has none
func get_map_type_at(tile: Vector2i) -> String:
	var tile_data: TileData = tile_map.get_cell_tile_data(tile)
	if tile_data == null:
		return ""
	return str(tile_data.get_custom_data("map_type"))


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
	_send_to_map_peers(_client_set_ground_item_count, [ground_item.entity_id, new_count])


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
		"type": map_type,
		"world_tile_x": world_tile.x,
		"world_tile_y": world_tile.y,
		"reset_due": reset_due,
		"next_entity_id": next_entity_id,
		"entities": entity_data,
	}


# Replaces everything on the map with the saved entities. The tiles come from setup
func load_data(data: Dictionary) -> void:
	clear()

	# Recreate entities in ID order, since registration order decides turn order
	# JSON turns the ID keys into text, so each must be a number and each entity a Dictionary
	var entity_data: Dictionary = SaveReader.read_dict(data, "entities", "Map " + map_id)
	var entity_ids: Array[int] = []
	for id_text: Variant in entity_data:
		if not (str(id_text).is_valid_int() and entity_data[id_text] is Dictionary):
			push_warning("[Save] Map %s: skipped a bad entity: %s" % [map_id, id_text])
			continue
		entity_ids.append(int(str(id_text)))
	entity_ids.sort()
	for entity_id in entity_ids:
		spawn_entity(entity_data[str(entity_id)], entity_id)

	next_entity_id = maxi(next_entity_id, SaveReader.read_int(data, "next_entity_id", 1, "Map " + map_id))


# ==============================================================================
# Network Sync
# ==============================================================================

# Host: calls a client RPC on every other computer whose player is on this map.
# Takes the method itself rather than its name, so a typo is caught by the editor
func _send_to_map_peers(method: Callable, args: Array) -> void:
	for slot in players:
		var peer_id: int = Network.get_peer_id(slot)
		if peer_id != 0 and peer_id != multiplayer.get_unique_id():
			method.bindv(args).rpc_id(peer_id)


# Host: sends a character's new HP to the players on this map
func _on_character_hp_changed(hp: int, _max_hp: int, character: Character) -> void:
	_send_to_map_peers(_client_set_hp, [character.entity_id, hp])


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
	if not entities.has(entity_id):
		_report_desync(entity_id, "despawn")
		return
	despawn_entity(entity_id)


# Client: animates a character the host moved
@rpc("authority", "call_remote", "reliable")
func _client_move_character(entity_id: int, tile: Vector2i) -> void:
	var character := entities.get(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "move")
		return
	character.move_to_tile(tile)


# Client: shows a pile's new count after part of it was picked up
@rpc("authority", "call_remote", "reliable")
func _client_set_ground_item_count(entity_id: int, new_count: int) -> void:
	var ground_item := entities.get(entity_id) as GroundItem
	if ground_item == null:
		_report_desync(entity_id, "ground item count")
		return
	ground_item.set_count(new_count)


# Client: sets a character's HP to the host's value
@rpc("authority", "call_remote", "reliable")
func _client_set_hp(entity_id: int, hp: int) -> void:
	var character := entities.get(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "HP")
		return
	character.set_hp(hp)


# Client: replaces a character's inventory with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_inventory(entity_id: int, inventory_data: Array) -> void:
	var character := entities.get(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "inventory")
		return
	character.inventory.load_data(inventory_data)


# Client: the host sent an update for an entity this computer doesn't have, so host and client disagree about the map
func _report_desync(entity_id: int, update: String) -> void:
	push_error("[Sync] %s update for entity #%d, which isn't on this client's %s" % [update, entity_id, map_id])
