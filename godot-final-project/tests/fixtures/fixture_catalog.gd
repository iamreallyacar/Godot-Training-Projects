class_name FixtureCatalog
extends DungeonCatalog

var _floors: Array[FloorDefinition] = []


func _init(floor_one: FloorDefinition, extra_floors: Array[FloorDefinition] = []) -> void:
	_floors = [floor_one]
	for extra: FloorDefinition in extra_floors:
		_floors.append(extra)


func get_floor_count() -> int:
	return _floors.size()


func get_all_floors() -> Array[FloorDefinition]:
	return _floors.duplicate()


func get_floor(number: int) -> FloorDefinition:
	for floor: FloorDefinition in _floors:
		if floor.number == number:
			return floor
	return null


func get_floor_one() -> FloorDefinition:
	return _floors[0]
