class_name Terrain
extends RefCounted
# What the ground of a tile can be (see Requirements/World.md, Terrain). Saves and snapshots hold these
# numbers, so a number never changes meaning

enum Ground { GRASS = 0, FOREST_FLOOR = 1, WATER = 2, DIRT = 3 }

# [Provisional] The ground no one can stand on
const NOT_WALKABLE: Array[Ground] = [Ground.WATER]


# Returns whether a character may stand on a ground
static func is_walkable(ground: int) -> bool:
	return not NOT_WALKABLE.has(ground)


# Returns whether a number is a ground
static func is_ground(value: int) -> bool:
	return Ground.values().has(value)
