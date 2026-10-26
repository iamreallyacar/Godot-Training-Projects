extends Node
class_name ActionSystem

# Runs the turn cycle: takes players' actions, lets ready characters act in turn, and paces the steps

# Emitted after every step of the turn cycle, since each step changes positions, energy or the clock
signal world_changed

# What one step of the turn cycle did
enum Step {
	ACT, # A character took its turn
	PASS_TIME, # Time jumped forward to when the next character is ready
	STOP, # No one is ready and no player needs time, so the cycle ends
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

# Base turn pacing in seconds
const BASE_TURN_PACE: float = 0.20


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# Only the host runs turns. Clients keep no turn order, queued actions or turn log, and send their actions to the host
	if not multiplayer.is_server():
		return

	# Characters joining or leaving the world join or leave the turn order
	maps.character_spawned.connect(_on_world_character_spawned)
	maps.character_removed.connect(_on_world_character_removed)
	maps.player_changed_map.connect(_on_player_changed_map)
	maps.player_defeated.connect(_on_player_defeated)
	maps.cleared.connect(_on_world_cleared)


# ==============================================================================
# Debug
# ==============================================================================

# Returns a character's energy debt, Speed and queued action as text for the debug view, e.g. "Debt 0 / 0, Speed 100\nAction: move"
func get_debug_text(character: Character) -> String:
	var text: String = "Debt %s / 0, Speed %d" % [TurnLog.energy_text(character.current_energy), character.get_energy_per_tick()]

	# Players keep their action between turns; NPCs choose theirs when their turn comes
	if not character.is_player:
		return text + "\nAction: chosen on its turn"
	var action: Action = pending_actions.get(character.slot)
	return text + "\nAction: %s" % (action.get_type() if action else "none")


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

	# Check action validity. A refused click is normal play (e.g. a blocked tile), so it's only logged
	if not action.is_valid(maps.world_of(actor), actor):
		turn_log.add(turn_manager.ticks_passed, "%s %s refused" % [TurnLog.describe(actor), action.get_type()])
		return

	# Replace current actions with new actions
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

	# Unknown types and fields of the wrong type are refused. Our own game never sends these, so warn
	var action: Action = Actions.from_dict(action_data)
	if action == null:
		push_warning("[Actions] Refused a malformed action from peer %d: %s" % [multiplayer.get_remote_sender_id(), action_data])
		return

	# The sender decides whose action it is, never the action itself
	submit_action(Network.get_slot(multiplayer.get_remote_sender_id()), action)


# ==============================================================================
# Turn Cycle
# ==============================================================================

# Starts and maintains the single synchronized turn cycle: runs steps until one says stop, pausing after each turn batch
func _start_turn_cycle() -> void:
	# If a turn cycle is already running, exit immediately
	if is_processing_turn:
		return

	# Acquire the turn processing lock
	is_processing_turn = true
	var cycle_generation: int = _world_generation

	# Keep taking steps until no one has anything left to do
	while true:
		var step: Step = run_step()
		if step == Step.STOP:
			break
		world_changed.emit()

		# Pause once all characters ready on this tick have acted (TR-10)
		if step == Step.ACT:
			# If another character is still ready on this tick, let them act immediately
			if turn_manager.has_ready_characters(_is_idle):
				continue

			# All characters ready on this tick have acted; pause once so their animations finish together
			step_timer.wait_time = get_turn_pace()
			step_timer.start()
			await step_timer.timeout
			# The world was rebuilt during the pause, so this cycle belongs to a world that's gone
			if cycle_generation != _world_generation:
				return

	# Release the lock once no one has anything left to do
	is_processing_turn = false


# Returns the turn pace duration to wait after ready characters act
func get_turn_pace() -> float:
	return BASE_TURN_PACE


# Returns the average speed of all active players, or 100.0 if none
func get_mean_player_speed() -> float:
	var total_speed: float = 0.0
	var player_count: int = 0
	if maps:
		for player: Character in maps.get_players().values():
			if is_instance_valid(player) and not player.is_defeated():
				total_speed += player.get_energy_per_tick()
				player_count += 1
	if player_count == 0:
		return 100.0
	return total_speed / player_count


# Returns the step duration for an actor scaled by the mean player speed ratio
func get_actor_step_duration(actor: Character) -> float:
	var mean_speed: float = get_mean_player_speed()
	var actor_speed: float = maxf(10.0, float(actor.get_energy_per_tick()))
	return clampf(BASE_TURN_PACE * (mean_speed / actor_speed), 0.08, 0.60)


# Decides what happens next and does it: a ready character acts, time passes, or the cycle stops.
# Never waits, so tests can call it step by step
func run_step() -> Step:
	# 1. Player actions that can't make progress are cancelled before anything else happens (TR-8)
	_cancel_stuck_player_actions()

	# 2. Someone is ready: the first in turn order acts (TR-7, TR-11). Players with no action are left out (TR-12)
	var ready_characters: Array[Character] = turn_manager.get_ready_characters(_is_idle)
	_check_ready_order(ready_characters)
	if not ready_characters.is_empty():
		# A turn that spends no energy would leave the same character ready forever, so stop instead of freezing
		if not _take_turn(ready_characters[0]):
			return Step.STOP
		_check_energy_limits()
		return Step.ACT

	# 3. A player has an action or owes turns: time jumps to when the next character is ready (TR-6)
	if _players_need_time():
		_check_actions_can_progress()
		var ticks: int = _ticks_until_next_event()
		if not turn_log.check(ticks > 0, "ending", "players need time, but no character can ever become ready"):
			return Step.STOP
		turn_log.add(turn_manager.ticks_passed, "-> %d time passes %d ticks" % [turn_manager.ticks_passed + ticks, ticks])
		turn_manager.advance_ticks(ticks)
		_check_energy_limits()
		return Step.PASS_TIME

	# 4. Nothing left to do
	turn_log.add(turn_manager.ticks_passed, "cycle stops: no player needs time")
	return Step.STOP


# Returns true if a character is a player with no action. They stay out of the turn order (TR-12)
func _is_idle(character: Character) -> bool:
	return character.is_player and not pending_actions.has(character.slot)


# Returns true if a player has an action, or still owes turns for one worth several, like a world-map step (TR-6).
# Owed turns pass straight after the action, not when the player's next action starts
func _players_need_time() -> bool:
	if not pending_actions.is_empty():
		return true

	# Players paying off a multi-turn action still need time to pass
	for character: Character in maps.get_players().values():
		if character.current_energy < 0:
			return true
	return false


# Returns how many ticks until something needs the turn cycle: a character becomes ready, or a player
# with no action finishes paying off owed turns. -1 if neither will ever happen
func _ticks_until_next_event() -> int:
	var fewest_ticks: int = turn_manager.ticks_until_next_ready(_is_idle)

	# Idle players don't act, but time only passes until their owed turns are paid off
	for character: Character in maps.get_players().values():
		if not _is_idle(character) or character.current_energy >= 0:
			continue
		var ticks: int = turn_manager.ticks_until_energy(character, 0)
		if ticks >= 0 and (fewest_ticks < 0 or ticks < fewest_ticks):
			fewest_ticks = ticks
	return fewest_ticks


# Cancels player actions that can't make progress right now, before any time passes (TR-8)
func _cancel_stuck_player_actions() -> void:
	# keys() returns a copy, so erasing inside the loop is safe
	for slot: int in pending_actions.keys():
		var actor: Character = maps.get_player(slot)
		if not pending_actions[slot].can_progress(maps.world_of(actor), actor):
			turn_log.add(turn_manager.ticks_passed, "%s %s cancelled: can't make progress" % [
				TurnLog.describe(actor), pending_actions[slot].get_type()])
			pending_actions.erase(slot)


# Lets a ready character take one turn: a player continues their action, an NPC's controller picks one.
# Returns false if the turn broke a rule it can't continue past, which stops the turn cycle
func _take_turn(actor: Character) -> bool:
	var actor_name: String = TurnLog.describe(actor)
	var world: World = maps.world_of(actor)
	# Either broken rule would crash the turn below, so stop here
	if not turn_log.check(world != null, "TR-5", "%s acts but isn't on a loaded map" % actor_name):
		return false
	if not turn_log.check(not _is_idle(actor), "TR-12", "%s acts with no action" % actor_name):
		return false
	var energy_before: int = actor.current_energy

	# Player turn: perform one step of their action, then remove it once it's finished
	if actor.is_player:
		var slot: int = actor.slot
		var action: Action = pending_actions[slot]
		var finished: bool = _perform_turn(action, world, actor)
		if finished:
			pending_actions.erase(slot)

		# Actor identity is preserved across map transitions (P5)
		var energy_after: int = actor.current_energy
		turn_log.add(turn_manager.ticks_passed, "%s %s%s, energy %s -> %s" % [actor_name, action.get_type(),
			" (finished)" if finished else "", TurnLog.energy_text(energy_before), TurnLog.energy_text(energy_after)])
		if not turn_log.check(is_instance_valid(actor) and not actor.is_queued_for_deletion(), "TR-5", "%s was destroyed during its own turn" % actor_name):
			return false
		return turn_log.check(energy_after < energy_before, "TR-15", "%s took a turn without spending energy" % actor_name)

	# NPC turn: the controller picks an action, which is checked like a player's. An action that can't happen
	# right now becomes a wait, so the NPC still decides how its turn is spent (TR-18)
	if actor.controller == null:
		push_error("[Actions] %s has no controller, so it can only wait" % TurnLog.describe(actor))
	var npc_action: Action = actor.controller.choose_action() if actor.controller else null
	var chosen_type: String = npc_action.get_type() if npc_action else "nothing"
	if npc_action == null or not npc_action.is_valid(world, actor):
		npc_action = WaitAction.new()
	_perform_turn(npc_action, world, actor)
	# NPCs never change map, so the same object should still be here (see _perform_turn)
	if not turn_log.check(is_instance_valid(actor) and not actor.is_queued_for_deletion(), "TR-5", "%s left its map during its own turn" % actor_name):
		return false

	# Log what the NPC actually did, noting when its choice was swapped for a wait
	var npc_summary: String = npc_action.get_type()
	if npc_summary != chosen_type:
		npc_summary = "can't %s, waits instead" % chosen_type
	turn_log.add(turn_manager.ticks_passed, "%s %s, energy %s -> %s" % [actor_name, npc_summary,
		TurnLog.energy_text(energy_before), TurnLog.energy_text(actor.current_energy)])
	return turn_log.check(actor.current_energy < energy_before, "TR-15", "%s took a turn without spending energy" % actor_name)


# Spends the turns the action's next step costs, then performs it. Returns true when the action is finished.
# The only place a turn's energy is spent. Spending comes first, since an actor that changes map during perform
# becomes a new object and energy spent on the old one would be lost
func _perform_turn(action: Action, world: World, actor: Character) -> bool:
	var turns: int = action.get_step_cost(world, actor)
	turn_log.check(turns >= 1, "TR-15", "%s costs %d turns" % [action.get_type(), turns])
	actor.consume_energy(Character.ENERGY_PER_TURN * maxi(turns, 1))
	return action.perform(world, actor)


# ==============================================================================
# Rule Checks
# ==============================================================================

# TR-2: no character's energy is ever above zero (deficit model)
func _check_energy_limits() -> void:
	if not OS.is_debug_build():
		return
	for character in turn_manager.characters:
		turn_log.check(character.current_energy <= 0, "TR-2",
			"%s has %s energy" % [TurnLog.describe(character), TurnLog.energy_text(character.current_energy)])


# TR-8: every queued player action can still make progress before time passes
func _check_actions_can_progress() -> void:
	if not OS.is_debug_build():
		return
	for slot: int in pending_actions:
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


# A player character was defeated: forget its queued action (DTH-2)
func _on_player_defeated(character: Character) -> void:
	if character.is_player:
		pending_actions.erase(character.slot)


# A player character moved to another map: update its map in the turn order and forget its queued action (DTH-2)
func _on_player_changed_map(character: Character, _old_world: World, new_world: World) -> void:
	if character.is_player:
		pending_actions.erase(character.slot)
	turn_manager.update_character_map(character, new_world.map_id)


# The world is being rebuilt: any running cycle stops at its next pause, and a new one may start right away
func _on_world_cleared() -> void:
	_world_generation += 1
	is_processing_turn = false


# Triggered when the inventory window asks to drop items from a slot or from the cursor
func _on_inventory_window_drop_requested(slot_index: int, count: int, item_id: String = "") -> void:
	# If a slot index is provided, drop from slot; otherwise drop the specified item directly
	if slot_index >= 0:
		request_local_action(DropAction.new(slot_index, count))
	else:
		request_local_action(DropAction.new(-1, count, item_id))
