extends CharacterController
class_name NPCController

# The four tiles beside a character (no diagonals, like movement)
const NEIGHBOUR_OFFSETS: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

# Direction the NPC will try to step on its next turn
var moving_left: bool = true


# Returns the action the NPC wants to perform this turn
func choose_action() -> Action:
	# An enemy right beside the NPC gets hit once
	var enemy: Character = _find_adjacent_enemy()
	if enemy:
		return AttackAction.new(enemy.entity_id)

	# Otherwise, alternate between stepping left and right
	var step_direction: Vector2i = Vector2i.LEFT if moving_left else Vector2i.RIGHT
	moving_left = not moving_left

	return MoveAction.new(character.grid_pos + step_direction)


# Returns the first enemy standing on a tile beside the NPC, or null if there is none
func _find_adjacent_enemy() -> Character:
	# Characters sit in the world's Characters node
	var world := character.get_parent().get_parent() as World
	if world == null:
		push_error("[NPC] Can't find the world of %s, so it never attacks" % TurnLog.describe(character))
		return null

	for offset in NEIGHBOUR_OFFSETS:
		for other in world.get_characters_at(character.grid_pos + offset):
			if character.is_hostile_to(other) and not other.is_defeated():
				return other
	return null
