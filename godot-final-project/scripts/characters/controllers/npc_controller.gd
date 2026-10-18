extends Node
class_name NPCController

# Direction the NPC will try to step on its next turn
var moving_left: bool = true

@onready var character: Character = get_parent()


# Moves the NPC one tile left or right, reversing direction when blocked
func take_turn() -> void:
	if not character or not character.can_act():
		return

	# 1. Decide target tile: Left (-1, 0) or Right (+1, 0)
	var step_dir = Vector2i(-1, 0) if moving_left else Vector2i(1, 0)
	var target_tile = character.grid_pos + step_dir

	# Check if Game Scene considers this tile blocked for this NPC
	var game_scene = character.get_parent()
	if game_scene and game_scene.has_method("is_tile_blocked_for"):
		if game_scene.is_tile_blocked_for(character, target_tile):
			# If blocked, reverse
			moving_left = !moving_left
			step_dir = Vector2i(-1, 0) if moving_left else Vector2i(1, 0)
			target_tile = character.grid_pos + step_dir
			character.consume_energy()
			character.set_path([character.grid_pos, target_tile])
			character.continue_path()
			return

	# Toggle direction for next turn
	moving_left = !moving_left

	# 2. Consume 100 energy for this turn
	character.consume_energy()

	# 3. Animate 1 tile step
	character.set_path([character.grid_pos, target_tile])
	character.continue_path()
