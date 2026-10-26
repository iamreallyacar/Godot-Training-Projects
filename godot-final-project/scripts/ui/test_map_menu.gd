extends Control
class_name TestMapMenu

# Menu listing available debug test scenes from res://scenes/debug/

# Emitted when a test map is chosen for launching
signal map_selected(scene_path: String)
# Emitted when the user wants to return to the title screen
signal back_requested

# Folder where test scenario scenes are located
const DEBUG_DIR: String = "res://scenes/debug/"

# Standard scenario display titles matching Test Instructions
const SCENARIO_TITLES: Dictionary = {
	"test_combat.tscn": "Combat & Targeting",
	"test_ranged_combat.tscn": "Ranged Combat",
	"test_dual_wield_and_equipment.tscn": "Dual Wield & Equipment",
	"test_inventory_and_ground_items.tscn": "Inventory & Ground Items",
	"test_progression_and_skills.tscn": "Progression & Skills",
	"test_pathfinding_and_movement.tscn": "Pathfinding & Movement",
	"test_settlement_and_claiming.tscn": "Settlement & Claiming",
	"test_world_map_travel.tscn": "World Map Travel",
	"test_playground.tscn": "Playground Sandbox",
	"test_edge_structures_and_doors.tscn": "Edge Structures & Doors",
	"test_tools_and_harvesting.tscn": "Tools & Harvesting",
	"test_turn_pacing.tscn": "Turn Pacing & Movement",
}

@onready var map_item_list: ItemList = %MapItemList
@onready var no_maps_label: Label = %NoMapsLabel
@onready var launch_button: Button = %LaunchButton
@onready var back_button: Button = %BackButton


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Keep the menu hidden until explicitly opened
	visible = false
	refresh_map_list()


# ==============================================================================
# Menu Control
# ==============================================================================

# Opens the menu and refreshes the test map list
func open() -> void:
	# Display the menu and update the scene list
	visible = true
	refresh_map_list()


# Closes the menu
func close() -> void:
	# Hide the menu overlay
	visible = false


# Queries the debug directory and populates the ItemList
func refresh_map_list() -> void:
	# Clear previous items and disable the launch button until selection
	map_item_list.clear()
	launch_button.disabled = true

	# Scan for all test scenario scene files
	var files: Array[String] = get_test_scene_files()
	if files.is_empty():
		# Show the empty notice when no test maps exist
		map_item_list.visible = false
		no_maps_label.visible = true
	else:
		# Display items in the list with clean titles
		map_item_list.visible = true
		no_maps_label.visible = false
		for scene_path: String in files:
			var display_name: String = format_scene_title(scene_path.get_file())
			var item_index: int = map_item_list.add_item(display_name)
			map_item_list.set_item_metadata(item_index, scene_path)


# Returns all valid test scenario scene file paths in the debug directory
static func get_test_scene_files() -> Array[String]:
	var result: Array[String] = []
	var dir: DirAccess = DirAccess.open(DEBUG_DIR)
	if not dir:
		return result

	# Iterate over all files inside the debug directory
	dir.list_dir_begin()
	var file_name: String = dir.get_next()
	while not file_name.is_empty():
		# Include only test_*.tscn scenes, ignoring base_test_map.tscn template
		if not dir.current_is_dir() and file_name.ends_with(".tscn"):
			if file_name.begins_with("test_") and file_name != "base_test_map.tscn":
				result.append(DEBUG_DIR + file_name)
		file_name = dir.get_next()
	dir.list_dir_end()

	# Sort the files alphabetically for consistent listing
	result.sort()
	return result


# Converts a scene filename into a clean readable title matching Test Instructions
static func format_scene_title(file_name: String) -> String:
	# Return predefined scenario title if known
	if SCENARIO_TITLES.has(file_name):
		return SCENARIO_TITLES[file_name]

	# Strip extension and prefix
	var base_name: String = file_name.trim_suffix(".tscn").trim_prefix("test_")

	# Capitalize each word separated by underscores
	var words: PackedStringArray = base_name.split("_")
	for i: int in words.size():
		words[i] = words[i].capitalize()

	# Join formatted words into title
	return " ".join(words)


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Enables the Launch button once a test map is selected
func _on_map_item_list_item_selected(_index: int) -> void:
	# Allow launching now that an item is selected
	launch_button.disabled = false


# Double clicking or pressing Enter on an item immediately launches it
func _on_map_item_list_item_activated(index: int) -> void:
	# Retrieve the scene path and emit selection
	var selected_path: String = str(map_item_list.get_item_metadata(index))
	map_selected.emit(selected_path)
	get_tree().change_scene_to_file(selected_path)


# Launches the selected test map
func _on_launch_button_pressed() -> void:
	# Check if an item is currently selected
	var selected_items: PackedInt32Array = map_item_list.get_selected_items()
	if selected_items.is_empty():
		return

	# Retrieve the scene path and emit selection
	var selected_path: String = str(map_item_list.get_item_metadata(selected_items[0]))
	map_selected.emit(selected_path)
	get_tree().change_scene_to_file(selected_path)


# Informs the parent title screen to return
func _on_back_button_pressed() -> void:
	# Notify parent and close
	back_requested.emit()
	close()
