class_name Sight
extends RefCounted
# What a character sees (see [[Requirements/NPC AI#Sight]])


# Returns whether a character sees another object: on its map and inside its sight range
static func sees(character: GameObject, other: GameObject) -> bool:
	if other.map_id == GameObject.NO_MAP or other.map_id != character.map_id:
		return false
	return covers(Stats.sight_range(character), character.tile, other.tile)


# Returns whether a sight range from one tile covers another. The range is a circle. EnemyBehavior calls this
# directly with a range it read once, as it asks about every Actor
static func covers(sight_range: int, from: Vector2i, to: Vector2i) -> bool:
	return Vector2(to - from).length_squared() <= sight_range * sight_range
