extends RefCounted
class_name WorldBoundaryManager

# Manages edge keys, boundary structures (walls, doors), construction permissions, automatic door opening, and weekly wipes.

var world: World

# Boundary structures keyed by entity id
var boundary_structures: Dictionary[int, BoundaryStructure] = {}
# Boundary structures keyed by canonical edge key
var boundary_structures_by_edge: Dictionary[String, BoundaryStructure] = {}


# Initializes the boundary manager with a World reference
func _init(p_world: World) -> void:
	world = p_world


# Returns canonical edge key representing boundary between two adjacent tiles (BLP-4, BLP-5)
static func get_edge_key(tile_a: Vector2i, tile_b: Vector2i) -> String:
	return Pathfinder.get_edge_key(tile_a, tile_b)


# Registers a boundary structure into the manager and updates barriers/doors
func register_boundary_structure(boundary_structure: BoundaryStructure) -> void:
	# Add structure to entity id and edge key tables
	boundary_structures[boundary_structure.entity_id] = boundary_structure
	var key: String = get_edge_key(boundary_structure.tile_a, boundary_structure.tile_b)
	boundary_structures_by_edge[key] = boundary_structure

	# If the structure blocks movement, register an edge barrier in pathfinder
	if boundary_structure.blocks_movement() and world.pathfinder:
		world.pathfinder.add_edge_barrier(boundary_structure.tile_a, boundary_structure.tile_b)

	# Update door state in case characters are already nearby
	boundary_structure.update_door_state(world)


# Unregisters a boundary structure by entity ID and removes any edge barrier
func unregister_boundary_structure(entity_id: int) -> void:
	# Forget the structure in both lookup tables
	if boundary_structures.has(entity_id):
		var boundary_structure: BoundaryStructure = boundary_structures[entity_id]
		var key: String = get_edge_key(boundary_structure.tile_a, boundary_structure.tile_b)
		boundary_structures_by_edge.erase(key)

		# Remove pathfinding barrier if this structure was blocking
		if boundary_structure.blocks_movement() and world.pathfinder:
			world.pathfinder.remove_edge_barrier(boundary_structure.tile_a, boundary_structure.tile_b)

		boundary_structures.erase(entity_id)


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
	if not world.is_settlement:
		return true

	# On settlement maps, players can build anywhere if the settlement belongs to the player (BLD-2, BLD-4)
	if actor and actor.is_player:
		return world.owning_faction == World.FACTION_PLAYER

	# Settlements not owned by the player disallow player construction (BLD-3)
	return false


# Wipes all player-built boundary structures and ground items on this map if unclaimed (WKC-6)
func wipe_unclaimed_player_structures() -> void:
	# Settlement maps do not wipe structures (CLM-7)
	if world.is_settlement:
		return

	# Collect all player-built boundary structures
	var to_despawn: Array[int] = []
	for structure: BoundaryStructure in boundary_structures.values():
		if structure.is_player_built:
			to_despawn.append(structure.entity_id)

	# Collect all ground items
	for entity: Entity in world.entities.values():
		if entity is GroundItem:
			to_despawn.append(entity.entity_id)

	# Despawn the collected entities
	for entity_id: int in to_despawn:
		world.despawn_entity(entity_id)


# Returns true if an edge barrier (such as a wall) blocks traversal between two adjacent tiles (BLP-1, BLP-5)
func has_boundary_barrier(tile_a: Vector2i, tile_b: Vector2i) -> bool:
	var structure: BoundaryStructure = get_boundary_structure_at(tile_a, tile_b)
	if structure != null and structure.blocks_movement():
		return true
	return false


# Updates the open/closed state of doors adjacent to a tile (BLP-7)
func update_doors_near(tile: Vector2i) -> void:
	# Check all adjacent orthogonal edges for doors
	for offset: Vector2i in Pathfinder.NEIGHBOUR_OFFSETS:
		var neighbour: Vector2i = tile + offset
		var structure: BoundaryStructure = get_boundary_structure_at(tile, neighbour)
		if structure and structure.structure_type == BoundaryStructure.TYPE_DOOR:
			structure.update_door_state(world)


# Clears all registered boundary structures
func clear() -> void:
	boundary_structures.clear()
	boundary_structures_by_edge.clear()
