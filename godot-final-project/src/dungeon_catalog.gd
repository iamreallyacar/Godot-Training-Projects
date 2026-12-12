class_name DungeonCatalog
extends RefCounted


func get_floor_one() -> FloorDefinition:
	var floor := FloorDefinition.new()
	floor.number = 1
	floor.size = Vector2i(16, 12)
	floor.tiles = _floor_one_tiles()
	floor.entrance = Vector2i(2, 9)
	floor.object_spawns = _floor_one_objects()
	floor.creature_spawns = _floor_one_creatures()
	return floor


func _floor_one_tiles() -> PackedStringArray:
	return PackedStringArray([
		"################",
		"#..............#",
		"#..............#",
		"#....##........#",
		"#....##........#",
		"#..............#",
		"#..............#",
		"#.........#....#",
		"#.........#....#",
		"#..............#",
		"#.............>#",
		"################",
	])


func _floor_one_objects() -> Array[EntitySpawn]:
	var objects: Array[EntitySpawn] = []
	objects.append(_make_spawn(&"campfire", Vector2i(9, 4), 0, [&"Burning"]))
	objects.append(_make_spawn(&"torch", Vector2i(3, 9), 0, [&"Burning"]))
	objects.append(_make_spawn(&"wooden_crate", Vector2i(6, 5), 3, [&"Solid", &"Flammable"]))
	objects.append(_make_spawn(&"wooden_crate", Vector2i(7, 5), 3, [&"Solid", &"Flammable"]))
	objects.append(_make_spawn(&"water_puddle", Vector2i(3, 6), 0, [&"Wet"]))
	objects.append(_make_spawn(&"water_flask", Vector2i(12, 9), 0, [&"Wet"]))
	objects.append(_make_spawn(&"edible_ration", Vector2i(4, 8), 0, [&"Edible"]))
	objects.append(_make_spawn(&"clay_pot", Vector2i(11, 8), 0, [&"Fragile"]))
	objects.append(_make_spawn(&"heavy_stone", Vector2i(12, 7), 0, [&"Solid", &"Heavy"]))
	objects.append(_make_spawn(&"moss_tuft", Vector2i(3, 2), 0, []))
	objects.append(_make_spawn(&"moss_tuft", Vector2i(13, 5), 0, []))
	return objects


func _floor_one_creatures() -> Array[EntitySpawn]:
	var creatures: Array[EntitySpawn] = []
	creatures.append(_make_spawn(&"slime", Vector2i(8, 2), 3, []))
	creatures.append(_make_spawn(&"slime", Vector2i(11, 2), 3, []))
	return creatures


func get_kind_name(kind: StringName) -> String:
	assert(false, "DungeonCatalog.get_kind_name is not implemented yet")
	return ""


func get_tag_explanation(tag: StringName) -> String:
	assert(false, "DungeonCatalog.get_tag_explanation is not implemented yet")
	return ""


func _make_spawn(
	kind: StringName, position: Vector2i, max_health: int, tags: Array[StringName]
) -> EntitySpawn:
	var spawn := EntitySpawn.new()
	spawn.kind = kind
	spawn.position = position
	spawn.max_health = max_health
	spawn.tags = tags.duplicate()
	return spawn
