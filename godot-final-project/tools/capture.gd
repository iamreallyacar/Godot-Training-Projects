extends SceneTree
# Plays the real game in a window from a list of steps and saves frames; the steps are in tools/README.md

const MAIN_SCENE: String = "res://scenes/main.tscn"

# Keeps the game's real saves in user://saves out of reach
const SAVE_FOLDER: String = "user://capture_saves"

const FRAMES_TO_SETTLE: int = 30

# PlayerInput polls, so a press has to last until its _process runs
const FRAMES_TO_HOLD_KEY: int = 5

# A tiled window can be far larger than the game's 1280 x 720, and a larger image costs more tokens to read
const MAX_FRAME_WIDTH: int = 1280

var _main: Node
var _output_folder: String


func _initialize() -> void:
	_run(OS.get_cmdline_user_args())


func _run(arguments: PackedStringArray) -> void:
	if arguments.size() < 2:
		_stop("Usage: godot --path godot-final-project -s res://tools/capture.gd -- <output folder> <step>...")
		return
	_output_folder = arguments[0]
	var folder_error: Error = DirAccess.make_dir_recursive_absolute(_output_folder)
	if folder_error != OK:
		_stop("Cannot make %s: %s" % [_output_folder, error_string(folder_error)])
		return

	_main = (load(MAIN_SCENE) as PackedScene).instantiate()
	_main.set("saves", SaveFolder.new(SAVE_FOLDER))
	root.add_child(_main)
	await _wait(FRAMES_TO_SETTLE)

	for step: String in arguments.slice(1):
		var problem: String = await _run_step(step)
		if not problem.is_empty():
			_stop("Step %s: %s" % [step, problem])
			return
	quit()


# Returns what went wrong, or nothing
func _run_step(step: String) -> String:
	var parts: PackedStringArray = step.split("=", true, 1)
	var value: String = parts[1] if parts.size() == 2 else ""
	match parts[0]:
		"new-game":
			_main.call("start_game", false)
		"host-game":
			_main.call("start_game", true)
		"join":
			_main.call("join_game", value)
		"wait":
			await _wait(value.to_int())
			return ""
		"press":
			await _press(value)
			return ""
		"tap":
			_tap(value)
		"click":
			_click(_pair(value), MOUSE_BUTTON_LEFT)
		"right-click":
			_click(_pair(value), MOUSE_BUTTON_RIGHT)
		"hover":
			if _main.get("client") == null:
				return "there is no game on screen to hover over"
			_show_tooltip(_pair(value))
		"shot":
			return _save_frame(value)
		_:
			return "there is no such step"
	await _wait(FRAMES_TO_SETTLE)
	return ""


func _wait(frames: int) -> void:
	for _frame: int in frames:
		await process_frame


func _press(action: String) -> void:
	Input.action_press(action)
	await _wait(FRAMES_TO_HOLD_KEY)
	Input.action_release(action)
	await _wait(FRAMES_TO_SETTLE)


# Sends one press of an action as an input event, for what reacts to events and not to a held action
func _tap(action: String) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventAction = InputEventAction.new()
		event.action = action
		event.pressed = pressed
		Input.parse_input_event(event)


func _pair(value: String) -> Vector2:
	var numbers: PackedStringArray = value.split(",")
	assert(numbers.size() == 2, "%s is not x,y" % value)
	return Vector2(numbers[0].to_float(), numbers[1].to_float())


# The window manager may have resized the window, so the click goes through the window's own mapping.
# push_input(event, true) would skip that mapping
func _click(viewport_position: Vector2, button: MouseButton) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
		event.position = root.get_final_transform() * viewport_position
		root.push_input(event)


# A capture cannot move the real mouse, so the tooltip is told its tile and stops following the mouse
func _show_tooltip(tile: Vector2) -> void:
	var tooltip: TagHover = _main.get("tag_hover")
	tooltip.set_process(false)
	tooltip.show_tile(Vector2i(tile))


func _save_frame(frame_name: String) -> String:
	var frame: Image = root.get_texture().get_image()
	if frame == null or frame.is_empty():
		return "no frame was drawn; captures need a window, not --headless"
	if frame.get_width() > MAX_FRAME_WIDTH:
		var scaled_height: int = frame.get_height() * MAX_FRAME_WIDTH / frame.get_width()
		frame.resize(MAX_FRAME_WIDTH, scaled_height, Image.INTERPOLATE_LANCZOS)
	var path: String = _output_folder.path_join(frame_name + ".png")
	var error: Error = frame.save_png(path)
	if error != OK:
		return error_string(error)
	print("Saved %s (%d x %d)" % [path, frame.get_width(), frame.get_height()])
	return ""


func _stop(problem: String) -> void:
	printerr(problem)
	quit(1)
