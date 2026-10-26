extends GdUnitTestSuite

# Tests for on-screen pause menu button and menu toggling (GSC-10, WMS-3)

const PAUSE_MENU_SCENE: PackedScene = preload("res://scenes/ui/pause_menu.tscn")

var _menu: PauseMenu


# Instantiates the PauseMenu before each test
func before_test() -> void:
	# Instantiate and add to tree
	_menu = PAUSE_MENU_SCENE.instantiate()
	add_child(_menu)


# Frees the PauseMenu after each test
func after_test() -> void:
	if is_instance_valid(_menu):
		_menu.free()


# On-screen pause button is visible initially while the menu modal is closed
func test_initial_state_shows_pause_button() -> void:
	assert_bool(_menu.pause_button.visible).is_true()
	assert_bool(_menu.is_open()).is_false()
	assert_str(_menu.pause_button.text).is_equal("Pause (Esc)")


# Pressing the on-screen pause button opens the pause menu (GSC-10)
func test_pressing_pause_button_opens_menu() -> void:
	# Click the pause button
	_menu.pause_button.pressed.emit()

	# Modal should now be open and pause button hidden
	assert_bool(_menu.is_open()).is_true()
	assert_bool(_menu.pause_button.visible).is_false()


# Pressing Resume closes the pause menu and restores the pause button
func test_resume_closes_menu() -> void:
	# Open menu then press resume
	_menu.open()
	assert_bool(_menu.is_open()).is_true()

	# Press resume to close the menu
	_menu._on_resume_pressed()
	assert_bool(_menu.is_open()).is_false()
	assert_bool(_menu.pause_button.visible).is_true()


# Toggle alternates between open and closed states
func test_toggle_alternates_state() -> void:
	# Open with toggle
	_menu.toggle()
	assert_bool(_menu.is_open()).is_true()

	# Close with toggle
	_menu.toggle()
	assert_bool(_menu.is_open()).is_false()


# Host mode controls visibility of Save and Load buttons
func test_host_mode_visibility() -> void:
	# Host sees Save and Load
	_menu.set_host_mode(true)
	assert_bool(_menu.save_button.visible).is_true()
	assert_bool(_menu.load_button.visible).is_true()

	# Client does not see Save and Load
	_menu.set_host_mode(false)
	assert_bool(_menu.save_button.visible).is_false()
	assert_bool(_menu.load_button.visible).is_false()


# Setting visible = false closes modal while preserving pause button
func test_setting_visible_false_closes_modal() -> void:
	# Open menu
	_menu.open()
	assert_bool(_menu.is_open()).is_true()

	# Simulate session closing menu via visible = false
	_menu.visible = false
	assert_bool(_menu.is_open()).is_false()
	assert_bool(_menu.pause_button.visible).is_true()


# Button signals are connected to their corresponding handler methods in the scene
func test_signals_are_connected() -> void:
	# Verify HUD pause button is connected
	assert_bool(_menu.pause_button.pressed.is_connected(_menu._on_pause_button_pressed)).is_true()

	# Verify menu control buttons in CenterContainer are connected
	var resume_button: Button = _menu.get_node("CenterContainer/VBoxContainer/Resume") as Button
	assert_bool(resume_button.pressed.is_connected(_menu._on_resume_pressed)).is_true()
	assert_bool(_menu.save_button.pressed.is_connected(_menu._on_save_button_pressed)).is_true()
	assert_bool(_menu.load_button.pressed.is_connected(_menu._on_load_button_pressed)).is_true()

	# Verify title and quit buttons are connected
	var title_button: Button = _menu.get_node("CenterContainer/VBoxContainer/TitleButton") as Button
	var quit_button: Button = _menu.get_node("CenterContainer/VBoxContainer/QuitButton") as Button
	assert_bool(title_button.pressed.is_connected(_menu._on_title_button_pressed)).is_true()
	assert_bool(quit_button.pressed.is_connected(_menu._on_quit_button_pressed)).is_true()
