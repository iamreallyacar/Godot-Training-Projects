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


# Lets the given real time pass and returns what clients are told about it
func advance(seconds: float) -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	_act_ready(false, results)

	# Each pass stops at the next Actor to get ready, so no tick is skipped over
	var ticks_left: float = seconds * _ticks_per_second()
	while ticks_left > 0.0 and _time_moves():
		var paying: Array[GameObject] = _players_paying()
		var ticks: float = minf(ticks_left, _ticks_to_next_ready())
		_count_down(ticks)
		ticks_left -= ticks
		_act_ready(true, results)
		_tell_ready(paying, results)
	return results


# Lets ready Actors act: players first, then NPCs in id order
func _act_ready(time_moved: bool, results: Array[Dictionary]) -> void:
	_cancel_blocked_actions(time_moved, results)
	for player: GameObject in _world.players():
		if _next_turn(player) == 0.0 and _actions.has(player.id):
			_act_player(player, results)

	# NPCs ready when time stops still take their turns, so this asks whether time moved at all
	if not time_moved and not _time_moves():
		return
	for object: GameObject in _actors():
		if _next_turn(object) == 0.0 and not _world.players().has(object):
			_add_turn(object)


# Drops player actions that cannot make progress, which costs nothing. A player left ready is told
# so they can try something else; after time moved, _tell_ready has already covered them
func _cancel_blocked_actions(time_moved: bool, results: Array[Dictionary]) -> void:
	for player: GameObject in _world.players():
		if not _actions.has(player.id) or _world.can_apply(player, _actions[player.id]):
			continue
		_actions.erase(player.id)
		if not time_moved and _next_turn(player) == 0.0:
			results.append({"type": "ready", "id": player.id})


# Pays for a player's action, then carries it out
func _act_player(player: GameObject, results: Array[Dictionary]) -> void:
	var action: Dictionary = _actions[player.id]
	_actions.erase(player.id)
	_add_turn(player)
	results.append_array(_world.apply_action(player, action))


# Adds one turn to an object's Next Turn; SPD is read here, so a change applies from the next action
func _add_turn(object: GameObject) -> void:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	var attributes: AttributesTag = object.tag(AttributesTag.NAME)
	actor.next_turn += TURN_LENGTH_TICKS_AT_ONE_SPD / attributes.spd


# Returns whether any player needs time
func _time_moves() -> bool:
	for player: GameObject in _world.players():
		if _actions.has(player.id) or _next_turn(player) > 0.0:
			return true
	return false


# Returns how many ticks pass each second at the players' mean SPD
func _ticks_per_second() -> float:
	var total_spd: int = 0
	for player: GameObject in _world.players():
		var attributes: AttributesTag = player.tag(AttributesTag.NAME)
		total_spd += attributes.spd
	var mean_spd: float = float(total_spd) / _world.players().size()
	return TICK_RATE_AT_ONE_SPD / mean_spd


# Returns the ticks until the soonest Actor that is still counting down is ready
func _ticks_to_next_ready() -> float:
	var soonest: float = INF
	for object: GameObject in _actors():
		if _next_turn(object) > 0.0:
			soonest = minf(soonest, _next_turn(object))
	assert(soonest < INF, "Time is moving, but no Actor is counting down")
	return soonest


# Counts every Actor down; Next Turn never goes below 0
func _count_down(ticks: float) -> void:
	for object: GameObject in _actors():
		var actor: ActorTag = object.tag(ActorTag.NAME)
		var left: float = actor.next_turn - ticks
		actor.next_turn = 0.0 if left < READY_SNAP_TICKS else left


# Returns the players whose Next Turn is still counting down
func _players_paying() -> Array[GameObject]:
	var paying: Array[GameObject] = []
	for player: GameObject in _world.players():
		if _next_turn(player) > 0.0:
			paying.append(player)
	return paying


# Tells each player who just finished paying and has nothing queued that they can act
func _tell_ready(paying: Array[GameObject], results: Array[Dictionary]) -> void:
	for player: GameObject in paying:
		if _next_turn(player) == 0.0 and not _actions.has(player.id):
			results.append({"type": "ready", "id": player.id})


# Returns every Actor on the map, in id order
func _actors() -> Array[GameObject]:
	var actors: Array[GameObject] = []
	for object: GameObject in _world.map.objects:
		if object.has_tag(ActorTag.NAME):
			actors.append(object)
	return actors


# Returns the Next Turn of an object
func _next_turn(object: GameObject) -> float:
	var actor: ActorTag = object.tag(ActorTag.NAME)
	return actor.next_turn
