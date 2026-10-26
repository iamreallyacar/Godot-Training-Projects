extends Node2D
class_name BaseGameScene

# Base harness for playable game scenes (GameScene and BaseTestMap).
# Manages core game nodes, dependency wiring, HUD bindings, and character controller assignment.

# Scene used to give this computer's player their controls
const PLAYER_CONTROLLER_SCENE: PackedScene = preload("res://scenes/characters/controllers/player_controller.tscn")

@onready var maps: Maps = $Maps
@onready var action_system: ActionSystem = $ActionSystem
@onready var turn_manager: TurnManager = $TurnManager
@onready var world_clock: WorldClock = $WorldClock
@onready var inventory_window: InventoryWindow = $InventoryWindow
@onready var health_bar: HealthBar = $HealthBar
@onready var info_hub: InfoHub = $InfoHub
@onready var message_log: MessageLog = $MessageLog
@onready var tool_belt: ToolBelt = get_node_or_null("ToolBelt")


# ==============================================================================
# Subsystem Wiring
# ==============================================================================

# Wires common subsystem dependencies and signal listeners
func _setup_subsystems() -> void:
	# Provide world clock reference to maps
	maps.world_clock = world_clock

	# Provide maps reference to info hub
	info_hub.maps = maps

	# Characters joining the world get their controls or NPC AI
	maps.character_spawned.connect(_on_world_character_spawned)
	maps.player_changed_map.connect(_on_player_changed_map)

	# The world clock follows every tick the turn system advances
	turn_manager.tick_advanced.connect(world_clock.advance_tick)

	# Clients get the time after every step, since their own turn cycle never runs
	action_system.world_changed.connect(world_clock.send_to_clients)

	# Generated maps reset at the start of every week
	world_clock.week_passed.connect(maps.reset_generated_maps)

	# Forward inventory drop requests to action system if not already connected
	if inventory_window and not inventory_window.drop_requested.is_connected(action_system._on_inventory_window_drop_requested):
		inventory_window.drop_requested.connect(action_system._on_inventory_window_drop_requested)


# ==============================================================================
# Characters & Controls
# ==============================================================================

# A character joined the world: it gets its controls or NPC AI
func _on_world_character_spawned(character: Character) -> void:
	# Decide who controls it from this computer: this person, the NPC AI (host only), or nobody
	if character.is_player and character.slot == Network.local_slot:
		_add_local_player_controls(character)
	elif not character.is_player and multiplayer.is_server():
		var npc_controller: CharacterController = NPCBehaviours.create(character.behaviour)
		npc_controller.world = maps.world_of(character)
		character.set_controller(npc_controller)


# Handles a player character transitioning between maps, updating HUD context
func _on_player_changed_map(character: Character, _old_world: World, new_world: World) -> void:
	if character.is_player and character.slot == Network.local_slot:
		# Update UI components that observe the active world
		info_hub.set_world(new_world, maps)
		message_log.set_world(new_world)

		# Ensure camera remains current on the active player
		var camera: Camera2D = character.get_node_or_null("Camera2D") as Camera2D
		if camera:
			camera.make_current()


# Lets the person at this computer control the character, and follows it with the camera
func _add_local_player_controls(character: Character) -> void:
	# Input turns into actions for this character
	var controller: PlayerController = PLAYER_CONTROLLER_SCENE.instantiate()
	var world: World = maps.world_of(character)
	controller.tile_map = world.tile_map
	controller.world = world
	# Deferred, so Godot finishes handling the click before the turn runs. A turn that moves the player to another map
	# removes these controls, which would otherwise happen in the middle of the click
	controller.action_requested.connect(action_system.request_local_action, CONNECT_DEFERRED)
	character.set_controller(controller)

	# The inventory window shows this character's inventory and equipment
	inventory_window.set_character(character)

	# The tool belt shows this character's tool belt slots and active tool (GSC-3)
	if tool_belt:
		tool_belt.inventory_window = inventory_window
		tool_belt.set_character(character)

	# The health bar shows this character's HP
	health_bar.set_character(character)

	# The info hub shows characters hovered on this character's map
	info_hub.set_world(world, maps)
	info_hub.player = character
	# Only the host knows every character's energy and action, so only it can show the debug view
	if multiplayer.is_server():
		info_hub.debug_source = action_system.get_debug_text

	# The message log follows events on this character's map
	message_log.set_world(world)

	# Attach camera to follow the player if one is not already present
	var camera: Camera2D = character.get_node_or_null("Camera2D") as Camera2D
	if not camera:
		camera = Camera2D.new()
		camera.name = "Camera2D"
		character.add_child(camera)
	camera.make_current()
