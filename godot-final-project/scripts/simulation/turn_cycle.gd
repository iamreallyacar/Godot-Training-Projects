class_name TurnCycle
extends RefCounted
# Decides who acts and when (see Requirements/Turn Rules.md). Only this adds to Next Turn

const TURN_LENGTH_TICKS_AT_ONE_SPD: float = 10000.0
const TICK_RATE_AT_ONE_SPD: float = 50000.0

# Keeps rounding errors in float ticks from splitting Actors who are ready on the same tick
const READY_SNAP_TICKS: float = 0.000001

var _world: GameWorld

# The action each player has waiting, by object id
var _actions: Dictionary[int, Dictionary] = {}


# Makes the turn cycle of a world
func _init(world: GameWorld) -> void:
	_world = world


# Gives a player their action, replacing the one they had
func set_action(player: GameObject, action: Dictionary) -> void:
	_actions[player.id] = action


# Takes back a player's action, for a player who is leaving
func drop_action(player: GameObject) -> void:
	_actions.erase(player.id)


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
	while seconds_left > 0.0 and not _active_maps().is_empty():
		var active: Array[int] = _active_maps()
		var paying: Array[GameObject] = _players_paying()
		var ticks_left: float = seconds_left * _ticks_per_second(active)
		var ticks: float = minf(ticks_left, _ticks_to_next_ready(active))
		_count_down(ticks, active)
		seconds_left *= 1.0 - ticks / ticks_left
		_act_ready(active, results)
		_tell_ready(paying, results)
	return results


# Returns the Actors on some maps: by map, then by id, as NPCs act (see Requirements/Turn Rules.md, Who Acts)
func actors_on(map_ids: Array[int]) -> Array[GameObject]:
	var actors: Array[GameObject] = []
	for map_id: int in _world.map_ids():
		if not map_ids.has(map_id):
			continue
		for object: GameObject in _world.map_with_id(map_id).objects:
			if object.works(ActorTag.NAME):
				actors.append(object)
	actors.sort_custom(_acts_first)
	return actors


# Lets ready Actors act: players first, then NPCs by map and id. NPCs act on the maps where time just
# moved and those active now, so one ready when time stops on its map still takes its turn
func _act_ready(moved_maps: Array[int], results: Array[Dictionary]) -> void:
	_cancel_blocked_actions(not moved_maps.is_empty(), results)
	var acting_maps: Array[int] = moved_maps + _active_maps()
	for player: GameObject in _world.players_on_maps():
		if _next_turn(player) == 0.0 and _actions.has(player.id):
			_act_player(player, not moved_maps.is_empty(), results)

	# A player who just acted may have made a map active
	for object: GameObject in actors_on(acting_maps + _active_maps()):
		if _next_turn(object) == 0.0 and not _world.players().has(object):
			_add_turn(object)


# Drops player actions that cannot make progress before any time passes
func _cancel_blocked_actions(time_moved: bool, results: Array[Dictionary]) -> void:
	for player: GameObject in _world.players_on_maps():
		if _actions.has(player.id) and not _world.can_apply(player, _actions[player.id]):
			_cancel_action(player, time_moved, results)


# Drops a player's action, which costs nothing. A player left ready is told so they can try something
# else; after time moved, _tell_ready covers them
func _cancel_action(player: GameObject, time_moved: bool, results: Array[Dictionary]) -> void:
	_actions.erase(player.id)
	if not time_moved and _next_turn(player) == 0.0:
		results.append({"type": "ready", "id": player.id})


# Pays for a player's action, then carries it out; a player who acted just before may have taken its
# target away, so it is checked again here
func _act_player(player: GameObject, time_moved: bool, results: Array[Dictionary]) -> void:
	var action: Dictionary = _actions[player.id]
	if not _world.can_apply(player, action):
		_cancel_action(player, time_moved, results)
		return
	_actions.erase(player.id)
	_add_turn(player)
	results.append_array(_world.apply_action(player, action))


# Adds one turn to an object's Next Turn; SPD is read here, so a change applies from the next action
func _add_turn(object: GameObject) -> void:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	actor.next_turn += TURN_LENGTH_TICKS_AT_ONE_SPD / Stats.attribute(object, AttributesTag.SPD)


# Returns the maps time is moving on: those of the players who need it
func _active_maps() -> Array[int]:
	var active: Array[int] = []
	for player: GameObject in _world.players_on_maps():
		if _needs_time(player) and not active.has(player.map_id):
			active.append(player.map_id)
	return active


# Returns whether a player needs time
func _needs_time(player: GameObject) -> bool:
	return _actions.has(player.id) or _next_turn(player) > 0.0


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
func _ticks_to_next_ready(active: Array[int]) -> float:
	var soonest: float = INF
	for object: GameObject in actors_on(active):
		if _next_turn(object) > 0.0:
			soonest = minf(soonest, _next_turn(object))
	assert(soonest < INF, "Time is moving, but no Actor is counting down")
	return soonest


# Counts down every Actor on the active maps; Next Turn never goes below 0
func _count_down(ticks: float, active: Array[int]) -> void:
	for object: GameObject in actors_on(active):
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
		if _next_turn(player) == 0.0 and not _actions.has(player.id):
			results.append({"type": "ready", "id": player.id})


# Returns whether one Actor comes before another in the turn order
func _acts_first(first: GameObject, second: GameObject) -> bool:
	if first.map_id != second.map_id:
		return first.map_id < second.map_id
	return first.id < second.id


# Returns the Next Turn of an object
func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn
