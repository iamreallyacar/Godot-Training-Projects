extends CharacterController
class_name PlayerController

# Signal to request an action for this controller's player
signal action_requested(action: Action)

@export var tile_map: TileMapLayer
# The world the character is in, used to find who was clicked
var world: World
# True when the character is on the world map, where clicking your own tile enters its map
var on_world_map: bool = false

# Turns mouse clicks into action requests
func _unhandled_input(event: InputEvent) -> void:
	if not tile_map:
		push_error("[Player] Controls have no tile map, so clicks are ignored")
		return

	# Only mouse button presses become actions
	if not (event is InputEventMouseButton and event.pressed):
		return

	# Get the tile map location clicked, even if it's outside the map
	var tile_coord = tile_map.local_to_map(tile_map.get_local_mouse_position())
	var enemy: Character = _find_enemy_at(tile_coord)

	# Right clicking an enemy chases it and keeps attacking until it is defeated
	if event.button_index == MOUSE_BUTTON_RIGHT:
		if enemy:
			action_requested.emit(AttackAction.new(enemy.entity_id, true))
		return

	if event.button_index == MOUSE_BUTTON_LEFT:
		# Left clicking an enemy beside you hits it once; one further away is walked to like any other tile
		if enemy and character.grid_pos.distance_squared_to(enemy.grid_pos) == 1:
			action_requested.emit(AttackAction.new(enemy.entity_id))
		# Your own tile enters its map on the world map, and picks up (or waits) anywhere else; any other tile is a move
		elif tile_coord == character.grid_pos and on_world_map:
			action_requested.emit(EnterAction.new())
		elif tile_coord == character.grid_pos:
			action_requested.emit(PickUpAction.new())
		else:
			action_requested.emit(MoveAction.new(tile_coord))


# Returns an enemy of this character standing on a tile, or null if there is none
func _find_enemy_at(tile: Vector2i) -> Character:
	if not world:
		push_error("[Player] Controls have no world, so enemies can't be clicked")
		return null
	for other in world.get_characters_at(tile):
		if character.is_hostile_to(other):
			return other
	return null
