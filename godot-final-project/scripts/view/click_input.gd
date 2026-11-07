class_name ClickInput
extends Node
# Turns map clicks into click actions; the host decides what each one does (see [[Requirements/Controls]])

const BUTTONS: Dictionary[MouseButton, String] = {
	MOUSE_BUTTON_LEFT: Interaction.LEFT,
	MOUSE_BUTTON_RIGHT: Interaction.RIGHT,
}

# What a click sends when no object is in focus; no object has this id
const NO_FOCUS: int = 0

var client: GameClient
var map_view: MapView


# Sends a click on the tile under the cursor; the interface gets its clicks first
func _unhandled_input(event: InputEvent) -> void:
	var mouse: InputEventMouseButton = event as InputEventMouseButton
	if mouse == null or not mouse.pressed or not BUTTONS.has(mouse.button_index):
		return

	# The client says what it had in focus, because the player clicked what they could see
	var tile: Vector2i = map_view.tile_on_screen(mouse.position)
	var entry: Dictionary = client.object_at(tile)
	var focus: int = NO_FOCUS if entry.is_empty() else entry["id"]
	client.send_action({"type": "click", "button": BUTTONS[mouse.button_index], "tile": tile, "focus": focus})
