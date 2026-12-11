class_name DungeonCatalog
extends RefCounted


func get_floor_one() -> FloorDefinition:
	_not_implemented("DungeonCatalog.get_floor_one")
	return FloorDefinition.new()


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
