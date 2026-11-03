extends GdUnitTestSuite
# Checks the real game in two windows' worth of scenes, joined over a real local connection
# Covers: Requirements/User Interface#Title Screen
# Covers: Requirements/User Interface#Pause Menu
# Covers: Requirements/Multiplayer#Joining
# Covers: Requirements/Multiplayer#Host Controls
# Covers: Requirements/Save and Load#Loading

const PORT: int = 27761
const MAX_FRAMES: int = 300
const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")

var _hosting: Node
var _joining: Node
var _path: String


# Starts every test with two windows on the Title Screen, saving to an empty folder
func before_test() -> void:
	_path = create_temp_dir("title_saves")
	_hosting = _window()
	_joining = _window()
	_hosting.set("saves", SaveFolder.new(_path))


# Removes the windows, which closes their ports, and the saves a test left behind
func after_test() -> void:
	for window: Node in [_hosting, _joining]:
		if is_instance_valid(window):
			window.free()
	for file_name: String in DirAccess.get_files_at(_path):
		DirAccess.remove_absolute(_path.path_join(file_name))


# Returns a new window of the game
func _window() -> Node:
	var window: Node = MAIN_SCENE.instantiate()
	window.set("port", PORT)
	add_child(window)
	return window


# Returns a window's Title Screen
func _title(window: Node) -> TitleScreen:
	var title: TitleScreen = window.get_node("Interface/TitleScreen")
	return title


# Returns a control of a window's Title Screen
func _title_item(window: Node, item_name: String) -> Control:
	var item: Control = _title(window).get_node("Menu/Items/" + item_name)
	return item


# Presses a button of a window's Title Screen
func _press(window: Node, button_name: String) -> void:
	var button: Button = _title_item(window, button_name)
	button.pressed.emit()


# Returns the client a window shows
func _client(window: Node) -> GameClient:
	var client: GameClient = window.get("client")
	return client


# Waits for a condition; a real connection takes a few frames
func _until(condition: Callable) -> void:
	for frame: int in MAX_FRAMES:
		if condition.call():
			return
		await get_tree().process_frame
		OS.delay_msec(1)
	fail("Waited %d frames for a condition" % MAX_FRAMES)


# Starts the hosting window with Let Others Join on
func _host_game() -> void:
	var box: CheckBox = _title_item(_hosting, "LetOthersJoin")
	box.button_pressed = true
	_press(_hosting, "NewGame")


# Joins the hosting window's game and waits until it shows
func _join_game() -> void:
	_press(_joining, "Join")
	await _until(func() -> bool: return not _title(_joining).visible)


# Saves the hosting window's game, then loads it through the Pause Menu's own signals
func _save_and_load() -> void:
	var menu: PauseMenu = _hosting.get_node("Interface/PauseMenu")
	menu.save_pressed.emit()
	menu.save_picked.emit("save_1")


func test_the_game_opens_on_the_title_screen_with_no_game_running() -> void:
	assert_bool(_title(_hosting).visible).is_true()
	assert_object(_hosting.get("host")).is_null()
	assert_object(_hosting.get("client")).is_null()
	var view: MapView = _hosting.get_node("MapView")
	assert_bool(view.visible).is_false()


func test_esc_does_nothing_on_the_title_screen() -> void:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = KEY_ESCAPE
	event.pressed = true
	get_viewport().push_input(event, true)
	await get_tree().process_frame
	var menu: PauseMenu = _hosting.get_node("Interface/PauseMenu")
	assert_bool(menu.visible).is_false()


func test_new_game_starts_a_game_with_the_host_in_slot_1() -> void:
	_press(_hosting, "NewGame")
	var host: GameHost = _hosting.get("host")
	assert_bool(_title(_hosting).visible).is_false()
	assert_int(_client(_hosting).player_id).is_equal(host.world.player_in_slot(1).id)
	var view: MapView = _hosting.get_node("MapView")
	assert_bool(view.visible).is_true()


func test_without_let_others_join_no_port_is_opened() -> void:
	_press(_hosting, "NewGame")
	assert_int(HostLink.new(GameHost.new(TestContent.world()), {}).open(PORT)).is_equal(OK)


func test_a_port_in_use_keeps_the_title_screen_and_says_so() -> void:
	var taken: HostLink = HostLink.new(GameHost.new(TestContent.world()), {})
	assert_int(taken.open(PORT)).is_equal(OK)
	await _host_game()
	assert_bool(_title(_hosting).visible).is_true()
	assert_object(_hosting.get("host")).is_null()
	assert_str(_title(_hosting).message.dialog_text).contains(str(PORT))
	taken.close()


func test_a_blank_address_joins_this_machine_and_the_client_controls_its_own_player() -> void:
	_host_game()
	await _join_game()
	var host: GameHost = _hosting.get("host")
	var character: GameObject = host.world.player_in_slot(2)
	assert_int(_client(_joining).player_id).is_equal(character.id)
	assert_object(_joining.get("host")).is_null()
	var tile: Vector2i = character.tile
	_client(_joining).send_action({"type": "move", "direction": Vector2i(0, 1)})
	await _until(func() -> bool: return _client(_joining).player_tile() == tile + Vector2i.DOWN)
	assert_object(character.tile).is_equal(tile + Vector2i.DOWN)


func test_the_address_field_is_what_join_game_connects_to() -> void:
	_host_game()
	var address: LineEdit = _title_item(_joining, "Address")
	address.text = "127.0.0.1"
	await _join_game()
	assert_int(_client(_joining).objects.size()).is_greater(0)


func test_an_address_that_cannot_be_used_says_so_on_the_title_screen() -> void:
	var address: LineEdit = _title_item(_joining, "Address")
	address.text = "no.such.host.invalid"
	_press(_joining, "Join")
	assert_str(_title(_joining).message.dialog_text).contains("no.such.host.invalid")
	assert_bool(_title(_joining).message.visible).is_true()
	var join: Button = _title_item(_joining, "Join")
	assert_bool(join.disabled).is_false()


func test_join_game_cannot_be_pressed_twice_while_connecting() -> void:
	_host_game()
	_press(_joining, "Join")
	var join: Button = _title_item(_joining, "Join")
	assert_bool(join.disabled).is_true()


func test_only_the_hosts_window_offers_save_and_load() -> void:
	_host_game()
	await _join_game()
	var hosting: PauseMenu = _hosting.get_node("Interface/PauseMenu")
	var joining: PauseMenu = _joining.get_node("Interface/PauseMenu")
	for button_name: String in ["Menu/Items/Save", "Menu/Items/Load"]:
		var own: Button = hosting.get_node(button_name)
		var other: Button = joining.get_node(button_name)
		assert_bool(own.visible).is_true()
		assert_bool(other.visible).is_false()


func test_loading_returns_clients_to_the_title_screen_with_a_message() -> void:
	_host_game()
	await _join_game()
	_save_and_load()
	await _until(func() -> bool: return _title(_joining).visible)
	assert_str(_title(_joining).message.dialog_text).is_equal(HostLink.HOST_LOADED)
	assert_bool(_title(_joining).message.visible).is_true()
	assert_object(_joining.get("client")).is_null()
	var view: MapView = _joining.get_node("MapView")
	assert_bool(view.visible).is_false()


func test_a_client_sent_to_the_title_screen_can_join_again_on_its_character() -> void:
	_host_game()
	await _join_game()
	var character: int = _client(_joining).player_id
	_save_and_load()
	await _until(func() -> bool: return _title(_joining).visible)
	await _join_game()
	assert_int(_client(_joining).player_id).is_equal(character)


func test_when_the_host_leaves_clients_return_to_the_title_screen_with_a_message() -> void:
	_host_game()
	await _join_game()
	_hosting.free()
	await _until(func() -> bool: return _title(_joining).visible)
	assert_str(_title(_joining).message.dialog_text).is_equal(ClientLink.HOST_LEFT)


func test_a_client_leaving_takes_its_character_off_the_hosts_map() -> void:
	_host_game()
	await _join_game()
	var host: GameHost = _hosting.get("host")
	var character: GameObject = host.world.player_in_slot(2)
	_joining.free()
	await _until(func() -> bool: return character.map_id == GameObject.NO_MAP)
	assert_bool(host.has_free_slot()).is_true()
