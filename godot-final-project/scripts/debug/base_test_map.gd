extends BaseGameScene
class_name BaseTestMap

# Base test harness providing an isolated, playable scenario environment.
# Sets up all required game systems (ActionSystem, TurnManager, Player, HUD)
# so test maps can run standalone via F6 or through the Test Maps menu.

# Title screen scene path to return to when exiting
const TITLE_SCREEN_PATH: String = "res://scenes/ui/title_screen.tscn"

# Display title of this test scenario
@export var test_title: String = "Test Scenario"
# Initial tile coordinates where the player spawns
@export var player_spawn_tile: Vector2i = Vector2i(25, 25)
# Initial player display name
@export var player_name: String = "Tester"
# Optional custom scene path for handmade map tiles. If empty, generates a plains arena
@export var custom_map_scene_path: String = ""
# Initial player inventory items
@export var player_starting_inventory: Array[Dictionary] = [
	{"slot": 0, "item": "wood", "count": 10},
	{"slot": 1, "item": "sword", "count": 1},
]
# Initial player equipment items by slot name
@export var player_starting_equipment: Dictionary = {}
# Initial player progression data (character level, skill levels and exp)
@export var player_starting_progression: Dictionary = {}
# Initial player reputation
@export var player_starting_reputation: int = 0

@onready var test_title_label: Label = %TestTitleLabel
@onready var restart_button: Button = %RestartButton
@onready var exit_button: Button = %ExitButton
@onready var pause_menu: PauseMenu = get_node_or_null("PauseMenu")

# Reference to the local player character
var _local_player: Character


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Configure networking for standalone single-player execution
	Network.local_slot = Network.HOST_SLOT
	Network.register_player(multiplayer.get_unique_id(), Network.HOST_SLOT)

	# Wire common subsystems and signals
	_setup_subsystems()

	# Configure pause menu for test map if present
	if pause_menu:
		pause_menu.set_host_mode(false)
		pause_menu.return_to_title_requested.connect(_exit_to_title)
		pause_menu.quit_requested.connect(func() -> void: get_tree().quit())

	# Build the testing world and spawn the player
	_setup_world()
	_setup_player()

	# Update the UI overlay with scenario metadata
	_update_overlay()

	# Invoke scenario-specific setup in inherited scenes
	_setup_scenario()


# Catches hotkeys for rapid testing workflows (Ctrl+R to restart)
func _unhandled_input(event: InputEvent) -> void:
	# Handle key press events
	var key_event: InputEventKey = event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo:
		if key_event.keycode == KEY_R and key_event.ctrl_pressed:
			_restart_scenario()
		elif key_event.keycode == KEY_ESCAPE and not pause_menu:
			_exit_to_title()


# ==============================================================================
# Setup Methods
# ==============================================================================

# Builds the test map world instance
func _setup_world() -> void:
	# Determine whether to use a custom tile scene or a generated plains map
	var map_info: Dictionary = {"danger_rating": 0}
	if custom_map_scene_path.is_empty():
		map_info["type"] = "plains"
	else:
		map_info["scene"] = custom_map_scene_path

	# Set the home settlement id so player spawning knows the target
	maps.home_settlement_id = "test_map"
	maps.load_map("test_map", map_info)


# Spawns the local player character into the test map
func _setup_player() -> void:
	# Construct player initialization data
	var player_data: Dictionary = {
		"kind": Character.KIND,
		"name": player_name,
		"species": "placeholder",
		"class": "placeholder",
		"team": Character.Team.PLAYER,
		"slot": Network.HOST_SLOT,
		"grid_x": player_spawn_tile.x,
		"grid_y": player_spawn_tile.y,
		"map": "test_map",
		"inventory": player_starting_inventory,
		"equipment": player_starting_equipment,
		"progression": player_starting_progression,
		"reputation": player_starting_reputation,
	}

	# Spawn the player through Maps
	_local_player = maps.spawn_player(player_data)


# Populates the scenario header overlay with the scenario title
func _update_overlay() -> void:
	# Set header title
	test_title_label.text = test_title


# Virtual hook overridden by specific test scenarios to add custom entities or state
func _setup_scenario() -> void:
	# Subclasses should override this function to configure test conditions
	pass


# ==============================================================================
# Helper Methods for Test Scenarios
# ==============================================================================

# Spawns an NPC into the test map with optional customization
func spawn_npc(grid_pos: Vector2i, team: Character.Team = Character.Team.HOSTILE, behaviour: String = "wander", hp: int = 100, npc_name: String = "NPC", extra_data: Dictionary = {}) -> Character:
	var world: World = get_world()
	if not world:
		return null

	# Create entity dictionary with default species and class
	var data: Dictionary = {
		"kind": Character.KIND,
		"name": npc_name,
		"species": "placeholder",
		"class": "placeholder",
		"team": team,
		"behaviour": behaviour,
		"hp": hp,
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
	}

	# Merge any extra custom attributes such as resident status or equipment
	data.merge(extra_data, true)

	# Spawn and return character instance
	return world.spawn_entity(data) as Character


# Spawns a ground item into the test map
func spawn_item(grid_pos: Vector2i, item_id: String, count: int = 1) -> GroundItem:
	var world: World = get_world()
	if not world:
		return null

	# Create ground item dictionary
	var data: Dictionary = {
		"kind": GroundItem.KIND,
		"item_id": item_id,
		"count": count,
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
	}

	# Spawn and return ground item instance
	return world.spawn_entity(data) as GroundItem


# Returns the loaded test world instance
func get_world() -> World:
	# Query maps for the test world
	return maps.get_world("test_map")


# Returns the active local player character
func get_player() -> Character:
	# Return stored player reference or query maps
	if _local_player:
		return _local_player
	return maps.get_player(Network.HOST_SLOT)


# ==============================================================================
# Navigation & Actions
# ==============================================================================

# Restarts the active test scenario
func _restart_scenario() -> void:
	# Reload current scene tree
	get_tree().reload_current_scene()


# Exits back to the title screen, resetting network and session state cleanly
func _exit_to_title() -> void:
	# Clean up network registration
	Network.leave_game()

	# Clear pending save data
	SaveManager.pending_save_data = {}

	# Change scene to title screen
	get_tree().change_scene_to_file(TITLE_SCREEN_PATH)


# Callback when the restart button is clicked
func _on_restart_button_pressed() -> void:
	# Trigger scenario restart
	_restart_scenario()


# Callback when the exit button is clicked
func _on_exit_button_pressed() -> void:
	# Trigger return to title screen
	_exit_to_title()
