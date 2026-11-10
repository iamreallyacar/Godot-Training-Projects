class_name PlayerInput
extends Node
# Turns held movement keys into move actions (see [[Requirements/Controls]])

var client: GameClient

var _last_direction: Vector2i = Vector2i.ZERO


# Sends a step for a newly pressed key, or for a held key once the player's turn comes
func _process(_delta: float) -> void:
	var direction: Vector2i = _held_direction()
	var is_new_press: bool = _adds_a_key(direction)
	_last_direction = direction
	if direction == Vector2i.ZERO or not (is_new_press or client.player_ready):
		return

	# The host decides when the step happens
	client.send_action({"type": "move", "direction": direction})


# Returns whether a direction points somewhere the last one did not, which only a key press does;
# releasing one of two keys must not queue a step, or stopping would take an extra step
func _adds_a_key(direction: Vector2i) -> bool:
	var adds_x: bool = direction.x != 0 and direction.x != _last_direction.x
	var adds_y: bool = direction.y != 0 and direction.y != _last_direction.y
	return adds_x or adds_y


# Returns the direction the held keys point in; opposite keys cancel out
func _held_direction() -> Vector2i:
	var x: int = int(Input.is_action_pressed(&"move_right")) - int(Input.is_action_pressed(&"move_left"))
	var y: int = int(Input.is_action_pressed(&"move_down")) - int(Input.is_action_pressed(&"move_up"))
	return Vector2i(x, y)
