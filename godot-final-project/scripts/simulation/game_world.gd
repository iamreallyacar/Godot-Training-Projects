class_name GameWorld
extends RefCounted
# The game's state and the rules that change it (see Documentation/Architecture.md)

const WILD_MAP_SIZE: int = 50
const PLAYER_SPRITE: String = "res://assets/characters/character_test_placeholder.png"

# The Human value in Requirements/Species.md, until species are content data
const PLAYER_SPD: int = 100

var map: GameMap
var player: GameObject


# Starts a new game
func _init() -> void:
	map = GameMap.new(WILD_MAP_SIZE)
	player = GameObject.new(PLAYER_SPRITE)
	player.add_tag(AttributesTag.new(PLAYER_SPD))
	player.add_tag(ActorTag.new())
	map.place(player, Vector2i(WILD_MAP_SIZE / 2, WILD_MAP_SIZE / 2))


# Returns the player-controlled characters
func players() -> Array[GameObject]:
	return [player]


# Returns whether an action would do anything
func can_apply(actor: GameObject, action: Dictionary) -> bool:
	return map.is_inside(actor.tile + _move_direction(action))


# Carries out an action and returns what clients are told about it
func apply_action(actor: GameObject, action: Dictionary) -> Array[Dictionary]:
	if not can_apply(actor, action):
		return []

	# The step happened, so clients need to hear about it
	actor.tile += _move_direction(action)
	return [{"type": "moved", "id": actor.id, "tile": actor.tile}]


# Returns the direction of a move action
func _move_direction(action: Dictionary) -> Vector2i:
	var action_type: String = action["type"]
	assert(action_type == "move", "Unknown action type %s" % action_type)
	var direction: Vector2i = action["direction"]
	var is_one_step: bool = direction != Vector2i.ZERO and absi(direction.x) <= 1 and absi(direction.y) <= 1
	assert(is_one_step, "A move is one tile in one of 8 directions, got %s" % direction)
	return direction
