class_name RulesEngine
extends RefCounted

var _catalog: DungeonCatalog
var _world: WorldState
var _floor_one: FloorDefinition = null


func _init(catalog: DungeonCatalog, world: WorldState) -> void:
	_catalog = catalog
	_world = world


func admit_player(slot: int) -> ActionOutcome:
	if _floor_one == null:
		_floor_one = _catalog.get_floor_one()
		_world.seed_floor(_floor_one)
	if _world.get_character(slot) == null:
		_world.add_character(slot, 1, &"player", _floor_one.entrance, 20)
	return _outcome(true, "", false)


func request_move(_slot: int, _target: Vector2i) -> ActionOutcome:
	_not_implemented("RulesEngine.request_move")
	return ActionOutcome.new()


func request_wait(_slot: int) -> ActionOutcome:
	_not_implemented("RulesEngine.request_wait")
	return ActionOutcome.new()


func _outcome(accepted: bool, message: String, turn_ended: bool) -> ActionOutcome:
	var outcome := ActionOutcome.new()
	outcome.accepted = accepted
	outcome.message = message
	outcome.turn_ended = turn_ended
	outcome.snapshot = _world.get_snapshot()
	return outcome


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
