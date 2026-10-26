extends CharacterController
class_name PlayerController

# Signal to request an action for this controller's player
signal action_requested(action: Action)

# The map layer that mouse positions are turned into tiles on
@export var tile_map: TileMapLayer

# Delay before retrying a blocked move when holding a direction against an obstacle
var _blocked_cooldown: float = 0.0

# Current edge orientation for structure placement preview (BLD-6, BLD-7)
var _placement_orientation: String = BoundaryStructure.ORIENTATION_HORIZONTAL
# Silhouette preview sprite hovering over the tile edge (BLD-6)
var _placement_preview: Sprite2D = null


# Cleans up placement preview node when controller exits tree
func _exit_tree() -> void:
	if is_instance_valid(_placement_preview):
		_placement_preview.queue_free()


# Handles continuous directional movement and placement preview updates
func _process(delta: float) -> void:
	# Tick down blocked cooldown when waiting to retry against an obstacle
	if _blocked_cooldown > 0.0:
		_blocked_cooldown -= delta

	# Ensure character and world are valid and character is alive
	if not (character and world and is_instance_valid(character) and not character.is_defeated()):
		if is_instance_valid(_placement_preview):
			_placement_preview.visible = false
		return

	# Only the local player slot should be driven by local keyboard input and preview
	if character.slot != Network.local_slot:
		return

	# Update placement preview silhouette when carrying furniture
	_update_placement_preview()

	# Read directional keyboard input
	var dir: Vector2i = _get_movement_direction()
	if dir == Vector2i.ZERO:
		return

	# Wait if the character is currently animating its step
	if character.is_animating_movement():
		return

	# Target tile adjacent in the pressed direction
	var target_tile: Vector2i = character.grid_pos + dir

	# If adjacent to an attackable enemy, attack it
	var target: Character = _find_attackable_at(target_tile)
	if target and World.are_adjacent(character.grid_pos, target.grid_pos):
		action_requested.emit(AttackAction.new(target.entity_id))
		return

	# If adjacent to a natural resource with active tool, harvest it
	var resource: NaturalResource = world.get_natural_resource_at(target_tile)
	if resource and character.is_holding_tool():
		action_requested.emit(HarvestAction.new(resource.entity_id))
		return

	# Build step action and check validity
	var move := MoveAction.new(target_tile)
	if not move.is_valid(world, character):
		# Avoid spamming invalid moves every frame against an obstacle
		if _blocked_cooldown <= 0.0:
			_blocked_cooldown = 0.2
		return

	# Emit action request for the next step
	action_requested.emit(move)


# Returns the movement direction from currently pressed keyboard inputs (cardinal directions only)
func _get_movement_direction() -> Vector2i:
	if Input.is_key_pressed(KEY_W) or Input.is_action_pressed("ui_up"):
		return Vector2i.UP
	if Input.is_key_pressed(KEY_S) or Input.is_action_pressed("ui_down"):
		return Vector2i.DOWN
	if Input.is_key_pressed(KEY_A) or Input.is_action_pressed("ui_left"):
		return Vector2i.LEFT
	if Input.is_key_pressed(KEY_D) or Input.is_action_pressed("ui_right"):
		return Vector2i.RIGHT
	return Vector2i.ZERO


# Turns mouse clicks into action requests
func _unhandled_input(event: InputEvent) -> void:
	if not (tile_map and world):
		push_error("[Player] Controls have no tile map or world, so clicks are ignored")
		return

	# Only mouse button presses become actions
	var click := event as InputEventMouseButton
	if not (click and click.pressed):
		return

	# Middle-clicking while carrying furniture rotates placement silhouette orientation (BLD-7)
	if click.button_index == MOUSE_BUTTON_MIDDLE:
		if character and character.has_carried_furniture():
			if _placement_orientation == BoundaryStructure.ORIENTATION_HORIZONTAL:
				_placement_orientation = BoundaryStructure.ORIENTATION_VERTICAL
			else:
				_placement_orientation = BoundaryStructure.ORIENTATION_HORIZONTAL
			_update_placement_preview()
			if get_viewport():
				get_viewport().set_input_as_handled()
			return

	# Require tile map inside scene tree to calculate local mouse coordinates
	if not tile_map.is_inside_tree():
		return

	# Get the tile map location clicked, even if it's outside the map
	var mouse_pos: Vector2 = tile_map.get_local_mouse_position()
	var tile_coord: Vector2i = tile_map.local_to_map(mouse_pos)
	var target: Character = _find_attackable_at(tile_coord)
	var resource: NaturalResource = world.get_natural_resource_at(tile_coord)

	# Right clicking: placement, attacks, structure pickup, or mining (BLD-8, BLD-11, BLD-12)
	if click.button_index == MOUSE_BUTTON_RIGHT:
		# If carrying furniture, right-clicking places the structure (BLD-8)
		if character and character.has_carried_furniture():
			var edge: Array[Vector2i] = _get_edge_under_mouse(mouse_pos)
			action_requested.emit(PlaceStructureAction.new(character.get_carried_furniture_id(), edge[0], edge[1]))
			return

		# Right clicking an attackable character chases it and keeps attacking
		if target:
			action_requested.emit(AttackAction.new(target.entity_id, true))
			return

		# Check if clicking on an existing boundary structure (BLD-11, BLD-12)
		var structure: BoundaryStructure = _find_boundary_structure_at(mouse_pos)
		if structure:
			# Empty hands right-click picks up structure as carried furniture (BLD-11)
			if not character.is_holding_tool() and not character.has_carried_furniture():
				action_requested.emit(DismantleStructureAction.new(structure.entity_id, DismantleStructureAction.MODE_PICKUP))
				return

			# Active pickaxe right-click mines structure directly into inventory (BLD-12)
			if character.is_holding_tool() and character.get_active_tool() and character.get_active_tool().tool_type == "pickaxe":
				action_requested.emit(DismantleStructureAction.new(structure.entity_id, DismantleStructureAction.MODE_MINE))
				return

		return

	# Left clicking: cancel placement, move, attack, harvest, enter, or pick up
	if click.button_index == MOUSE_BUTTON_LEFT:
		# If carrying furniture, left-clicking player character cancels placement and returns item to inventory (BLD-10)
		if character and character.has_carried_furniture():
			if tile_coord == character.grid_pos:
				var item_id: String = character.get_carried_furniture_id()
				character.clear_carried_furniture()
				var excess: int = character.inventory.add_item(item_id, 1)
				if excess > 0:
					world.spawn_entity({
						"kind": GroundItem.KIND,
						"item": item_id,
						"count": excess,
						"grid_x": character.grid_pos.x,
						"grid_y": character.grid_pos.y,
					})
				_update_placement_preview()
				return
			else:
				# Left-clicking the map while carrying furniture moves character without canceling (BLD-9)
				action_requested.emit(MoveAction.new(tile_coord))
				return

		# Left clicking an attackable character beside you hits it once; one further away is walked to like any other tile
		if target and World.are_adjacent(character.grid_pos, target.grid_pos):
			action_requested.emit(AttackAction.new(target.entity_id))
		# Left clicking a natural resource with active tool pathfinds adjacent and harvests it (MOV-16)
		elif resource and character.is_holding_tool():
			action_requested.emit(HarvestAction.new(resource.entity_id))
		# Left clicking a natural resource without matching tool warns the player if adjacent
		elif resource and World.are_adjacent(character.grid_pos, resource.grid_pos):
			world.log_message("[Player] Requires a %s to harvest" % resource.required_tool.capitalize())
		# Your own tile enters its map on the world map, and picks up (or waits) anywhere else; any other tile is a move
		elif tile_coord == character.grid_pos and world.is_world_map:
			action_requested.emit(EnterAction.new())
		elif tile_coord == character.grid_pos:
			action_requested.emit(PickUpAction.new())
		else:
			action_requested.emit(MoveAction.new(tile_coord))


# Computes the two adjacent grid coordinates defining the boundary edge under the mouse (BLD-6, BLD-8)
func _get_edge_under_mouse(mouse_pos: Vector2) -> Array[Vector2i]:
	var tile_coord: Vector2i = tile_map.local_to_map(mouse_pos)
	var tile_center: Vector2 = tile_map.map_to_local(tile_coord)
	var diff: Vector2 = mouse_pos - tile_center

	var edge_a: Vector2i = tile_coord
	var edge_b: Vector2i = tile_coord

	# Horizontal orientation: edge above or below current tile
	if _placement_orientation == BoundaryStructure.ORIENTATION_HORIZONTAL:
		if diff.y < 0.0:
			edge_a = tile_coord + Vector2i(0, -1)
			edge_b = tile_coord
		else:
			edge_a = tile_coord
			edge_b = tile_coord + Vector2i(0, 1)

	# Vertical orientation: edge to left or right of current tile
	else:
		if diff.x < 0.0:
			edge_a = tile_coord + Vector2i(-1, 0)
			edge_b = tile_coord
		else:
			edge_a = tile_coord
			edge_b = tile_coord + Vector2i(1, 0)

	var result: Array[Vector2i] = [edge_a, edge_b]
	return result


# Returns a boundary structure under or close to the mouse position (BLD-11, BLD-12)
func _find_boundary_structure_at(mouse_pos: Vector2) -> BoundaryStructure:
	if not world:
		return null

	var candidate: BoundaryStructure = null
	var min_distance: float = 24.0

	# Check all boundary structures currently in the world
	for structure: BoundaryStructure in world.boundary_structures.values():
		# Direct hit on the structure's visual bounding box
		if structure.contains_local_point(mouse_pos):
			return structure

		# Proximity check near the boundary contact position
		var dist: float = structure.position.distance_to(mouse_pos)
		if dist < min_distance:
			min_distance = dist
			candidate = structure

	return candidate


# Ensures the silhouette preview node is instantiated and mounted to the tile map
func _ensure_placement_preview() -> void:
	if is_instance_valid(_placement_preview):
		if tile_map and _placement_preview.get_parent() != tile_map:
			if _placement_preview.get_parent():
				_placement_preview.get_parent().remove_child(_placement_preview)
			tile_map.add_child(_placement_preview)
		return

	# Create new silhouette preview sprite
	_placement_preview = Sprite2D.new()
	_placement_preview.name = "PlacementPreview"
	_placement_preview.visible = false
	_placement_preview.z_index = 10
	if tile_map:
		tile_map.add_child(_placement_preview)


# Updates preview sprite position, texture, and green/red modulation (BLD-6)
func _update_placement_preview() -> void:
	# Only display preview while character carries furniture and tile map is inside the tree
	if not (character and character.has_carried_furniture() and tile_map and world and tile_map.is_inside_tree()):
		if is_instance_valid(_placement_preview):
			_placement_preview.visible = false
		return

	_ensure_placement_preview()
	if not is_instance_valid(_placement_preview):
		return

	# Calculate edge under cursor
	var mouse_pos: Vector2 = tile_map.get_local_mouse_position()
	var edge: Array[Vector2i] = _get_edge_under_mouse(mouse_pos)
	var edge_a: Vector2i = edge[0]
	var edge_b: Vector2i = edge[1]

	# Position preview at the boundary edge contact point
	_placement_preview.position = BoundaryStructure.get_structure_position(tile_map, edge_a, edge_b)

	# Select texture and offset matching carried item and orientation
	var item: ItemResource = character.get_carried_furniture_item()
	var is_door: bool = item != null and item.is_door()

	if _placement_orientation == BoundaryStructure.ORIENTATION_HORIZONTAL:
		_placement_preview.texture = BoundaryStructure.TEXTURE_DOOR_FRONT_CLOSED if is_door else BoundaryStructure.TEXTURE_WALL_FRONT
		_placement_preview.offset = Vector2(0, -27)
	else:
		_placement_preview.texture = BoundaryStructure.TEXTURE_DOOR_SIDE_CLOSED if is_door else BoundaryStructure.TEXTURE_WALL_SIDE
		_placement_preview.offset = Vector2(0, -48)

	# Check placement validity for green (valid) / red (invalid) color tint
	var is_valid: bool = world.can_construct_at(character, edge_a, edge_b)
	_placement_preview.modulate = Color(0.2, 1.0, 0.2, 0.65) if is_valid else Color(1.0, 0.2, 0.2, 0.65)
	_placement_preview.visible = true


# Returns an enemy or neutral that this character can attack on a tile, or null if there is none
func _find_attackable_at(tile: Vector2i) -> Character:
	var neutral: Character = null
	for other: Character in world.get_characters_at(tile):
		if other == character or other.is_defeated():
			continue
		if character.is_hostile_to(other):
			return other
		if neutral == null and other.team == Character.Team.NEUTRAL and character.is_player_side():
			neutral = other
	return neutral

