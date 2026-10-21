extends Node
class_name ActionSystem

# Runs the turn cycle: takes players' actions, lets ready characters act in turn, and paces the steps

# Emitted after every step of the turn cycle, since each step changes positions, energy or the clock
signal world_changed

# What a step of the turn cycle did
enum StepOutcome {
	ACTED, # A character took its turn
	IDLE_WAITED, # Only idle players were ready, so they waited a turn
	NOTHING, # No one could act
}

@export var maps: Maps
@export var turn_manager: TurnManager
# Tick to print every decision the turn cycle makes to the Output panel
@export var log_turns: bool = false:
	set(value):
		log_turns = value
		turn_log.print_lines = value

# Each player's current action, by slot
var pending_actions: Dictionary[int, Action] = {}

# Lock to keep only one turn cycle running at a time
var is_processing_turn: bool = false

# Goes up every time the world is rebuilt, so a turn cycle paused in the old world knows to stop
var _world_generation: int = 0

# Records the turn cycle's decisions and reports broken turn rules
var turn_log: TurnLog = TurnLog.new()

# Pauses after each step so movement can be followed by eye. Its own child, so it is freed with the scene on
# Return to Title and a waiting cycle never resumes on a freed scene
@onready var step_timer: Timer = $StepTimer


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Characters joining or leaving the world join or leave the turn order
	maps.character_spawned.connect(_on_world_character_spawned)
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
		var ticks_before: int = turn_manager.ticks_passed
		var outcome: StepOutcome = _take_step()
		world_changed.emit()
		_check_energy_limits()

		# A step that neither spent a turn nor passed time would repeat forever, so stop the cycle instead of freezing
		var made_progress: bool = outcome != StepOutcome.NOTHING or turn_manager.ticks_passed != ticks_before
		if not turn_log.check(made_progress, "ending", "a step neither spent a turn nor passed time"):
			break

		if outcome == StepOutcome.ACTED:
			anyone_acted = true
			step_timer.start()
			await step_timer.timeout
			# The world was rebuilt during the pause, so this cycle belongs to a world that's gone
			if generation != _world_generation:
				return
		_end_stuck_player_actions()
	turn_log.add(turn_manager.ticks_passed, "cycle stops: no player needs time")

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
			turn_log.add(turn_manager.ticks_passed, "%s %s cancelled: can't make progress" % [
				TurnLog.describe(actor), pending_actions[slot].get_type()])
			pending_actions.erase(slot)
			actor.clear_path()


# Advances time and lets the next ready character act
func _take_step() -> StepOutcome:
	# 1. Advance simulation ticks until at least one character has enough energy. Stops early once a player's
	# multi-turn action has been paid for, so its turns pass straight after it and not when the next action starts
	_check_actions_can_progress()
	var time_needed: bool = not _can_time_stop()
	var ticks_before: int = turn_manager.ticks_passed
	var ready_characters: Array[Character] = turn_manager.advance_ticks_until_ready(_can_time_stop)
	var ticks_waited: int = turn_manager.ticks_passed - ticks_before
	if ticks_waited > 0:
		turn_log.add(ticks_before, "-> %d time passes %d ticks" % [turn_manager.ticks_passed, ticks_waited])
		turn_log.check(time_needed, "TR-6", "time passed while no player had an action or owed turns")
	_check_ready_order(ready_characters)
	if ready_characters.is_empty():
		return StepOutcome.NOTHING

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
			turn_log.add(turn_manager.ticks_passed, "%s idle, waits a turn" % TurnLog.describe(character))
			character.consume_energy()
		return StepOutcome.IDLE_WAITED

	turn_log.check(maps.world_of(actor) != null, "TR-5", "%s acts but isn't on a loaded map" % TurnLog.describe(actor))
	turn_log.check(not actor.is_player or pending_actions.has(actor.slot), "TR-12",
		"%s acts with no action" % TurnLog.describe(actor))
	var energy_before: float = actor.current_energy

	# 3. Player Turn
	if actor.is_player:
		# Perform one step of the action, then remove it once it's finished
		var slot: int = actor.slot
		var action: Action = pending_actions[slot]
		var actor_name: String = TurnLog.describe(actor)
		var finished: bool = _perform_turn(action, maps.world_of(actor), actor)
		if finished:
			pending_actions.erase(slot)

		# A player who changed map is a new character object, so look them up again by slot
		var energy_after: float = maps.get_player(slot).current_energy if maps.get_player(slot) else energy_before
		turn_log.add(turn_manager.ticks_passed, "%s %s%s, energy %d -> %d" % [
			actor_name, action.get_type(), " (finished)" if finished else "", energy_before, energy_after])
		turn_log.check(energy_after < energy_before, "TR-15", "%s took a turn without spending energy" % actor_name)
		return StepOutcome.ACTED

	# 4. NPC Turn: the controller picks an action, which is checked like a player's
	actor.clear_path()
	var npc_action: Action = actor.controller.choose_action() if actor.controller else null
	# An action that can't happen right now becomes a wait, so the NPC still decides how its turn is spent
	var world: World = maps.world_of(actor)
	var chosen_type: String = npc_action.get_type() if npc_action else "nothing"
	if npc_action == null or not npc_action.is_valid(world, actor):
		npc_action = WaitAction.new()
	_perform_turn(npc_action, world, actor)

	var npc_text: String = npc_action.get_type()
	if npc_text != chosen_type:
		npc_text = "can't %s, waits instead" % chosen_type
	turn_log.add(turn_manager.ticks_passed, "%s %s, energy %d -> %d" % [
		TurnLog.describe(actor), npc_text, energy_before, actor.current_energy])
	turn_log.check(actor.current_energy < energy_before, "TR-15",
		"%s took a turn without spending energy" % TurnLog.describe(actor))
	return StepOutcome.ACTED


# Spends the turns the action's next step costs, then performs it. Returns true when the action is finished.
# The only place a turn's energy is spent. Spending comes first, since an actor that changes map during perform
# becomes a new object and energy spent on the old one would be lost
func _perform_turn(action: Action, world: World, actor: Character) -> bool:
	var turns: int = action.get_step_cost(world, actor)
	turn_log.check(turns >= 1, "TR-15", "%s costs %d turns" % [action.get_type(), turns])
	actor.consume_energy(Character.ACTION_ENERGY_THRESHOLD * maxi(turns, 1))
	return action.perform(world, actor)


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
# Rule Checks
# ==============================================================================

# TR-2: no character's energy is ever above a full turn
func _check_energy_limits() -> void:
	if not OS.is_debug_build():
		return
	for character in turn_manager.characters:
		turn_log.check(character.current_energy <= Character.ACTION_ENERGY_THRESHOLD, "TR-2",
			"%s has %s energy" % [TurnLog.describe(character), character.current_energy])


# TR-8: every queued player action can still make progress before time passes
func _check_actions_can_progress() -> void:
	if not OS.is_debug_build():
		return
	for slot in pending_actions:
		var actor: Character = maps.get_player(slot)
		turn_log.check(actor != null and pending_actions[slot].can_progress(maps.world_of(actor), actor), "TR-8",
			"player %d's %s can't make progress but is still queued" % [slot, pending_actions[slot].get_type()])


# TR-11: ready players come before NPCs, in slot order. NPC order is checked by TurnManager's sort itself
func _check_ready_order(ready_characters: Array[Character]) -> void:
	if not OS.is_debug_build():
		return
	for i in range(1, ready_characters.size()):
		var before: Character = ready_characters[i - 1]
		var after: Character = ready_characters[i]
		var in_order: bool = before.is_player or not after.is_player
		if before.is_player and after.is_player:
			in_order = before.slot < after.slot
		turn_log.check(in_order, "TR-11", "%s is ready before %s" % [TurnLog.describe(before), TurnLog.describe(after)])


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# A character joined the world: it takes turns, ordered by the map it is on
func _on_world_character_spawned(character: Character) -> void:
	turn_manager.register_character(character, maps.world_of(character).map_id)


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
