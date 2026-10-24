extends GdUnitTestSuite

# Tests for SaveLoadMenu timestamp display and sorting (SLS-6)

const SAVE_LOAD_MENU_SCENE: PackedScene = preload("res://scenes/ui/save_load_menu.tscn")
const TEST_FILE_A: String = "gdunit_test_save_a.json"
const TEST_FILE_B: String = "gdunit_test_save_b.json"

var _menu: SaveLoadMenu


# Instantiates the SaveLoadMenu before each test
func before_test() -> void:
	# Clean up any existing test files before running
	DirAccess.remove_absolute(SaveManager.SAVE_DIR + TEST_FILE_A)
	DirAccess.remove_absolute(SaveManager.SAVE_DIR + TEST_FILE_B)

	# Instantiate and add the save load menu to the scene tree
	_menu = SAVE_LOAD_MENU_SCENE.instantiate()
	add_child(_menu)


# Cleans up test files and frees the menu
func after_test() -> void:
	# Clean up instantiated menu
	if is_instance_valid(_menu):
		_menu.free()

	# Remove created test files
	DirAccess.remove_absolute(SaveManager.SAVE_DIR + TEST_FILE_A)
	DirAccess.remove_absolute(SaveManager.SAVE_DIR + TEST_FILE_B)

	# Restore any stashed files in case a test was interrupted
	for file_name: String in DirAccess.get_files_at(SaveManager.SAVE_DIR):
		if file_name.ends_with(".stashed"):
			var original_name: String = file_name.trim_suffix(".stashed")
			DirAccess.rename_absolute(SaveManager.SAVE_DIR + file_name, SaveManager.SAVE_DIR + original_name)


# Shows notice label when no saves exist
func test_empty_saves_shows_label() -> void:
	# Stash all existing save files temporarily to guarantee an empty save directory
	var existing_files: Array[String] = SaveManager.get_save_files()
	for file_name: String in existing_files:
		DirAccess.rename_absolute(SaveManager.SAVE_DIR + file_name, SaveManager.SAVE_DIR + file_name + ".stashed")

	# Refresh save list with no saves present
	_menu.refresh_save_list()

	# Notice label is visible and item list is hidden
	assert_bool(_menu.save_item_list.visible).is_false()
	assert_bool(_menu.no_saves_label.visible).is_true()

	# Restore stashed save files
	for file_name: String in existing_files:
		DirAccess.rename_absolute(SaveManager.SAVE_DIR + file_name + ".stashed", SaveManager.SAVE_DIR + file_name)


# Save list displays filename alongside formatted timestamp (SLS-6)
func test_save_list_shows_filename_and_timestamp() -> void:
	# Save a test file and refresh
	SaveManager.save_game(TEST_FILE_A, {"version": 10})
	_menu.refresh_save_list()

	# Find the item matching TEST_FILE_A
	var found_index: int = -1
	for i in _menu.save_item_list.item_count:
		if _menu.save_item_list.get_item_metadata(i) == TEST_FILE_A:
			found_index = i
			break

	# Item exists with formatted text
	assert_int(found_index).is_greater_equal(0)
	var text: String = _menu.save_item_list.get_item_text(found_index)
	assert_bool(text.begins_with(TEST_FILE_A)).is_true()
	assert_bool(text.contains("(")).is_true()
	assert_bool(text.contains(":")).is_true()


# Activating an item emits the actual filename, not the formatted label text
func test_activating_item_emits_actual_filename() -> void:
	# Save a test file and refresh
	SaveManager.save_game(TEST_FILE_A, {"version": 10})
	_menu.refresh_save_list()

	# Locate the item
	var target_index: int = -1
	for i in _menu.save_item_list.item_count:
		if _menu.save_item_list.get_item_metadata(i) == TEST_FILE_A:
			target_index = i
			break

	# Connect signal receiver
	var selected_files: Array[String] = []
	_menu.save_file_selected.connect(func(file_name: String) -> void: selected_files.append(file_name))

	# Activate item
	_menu._on_save_item_list_item_activated(target_index)

	# Verify emitted value
	assert_int(selected_files.size()).is_equal(1)
	assert_str(selected_files[0]).is_equal(TEST_FILE_A)


# Confirm load button emits the actual filename stored in metadata
func test_confirm_load_button_emits_filename() -> void:
	# Save a test file and refresh
	SaveManager.save_game(TEST_FILE_A, {"version": 10})
	_menu.refresh_save_list()

	# Locate the item
	var target_index: int = -1
	for i in _menu.save_item_list.item_count:
		if _menu.save_item_list.get_item_metadata(i) == TEST_FILE_A:
			target_index = i
			break

	# Select item and connect signal receiver
	_menu.save_item_list.select(target_index)
	var selected_files: Array[String] = []
	_menu.save_file_selected.connect(func(file_name: String) -> void: selected_files.append(file_name))

	# Press confirm load button
	_menu._on_confirm_load_button_pressed()

	# Verify emitted value
	assert_int(selected_files.size()).is_equal(1)
	assert_str(selected_files[0]).is_equal(TEST_FILE_A)


# Saves are sorted chronologically with newest first
func test_save_files_sorted_newest_first() -> void:
	# Create two save files with delay to guarantee distinct modification timestamps
	SaveManager.save_game(TEST_FILE_A, {"version": 10})
	OS.delay_msec(1100)
	SaveManager.save_game(TEST_FILE_B, {"version": 10})

	# Get sorted files
	var sorted_files: Array[String] = SaveManager.get_save_files_sorted_by_date()
	var index_a: int = sorted_files.find(TEST_FILE_A)
	var index_b: int = sorted_files.find(TEST_FILE_B)

	# File B should be listed before File A
	assert_bool(index_b < index_a).is_true()


# Button and list signals are connected to their handler methods in the scene
func test_signals_are_connected() -> void:
	# Verify button and list signals are hooked to expected methods
	assert_bool(_menu.confirm_load_button.pressed.is_connected(_menu._on_confirm_load_button_pressed)).is_true()
	assert_bool(_menu.back_button.pressed.is_connected(_menu._on_back_button_pressed)).is_true()
	assert_bool(_menu.save_item_list.item_activated.is_connected(_menu._on_save_item_list_item_activated)).is_true()
	assert_bool(_menu.save_item_list.item_selected.is_connected(_menu._on_save_item_list_item_selected)).is_true()
