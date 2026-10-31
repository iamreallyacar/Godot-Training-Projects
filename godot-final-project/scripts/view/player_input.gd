class_name PlayerInput
extends Node
# Turns held movement keys into move actions (see Requirements/Controls.md)

# One turn at the normal pace (see Requirements/Turn Rules.md, Pacing); the turn system replaces this
const STEP_SECONDS: float = 0.2

var client: GameClient

var _cooldown: float = 0.0


# Sends a step for the held keys once the last step's interval is over
func _process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	var direction: Vector2i = _held_direction()
	if direction == Vector2i.ZERO or _cooldown > 0.0:
		return

	# The next step waits for the interval, however the host answers
	client.send_action({"type": "move", "direction": direction})
	_cooldown = STEP_SECONDS


# Returns the direction the held keys point in; opposite keys cancel out
func _held_direction() -> Vector2i:
	var x: int = int(Input.is_action_pressed(&"move_right")) - int(Input.is_action_pressed(&"move_left"))
	var y: int = int(Input.is_action_pressed(&"move_down")) - int(Input.is_action_pressed(&"move_up"))
	return Vector2i(x, y)
