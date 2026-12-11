class_name FloorDefinition
extends RefCounted

var number: int = 0
var size: Vector2i = Vector2i.ZERO
var tiles: PackedStringArray = PackedStringArray()
var entrance: Vector2i = Vector2i.ZERO
var object_spawns: Array[EntitySpawn] = []
var creature_spawns: Array[EntitySpawn] = []


func is_inside(_position: Vector2i) -> bool:
	_not_implemented("FloorDefinition.is_inside")
	return false


func is_floor_tile(_position: Vector2i) -> bool:
	_not_implemented("FloorDefinition.is_floor_tile")
	return false


func _not_implemented(method: String) -> void:
	assert(false, "%s is not implemented yet" % method)
