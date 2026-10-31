class_name GameWorld
extends RefCounted
# The game's state and the rules that change it (see Documentation/Architecture.md)

const WILD_MAP_SIZE: int = 50
const PLAYER_SPRITE: String = "res://assets/characters/character_test_placeholder.png"

var map: GameMap
var player: GameObject


# Starts a new game
func _init() -> void:
	map = GameMap.new(WILD_MAP_SIZE)
	player = GameObject.new(PLAYER_SPRITE)
	map.place(player, Vector2i(WILD_MAP_SIZE / 2, WILD_MAP_SIZE / 2))


# Carries out an action and returns what clients are told about it
func apply_action(actor: GameObject, action: Dictionary) -> Array[Dictionary]:
	var action_type: String = action["type"]
	assert(action_type == "move", "Unknown action type %s" % action_type)
	var direction: Vector2i = action["direction"]
	return _move(actor, direction)


# Steps an object one tile; a blocked move does nothing, so it has no results
func _move(actor: GameObject, direction: Vector2i) -> Array[Dictionary]:
	var is_one_step: bool = direction != Vector2i.ZERO and absi(direction.x) <= 1 and absi(direction.y) <= 1
	assert(is_one_step, "A move is one tile in one of 8 directions, got %s" % direction)
	var target: Vector2i = actor.tile + direction
	if not map.is_inside(target):
		return []

	# The step happened, so clients need to hear about it
	actor.tile = target
	return [{"type": "moved", "id": actor.id, "tile": target}]
