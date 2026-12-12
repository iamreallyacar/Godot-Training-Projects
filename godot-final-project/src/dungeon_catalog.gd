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
	match kind:
		&"campfire":
			return "Campfire"
		&"torch":
			return "Torch"
		&"wooden_crate":
			return "Wooden crate"
		&"water_puddle":
			return "Water puddle"
		&"water_flask":
			return "Water flask"
		&"edible_ration":
			return "Edible ration"
		&"clay_pot":
			return "Clay pot"
		&"heavy_stone":
			return "Heavy stone"
		&"moss_tuft":
			return "Moss tuft"
		_:
			assert(false, "no display name for object kind %s" % kind)
			return ""


func get_tag_explanation(tag: StringName) -> String:
	match tag:
		&"Solid":
			return "Solid: blocks movement into its tile."
		&"Fixed":
			return "Fixed: cannot be picked up, pushed, or thrown."
		&"Fragile":
			return "Fragile: any one hit destroys it."
		&"Heavy":
			return "Heavy: flies at most 2 tiles, crushes Fragile objects, and slows the character or creature carrying it."
		&"Edible":
			return "Edible: can be eaten to restore 5 health."
		&"Flammable":
			return "Flammable: catches Burning from nearby fire."
		&"Burning":
			return "Burning: deals 1 damage each turn and ignites nearby Flammable objects."
		&"Wet":
			return "Wet: prevents ignition, conducts electricity, and freezes when Cold is applied."
		&"Cold":
			return "Cold: freezes nearby Wet objects."
		&"Frozen":
			return "Frozen: cannot act, is destroyed by one hit, and thaws after 3 turns."
		&"Conductive":
			return "Conductive: carries a shock to adjacent Conductive objects."
		&"Acidic":
			return "Acidic: corrodes objects on the same or an adjacent tile."
		&"Corroded":
			return "Corroded: strips Fixed and Solid, adds Fragile, and deals 1 damage to characters and creatures each turn."
		&"Explosive":
			return "Explosive: detonates when burned or destroyed."
		&"Sticky":
			return "Sticky: holds characters and creatures in place until washed with Wet."
		&"Sweet":
			return "Sweet: hungry creatures chase and bite it first."
		&"Petrified":
			return "Petrified: cannot act, blocks movement, and can be pushed for 3 turns."
		_:
			assert(false, "no explanation for starter tag %s" % tag)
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
