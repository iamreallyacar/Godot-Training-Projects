extends CharacterController
class_name PlayerController

# Signal to request an action for this controller's player
signal action_requested(action: Action)

# The map layer that mouse positions are turned into tiles on
@export var tile_map: TileMapLayer

# Delay before retrying a blocked move when holding a direction against an obstacle
var _blocked_cooldown: float = 0.0


# Handles continuous directional movement
func _process(delta: float) -> void:
	# Tick down blocked cooldown when waiting to retry against an obstacle
	if _blocked_cooldown > 0.0:
		_blocked_cooldown -= delta

	# Ensure character and world are valid and character is alive
	if not (character and world and is_instance_valid(character) and not character.is_defeated()):
		return

	# Only the local player slot should be driven by local keyboard input
	if character.slot != Network.local_slot:
		return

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

	# Get the tile map location clicked, even if it's outside the map
	var tile_coord: Vector2i = tile_map.local_to_map(tile_map.get_local_mouse_position())
	var target: Character = _find_attackable_at(tile_coord)
	var resource: NaturalResource = world.get_natural_resource_at(tile_coord)

	# Right clicking an attackable character chases it and keeps attacking until it is defeated
	if click.button_index == MOUSE_BUTTON_RIGHT:
		if target:
			action_requested.emit(AttackAction.new(target.entity_id, true))
		# Right click on natural resources is reserved for future auto-harvesting
		return

	# Left clicking attacks, enters, picks up, harvests or moves, depending on the tile
	if click.button_index == MOUSE_BUTTON_LEFT:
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

