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
# Emitted when a message is logged to this map's message log
signal message_logged(text: String)
# Emitted when the settlement's owning faction changes (SAT-1)
signal owning_faction_changed(new_faction: String)
# Emitted when the settlement's fertility changes (SAT-2)
signal fertility_changed(current: int, maximum: int)
# Emitted when the settlement's population count or cap changes (SAT-3)
signal population_changed(current: int, maximum: int)

# Default owning faction for player-claimed settlements (SAT-1)
const FACTION_PLAYER: String = "player"
# Default maximum fertility for settlements (SAT-2)
const DEFAULT_MAX_FERTILITY: int = 100
# Default maximum population for settlements (SAT-3)
const DEFAULT_MAX_POPULATION: int = 10

# Scenes used to build entities at runtime
const CHARACTER_SCENE: PackedScene = preload("res://scenes/characters/character.tscn")
const GROUND_ITEM_SCENE: PackedScene = preload("res://scenes/items/ground_item.tscn")
const NATURAL_RESOURCE_SCENE: PackedScene = preload("res://scenes/entities/natural_resource.tscn")
const BOUNDARY_STRUCTURE_SCENE: PackedScene = preload("res://scenes/entities/boundary_structure.tscn")

# The scene to build for each kind of entity. A new kind of entity adds its script's KIND here
const ENTITY_SCENES: Dictionary[String, PackedScene] = {
	Character.KIND: CHARACTER_SCENE,
	GroundItem.KIND: GROUND_ITEM_SCENE,
	NaturalResource.KIND: NATURAL_RESOURCE_SCENE,
	BoundaryStructure.KIND: BOUNDARY_STRUCTURE_SCENE,
}

# Every entity in the world
var entities: Dictionary[int, Entity] = {}
# Player characters in the world, by slot
var players: Dictionary[int, Character] = {}
# Natural resources in the world, by entity id (TLS-6)
var natural_resources: Dictionary[int, NaturalResource] = {}
# Boundary structures in the world, by entity id (BLP-4, BLP-5)
var boundary_structures: Dictionary[int, BoundaryStructure] = {}
# Boundary structures indexed by canonical edge key (BLP-4)
var boundary_structures_by_edge: Dictionary[String, BoundaryStructure] = {}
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
# Danger rating of this map that decides enemy difficulty (MAP-3, MAP-13, MAP-15)
var danger_rating: int = 0
# True if this map is a settlement (TRM-2)
var is_settlement: bool = false
# Faction that owns this settlement, or empty if wild/unclaimed (SAT-1)
var owning_faction: String = ""
# Current fertility of the settlement, deciding crop growth capacity (SAT-2)
var current_fertility: int = DEFAULT_MAX_FERTILITY
# Maximum fertility capacity of the settlement (SAT-2)
var max_fertility: int = DEFAULT_MAX_FERTILITY
# Maximum population cap for residents in this settlement (SAT-3)
var max_population: int = DEFAULT_MAX_POPULATION
# The map's tiles, from the map scene
var tile_map: TileMapLayer

var pathfinder: Pathfinder

# Guard to prevent echoing when applying client inventory sync on the host
var _applying_client_sync: bool = false
# Guard to prevent echoing when applying host inventory sync on the client
var _suppress_host_sync: bool = false



# Builds the map's tiles. Called by Maps before the World enters the scene tree
func setup(new_map_id: String, scene_path: String, new_map_type: String, new_world_tile: Vector2i, new_danger_rating: int = 0) -> void:
	map_id = new_map_id
	name = new_map_id
	map_scene_path = scene_path
	map_type = new_map_type
	world_tile = new_world_tile
	danger_rating = new_danger_rating

	# The tiles go first, so they draw under ground items and characters
	# The scene path comes from the save, so a missing or wrong scene falls back to an empty map
	var map_scene: PackedScene = load(scene_path) as PackedScene if ResourceLoader.exists(scene_path) else null
	if map_scene == null:
		push_warning("[Save] Map %s: no map scene at \"%s\", so it has no tiles" % [new_map_id, scene_path])
		map_scene = load(Maps.GENERATED_MAP_SCENE)
	tile_map = map_scene.instantiate()
	add_child(tile_map)
	move_child(tile_map, 0)
	if MapGenerator.has_type(map_type):
		MapGenerator.fill_tiles(tile_map, map_type)
	elif not map_type.is_empty():
		push_warning("[Save] Map %s: unknown map type %s, so it has no tiles" % [map_id, map_type])
	pathfinder = Pathfinder.new(tile_map)
	# Re-apply any existing boundary barriers (BLP-1, BLP-5)
	for structure: BoundaryStructure in boundary_structures.values():
		if structure.blocks_movement():
			pathfinder.add_edge_barrier(structure.tile_a, structure.tile_b)

	# Settlement initialization (CLM-1, HOM-1, SAT-1, SAT-2, SAT-3)
	if new_map_id == Maps.HOME_MAP_ID or Maps.is_settlement(new_map_id):
		is_settlement = true
		danger_rating = Maps.SETTLEMENT_DANGER
		if new_map_id == Maps.HOME_MAP_ID and owning_faction.is_empty():
			owning_faction = FACTION_PLAYER


# ==============================================================================
# Entity Registry & Spawning
# ==============================================================================

# Creates an entity from its data and adds it to the world
func spawn_entity(data: Dictionary, entity_id: int = -1) -> Entity:
	# Pick the scene for this kind of entity
	var kind: String = SaveReader.read_string(data, "kind", "", "Entity")
	if not ENTITY_SCENES.has(kind):
		push_warning("[Entities] Unknown kind: %s" % kind)
		return null

	# Build the entity from its data before it enters the scene tree
	var entity: Entity = ENTITY_SCENES[kind].instantiate()
	entity.tile_map = tile_map
	entity.entity_id = entity_id
	entity.load_data(data)

	# Each entity says which container it goes in, which decides what draws on top
	var container: Node = get_node_or_null(NodePath(entity.get_container_name()))
	if container == null:
		push_error("[Entities] World has no %s node for a %s" % [entity.get_container_name(), kind])
		entity.free()
		return null
	container.add_child(entity)
	_register_entity(entity)

	# Characters also sync their inventory and HP, and join the turn order
	var character := entity as Character
	if character:
		# Send inventory and equipment changes to the player who owns it
		if multiplayer and multiplayer.is_server():
			character.inventory.changed.connect(_on_character_inventory_changed.bind(character))
			character.equipment.changed.connect(_on_character_equipment_changed.bind(character))
			# Send HP changes to the players on this map
			character.hp_changed.connect(_on_character_hp_changed.bind(character))
		elif character.is_player and character.slot == Network.local_slot:
			character.inventory.changed.connect(_on_local_player_inventory_changed.bind(character))
			character.equipment.changed.connect(_on_local_player_equipment_changed.bind(character))
		character.resident_status_changed.connect(_on_character_resident_status_changed)
		character_spawned.emit(character)
		if is_settlement and character.is_resident():
			population_changed.emit(get_current_population(), max_population)

	# Tell the players on this map to create the same entity
	if multiplayer and multiplayer.is_server():
		_send_to_map_peers(_client_spawn_entity, [entity.save(), entity.entity_id])
	return entity


# Returns the entity with this id, or null if it isn't on this map
func _get_entity(entity_id: int) -> Entity:
	return entities.get(entity_id)


# Removes an entity from the world and from every lookup table
func despawn_entity(entity_id: int) -> void:
	var entity: Entity = entities.get(entity_id)
	if entity == null:
		return

	# Forget it everywhere before freeing it, so nothing holds a broken reference
	entities.erase(entity_id)
	natural_resources.erase(entity_id)
	if boundary_structures.has(entity_id):
		var boundary_structure: BoundaryStructure = boundary_structures[entity_id]
		var key: String = get_edge_key(boundary_structure.tile_a, boundary_structure.tile_b)
		boundary_structures_by_edge.erase(key)
		if boundary_structure.blocks_movement() and pathfinder:
			pathfinder.remove_edge_barrier(boundary_structure.tile_a, boundary_structure.tile_b)
		boundary_structures.erase(entity_id)
	var character := entity as Character
	var was_resident: bool = false
	if character:
		was_resident = character.is_resident()
		if character.resident_status_changed.is_connected(_on_character_resident_status_changed):
			character.resident_status_changed.disconnect(_on_character_resident_status_changed)
		if character.is_player:
			players.erase(character.slot)
		character_removed.emit(character)
		if is_settlement and was_resident:
			population_changed.emit(get_current_population(), max_population)

	# Free it once it is forgotten everywhere
	entity.queue_free()

	# Tell the players on this map to remove it too
	if multiplayer and multiplayer.is_server():
		_send_to_map_peers(_client_despawn_entity, [entity_id])


# Host: a character's HP reached 0. Defeated NPCs leave the map; defeated players wake up at home (see DTH-1)
func defeat_character(character: Character) -> void:
	if character.is_player:
		player_defeated.emit(character)
	else:
		despawn_entity(character.entity_id)


# Logs a message to this map's message log and syncs it to players on this map
func log_message(text: String) -> void:
	message_logged.emit(text)
	if is_inside_tree() and multiplayer and multiplayer.is_server():
		_send_to_map_peers(_client_log_message, [text])


# Changes a character's team and syncs it to players on this map
func set_character_team(character: Character, new_team: Character.Team) -> void:
	character.set_team(new_team)
	if is_inside_tree() and multiplayer and multiplayer.is_server():
		_send_to_map_peers(_client_set_team, [character.entity_id, new_team])


# Removes every entity, so the world can be rebuilt
func clear() -> void:
	# keys() returns a copy, so despawning inside the loop is safe
	for entity_id: int in entities.keys():
		despawn_entity(entity_id)
	next_entity_id = 1


# Fills a map with the entities it starts with, written like saved entity data
func spawn_starting_entities(entity_list: Array[Dictionary]) -> void:
	for entity_data in entity_list:
		spawn_entity(entity_data)


# Adds an entity to the lookup tables. Player characters also join the players table
func _register_entity(entity: Entity) -> void:
	# Assign a new ID if the entity doesn't have one
	if entity.entity_id < 0:
		entity.entity_id = next_entity_id

	# Never hand out an ID that's already taken, including ones restored from a save
	next_entity_id = max(next_entity_id, entity.entity_id + 1)
	entities[entity.entity_id] = entity

	# Players are also kept by slot
	var character := entity as Character
	if character and character.is_player:
		players[character.slot] = character

	# Natural resources are kept by entity id (TLS-6)
	var resource := entity as NaturalResource
	if resource:
		natural_resources[resource.entity_id] = resource

	# Boundary structures are kept by entity id and by edge key (BLP-4, BLP-5)
	var boundary_structure := entity as BoundaryStructure
	if boundary_structure:
		boundary_structures[boundary_structure.entity_id] = boundary_structure
		var key: String = get_edge_key(boundary_structure.tile_a, boundary_structure.tile_b)
		boundary_structures_by_edge[key] = boundary_structure
		if boundary_structure.blocks_movement() and pathfinder:
			pathfinder.add_edge_barrier(boundary_structure.tile_a, boundary_structure.tile_b)
		boundary_structure.update_door_state(self)


# Returns canonical edge key representing boundary between two adjacent tiles (BLP-4, BLP-5)
static func get_edge_key(tile_a: Vector2i, tile_b: Vector2i) -> String:
	return Pathfinder.get_edge_key(tile_a, tile_b)


# Returns the boundary structure on the edge between two tiles, or null if none
func get_boundary_structure_at(tile_a: Vector2i, tile_b: Vector2i) -> BoundaryStructure:
	var key: String = get_edge_key(tile_a, tile_b)
	return boundary_structures_by_edge.get(key, null)


# Returns every boundary structure in the world
func get_boundary_structures() -> Array[BoundaryStructure]:
	var list: Array[BoundaryStructure] = []
	for structure: BoundaryStructure in boundary_structures.values():
		list.append(structure)
	return list


# Returns true if an actor is permitted to place a structure on the edge between tile_a and tile_b (BLD-1, BLD-2, BLD-3, BLD-4)
func can_construct_at(actor: Character, tile_a: Vector2i, tile_b: Vector2i) -> bool:
	# Only adjacent tiles can share a boundary edge
	if absi(tile_a.x - tile_b.x) + absi(tile_a.y - tile_b.y) != 1:
		return false

	# Must not already have a boundary structure on this edge
	if get_boundary_structure_at(tile_a, tile_b) != null:
		return false

	# Non-settlement maps allow construction anywhere without claiming requirements (BLD-1)
	if not is_settlement:
		return true

	# On settlement maps, players can build anywhere if the settlement belongs to the player (BLD-2, BLD-4)
	if actor and actor.is_player:
		return owning_faction == FACTION_PLAYER

	# Settlements not owned by the player disallow player construction (BLD-3)
	return false


# Wipes all player-built boundary structures and ground items on this map if unclaimed (WKC-6)
func wipe_unclaimed_player_structures() -> void:
	# Settlement maps do not wipe structures (CLM-7)
	if is_settlement:
		return

	# Collect all player-built boundary structures
	var to_despawn: Array[int] = []
	for structure: BoundaryStructure in boundary_structures.values():
		if structure.is_player_built:
			to_despawn.append(structure.entity_id)

	# Collect all ground items
	for entity: Entity in entities.values():
		if entity is GroundItem:
			to_despawn.append(entity.entity_id)

	# Despawn the collected entities
	for entity_id: int in to_despawn:
		despawn_entity(entity_id)


# Returns true if an edge barrier (such as a wall) blocks traversal between two adjacent tiles (BLP-1, BLP-5)
func has_boundary_barrier(tile_a: Vector2i, tile_b: Vector2i) -> bool:
	var structure: BoundaryStructure = get_boundary_structure_at(tile_a, tile_b)
	if structure != null and structure.blocks_movement():
		return true
	return false


# Returns true if a character currently occupies the given tile
func has_character_at(tile: Vector2i) -> bool:
	for character: Character in get_characters():
		if character.grid_pos == tile:
			return true
	return false


# Updates the open/closed state of doors adjacent to a tile (BLP-7)
func _update_doors_near(tile: Vector2i) -> void:
	for offset: Vector2i in Pathfinder.NEIGHBOUR_OFFSETS:
		var neighbour: Vector2i = tile + offset
		var structure: BoundaryStructure = get_boundary_structure_at(tile, neighbour)
		if structure and structure.structure_type == BoundaryStructure.TYPE_DOOR:
			structure.update_door_state(self)


# Returns the natural resource with this ID, or null if it isn't on this map
func get_natural_resource(entity_id: int) -> NaturalResource:
	return natural_resources.get(entity_id)


# Returns the natural resource occupying a specific tile, or null
func get_natural_resource_at(tile: Vector2i) -> NaturalResource:
	for resource: NaturalResource in natural_resources.values():
		if resource.grid_pos == tile:
			return resource
	return null


# Returns every natural resource in the world (TLS-6)
func get_natural_resources() -> Array[NaturalResource]:
	var list: Array[NaturalResource] = []
	for resource: NaturalResource in natural_resources.values():
		list.append(resource)
	return list


# Returns every character in the world, in spawn order
func get_characters() -> Array[Character]:
	var found: Array[Character] = []
	for entity: Entity in entities.values():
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
# Characters the actor can't share a tile with and natural resources are in the way
func find_path(actor: Character, destination: Vector2i) -> Array[Vector2i]:
	var blocked_tiles: Array[Vector2i] = []
	for other in get_characters():
		if other != actor and not actor.can_share_tile_with(other):
			blocked_tiles.append(other.grid_pos)
	# Natural resources block movement across tiles (TLS-6, TLS-7)
	for resource in get_natural_resources():
		blocked_tiles.append(resource.grid_pos)
	return pathfinder.find_path(actor.grid_pos, destination, blocked_tiles)


# Checks if a tile is blocked by any character that actor cannot share a tile with, or a natural resource
func is_tile_blocked_for(actor: Character, tile: Vector2i) -> bool:
	# Natural resources are impassable obstacle entities (TLS-6, TLS-7)
	if get_natural_resource_at(tile) != null:
		return true

	for other in get_characters():
		if other != actor and other.grid_pos == tile and not actor.can_share_tile_with(other):
			return true
	return false


# Moves the actor one step onto a neighbouring tile, on every computer
func step_to(actor: Character, tile: Vector2i, duration: float = -1.0) -> void:
	# On the world map, remember the side the actor came from, since it enters the next map on that edge
	var from_tile: Vector2i = actor.grid_pos
	actor.move_to_tile(tile, duration)
	if is_world_map:
		actor.entry_side = from_tile - actor.grid_pos
	_send_to_map_peers(_client_move_character, [actor.entity_id, actor.grid_pos, duration])

	# Update doors near the source and destination tiles (BLP-7)
	_update_doors_near(from_tile)
	_update_doors_near(tile)


# Returns the side of the map the actor would step off by walking towards the destination, or zero if it wouldn't.
# Only an actor already on the edge, heading past it, steps off; anyone else walks to the edge first
func get_exit_side(actor: Character, destination: Vector2i) -> Vector2i:
	var edge_tile: Vector2i = pathfinder.clamp_to_map(destination)
	if is_world_map or edge_tile == destination or actor.grid_pos != edge_tile:
		return Vector2i.ZERO

	# Step one tile off the map, along whichever axis the destination lies past the edge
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


# Returns true if two tiles are side by side (no diagonals, like movement)
static func are_adjacent(a: Vector2i, b: Vector2i) -> bool:
	var offset: Vector2i = (a - b).abs()
	return offset.x + offset.y == 1


# Returns the free tile closest to the given one (by steps, no diagonals) that a member of the team can stand on,
# so a character never lands on someone it can't share a tile with (BUG-3). Returns the tile itself if the map is full
func find_free_tile_near(tile: Vector2i, team: Character.Team) -> Vector2i:
	# Tiles where someone the team can't share with already stands
	var taken: Dictionary[Vector2i, bool] = {}
	for other in get_characters():
		if not Character.can_teams_share_tile(team, other.team):
			taken[other.grid_pos] = true

	# Search outwards from the tile, nearest first, staying on the map
	var start: Vector2i = pathfinder.clamp_to_map(tile)
	var to_visit: Array[Vector2i] = [start]
	var seen: Dictionary[Vector2i, bool] = {start: true}
	while not to_visit.is_empty():
		var current: Vector2i = to_visit.pop_front()
		if not taken.has(current):
			return current
		for offset: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next: Vector2i = pathfinder.clamp_to_map(current + offset)
			if not seen.has(next):
				seen[next] = true
				to_visit.append(next)

	# No free tile anywhere, so share the starting one rather than fail the spawn
	push_warning("[World] Map %s has no free tile, so a character shares %s" % [map_id, tile])
	return start


# Returns the type of map a world-map tile leads to, or "" if it has none
func get_map_type_at(tile: Vector2i) -> String:
	# Tile data must exist and the TileSet must define the custom map_type layer
	var tile_data: TileData = tile_map.get_cell_tile_data(tile)
	if tile_data == null or tile_map.tile_set == null or tile_map.tile_set.get_custom_data_layer_by_name("map_type") == -1:
		return ""

	# Query map type custom data
	return str(tile_data.get_custom_data("map_type"))


# ==============================================================================
# Ground Items
# ==============================================================================

# Returns every ground item on a tile
func get_ground_items_at(tile: Vector2i) -> Array[GroundItem]:
	var found: Array[GroundItem] = []
	for entity: Entity in entities.values():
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
			despawn_entity(ground_item.entity_id)
		elif left_over < ground_item.count:
			_set_ground_item_count(ground_item, left_over)


# Returns how many of an item fit in one ground stack
func _get_item_max_stack(item_id: String) -> int:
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
	var max_stack: int = _get_item_max_stack(item_id)
	var remaining: int = count

	# 1. Top up existing ground stacks of this item up to the stack limit
	for ground_item in get_ground_items_at(tile):
		if remaining <= 0:
			break
		if ground_item.item_id == item_id and ground_item.count < max_stack:
			var added: int = mini(remaining, max_stack - ground_item.count)
			_set_ground_item_count(ground_item, ground_item.count + added)
			remaining -= added

	# 2. Put any remaining items into new ground stack(s) capped at max_stack
	while remaining > 0:
		var spawn_count: int = mini(remaining, max_stack)
		spawn_entity({
			"kind": GroundItem.KIND,
			"item": item_id,
			"count": spawn_count,
			"grid_x": tile.x,
			"grid_y": tile.y,
		})
		remaining -= spawn_count


# Host: changes a pile's count here and on every client
func _set_ground_item_count(ground_item: GroundItem, new_count: int) -> void:
	ground_item.set_count(new_count)
	_send_to_map_peers(_client_set_ground_item_count, [ground_item.entity_id, new_count])


# ==============================================================================
# Settlement Attributes & Tracking
# ==============================================================================

# Returns the number of resident NPCs currently in this settlement (SAT-3, HOM-2, ROL-28)
func get_current_population() -> int:
	var count: int = 0
	# Count characters who are residents and not players or livestock
	for entity: Entity in entities.values():
		var character := entity as Character
		if character and not character.is_player and character.is_resident():
			count += 1
	return count


# Sets the current fertility of the settlement, clamped to [0, max_fertility] (SAT-2)
func set_fertility(amount: int) -> void:
	# Clamp fertility to valid bounds
	var clamped_value: int = clampi(amount, 0, max_fertility)
	if current_fertility == clamped_value:
		return

	# Update value and notify listeners
	current_fertility = clamped_value
	fertility_changed.emit(current_fertility, max_fertility)


# Sets the maximum fertility capacity of the settlement (SAT-2)
func set_max_fertility(new_max: int) -> void:
	# Maximum fertility cannot be negative
	var clamped_max: int = maxi(0, new_max)
	if max_fertility == clamped_max:
		return

	# Update max fertility and clamp current fertility if it exceeds the new cap
	max_fertility = clamped_max
	current_fertility = mini(current_fertility, max_fertility)
	fertility_changed.emit(current_fertility, max_fertility)


# Modifies fertility by a relative delta (SAT-2)
func modify_fertility(delta: int) -> void:
	# Delegate to set_fertility with clamped addition
	set_fertility(current_fertility + delta)


# Sets the maximum resident population cap for this settlement (SAT-3)
func set_max_population(new_max: int) -> void:
	# Max population cannot be negative
	var clamped_max: int = maxi(0, new_max)
	if max_population == clamped_max:
		return

	# Update max population and emit change signal
	max_population = clamped_max
	population_changed.emit(get_current_population(), max_population)


# Sets the owning faction of this settlement (SAT-1, CLM-1)
func set_owning_faction(new_faction: String) -> void:
	# If unchanged, do nothing
	if owning_faction == new_faction:
		return

	# Update owning faction and settlement status
	owning_faction = new_faction
	if not owning_faction.is_empty():
		is_settlement = true
		danger_rating = Maps.SETTLEMENT_DANGER
	owning_faction_changed.emit(owning_faction)


# Callback when a character's resident status changes while on this map (SAT-3, AFL-2)
func _on_character_resident_status_changed(_new_status: String) -> void:
	# Update settlement population listeners if this is a settlement
	if is_settlement:
		population_changed.emit(get_current_population(), max_population)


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

	# Keep the map's own info alongside its entities
	return {
		"scene": map_scene_path,
		"type": map_type,
		"world_tile_x": world_tile.x,
		"world_tile_y": world_tile.y,
		"reset_due": reset_due,
		"danger_rating": danger_rating,
		"next_entity_id": next_entity_id,
		"entities": entity_data,
		"is_settlement": is_settlement,
		"owning_faction": owning_faction,
		"current_fertility": current_fertility,
		"max_fertility": max_fertility,
		"max_population": max_population,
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
		var entity_entry: Dictionary = entity_data[str(entity_id)]
		spawn_entity(entity_entry, entity_id)

	# Never reuse an id the saved map had already handed out
	next_entity_id = maxi(next_entity_id, SaveReader.read_int(data, "next_entity_id", 1, "Map " + map_id))

	# Restore map danger rating (MAP-3)
	danger_rating = SaveReader.read_int(data, "danger_rating", danger_rating, "Map " + map_id)

	# Restore settlement attributes (SAT-1, SAT-2, SAT-3, CLM-1)
	var default_is_settlement: bool = (map_id == Maps.HOME_MAP_ID or Maps.is_settlement(map_id))
	is_settlement = SaveReader.read_bool(data, "is_settlement", default_is_settlement, "Map " + map_id)
	var default_faction: String = FACTION_PLAYER if (map_id == Maps.HOME_MAP_ID) else ""
	owning_faction = SaveReader.read_string(data, "owning_faction", default_faction, "Map " + map_id)
	max_fertility = SaveReader.read_int(data, "max_fertility", DEFAULT_MAX_FERTILITY, "Map " + map_id)
	current_fertility = SaveReader.read_int(data, "current_fertility", max_fertility, "Map " + map_id)
	max_population = SaveReader.read_int(data, "max_population", DEFAULT_MAX_POPULATION, "Map " + map_id)


# ==============================================================================
# Network Sync
# ==============================================================================

# Host: calls a client RPC on every other computer whose player is on this map.
# Takes the method itself rather than its name, so a typo is caught by the editor
func _send_to_map_peers(method: Callable, args: Array) -> void:
	if not (is_inside_tree() and multiplayer):
		return
	for slot in players:
		var peer_id: int = Network.get_peer_id(slot)
		if peer_id != 0 and peer_id != multiplayer.get_unique_id():
			method.bindv(args).rpc_id(peer_id)


# Host: sends a character's new HP to the players on this map
func _on_character_hp_changed(hp: int, _max_hp: int, character: Character) -> void:
	_send_to_map_peers(_client_set_hp, [character.entity_id, hp])


# Host: sends a player's changed inventory to that player
func _on_character_inventory_changed(character: Character) -> void:
	if _applying_client_sync:
		return
	if not character.is_player:
		return
	# The host's own inventory is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id == 0 or peer_id == multiplayer.get_unique_id():
		return
	_client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())


# Host: sends a player's changed equipment to that player
func _on_character_equipment_changed(character: Character) -> void:
	if _applying_client_sync:
		return
	if not character.is_player:
		return
	# The host's own equipment is already up to date, and offline players can't receive it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id == 0 or peer_id == multiplayer.get_unique_id():
		return
	_client_receive_equipment.rpc_id(peer_id, character.entity_id, character.equipment.save())


# Client: creates an entity the host spawned
@rpc("authority", "call_remote", "reliable")
func _client_spawn_entity(data: Dictionary, entity_id: int) -> void:
	# A map that has left the scene tree is being replaced, so the entity would land on a map nobody sees (BUG-6)
	if not is_inside_tree():
		push_error("[Sync] Spawn of %s #%d reached map %s after it was removed (players here: %s)" % [
			SaveReader.read_string(data, "kind", "?", "Entity"), entity_id, map_id, players.keys()])
		return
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
func _client_move_character(entity_id: int, tile: Vector2i, duration: float = -1.0) -> void:
	var character := _get_entity(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "move")
		return
	character.move_to_tile(tile, duration)


# Client: shows a pile's new count after part of it was picked up
@rpc("authority", "call_remote", "reliable")
func _client_set_ground_item_count(entity_id: int, new_count: int) -> void:
	var ground_item := _get_entity(entity_id) as GroundItem
	if ground_item == null:
		_report_desync(entity_id, "ground item count")
		return
	ground_item.set_count(new_count)


# Client: sets a character's HP to the host's value
@rpc("authority", "call_remote", "reliable")
func _client_set_hp(entity_id: int, hp: int) -> void:
	var character := _get_entity(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "HP")
		return
	character.set_hp(hp)


# Client: replaces a character's inventory with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_inventory(entity_id: int, inventory_data: Array) -> void:
	var character := _get_entity(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "inventory")
		return

	# Load host inventory data without echoing back to host
	_suppress_host_sync = true
	character.inventory.load_data(inventory_data)
	_suppress_host_sync = false


# Client: replaces a character's equipment with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_receive_equipment(entity_id: int, equipment_data: Dictionary) -> void:
	var character := _get_entity(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "equipment")
		return

	# Load host equipment data without echoing back to host
	_suppress_host_sync = true
	character.equipment.load_data(equipment_data)
	_suppress_host_sync = false


# Client: the host sent an update for an entity this computer doesn't have, so host and client disagree about the map
func _report_desync(entity_id: int, update: String) -> void:
	push_error("[Sync] %s update for entity #%d, which isn't on this client's %s" % [update, entity_id, map_id])


# Client: sets a character's team to the host's value
@rpc("authority", "call_remote", "reliable")
func _client_set_team(entity_id: int, new_team: int) -> void:
	var character := _get_entity(entity_id) as Character
	if character == null:
		_report_desync(entity_id, "team")
		return

	# Check that the received team is a valid team value
	if not Character.Team.values().has(new_team):
		push_warning("[Sync] Client: unknown team %d received from host" % new_team)
		return

	character.set_team(new_team as Character.Team)


# Client: receives a message logged by the host
@rpc("authority", "call_remote", "reliable")
func _client_log_message(text: String) -> void:
	message_logged.emit(text)


# Client: sends local player inventory and equipment to the host
func send_player_inventory_to_host(character: Character) -> void:
	# Only client peers send their inventory to the host
	if not (is_inside_tree() and multiplayer and not multiplayer.is_server()):
		return
	if character == null or not character.is_player or character.slot != Network.local_slot:
		return
	_host_receive_inventory_and_equipment.rpc_id(1, character.entity_id, character.inventory.save(), character.equipment.save())


# Client: triggered when local player inventory changes
func _on_local_player_inventory_changed(character: Character) -> void:
	# Skip syncing if currently applying incoming data from host
	if _suppress_host_sync:
		return
	send_player_inventory_to_host(character)


# Client: triggered when local player equipment changes
func _on_local_player_equipment_changed(character: Character) -> void:
	# Skip syncing if currently applying incoming data from host
	if _suppress_host_sync:
		return
	send_player_inventory_to_host(character)


# Returns true if the new inventory and equipment do not exceed the character's currently owned item counts
func _validate_item_conservation(character: Character, new_inventory: Array, new_equipment: Dictionary) -> bool:
	# Tally existing items in character's inventory
	var current_counts: Dictionary = character.inventory.get_item_counts()

	# Tally existing items in character's equipment
	for eq_slot: String in character.equipment.get_slots():
		var item_id: String = character.equipment.get_slot_item(eq_slot)
		if not item_id.is_empty():
			current_counts[item_id] = current_counts.get(item_id, 0) + 1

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

	# New counts cannot exceed existing counts for any item
	for item_id: String in new_counts:
		if new_counts[item_id] > current_counts.get(item_id, 0):
			return false

	return true


# Host: receives updated inventory and equipment from a client player
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_inventory_and_equipment(entity_id: int, inventory_data: Array, equipment_data: Dictionary) -> void:
	# Only the host processes client inventory updates
	if not (is_inside_tree() and multiplayer and multiplayer.is_server()):
		return

	# Identify the sending peer and verify player slot ownership
	var peer_id: int = multiplayer.get_remote_sender_id()
	var slot: int = Network.get_slot(peer_id)
	var character := _get_entity(entity_id) as Character
	if character == null or not character.is_player or character.slot != slot:
		push_warning("[Sync] Host: rejected inventory sync for entity #%d from peer %d (slot %d)" % [entity_id, peer_id, slot])
		return

	# Validate format
	if not (inventory_data is Array and equipment_data is Dictionary):
		push_warning("[Sync] Host: invalid inventory sync data format from peer %d" % peer_id)
		return

	# Validate item conservation so items cannot be duplicated or invented
	if not _validate_item_conservation(character, inventory_data, equipment_data):
		push_warning("[Sync] Host: item conservation check failed for peer %d" % peer_id)
		_client_receive_inventory.rpc_id(peer_id, character.entity_id, character.inventory.save())
		_client_receive_equipment.rpc_id(peer_id, character.entity_id, character.equipment.save())
		return

	# Apply the client's inventory and equipment changes without re-broadcasting to sender
	_applying_client_sync = true
	character.inventory.load_data(inventory_data)
	character.equipment.load_data(equipment_data)
	_applying_client_sync = false

