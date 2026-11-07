class_name TurnCycle
extends RefCounted
# Decides who acts and when (see [[Requirements/Turn Rules]]). Only this adds to Next Turn. What each Actor
# does comes from its controller, so players and NPCs take the same path through _take_turn

const TURN_LENGTH_TICKS_AT_ONE_SPD: float = 10000.0
const TICK_RATE_AT_ONE_SPD: float = 50000.0

# Keeps rounding errors in float ticks from splitting Actors who are ready on the same tick. Next Turn is a
# float because 10,000 / SPD is not always a whole number
const READY_SNAP_TICKS: float = 0.000001

# [Provisional] The fewest turns an action taken as a turn can cost; only one that skips the queue costs none
const FEWEST_TURNS: int = 1

var _world: GameWorld


# Makes the turn cycle of a world
func _init(world: GameWorld) -> void:
	_world = world


# Gives a player an action and returns what clients are told at once. It replaces the one they had, which
# may be under way. One that costs no turn runs now instead, so it leaves that one alone
func set_action(player: GameObject, action: Action) -> Array[Dictionary]:
	var turns: int = action.cost(_world, player)
	assert(turns >= 0, "An action cannot cost %d turns" % turns)
	if turns == 0:
		return _act_at_once(player, action)
	_controller(player).action = action
	return []


# Takes back a player's action, for a player who is leaving
func drop_action(player: GameObject) -> void:
	_controller(player).action = null


# Returns whether a player can act at once
func is_ready(player: GameObject) -> bool:
	return _next_turn(player) == 0.0


# Lets the given real time pass and returns what clients are told about it
func advance(seconds: float) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	_act_ready([], results)

	# Each pass stops at the next Actor to get ready, so no tick is skipped over. A map can start or
	# stop between passes, and the rate with it, so what is left is kept in seconds
	var seconds_left: float = seconds
	var active: Array[int] = _active_maps()
	while seconds_left > 0.0 and not active.is_empty():
		var paying: Array[GameObject] = _players_paying()
		var ticks_left: float = seconds_left * _ticks_per_second(active)
		var actors: Array[GameObject] = actors_on(active)
		var ticks: float = minf(minf(ticks_left, _ticks_to_next_ready(actors)), _world.clock.ticks_until_next_effect())
		_count_down(ticks, actors)
		_world.clock.advance(ticks)
		_run_due_effects(results)
		seconds_left *= 1.0 - ticks / ticks_left
		_act_ready(active, results)
		_tell_ready(paying, results)
		active = _active_maps()
	return results


# Returns the Actors on some maps: by map, then by id, as NPCs act (see
# [[Requirements/Turn Rules#Who Acts]]). Each map's list is in id order already, and a map named twice counts once
func actors_on(map_ids: Array[int]) -> Array[GameObject]:
	var in_order: Array[int] = map_ids.duplicate()
	in_order.sort()
	var actors: Array[GameObject] = []
	var last_map: int = GameObject.NO_MAP
	for map_id: int in in_order:
		if map_id != last_map:
			actors.append_array(_world.map_with_id(map_id).actors())
		last_map = map_id
	return actors


# Effects run before the Actors ready on the same tick, so a turn sees what they changed
func _run_due_effects(results: Array[Dictionary]) -> void:
	for effect: Callable in _world.clock.take_due_effects():
		var context: ActionContext = ActionContext.new(_world)
		effect.call(context)
		context.run()
		results.append_array(context.results)


# Lets ready Actors act: players first, then NPCs by map and id. NPCs act on the maps where time just
# moved and those active now, so one ready when time stops on its map still takes its turn
func _act_ready(moved_maps: Array[int], results: Array[Dictionary]) -> void:
	var time_moved: bool = not moved_maps.is_empty()
	_cancel_blocked_actions(time_moved, results)
	var acting_maps: Array[int] = moved_maps + _active_maps()
	for player: GameObject in _world.players_on_maps():
		if _next_turn(player) == 0.0:
			_take_turn(player, time_moved, results)

	# A player who just acted may have made a map active
	for object: GameObject in actors_on(acting_maps + _active_maps()):
		if _next_turn(object) == 0.0 and not _world.is_player(object):
			_take_turn(object, time_moved, results)


# Drops player actions that cannot make progress before any time passes
func _cancel_blocked_actions(time_moved: bool, results: Array[Dictionary]) -> void:
	for player: GameObject in _world.players_on_maps():
		var action: Action = _controller(player).action
		if action != null and not action.can_apply(_world, player):
			_cancel_action(player, time_moved, results)


# Drops a player's action, which costs nothing. A player left ready is told so they can try something
# else; after time moved, _tell_ready covers them. So a key held against the map edge resends its step every
# frame; for a remote client the round trip limits that to one step each way
func _cancel_action(player: GameObject, time_moved: bool, results: Array[Dictionary]) -> void:
	_controller(player).action = null
	if not time_moved and _next_turn(player) == 0.0:
		results.append(_ready_result(player))


# Takes a ready Actor's turn. The lists of a pass are made before it, so whoever acted earlier may have taken
# this Actor away. They may also have taken an action's target away, so the action is checked again here.
# The cost is paid first, and an action that continues stays with the controller
func _take_turn(object: GameObject, time_moved: bool, results: Array[Dictionary]) -> void:
	if not object.works(ActorTag.NAME):
		return
	var controller: Controller = _controller(object)
	var action: Action = controller.next_action(_world, object)
	if action == null:
		return
	if not action.can_apply(_world, object):
		_cancel_action(object, time_moved, results)
		return
	_add_turns(object, maxi(action.cost(_world, object), FEWEST_TURNS))
	var context: ActionContext = ActionContext.new(_world)
	context.raise(object, ActorTag.TURN_STARTED, {}, null)
	context.run()

	# The turn's start can defeat the Actor or take away what its action needs, and the turn stays spent. A
	# player who dies is still an Actor on a map, but their action is gone: PlayerDeath.wake clears it from outside
	# the cycle, so the action held here is compared with the controller's before it runs
	var can_still_act: bool = controller.action == action and object.works(ActorTag.NAME) and action.can_apply(_world, object)
	if not can_still_act or not context.perform(action, object):
		controller.action = null
	results.append_array(context.results)


# Runs an action that costs no turn, whatever the player is paying, and tells a ready player they still are
func _act_at_once(player: GameObject, action: Action) -> Array[Dictionary]:
	var context: ActionContext = ActionContext.new(_world)
	if action.can_apply(_world, player):
		var continues: bool = context.perform(action, player)
		assert(not continues, "An action that costs no turn cannot continue, as nothing would run its next step")
	if not _needs_time(player):
		context.results.append(_ready_result(player))
	return context.results


# Adds turns to an object's Next Turn; SPD is read here, so a change applies from the next action
func _add_turns(object: GameObject, turns: int) -> void:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	actor.next_turn += turns * TURN_LENGTH_TICKS_AT_ONE_SPD / Stats.attribute(object, AttributesTag.SPD)


# Returns the maps time is moving on: those of the players who need it
func _active_maps() -> Array[int]:
	var active: Array[int] = []
	for player: GameObject in _world.players_on_maps():
		if _needs_time(player) and not active.has(player.map_id):
			active.append(player.map_id)
	return active


# Returns whether a player needs time
func _needs_time(player: GameObject) -> bool:
	return _controller(player).action != null or _next_turn(player) > 0.0


# Returns how many ticks pass each second at the mean SPD of the players on active maps
func _ticks_per_second(active: Array[int]) -> float:
	var total_spd: int = 0
	var counted: int = 0
	for player: GameObject in _world.players_on_maps():
		if active.has(player.map_id):
			total_spd += Stats.attribute(player, AttributesTag.SPD)
			counted += 1
	var mean_spd: float = float(total_spd) / counted
	return TICK_RATE_AT_ONE_SPD / mean_spd


# Returns the ticks until the soonest Actor that is still counting down is ready
func _ticks_to_next_ready(actors: Array[GameObject]) -> float:
	var soonest: float = INF
	for object: GameObject in actors:
		if _next_turn(object) > 0.0:
			soonest = minf(soonest, _next_turn(object))
	assert(soonest < INF, "Time is moving, but no Actor is counting down")
	return soonest


# Counts down some Actors; Next Turn never goes below 0
func _count_down(ticks: float, actors: Array[GameObject]) -> void:
	for object: GameObject in actors:
		var actor: ActorTag = object.tag(ActorTag.NAME)
		var left: float = actor.next_turn - ticks
		actor.next_turn = 0.0 if left < READY_SNAP_TICKS else left


# Returns the players whose Next Turn is still counting down
func _players_paying() -> Array[GameObject]:
	var paying: Array[GameObject] = []
	for player: GameObject in _world.players_on_maps():
		if _next_turn(player) > 0.0:
			paying.append(player)
	return paying


# Tells each player who just finished paying and has nothing queued that they can act
func _tell_ready(paying: Array[GameObject], results: Array[Dictionary]) -> void:
	for player: GameObject in paying:
		if not _needs_time(player):
			results.append(_ready_result(player))


# Returns what tells a player they can act
func _ready_result(player: GameObject) -> Dictionary:
	return {"type": "ready", "id": player.id, "audience": Audience.player(player)}


# Returns what supplies an Actor's actions
func _controller(object: GameObject) -> Controller:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.controller


# Returns the Next Turn of an object
func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn
