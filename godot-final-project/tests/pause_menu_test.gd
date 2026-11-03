extends GdUnitTestSuite
# Checks saving and loading in the real scene, through the Pause Menu and the Save List
# Covers: Requirements/User Interface#Pause Menu
# Covers: Requirements/User Interface#Save List
# Covers: Requirements/Save and Load#Saving
# Covers: Requirements/Save and Load#Loading

const FRAMES_TO_SETTLE: int = 3

var _runner: GdUnitSceneRunner
var _scene: Node
var _menu: PauseMenu
var _list: SaveList
var _path: String


# Starts every test in a fresh game that saves to an empty folder
func before_test() -> void:
	_path = create_temp_dir("menu_saves")
	_runner = scene_runner("res://scenes/main.tscn")
	_scene = _runner.scene()
	TestContent.use_in(_scene)
	_scene.set("saves", SaveFolder.new(_path))
	_scene.call("start_game", false)
	_menu = _scene.get_node("Interface/PauseMenu")
	_list = _menu.get_node("SaveList")
	await _runner.simulate_frames(1)


# Removes the saves a test left behind
func after_test() -> void:
	for file_name: String in DirAccess.get_files_at(_path):
		DirAccess.remove_absolute(_path.path_join(file_name))


# Presses a key once; the runner's own key press reaches the scene twice, so the event goes in directly
func _press(key: Key) -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	_scene.get_viewport().push_input(event, true)
	await _runner.simulate_frames(FRAMES_TO_SETTLE)


# Returns the client the window shows
func _client() -> GameClient:
	var client: GameClient = _scene.get("client")
	return client


# Returns the saves the game can see
func _saves() -> Array[Dictionary]:
	var saves: SaveFolder = _scene.get("saves")
	return saves.entries()


# Returns a button of the Pause Menu
func _menu_button(button_name: String) -> Button:
	var button: Button = _menu.get_node("Menu/Items/" + button_name)
	return button


# Returns a button of the Save List
func _list_button(button_name: String) -> Button:
	var button: Button = _list.get_node("Items/Buttons/" + button_name)
	return button


# Returns the list of saves
func _entries() -> ItemList:
	var entries: ItemList = _list.get_node("Items/Entries")
	return entries


# Opens the menu and saves the game
func _save_game() -> void:
	await _press(KEY_ESCAPE)
	_menu_button("Save").pressed.emit()


# Opens the Save List from an open menu
func _open_list() -> void:
	_menu_button("Load").pressed.emit()
	await _runner.simulate_frames(1)


# Takes the shown client's player one step right, through the game's own actions
func _step() -> void:
	_client().send_action({"type": "move", "direction": Vector2i.RIGHT})
	await _runner.simulate_frames(FRAMES_TO_SETTLE)


func test_esc_opens_and_closes_the_pause_menu() -> void:
	assert_bool(_menu.visible).is_false()
	await _press(KEY_ESCAPE)
	assert_bool(_menu.visible).is_true()
	await _press(KEY_ESCAPE)
	assert_bool(_menu.visible).is_false()


func test_resume_closes_the_pause_menu() -> void:
	await _press(KEY_ESCAPE)
	_menu_button("Resume").pressed.emit()
	assert_bool(_menu.visible).is_false()


func test_the_game_keeps_going_while_the_menu_is_open() -> void:
	await _press(KEY_ESCAPE)
	var tile: Vector2i = _client().player_tile()
	await _step()
	assert_object(_client().player_tile()).is_equal(tile + Vector2i.RIGHT)


func test_save_game_writes_a_file_and_says_so() -> void:
	await _save_game()
	assert_int(_saves().size()).is_equal(1)
	assert_str(_saves()[0]["name"]).is_equal("save_1")
	assert_str(_menu.status.text).contains("save_1")


func test_saving_again_overwrites_this_games_save() -> void:
	await _save_game()
	_menu_button("Save").pressed.emit()
	assert_int(_saves().size()).is_equal(1)


func test_load_game_lists_the_saves_and_back_returns() -> void:
	await _save_game()
	await _open_list()
	assert_bool(_list.visible).is_true()
	assert_int(_entries().item_count).is_equal(1)
	assert_str(_entries().get_item_text(0)).contains("save_1")
	_list_button("Back").pressed.emit()
	assert_bool(_list.visible).is_false()
	assert_bool(_menu.visible).is_true()


func test_esc_closes_the_save_list_with_the_menu_and_reopening_shows_the_menu() -> void:
	await _press(KEY_ESCAPE)
	await _open_list()
	await _press(KEY_ESCAPE)
	assert_bool(_menu.visible).is_false()
	await _press(KEY_ESCAPE)
	assert_bool(_list.visible).is_false()
	assert_bool(_menu.menu.visible).is_true()


func test_the_load_button_needs_a_selected_save() -> void:
	await _save_game()
	await _open_list()
	assert_bool(_list_button("Load").disabled).is_true()
	_entries().select(0)
	_entries().item_selected.emit(0)
	assert_bool(_list_button("Load").disabled).is_false()


func test_the_load_button_brings_the_saved_game_back_and_closes_the_menu() -> void:
	var tile: Vector2i = _client().player_tile()
	await _save_game()
	await _step()
	await _open_list()
	_entries().select(0)
	_entries().item_selected.emit(0)
	_list_button("Load").pressed.emit()
	await _runner.simulate_frames(FRAMES_TO_SETTLE)
	assert_object(_client().player_tile()).is_equal(tile)
	assert_bool(_menu.visible).is_false()


func test_double_clicking_a_save_loads_it() -> void:
	var tile: Vector2i = _client().player_tile()
	await _save_game()
	await _step()
	await _open_list()
	_entries().item_activated.emit(0)
	await _runner.simulate_frames(FRAMES_TO_SETTLE)
	assert_object(_client().player_tile()).is_equal(tile)


func test_saving_after_a_load_writes_to_the_loaded_save() -> void:
	await _save_game()
	await _open_list()
	_entries().item_activated.emit(0)
	await _save_game()
	assert_int(_saves().size()).is_equal(1)


func test_a_save_that_cannot_be_loaded_says_why_and_the_game_goes_on() -> void:
	var broken: FileAccess = FileAccess.open(_path.path_join("save_1.json"), FileAccess.WRITE)
	broken.store_string("{not json")
	broken.close()
	var tile: Vector2i = _client().player_tile()
	await _press(KEY_ESCAPE)
	await _open_list()
	assert_str(_entries().get_item_text(0)).contains("cannot be read")
	_entries().item_activated.emit(0)
	await _runner.simulate_frames(FRAMES_TO_SETTLE)
	assert_str(_list.problem.text).contains("This file is not a save")
	assert_bool(_list.visible).is_true()
	await _step()
	assert_object(_client().player_tile()).is_equal(tile + Vector2i.RIGHT)
