extends Node
class_name ActionSystem

# Runs the turn cycle: takes players' actions, lets ready characters act in turn, and paces the steps

# Emitted after every step of the turn cycle, since each step changes positions, energy or the clock
signal world_changed

@export var maps: Maps
@export var turn_manager: TurnManager

# Each player's current action, by slot
var pending_actions: Dictionary[int, Action] = {}

# Lock to keep only one turn cycle running at a time
var is_processing_turn: bool = false

# Goes up every time the world is rebuilt, so a turn cycle paused in the old world knows to stop
var _world_generation: int = 0

# Pauses after each step so movement can be followed by eye. Its own child, so it is freed with the scene on
# Return to Title and a waiting cycle never resumes on a freed scene
@onready var step_timer: Timer = $StepTimer


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Characters joining or leaving the world join or leave the turn order
	maps.character_spawned.connect(turn_manager.register_character)
	maps.character_removed.connect(_on_world_character_removed)
	maps.cleared.connect(_on_world_cleared)


# ==============================================================================
# Action Pipeline
# ==============================================================================

# The single entry point for all player actions
func submit_action(slot: int, action: Action) -> void:
	# Get the character this player controls
	var actor: Character = maps.get_player(slot)
	if actor == null:
		push_warning("[Actions] No player in slot %d" % slot)
		return

	# Check action validity
	if not action.is_valid(maps.world_of(actor), actor):
		return

	# Replace current actions with new actions
	actor.clear_path()
	pending_actions[slot] = action

	# Start the synchronized turn cycle (if not already running)
	_start_turn_cycle()


# Sends an action for this computer's player: the host handles it directly, a client sends it to the host
func request_local_action(action: Action) -> void:
	if multiplayer.is_server():
		submit_action(Network.local_slot, action)
	else:
		_host_receive_action.rpc_id(1, action.to_dict())


# Host: a client wants its character to do something
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_action(action_data: Dictionary) -> void:
	if not multiplayer.is_server():
		return

	# Unknown types and fields of the wrong type are refused
	var action: Action = Actions.from_dict(action_data)
	if action == null:
		return

	# The sender decides whose action it is, never the action itself
	submit_action(Network.get_slot(multiplayer.get_remote_sender_id()), action)


# ==============================================================================
# Turn Cycle
# ==============================================================================

# Starts and maintains the single synchronized turn cycle
func _start_turn_cycle() -> void:
	# If a turn cycle is already running, exit immediately
	if is_processing_turn:
		return

	# Acquire the turn processing lock
	is_processing_turn = true
	var generation: int = _world_generation

	# Keep going until no player has anything to do or turns left to pay for, and no NPC is ready
	var anyone_acted: bool = false
	_end_stuck_player_actions()
	while has_active_player_actions() or has_player_energy_debt() or has_ready_npcs():
		var someone_acted: bool = _take_step()
		world_changed.emit()
		if someone_acted:
			anyone_acted = true
			step_timer.start()
			await step_timer.timeout
			# The world was rebuilt during the pause, so this cycle belongs to a world that's gone
			if generation != _world_generation:
				return
		_end_stuck_player_actions()

	# Idle players still ready on the last turn wait it out, like on every other turn of the cycle.
	# Otherwise they keep that turn and their next action happens before anyone else can act
	if anyone_acted:
		_end_idle_players_turns()

	# Release the lock once all characters have finished their turns for this round
	is_processing_turn = false


# Ends player actions that can't make progress right now, before any time passes
func _end_stuck_player_actions() -> void:
	# keys() returns a copy, so erasing inside the loop is safe
	for slot in pending_actions.keys():
		var actor: Character = maps.get_player(slot)
		if not pending_actions[slot].can_progress(maps.world_of(actor), actor):
			pending_actions.erase(slot)
			actor.clear_path()


# Advances time and lets the next ready character act. Returns true if someone acted
func _take_step() -> bool:
	# 1. Advance simulation ticks until at least one character has enough energy. Stops early once a player's
	# multi-turn action has been paid for, so its turns pass straight after it and not when the next action starts
	var ready_characters: Array[Character] = turn_manager.advance_ticks_until_ready(_can_time_stop)
	if ready_characters.is_empty():
		return false

	# 2. Pick the first ready character with something to do. Idle players are skipped, so a ready NPC
	# can never make them lose their turn
	var actor: Character = null
	for character in ready_characters:
		if not character.is_player or pending_actions.has(character.slot):
			actor = character
			break

	# Only idle players are ready, so time has to pass for another player's action; they wait a full turn
	if actor == null:
		for character in ready_characters:
			character.consume_energy()
		return false

	# 3. Player Turn
	if actor.is_player:
		# Perform one step of the action, then remove it once it's finished
		if pending_actions[actor.slot].perform(maps.world_of(actor), actor):
			pending_actions.erase(actor.slot)
		return true

	# 4. NPC Turn: the controller picks an action, which is checked like a player's
	actor.clear_path()
	var action: Action = actor.controller.choose_action() if actor.controller else null
	# An action that can't happen right now becomes a wait, so the NPC still decides how its turn is spent
	var world: World = maps.world_of(actor)
	if action == null or not action.is_valid(world, actor):
		action = WaitAction.new()
	action.perform(world, actor)

	# An NPC's turn always ends, even if its action finished without using energy
	if actor.can_act():
		actor.consume_energy()
	return true


# Returns true if any NPC currently has enough energy to act
func has_ready_npcs() -> bool:
	for character in turn_manager.characters:
		if not character.is_player and character.can_act():
			return true

	return false


# Returns true if any player has a queued action or is still walking their path
func has_active_player_actions() -> bool:
	# Check if any player has an action waiting
	if not pending_actions.is_empty():
		return true

	# Check if any player still has remaining path tiles to complete
	for character in maps.get_players().values():
		if character.has_path():
			return true

	return false


# Idle players who are ready to act wait a full turn
func _end_idle_players_turns() -> void:
	for character in maps.get_players().values():
		if character.can_act() and not pending_actions.has(character.slot):
			character.consume_energy()


# Returns true if any player still owes turns for an action worth several turns, like a world-map step
func has_player_energy_debt() -> bool:
	for character in maps.get_players().values():
		if character.current_energy < 0:
			return true

	return false


# Returns true if no player needs time to pass any more
func _can_time_stop() -> bool:
	return not has_active_player_actions() and not has_player_energy_debt()


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# A character is leaving the world: forget its turn and its queued action
func _on_world_character_removed(character: Character) -> void:
	if character.is_player:
		pending_actions.erase(character.slot)
	turn_manager.unregister_character(character)


# The world is being rebuilt: any running cycle stops at its next pause, and a new one may start right away
func _on_world_cleared() -> void:
	_world_generation += 1
	is_processing_turn = false


# Triggered when the inventory window asks to drop items from a slot
func _on_inventory_window_drop_requested(slot_index: int, count: int) -> void:
	request_local_action(DropAction.new(slot_index, count))
