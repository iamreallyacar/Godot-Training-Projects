class_name WorldState
extends RefCounted

class FloorState:
	var number: int = 0
	var turn_count: int = 0
	var entities: Array[EntityState] = []

var _floors: Dictionary[int, FloorState] = {}


func seed_floor(_definition: FloorDefinition) -> void:
	_not_implemented("WorldState.seed_floor")


func add_character(
	_slot: int,
	_floor_number: int,
	_kind: StringName,
	_position: Vector2i,
	_max_health: int
) -> EntityState:
	_not_implemented("WorldState.add_character")
	return EntityState.new()


func get_character(_slot: int) -> EntityState:
	_not_implemented("WorldState.get_character")
	return null


func get_entities_at(_floor_number: int, _position: Vector2i) -> Array[EntityState]:
	_not_implemented("WorldState.get_entities_at")
	return []


func move_entity(_entity_id: StringName, _target: Vector2i) -> void:
	_not_implemented("WorldState.move_entity")


func complete_turn(_floor_number: int) -> void:
	_not_implemented("WorldState.complete_turn")


func get_snapshot() -> WorldSnapshot:
	_not_implemented("WorldState.get_snapshot")
	return WorldSnapshot.new()


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
