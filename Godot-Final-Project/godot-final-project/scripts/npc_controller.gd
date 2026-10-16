extends Node
class_name NPCController

@onready var character: Character = get_parent()

var moving_left: bool = true

func take_turn() -> void:
	# If there's no character or can't act
	if not character or not character.can_act():
		return
	# 1. Decide target tile: Left (-1, 0) or Right (+1, 0)
	var step_dir = Vector2i(-1, 0) if moving_left else Vector2i(1, 0)
	var target_tile = character.grid_pos + step_dir
	# Toggle direction for the next turn
	moving_left = !moving_left
	# 2. Consume 100 energy for this turn
	character.consume_energy()
	# 3. Animate 1 tile step
	character.set_path(PackedVector2Array([Vector2(character.grid_pos), Vector2(target_tile)]))
	character._continue_path()
