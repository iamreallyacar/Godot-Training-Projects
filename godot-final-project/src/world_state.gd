class_name WorldState
extends RefCounted

class FloorState:
	var number: int = 0
	var turn_count: int = 0
	var turn_slot: int = 0
	var held_slots: Array[int] = []
	var entities: Array[EntityState] = []

var _floors: Dictionary[int, FloorState] = {}
var _victory_reached: bool = false


func is_victory_reached() -> bool:
	return _victory_reached


func set_victory_reached(reached: bool) -> void:
	_victory_reached = reached


func clear() -> void:
	_floors.clear()
	_victory_reached = false


func seed_floor(definition: FloorDefinition) -> void:
	var floor_state := FloorState.new()
	floor_state.number = definition.number
	floor_state.turn_count = 0
	floor_state.turn_slot = 0
	floor_state.held_slots = []
	var id_prefix := "" if definition.number == 1 else "f%d_" % definition.number
	for index: int in definition.object_spawns.size():
		var object_id := StringName("%sobject_%d" % [id_prefix, index + 1])
		floor_state.entities.append(
			_make_entity(object_id, definition.object_spawns[index], EntityState.Category.OBJECT, definition.number)
		)
	for index: int in definition.creature_spawns.size():
		var creature_id := StringName("%screature_%d" % [id_prefix, index + 1])
		floor_state.entities.append(
			_make_entity(creature_id, definition.creature_spawns[index], EntityState.Category.CREATURE, definition.number)
		)
	_floors[definition.number] = floor_state


func add_character(
	slot: int,
	floor_number: int,
	kind: StringName,
	position: Vector2i,
	max_health: int
) -> EntityState:
	assert(get_character(slot) == null, "each slot is admitted only once")
	assert(_floors.has(floor_number), "add_character requires an existing floor")
	var entity := EntityState.new()
	entity.id = StringName("player_%d" % slot)
	entity.kind = kind
	entity.category = EntityState.Category.CHARACTER
	entity.floor_number = floor_number
	entity.position = position
	entity.health = max_health
	entity.max_health = max_health
	entity.owner_slot = slot
	entity.carrier_slot = -1
	_floors[floor_number].entities.append(entity)
	return entity


func get_entity(entity_id: StringName) -> EntityState:
	for floor_number: int in _floors:
		for entity: EntityState in _floors[floor_number].entities:
			if entity.id == entity_id:
				return entity
	return null


func get_carried_objects(slot: int) -> Array[EntityState]:
	var carried: Array[EntityState] = []
	for floor_number: int in _floors:
		for entity: EntityState in _floors[floor_number].entities:
			if entity.category == EntityState.Category.OBJECT and entity.carrier_slot == slot:
				carried.append(entity)
	return carried


func attach_object(entity_id: StringName, slot: int) -> void:
	var object := get_entity(entity_id)
	assert(object != null and object.category == EntityState.Category.OBJECT, "attach_object requires an object")
	if object == null:
		return
	var character := get_character(slot)
	assert(character != null, "attach_object requires an admitted slot")
	if character == null:
		return
	assert(
		object.carrier_slot == -1 or object.carrier_slot == slot,
		"attach_object requires an unclaimed object"
	)
	object.carrier_slot = slot
	object.position = character.position


func detach_object(entity_id: StringName, position: Vector2i) -> void:
	var object := get_entity(entity_id)
	assert(
		object != null and object.category == EntityState.Category.OBJECT,
		"detach_object requires an object"
	)
	if object == null:
		return
	assert(object.carrier_slot != -1, "detach_object requires a carried object")
	object.carrier_slot = -1
	object.position = position


func damage_entity(entity_id: StringName, amount: int) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "damage_entity requires a known entity id")
	if entity == null:
		return
	entity.health = maxi(0, entity.health - amount)


func heal_entity(entity_id: StringName, amount: int) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "heal_entity requires a known entity id")
	if entity == null or entity.max_health <= 0:
		return
	entity.health = mini(entity.max_health, entity.health + amount)


func remove_entity(entity_id: StringName) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "remove_entity requires a known entity id")
	if entity == null:
		return
	assert(
		entity.category != EntityState.Category.CHARACTER,
		"remove_entity does not remove characters"
	)
	var floor_state := _floors[entity.floor_number]
	var kept: Array[EntityState] = []
	for candidate: EntityState in floor_state.entities:
		if candidate.id == entity_id:
			continue
		kept.append(candidate)
	floor_state.entities = kept


func add_tag(entity_id: StringName, tag: StringName) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "add_tag requires a known entity id")
	if entity == null:
		return
	if not entity.tags.has(tag):
		entity.tags.append(tag)


func remove_tag(entity_id: StringName, tag: StringName) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "remove_tag requires a known entity id")
	if entity == null:
		return
	entity.tags.erase(tag)
	entity.tag_timers.erase(tag)


func clear_tags(entity_id: StringName) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "clear_tags requires a known entity id")
	if entity == null:
		return
	entity.tags.clear()
	entity.tag_timers.clear()
	entity.heavy_step_count = 0


func set_tag_timer(entity_id: StringName, tag: StringName, turns: int) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "set_tag_timer requires a known entity id")
	if entity == null:
		return
	if turns <= 0:
		entity.tag_timers.erase(tag)
	else:
		entity.tag_timers[tag] = turns


func get_tag_timer(entity_id: StringName, tag: StringName) -> int:
	var entity := get_entity(entity_id)
	if entity == null:
		return 0
	return entity.tag_timers.get(tag, 0)


func clear_tag_timer(entity_id: StringName, tag: StringName) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "clear_tag_timer requires a known entity id")
	if entity == null:
		return
	entity.tag_timers.erase(tag)


func advance_heavy_step(entity_id: StringName) -> int:
	var entity := get_entity(entity_id)
	assert(entity != null, "advance_heavy_step requires a known entity id")
	if entity == null:
		return 0
	entity.heavy_step_count += 1
	return entity.heavy_step_count


func reset_heavy_step(entity_id: StringName) -> void:
	var entity := get_entity(entity_id)
	assert(entity != null, "reset_heavy_step requires a known entity id")
	if entity == null:
		return
	entity.heavy_step_count = 0


func get_entities_on_floor(floor_number: int) -> Array[EntityState]:
	var entities: Array[EntityState] = []
	if not _floors.has(floor_number):
		return entities
	for entity: EntityState in _floors[floor_number].entities:
		entities.append(entity)
	return entities


func get_character(slot: int) -> EntityState:
	for floor_number: int in _floors:
		for entity: EntityState in _floors[floor_number].entities:
			if entity.category == EntityState.Category.CHARACTER and entity.owner_slot == slot:
				return entity
	return null


func get_entities_at(floor_number: int, position: Vector2i) -> Array[EntityState]:
	var matches: Array[EntityState] = []
	if not _floors.has(floor_number):
		return matches
	for entity: EntityState in _floors[floor_number].entities:
		if entity.position != position:
			continue
		if entity.carrier_slot != -1:
			continue
		matches.append(entity)
	return matches


func get_character_slots_on_floor(floor_number: int) -> Array[int]:
	var slots: Array[int] = []
	if not _floors.has(floor_number):
		return slots
	for entity: EntityState in _floors[floor_number].entities:
		if entity.category == EntityState.Category.CHARACTER:
			slots.append(entity.owner_slot)
	slots.sort()
	return slots


func get_all_character_slots() -> Array[int]:
	var slots: Array[int] = []
	for floor_number: int in _floors:
		for entity: EntityState in _floors[floor_number].entities:
			if entity.category == EntityState.Category.CHARACTER:
				slots.append(entity.owner_slot)
	slots.sort()
	return slots


func move_character_to_floor(slot: int, target_floor: int, target_position: Vector2i) -> void:
	var character := get_character(slot)
	assert(character != null, "move_character_to_floor requires an admitted slot")
	if character == null:
		return
	assert(_floors.has(target_floor), "move_character_to_floor requires an existing target floor")
	if not _floors.has(target_floor):
		return
	var old_floor := character.floor_number
	if old_floor == target_floor:
		move_entity(character.id, target_position)
		return
	var source_state := _floors[old_floor]
	var dest_state := _floors[target_floor]
	var kept: Array[EntityState] = []
	var moved: Array[EntityState] = []
	for entity: EntityState in source_state.entities:
		var is_character := entity.category == EntityState.Category.CHARACTER and entity.owner_slot == slot
		var is_carried := entity.category == EntityState.Category.OBJECT and entity.carrier_slot == slot
		if is_character or is_carried:
			entity.floor_number = target_floor
			entity.position = target_position
			moved.append(entity)
		else:
			kept.append(entity)
	source_state.entities = kept
	source_state.held_slots.erase(slot)
	for entity: EntityState in moved:
		dest_state.entities.append(entity)


func restore_character_health(slot: int) -> void:
	var character := get_character(slot)
	assert(character != null, "restore_character_health requires an admitted slot")
	if character == null:
		return
	character.health = character.max_health


func get_turn_slot(floor_number: int) -> int:
	if not _floors.has(floor_number):
		return 0
	return _floors[floor_number].turn_slot


func set_turn_slot(floor_number: int, slot: int) -> void:
	assert(_floors.has(floor_number), "set_turn_slot requires an existing floor")
	_floors[floor_number].turn_slot = slot


func toggle_hold(floor_number: int, slot: int) -> void:
	assert(_floors.has(floor_number), "toggle_hold requires an existing floor")
	var character := get_character(slot)
	assert(
		character != null and character.floor_number == floor_number,
		"toggle_hold requires a character on the floor"
	)
	var held_slots := _floors[floor_number].held_slots
	if held_slots.has(slot):
		held_slots.erase(slot)
	else:
		held_slots.append(slot)
		held_slots.sort()


func is_floor_held(floor_number: int) -> bool:
	if not _floors.has(floor_number):
		return false
	return not _floors[floor_number].held_slots.is_empty()


func remove_character(slot: int) -> void:
	var character := get_character(slot)
	assert(character != null, "remove_character requires an admitted slot")
	var floor_state := _floors[character.floor_number]
	var kept: Array[EntityState] = []
	for entity: EntityState in floor_state.entities:
		if entity.category == EntityState.Category.CHARACTER and entity.owner_slot == slot:
			continue
		if entity.category == EntityState.Category.OBJECT and entity.carrier_slot == slot:
			continue
		kept.append(entity)
	floor_state.entities = kept
	floor_state.held_slots.erase(slot)


func move_entity(entity_id: StringName, target: Vector2i) -> void:
	var moved := get_entity(entity_id)
	assert(moved != null, "move_entity requires a known entity id")
	if moved == null:
		return
	moved.position = target
	if moved.category != EntityState.Category.CHARACTER:
		return
	var floor_state := _floors[moved.floor_number]
	for entity: EntityState in floor_state.entities:
		if entity.category == EntityState.Category.OBJECT and entity.carrier_slot == moved.owner_slot:
			entity.position = target


func complete_turn(floor_number: int) -> void:
	assert(_floors.has(floor_number), "complete_turn requires an existing floor")
	_floors[floor_number].turn_count += 1


func get_snapshot() -> WorldSnapshot:
	var snapshot := WorldSnapshot.new()
	snapshot.victory_reached = _victory_reached
	var floors: Array[FloorSnapshot] = []
	var floor_numbers: Array[int] = []
	for floor_number: int in _floors:
		floor_numbers.append(floor_number)
	floor_numbers.sort()
	for floor_number: int in floor_numbers:
		var floor_state := _floors[floor_number]
		var floor_snapshot := FloorSnapshot.new()
		floor_snapshot.number = floor_state.number
		floor_snapshot.turn_count = floor_state.turn_count
		floor_snapshot.turn_slot = floor_state.turn_slot
		floor_snapshot.held_slots = floor_state.held_slots.duplicate()
		var entities: Array[EntityState] = []
		for entity: EntityState in floor_state.entities:
			entities.append(_copy_entity(entity))
		floor_snapshot.entities = entities
		floors.append(floor_snapshot)
	snapshot.floors = floors
	return snapshot


func _make_entity(
	id: StringName,
	spawn: EntitySpawn,
	category: EntityState.Category,
	floor_number: int
) -> EntityState:
	var entity := EntityState.new()
	entity.id = id
	entity.kind = spawn.kind
	entity.category = category
	entity.floor_number = floor_number
	entity.position = spawn.position
	entity.health = spawn.max_health
	entity.max_health = spawn.max_health
	entity.tags = spawn.tags.duplicate()
	entity.owner_slot = -1
	entity.carrier_slot = -1
	return entity


func _copy_entity(entity: EntityState) -> EntityState:
	var copy := EntityState.new()
	copy.id = entity.id
	copy.kind = entity.kind
	copy.category = entity.category
	copy.floor_number = entity.floor_number
	copy.position = entity.position
	copy.health = entity.health
	copy.max_health = entity.max_health
	copy.tags = entity.tags.duplicate()
	copy.tag_timers = entity.tag_timers.duplicate()
	copy.heavy_step_count = entity.heavy_step_count
	copy.owner_slot = entity.owner_slot
	copy.carrier_slot = entity.carrier_slot
	return copy
