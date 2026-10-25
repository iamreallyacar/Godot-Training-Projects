extends Node2D
class_name BaseTestMap

# Base test harness providing an isolated, playable scenario environment.
# Sets up all required game systems (ActionSystem, TurnManager, Player, HUD)
# so test maps can run standalone via F6 or through the Test Maps menu.

# Scene used to give the player character their keyboard and mouse controls
const PLAYER_CONTROLLER_SCENE: PackedScene = preload("res://scenes/characters/controllers/player_controller.tscn")
# Title screen scene path to return to when exiting
const TITLE_SCREEN_PATH: String = "res://scenes/ui/title_screen.tscn"

# Display title of this test scenario
@export var test_title: String = "Test Scenario"
# Brief description or instructions for the tester
@export var test_description: String = "Press Esc or click Exit to return to title screen."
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

@onready var maps: Maps = $Maps
@onready var turn_manager: TurnManager = $TurnManager
@onready var action_system: ActionSystem = $ActionSystem
@onready var world_clock: WorldClock = $WorldClock
@onready var inventory_window: InventoryWindow = $InventoryWindow
@onready var health_bar: HealthBar = $HealthBar
@onready var info_hub: InfoHub = $InfoHub
@onready var message_log: MessageLog = $MessageLog
@onready var tool_belt: ToolBelt = get_node_or_null("ToolBelt")

@onready var test_title_label: Label = %TestTitleLabel
@onready var test_description_label: Label = %TestDescriptionLabel
@onready var restart_button: Button = %RestartButton
@onready var exit_button: Button = %ExitButton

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

	# Wire maps and info hub dependencies
	maps.world_clock = world_clock
	info_hub.maps = maps

	# Wire turn manager and clock progression
	turn_manager.tick_advanced.connect(world_clock.advance_tick)
	action_system.world_changed.connect(world_clock.send_to_clients)
	world_clock.week_passed.connect(maps.reset_generated_maps)

	# Connect character spawning across maps
	maps.character_spawned.connect(_on_world_character_spawned)

	# Wire inventory drop requests to action system
	inventory_window.drop_requested.connect(action_system._on_inventory_window_drop_requested)

	# Build the testing world and spawn the player
	_setup_world()
	_setup_player()

	# Update the UI overlay with scenario metadata
	_update_overlay()

	# Invoke scenario-specific setup in inherited scenes
	_setup_scenario()


# Catches hotkeys for rapid testing workflows (Esc to exit, Ctrl+R to restart)
func _unhandled_input(event: InputEvent) -> void:
	# Handle key press events
	var key_event: InputEventKey = event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo:
		if key_event.keycode == KEY_ESCAPE:
			_exit_to_title()
		elif key_event.keycode == KEY_R and key_event.ctrl_pressed:
			_restart_scenario()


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


# Populates the scenario header overlay with title and description text
func _update_overlay() -> void:
	# Set header labels
	test_title_label.text = test_title
	test_description_label.text = test_description


# Virtual hook overridden by specific test scenarios to add custom entities or state
func _setup_scenario() -> void:
	# Subclasses should override this function to configure test conditions
	pass


# ==============================================================================
# Character & Controls Handling
# ==============================================================================

# Adds controls to the player or AI behaviour to spawned NPCs
func _on_world_character_spawned(character: Character) -> void:
	# Provide player controls for local player, or NPC behaviour for others
	if character.is_player and character.slot == Network.local_slot:
		_add_local_player_controls(character)
	elif not character.is_player and multiplayer.is_server():
		var npc_controller: CharacterController = NPCBehaviours.create(character.behaviour)
		npc_controller.world = maps.world_of(character)
		character.set_controller(npc_controller)


# Gives the player character input controls, camera, and connects the UI
func _add_local_player_controls(character: Character) -> void:
	# Instantiate player controller and assign world context
	var controller: PlayerController = PLAYER_CONTROLLER_SCENE.instantiate()
	var world: World = maps.world_of(character)
	controller.tile_map = world.tile_map
	controller.world = world

	# Forward actions to action system
	controller.action_requested.connect(action_system.request_local_action, CONNECT_DEFERRED)
	character.set_controller(controller)

	# Connect HUD panels to the player
	inventory_window.set_character(character)
	if tool_belt:
		tool_belt.inventory_window = inventory_window
		tool_belt.set_character(character)
	health_bar.set_character(character)
	info_hub.set_world(world, maps)
	info_hub.player = character
	info_hub.debug_source = action_system.get_debug_text
	message_log.set_world(world)

	# Attach camera to follow the player if one is not already present
	var camera: Camera2D = character.get_node_or_null("Camera2D") as Camera2D
	if not camera:
		camera = Camera2D.new()
		camera.name = "Camera2D"
		character.add_child(camera)
	camera.make_current()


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


# Exits back to the title screen
func _exit_to_title() -> void:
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
