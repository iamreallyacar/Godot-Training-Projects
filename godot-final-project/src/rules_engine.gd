class_name RulesEngine
extends RefCounted

var _catalog: DungeonCatalog
var _world: WorldState


func _init(catalog: DungeonCatalog, world: WorldState) -> void:
	_catalog = catalog
	_world = world


func admit_player(_slot: int) -> ActionOutcome:
	_not_implemented("RulesEngine.admit_player")
	return ActionOutcome.new()


func request_move(_slot: int, _target: Vector2i) -> ActionOutcome:
	_not_implemented("RulesEngine.request_move")
	return ActionOutcome.new()


func request_wait(_slot: int) -> ActionOutcome:
	_not_implemented("RulesEngine.request_wait")
	return ActionOutcome.new()


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
