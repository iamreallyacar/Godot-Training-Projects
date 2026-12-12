class_name DungeonCatalog
extends RefCounted

const FLOOR_COUNT := 5


func get_floor_count() -> int:
	return FLOOR_COUNT


func get_all_floors() -> Array[FloorDefinition]:
	return [
		get_floor_one(),
		get_floor_two(),
		get_floor_three(),
		get_floor_four(),
		get_floor_five(),
	]


func get_floor(number: int) -> FloorDefinition:
	match number:
		1:
			return get_floor_one()
		2:
			return get_floor_two()
		3:
			return get_floor_three()
		4:
			return get_floor_four()
		5:
			return get_floor_five()
		_:
			assert(false, "no floor definition for floor %d" % number)
			return null


func get_floor_one() -> FloorDefinition:
	var floor := FloorDefinition.new()
	floor.number = 1
	floor.size = Vector2i(16, 12)
	floor.tiles = _floor_one_tiles()
	floor.entrance = Vector2i(2, 9)
	floor.stairs_down = Vector2i(14, 10)
	floor.object_spawns = _floor_one_objects()
	floor.creature_spawns = _floor_one_creatures()
	return floor


func get_floor_two() -> FloorDefinition:
	var floor := FloorDefinition.new()
	floor.number = 2
	floor.size = Vector2i(18, 12)
	floor.tiles = _floor_two_tiles()
	floor.stairs_up = Vector2i(1, 1)
	floor.stairs_down = Vector2i(16, 10)
	floor.object_spawns = _floor_two_objects()
	floor.creature_spawns = _floor_two_creatures()
	return floor


func get_floor_three() -> FloorDefinition:
	var floor := FloorDefinition.new()
	floor.number = 3
	floor.size = Vector2i(18, 14)
	floor.tiles = _floor_three_tiles()
	floor.stairs_up = Vector2i(1, 1)
	floor.stairs_down = Vector2i(16, 12)
	floor.object_spawns = _floor_three_objects()
	floor.creature_spawns = _floor_three_creatures()
	return floor


func get_floor_four() -> FloorDefinition:
	var floor := FloorDefinition.new()
	floor.number = 4
	floor.size = Vector2i(20, 14)
	floor.tiles = _floor_four_tiles()
	floor.stairs_up = Vector2i(1, 1)
	floor.stairs_down = Vector2i(18, 12)
	floor.object_spawns = _floor_four_objects()
	floor.creature_spawns = _floor_four_creatures()
	return floor


func get_floor_five() -> FloorDefinition:
	var floor := FloorDefinition.new()
	floor.number = 5
	floor.size = Vector2i(20, 14)
	floor.tiles = _floor_five_tiles()
	floor.stairs_up = Vector2i(1, 1)
	floor.goal = Vector2i(18, 12)
	floor.object_spawns = _floor_five_objects()
	floor.creature_spawns = _floor_five_creatures()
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


func _floor_two_tiles() -> PackedStringArray:
	return PackedStringArray([
		"##################",
		"#<....#..........#",
		"#.....#..........#",
		"#.....#..........#",
		"#.....#...###....#",
		"#.........#.#....#",
		"#.....#...#......#",
		"#.....#..........#",
		"#.....#..........#",
		"#.....#..........#",
		"#.....#.........>#",
		"##################",
	])


func _floor_three_tiles() -> PackedStringArray:
	return PackedStringArray([
		"##################",
		"#<...............#",
		"#................#",
		"#....##....##....#",
		"#....##....##....#",
		"#................#",
		"#................#",
		"#.......##.......#",
		"#.......##.......#",
		"#................#",
		"#....##..........#",
		"#....##..........#",
		"#...............>#",
		"##################",
	])


func _floor_four_tiles() -> PackedStringArray:
	return PackedStringArray([
		"####################",
		"#<.................#",
		"#..................#",
		"#.....##....##.....#",
		"#.....##....##.....#",
		"#..................#",
		"#..................#",
		"#.........##.......#",
		"#.........##.......#",
		"#..................#",
		"#....##......##....#",
		"#....##......##....#",
		"#.................>#",
		"####################",
	])


func _floor_five_tiles() -> PackedStringArray:
	return PackedStringArray([
		"####################",
		"#<.................#",
		"#..................#",
		"#....##......##....#",
		"#....##......##....#",
		"#..................#",
		"#........##........#",
		"#........##........#",
		"#..................#",
		"#....##......##....#",
		"#....##......##....#",
		"#..................#",
		"#.................G#",
		"####################",
	])


func _floor_one_objects() -> Array[EntitySpawn]:
	var objects: Array[EntitySpawn] = []
	objects.append(_make_spawn(&"campfire", Vector2i(9, 4), 0, [&"Burning", &"Fixed"]))
	objects.append(_make_spawn(&"torch", Vector2i(3, 9), 0, [&"Burning"]))
	objects.append(_make_spawn(&"wooden_crate", Vector2i(6, 5), 3, [&"Solid", &"Flammable"]))
	objects.append(_make_spawn(&"wooden_crate", Vector2i(7, 5), 3, [&"Solid", &"Flammable"]))
	objects.append(_make_spawn(&"water_puddle", Vector2i(3, 6), 0, [&"Wet", &"Fixed"]))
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


func _floor_two_objects() -> Array[EntitySpawn]:
	var objects: Array[EntitySpawn] = []
	objects.append(
		_make_spawn(&"metal_door", Vector2i(6, 5), 6, [&"Solid", &"Fixed", &"Conductive"])
	)
	objects.append(_make_spawn(&"acid_pool", Vector2i(3, 5), 0, [&"Acidic", &"Fixed"]))
	objects.append(_make_spawn(&"acid_vial", Vector2i(3, 3), 0, [&"Acidic"]))
	objects.append(_make_spawn(&"water_puddle", Vector2i(9, 8), 0, [&"Wet", &"Fixed"]))
	objects.append(_make_spawn(&"water_flask", Vector2i(4, 8), 0, [&"Wet"]))
	objects.append(_make_spawn(&"fixing_resin", Vector2i(3, 9), 0, []))
	objects.append(_make_spawn(&"spark_crystal", Vector2i(10, 2), 0, [&"Fixed"]))
	objects.append(_make_spawn(&"metal_grate", Vector2i(12, 2), 3, [&"Conductive"]))
	objects.append(_make_spawn(&"metal_grate", Vector2i(13, 2), 3, [&"Conductive"]))
	objects.append(_make_spawn(&"metal_grate", Vector2i(14, 2), 3, [&"Conductive"]))
	objects.append(_make_spawn(&"metal_grate", Vector2i(14, 3), 3, [&"Conductive"]))
	return objects


func _floor_two_creatures() -> Array[EntitySpawn]:
	var creatures: Array[EntitySpawn] = []
	creatures.append(_make_spawn(&"acid_slime", Vector2i(13, 8), 4, []))
	return creatures


func _floor_three_objects() -> Array[EntitySpawn]:
	var objects: Array[EntitySpawn] = []
	objects.append(_make_spawn(&"frost_vent", Vector2i(4, 6), 0, [&"Cold", &"Fixed"]))
	objects.append(_make_spawn(&"frost_flask", Vector2i(3, 2), 0, [&"Cold"]))
	objects.append(_make_spawn(&"water_puddle", Vector2i(6, 6), 0, [&"Wet", &"Fixed"]))
	objects.append(_make_spawn(&"water_flask", Vector2i(2, 8), 0, [&"Wet"]))
	objects.append(_make_spawn(&"explosive_keg", Vector2i(11, 6), 3, [&"Explosive", &"Flammable"]))
	objects.append(_make_spawn(&"explosive_keg", Vector2i(12, 6), 3, [&"Explosive", &"Flammable"]))
	objects.append(_make_spawn(&"heavy_stone", Vector2i(10, 10), 0, [&"Solid", &"Heavy"]))
	objects.append(_make_spawn(&"clay_pot", Vector2i(13, 10), 0, [&"Fragile"]))
	return objects


func _floor_three_creatures() -> Array[EntitySpawn]:
	var creatures: Array[EntitySpawn] = []
	creatures.append(_make_spawn(&"armored_brute", Vector2i(13, 4), 8, []))
	creatures.append(_make_spawn(&"slime", Vector2i(8, 3), 3, []))
	creatures.append(_make_spawn(&"slime", Vector2i(14, 8), 3, []))
	return creatures


func _floor_four_objects() -> Array[EntitySpawn]:
	var objects: Array[EntitySpawn] = []
	objects.append(_make_spawn(&"honey_jar", Vector2i(3, 3), 0, [&"Sticky", &"Sweet"]))
	objects.append(_make_spawn(&"honey_spill", Vector2i(6, 6), 0, [&"Sticky", &"Fixed"]))
	objects.append(_make_spawn(&"sweetcake", Vector2i(2, 5), 0, [&"Sweet", &"Edible"]))
	objects.append(_make_spawn(&"water_flask", Vector2i(3, 8), 0, [&"Wet"]))
	objects.append(_make_spawn(&"petrify_flask", Vector2i(14, 5), 0, []))
	return objects


func _floor_four_creatures() -> Array[EntitySpawn]:
	var creatures: Array[EntitySpawn] = []
	creatures.append(_make_spawn(&"hungry_beast", Vector2i(11, 2), 5, []))
	creatures.append(_make_spawn(&"hungry_beast", Vector2i(15, 9), 5, []))
	creatures.append(_make_spawn(&"knight", Vector2i(16, 4), 8, []))
	return creatures


func _floor_five_objects() -> Array[EntitySpawn]:
	var objects: Array[EntitySpawn] = []
	objects.append(_make_spawn(&"campfire", Vector2i(4, 6), 0, [&"Burning", &"Fixed"]))
	objects.append(_make_spawn(&"water_puddle", Vector2i(6, 7), 0, [&"Wet", &"Fixed"]))
	objects.append(_make_spawn(&"water_flask", Vector2i(3, 3), 0, [&"Wet"]))
	objects.append(_make_spawn(&"frost_vent", Vector2i(8, 3), 0, [&"Cold", &"Fixed"]))
	objects.append(_make_spawn(&"acid_pool", Vector2i(11, 3), 0, [&"Acidic", &"Fixed"]))
	objects.append(_make_spawn(&"acid_vial", Vector2i(12, 5), 0, [&"Acidic"]))
	objects.append(_make_spawn(&"spark_crystal", Vector2i(15, 5), 0, [&"Fixed"]))
	objects.append(_make_spawn(&"honey_jar", Vector2i(4, 11), 0, [&"Sticky", &"Sweet"]))
	objects.append(_make_spawn(&"sweetcake", Vector2i(8, 11), 0, [&"Sweet", &"Edible"]))
	objects.append(_make_spawn(&"petrify_flask", Vector2i(12, 11), 0, []))
	return objects


func _floor_five_creatures() -> Array[EntitySpawn]:
	var creatures: Array[EntitySpawn] = []
	creatures.append(_make_spawn(&"guardian", Vector2i(16, 10), 12, []))
	return creatures


func get_kind_name(kind: StringName) -> String:
	match kind:
		&"player":
			return "Player"
		&"slime":
			return "Slime"
		&"acid_slime":
			return "Acid slime"
		&"armored_brute":
			return "Armored brute"
		&"hungry_beast":
			return "Hungry beast"
		&"knight":
			return "Knight"
		&"guardian":
			return "Guardian"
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
		&"metal_door":
			return "Metal door"
		&"acid_pool":
			return "Acid pool"
		&"acid_vial":
			return "Acid vial"
		&"fixing_resin":
			return "Fixing resin"
		&"spark_crystal":
			return "Spark crystal"
		&"metal_grate":
			return "Metal grate"
		&"frost_vent":
			return "Frost vent"
		&"frost_flask":
			return "Frost flask"
		&"explosive_keg":
			return "Explosive keg"
		&"honey_jar":
			return "Honey jar"
		&"honey_spill":
			return "Honey spill"
		&"sweetcake":
			return "Sweetcake"
		&"petrify_flask":
			return "Petrify flask"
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
