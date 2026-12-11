class_name FixtureCatalog
extends DungeonCatalog

var _floor_one: FloorDefinition


func _init(floor_one: FloorDefinition) -> void:
	_floor_one = floor_one


func get_floor_one() -> FloorDefinition:
	return _floor_one
