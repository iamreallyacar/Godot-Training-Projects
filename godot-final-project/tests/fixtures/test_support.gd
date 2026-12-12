class_name TestSupport
extends RefCounted


static func make_spawn(
	kind: StringName,
	position: Vector2i,
	max_health: int = 0,
	tags: Array[StringName] = []
) -> EntitySpawn:
	var spawn := EntitySpawn.new()
	spawn.kind = kind
	spawn.position = position
	spawn.max_health = max_health
	spawn.tags = tags.duplicate()
	return spawn


static func make_floor(
	tiles: PackedStringArray,
	entrance: Vector2i,
	objects: Array[EntitySpawn] = [],
	creatures: Array[EntitySpawn] = [],
	number: int = 1
) -> FloorDefinition:
	var definition := FloorDefinition.new()
	definition.number = number
	definition.size = Vector2i(tiles[0].length(), tiles.size())
	definition.tiles = tiles.duplicate()
	definition.entrance = entrance
	for y: int in tiles.size():
		var row := tiles[y]
		for x: int in row.length():
			var cell := row[x]
			if cell == "<":
				definition.stairs_up = Vector2i(x, y)
			elif cell == ">":
				definition.stairs_down = Vector2i(x, y)
			elif cell == "G":
				definition.goal = Vector2i(x, y)
	definition.object_spawns = objects.duplicate()
	definition.creature_spawns = creatures.duplicate()
	return definition


static func open_room(width: int, height: int, entrance: Vector2i) -> FloorDefinition:
	var rows := PackedStringArray()
	for y: int in height:
		var row := ""
		for x: int in width:
			if x == 0 or y == 0 or x == width - 1 or y == height - 1:
				row += "#"
			else:
				row += "."
		rows.append(row)
	return make_floor(rows, entrance)


static func make_engine_harness(catalog: DungeonCatalog) -> EngineHarness:
	return EngineHarness.new(catalog)


static func make_session_harness(catalog: DungeonCatalog) -> SessionHarness:
	return SessionHarness.new(catalog)


static func floor_of(snapshot: WorldSnapshot, floor_number: int) -> FloorSnapshot:
	if snapshot == null:
		return null
	for floor: FloorSnapshot in snapshot.floors:
		if floor.number == floor_number:
			return floor
	return null


static func entities_of_kind(snapshot: WorldSnapshot, kind: StringName) -> Array[EntityState]:
	var matches: Array[EntityState] = []
	if snapshot == null:
		return matches
	for floor: FloorSnapshot in snapshot.floors:
		for entity: EntityState in floor.entities:
			if entity.kind == kind:
				matches.append(entity)
	return matches


static func entities_with_category(
	snapshot: WorldSnapshot,
	category: EntityState.Category
) -> Array[EntityState]:
	var matches: Array[EntityState] = []
	if snapshot == null:
		return matches
	for floor: FloorSnapshot in snapshot.floors:
		for entity: EntityState in floor.entities:
			if entity.category == category:
				matches.append(entity)
	return matches


static func entity_by_id(snapshot: WorldSnapshot, entity_id: StringName) -> EntityState:
	if snapshot == null:
		return null
	for floor: FloorSnapshot in snapshot.floors:
		for entity: EntityState in floor.entities:
			if entity.id == entity_id:
				return entity
	return null


static func turn_count(snapshot: WorldSnapshot, floor_number: int) -> int:
	var floor := floor_of(snapshot, floor_number)
	if floor == null:
		return -1
	return floor.turn_count


static func has_tag(entity: EntityState, tag: StringName) -> bool:
	if entity == null:
		return false
	return entity.tags.has(tag)


static func character_for_slot(snapshot: WorldSnapshot, slot: int) -> EntityState:
	if snapshot == null:
		return null
	for floor: FloorSnapshot in snapshot.floors:
		for entity: EntityState in floor.entities:
			if entity.category == EntityState.Category.CHARACTER and entity.owner_slot == slot:
				return entity
	return null


static func turn_slot(snapshot: WorldSnapshot, floor_number: int) -> int:
	var floor := floor_of(snapshot, floor_number)
	if floor == null:
		return -1
	return floor.turn_slot


static func held_slots(snapshot: WorldSnapshot, floor_number: int) -> Array[int]:
	var slots: Array[int] = []
	var floor := floor_of(snapshot, floor_number)
	if floor == null:
		return slots
	slots.append_array(floor.held_slots)
	return slots


static func find_button(root: Node, exact_text: String) -> Button:
	for node: Node in root.find_children("*", "Button", true, false):
		var button := node as Button
		if button.text == exact_text:
			return button
	return null


static func find_button_containing(root: Node, fragment: String) -> Button:
	for node: Node in root.find_children("*", "Button", true, false):
		var button := node as Button
		if button.text.contains(fragment):
			return button
	return null
