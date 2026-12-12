class_name FloorDefinition
extends RefCounted

const INVALID_TILE := Vector2i(-1, -1)

var number: int = 0
var size: Vector2i = Vector2i.ZERO
var tiles: PackedStringArray = PackedStringArray()
var entrance: Vector2i = Vector2i.ZERO
var stairs_up: Vector2i = INVALID_TILE
var stairs_down: Vector2i = INVALID_TILE
var goal: Vector2i = INVALID_TILE
var object_spawns: Array[EntitySpawn] = []
var creature_spawns: Array[EntitySpawn] = []


func is_inside(position: Vector2i) -> bool:
	return (
		position.x >= 0
		and position.y >= 0
		and position.x < size.x
		and position.y < size.y
	)


func is_floor_tile(position: Vector2i) -> bool:
	if not is_inside(position):
		return false
	if position.y >= tiles.size():
		return false
	var row := tiles[position.y]
	if position.x >= row.length():
		return false
	return row[position.x] != "#"


func is_stairs_up(position: Vector2i) -> bool:
	return stairs_up != INVALID_TILE and position == stairs_up


func is_stairs_down(position: Vector2i) -> bool:
	return stairs_down != INVALID_TILE and position == stairs_down


func is_goal(position: Vector2i) -> bool:
	return goal != INVALID_TILE and position == goal
