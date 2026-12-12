class_name RulesEngine
extends RefCounted

const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
]
const INVALID_STEP := Vector2i(-1, -1)
const ATTACK_DAMAGE := 3
const CREATURE_ATTACK_DAMAGE := 1
const MAX_CARRIED_OBJECTS := 4
const THROW_RANGE := 6
const HEAVY_THROW_RANGE := 2
const THROW_DAMAGE := 3
const EAT_HEAL_AMOUNT := 5
const VICTORY_MESSAGE := "Victory! The goal was reached, and the dungeon stays open."

var _catalog: DungeonCatalog
var _world: WorldState
var _reactions: TagReactionResolver
var _floors: Dictionary[int, FloorDefinition] = {}


func _init(catalog: DungeonCatalog, world: WorldState) -> void:
	_catalog = catalog
	_world = world
	_reactions = TagReactionResolver.new(world)


func reset_session() -> void:
	_floors.clear()
	_world.clear()


func admit_player(slot: int) -> ActionOutcome:
	_ensure_seeded()
	var floor_one := _floor_definition(1)
	if _world.get_character(slot) == null:
		_world.add_character(slot, 1, &"player", floor_one.entrance, 20)
	if _world.get_turn_slot(1) == 0:
		var slots := _world.get_character_slots_on_floor(1)
		if not slots.is_empty():
			_world.set_turn_slot(1, slots[0])
	return _accepted(false)


func request_move(slot: int, target: Vector2i) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	if character.tags.has(&"Frozen"):
		return _silent_refusal()
	var first_step := _find_first_step(floor_number, character.position, target, character.id)
	if first_step == INVALID_STEP:
		return _refusal("No reachable path.", slot)
	if _consume_heavy_slow_step(character):
		_complete_player_turn(floor_number, slot)
		return _accepted(true)
	var floor := _floor_definition(floor_number)
	var stair_floor := _stair_target_floor(floor, first_step)
	if stair_floor != 0:
		var dest_position := _stair_target_position(floor, first_step, stair_floor)
		_transition_character_by_stairs(slot, floor_number, stair_floor, dest_position)
		return _accepted(true)
	_world.move_entity(character.id, first_step)
	if _is_heavy_carrier(character):
		_crush_fragile_objects_at(floor_number, first_step)
	var triggered_victory := floor != null and floor.is_goal(first_step) and not _world.is_victory_reached()
	if triggered_victory:
		_world.set_victory_reached(true)
	_complete_player_turn(floor_number, slot)
	if triggered_victory:
		return _outcome(true, VICTORY_MESSAGE, true, -1)
	return _accepted(true)


func request_wait(slot: int) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	_complete_player_turn(floor_number, slot)
	return _accepted(true)


func request_attack(slot: int, target: Vector2i) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	if character.tags.has(&"Frozen"):
		return _silent_refusal()
	var floor := _floor_definition(floor_number)
	if floor == null or not floor.is_floor_tile(target) or not _is_adjacent(character.position, target):
		return _refusal("No target in range.", slot)
	var target_entity := _first_attack_target_at(floor_number, target)
	if target_entity == null:
		return _refusal("No target in range.", slot)
	_hit_entity(target_entity.id, ATTACK_DAMAGE)
	_complete_player_turn(floor_number, slot)
	return _accepted(true)


func request_pick_up(slot: int, object_id: StringName) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	if character.tags.has(&"Frozen"):
		return _silent_refusal()
	var object := _world.get_entity(object_id)
	if (
		object == null
		or object.category != EntityState.Category.OBJECT
		or object.carrier_slot != -1
		or object.floor_number != floor_number
	):
		return _silent_refusal()
	if object.position != character.position and not _is_adjacent(character.position, object.position):
		return _silent_refusal()
	if object.tags.has(&"Fixed"):
		return _refusal("Object is fixed in place.", slot)
	if _world.get_carried_objects(slot).size() >= MAX_CARRIED_OBJECTS:
		return _refusal("Carry limit reached (4 objects).", slot)
	_world.attach_object(object_id, slot)
	_complete_player_turn(floor_number, slot)
	return _accepted(true)


func request_drop(slot: int, object_id: StringName) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	if character.tags.has(&"Frozen"):
		return _silent_refusal()
	if not _is_carried_by(slot, object_id):
		return _silent_refusal()
	var dropped := _world.get_entity(object_id)
	_world.detach_object(object_id, character.position)
	if dropped != null:
		_resolve_drop_effects(floor_number, character.position, dropped)
	_complete_player_turn(floor_number, slot)
	return _accepted(true)


func request_eat(slot: int, object_id: StringName) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	if character.tags.has(&"Frozen"):
		return _silent_refusal()
	var object := _world.get_entity(object_id)
	if (
		object == null
		or object.category != EntityState.Category.OBJECT
		or not object.tags.has(&"Edible")
	):
		return _silent_refusal()
	var carried := object.carrier_slot == slot
	var on_same_tile := (
		object.carrier_slot == -1
		and object.floor_number == floor_number
		and object.position == character.position
	)
	if not carried and not on_same_tile:
		return _silent_refusal()
	if character.health >= character.max_health:
		return _refusal("Already at full health.", slot)
	_world.heal_entity(character.id, EAT_HEAL_AMOUNT)
	_world.remove_entity(object_id)
	_complete_player_turn(floor_number, slot)
	return _accepted(true)


func request_throw(slot: int, object_id: StringName, target: Vector2i) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	if _world.is_floor_held(floor_number):
		return _refusal("Time is held.", slot)
	if _world.get_turn_slot(floor_number) != slot:
		return _refusal("Not your turn.", slot)
	if character.tags.has(&"Frozen"):
		return _silent_refusal()
	if not _is_carried_by(slot, object_id):
		return _silent_refusal()
	var object := _world.get_entity(object_id)
	assert(object != null, "request_throw requires a carried object")
	if object == null:
		return _silent_refusal()
	var floor := _floor_definition(floor_number)
	if floor == null or not floor.is_floor_tile(target) or target == character.position:
		return _silent_refusal()
	if _throw_distance(character.position, target) > THROW_RANGE:
		return _refusal("Target out of range.", slot)
	var limit := HEAVY_THROW_RANGE if object.tags.has(&"Heavy") else THROW_RANGE
	var line := _flight_line(character.position, target)
	var flight := line.slice(0, mini(line.size(), limit))
	var landing: Vector2i = character.position
	for tile: Vector2i in flight:
		if not floor.is_floor_tile(tile):
			break
		landing = tile
		if _tile_blocks_throw(floor_number, tile):
			break
	var is_applicator := _is_breaking_applicator(object.kind)
	var applied_tags := _impact_tags_for_object(object)
	_resolve_throw_landing(
		floor_number, landing, applied_tags, not is_applicator, character.id
	)
	if is_applicator:
		_world.remove_entity(object_id)
	else:
		_world.detach_object(object_id, landing)
	_complete_player_turn(floor_number, slot)
	return _accepted(true)


func request_toggle_hold(slot: int) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	_world.toggle_hold(character.floor_number, slot)
	return _accepted(false)


func request_reset(slot: int, is_host: bool) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	if not is_host:
		return _refusal("Only the host can reset the dungeon.", slot)
	var admitted_slots := _world.get_all_character_slots()
	_floors.clear()
	_ensure_seeded()
	_world.set_victory_reached(false)
	var floor_one := _floor_definition(1)
	for admitted_slot: int in admitted_slots:
		_world.add_character(admitted_slot, 1, &"player", floor_one.entrance, 20)
	if not admitted_slots.is_empty():
		_world.set_turn_slot(1, admitted_slots[0])
	return _accepted(false)


func remove_player(slot: int) -> ActionOutcome:
	var character := _world.get_character(slot)
	if character == null:
		return _silent_refusal()
	var floor_number := character.floor_number
	var turn_slot := _world.get_turn_slot(floor_number)
	_world.remove_character(slot)
	if turn_slot == slot:
		_world.set_turn_slot(floor_number, _next_turn_slot(floor_number, slot))
	elif turn_slot == 0:
		var slots := _world.get_character_slots_on_floor(floor_number)
		_world.set_turn_slot(floor_number, 0 if slots.is_empty() else slots[0])
	return _accepted(false)


func _ensure_seeded() -> void:
	if not _floors.is_empty():
		return
	for floor: FloorDefinition in _catalog.get_all_floors():
		_floors[floor.number] = floor
		_world.seed_floor(floor)


func _floor_definition(floor_number: int) -> FloorDefinition:
	return _floors.get(floor_number, null)


func _stair_target_floor(floor: FloorDefinition, position: Vector2i) -> int:
	if floor == null:
		return 0
	if floor.is_stairs_down(position):
		var down_floor := _floor_definition(floor.number + 1)
		if down_floor != null and down_floor.stairs_up != FloorDefinition.INVALID_TILE:
			return down_floor.number
	if floor.is_stairs_up(position):
		var up_floor := _floor_definition(floor.number - 1)
		if up_floor != null and up_floor.stairs_down != FloorDefinition.INVALID_TILE:
			return up_floor.number
	return 0


func _stair_target_position(
	source_floor: FloorDefinition, position: Vector2i, dest_floor_number: int
) -> Vector2i:
	var dest_floor := _floor_definition(dest_floor_number)
	assert(dest_floor != null, "stair target floor must exist")
	if source_floor.is_stairs_down(position):
		return dest_floor.stairs_up
	return dest_floor.stairs_down


func _transition_character_by_stairs(
	slot: int, source_floor: int, dest_floor: int, dest_position: Vector2i
) -> void:
	var dest_had_turn := _world.get_turn_slot(dest_floor)
	_world.move_character_to_floor(slot, dest_floor, dest_position)
	var moved_character := _world.get_character(slot)
	if moved_character != null and _is_heavy_carrier(moved_character):
		_crush_fragile_objects_at(dest_floor, dest_position)
	_repair_floor_turn_after_departure(source_floor, slot)
	if _world.is_floor_held(dest_floor):
		if dest_had_turn == 0:
			var able := _able_character_slots_on_floor(dest_floor)
			if not able.is_empty():
				_world.set_turn_slot(dest_floor, able[0])
		return
	if dest_had_turn == 0:
		_complete_player_turn(dest_floor, slot)
	else:
		var guard: Dictionary[String, bool] = {}
		_world.complete_turn(dest_floor)
		_reactions.resolve_tick(dest_floor, guard, _damage_and_resolve_death)
		var able_after := _able_character_slots_on_floor(dest_floor)
		if able_after.is_empty():
			_world.set_turn_slot(dest_floor, 0)
		elif able_after.has(dest_had_turn):
			_world.set_turn_slot(dest_floor, dest_had_turn)
		else:
			_world.set_turn_slot(dest_floor, _next_turn_slot(dest_floor, dest_had_turn))


func _repair_floor_turn_after_departure(floor_number: int, departing_slot: int) -> void:
	var slots := _world.get_character_slots_on_floor(floor_number)
	if slots.is_empty():
		_world.set_turn_slot(floor_number, 0)
		return
	var current_turn := _world.get_turn_slot(floor_number)
	if current_turn == departing_slot:
		_world.set_turn_slot(floor_number, _next_turn_slot(floor_number, departing_slot))
	elif current_turn == 0:
		_world.set_turn_slot(floor_number, slots[0])


func _find_first_step(
	floor_number: int, start: Vector2i, target: Vector2i, moving_id: StringName
) -> Vector2i:
	if start == target:
		return INVALID_STEP
	var floor := _floor_definition(floor_number)
	if floor == null or not floor.is_floor_tile(target):
		return INVALID_STEP
	if _is_blocked(floor_number, target, moving_id):
		return INVALID_STEP
	var frontier: Array[Vector2i] = [start]
	var visited: Dictionary[Vector2i, bool] = {start: true}
	var came_from: Dictionary[Vector2i, Vector2i] = {}
	while not frontier.is_empty():
		var current: Vector2i = frontier.pop_front()
		for offset: Vector2i in NEIGHBOR_OFFSETS:
			var next: Vector2i = current + offset
			if visited.has(next):
				continue
			if not floor.is_floor_tile(next):
				continue
			if _is_blocked(floor_number, next, moving_id):
				continue
			came_from[next] = current
			if next == target:
				return _first_step_from(start, target, came_from)
			visited[next] = true
			frontier.append(next)
	return INVALID_STEP


func _throw_distance(origin: Vector2i, target: Vector2i) -> int:
	return maxi(absi(target.x - origin.x), absi(target.y - origin.y))


func _flight_line(origin: Vector2i, target: Vector2i) -> Array[Vector2i]:
	var line: Array[Vector2i] = []
	var x := origin.x
	var y := origin.y
	var delta_x := absi(target.x - x)
	var delta_y := -absi(target.y - y)
	var step_x := 1 if x < target.x else -1
	var step_y := 1 if y < target.y else -1
	var error := delta_x + delta_y
	while true:
		if Vector2i(x, y) != origin:
			line.append(Vector2i(x, y))
		if x == target.x and y == target.y:
			break
		var doubled := 2 * error
		if doubled >= delta_y:
			error += delta_y
			x += step_x
		if doubled <= delta_x:
			error += delta_x
			y += step_y
	return line


func _tile_blocks_throw(floor_number: int, position: Vector2i) -> bool:
	for entity: EntityState in _world.get_entities_at(floor_number, position):
		if entity.category == EntityState.Category.CREATURE:
			return true
		if entity.category == EntityState.Category.OBJECT and entity.tags.has(&"Solid"):
			return true
	return false


func _resolve_throw_landing(
	floor_number: int,
	landing: Vector2i,
	thrown_tags: Array[StringName],
	deals_impact_damage: bool = true,
	thrower_id: StringName = &""
) -> void:
	var hit: Array[EntityState] = _world.get_entities_at(floor_number, landing)
	var hit_ids: Array[StringName] = []
	for entity: EntityState in hit:
		if entity.id == thrower_id:
			continue
		hit_ids.append(entity.id)
	var died_ids: Dictionary[StringName, bool] = {}
	if deals_impact_damage:
		for entity_id: StringName in hit_ids:
			var entity := _world.get_entity(entity_id)
			if entity == null:
				continue
			if entity.category == EntityState.Category.OBJECT:
				if entity.tags.has(&"Fragile") or entity.tags.has(&"Frozen"):
					_world.remove_entity(entity_id)
					died_ids[entity_id] = true
			else:
				if _hit_entity(entity_id, THROW_DAMAGE):
					died_ids[entity_id] = true
	for entity: EntityState in _world.get_entities_at(floor_number, landing):
		if entity.id == thrower_id or died_ids.has(entity.id):
			continue
		for tag: StringName in thrown_tags:
			_world.add_tag(entity.id, tag)


func _is_breaking_applicator(kind: StringName) -> bool:
	return (
		kind == &"water_flask"
		or kind == &"frost_flask"
		or kind == &"acid_vial"
		or kind == &"fixing_resin"
		or kind == &"honey_jar"
		or kind == &"petrify_flask"
	)


func _impact_tags_for_object(object: EntityState) -> Array[StringName]:
	var tags: Array[StringName] = []
	match object.kind:
		&"torch":
			if object.tags.has(&"Burning"):
				tags.append(&"Burning")
		&"water_flask":
			if object.tags.has(&"Wet"):
				tags.append(&"Wet")
		&"frost_flask":
			if object.tags.has(&"Cold"):
				tags.append(&"Cold")
		&"acid_vial":
			if object.tags.has(&"Acidic"):
				tags.append(&"Corroded")
		&"fixing_resin":
			tags.append(&"Fixed")
		&"honey_jar":
			if object.tags.has(&"Sticky"):
				tags.append(&"Sticky")
			if object.tags.has(&"Sweet"):
				tags.append(&"Sweet")
		&"petrify_flask":
			tags.append(&"Petrified")
	return tags


func _resolve_drop_effects(floor_number: int, position: Vector2i, dropped: EntityState) -> void:
	if dropped.tags.has(&"Heavy"):
		_crush_fragile_objects_at(floor_number, position, dropped.id)
	if dropped.kind == &"fixing_resin":
		for entity: EntityState in _world.get_entities_at(floor_number, position):
			if entity.id == dropped.id or entity.category == EntityState.Category.CHARACTER:
				continue
			_world.add_tag(entity.id, &"Fixed")
	if dropped.kind == &"water_flask" and dropped.tags.has(&"Wet"):
		for entity: EntityState in _world.get_entities_at(floor_number, position):
			if entity.id == dropped.id:
				continue
			_world.add_tag(entity.id, &"Wet")
	if dropped.kind == &"frost_flask" and dropped.tags.has(&"Cold"):
		for entity: EntityState in _world.get_entities_at(floor_number, position):
			if entity.id == dropped.id:
				continue
			_world.add_tag(entity.id, &"Cold")


func _crush_fragile_objects_at(
	floor_number: int, position: Vector2i, excluded_id: StringName = &""
) -> void:
	var to_remove: Array[StringName] = []
	for entity: EntityState in _world.get_entities_at(floor_number, position):
		if entity.id == excluded_id or entity.category != EntityState.Category.OBJECT:
			continue
		if entity.tags.has(&"Fragile"):
			to_remove.append(entity.id)
	for entity_id: StringName in to_remove:
		_world.remove_entity(entity_id)


func _is_heavy_carrier(entity: EntityState) -> bool:
	if entity == null:
		return false
	if entity.tags.has(&"Heavy"):
		return true
	if entity.category == EntityState.Category.CHARACTER:
		for carried: EntityState in _world.get_carried_objects(entity.owner_slot):
			if carried.tags.has(&"Heavy"):
				return true
	return false


func _consume_heavy_slow_step(entity: EntityState) -> bool:
	if not _is_heavy_carrier(entity):
		if entity.heavy_step_count != 0:
			_world.reset_heavy_step(entity.id)
		return false
	return _world.advance_heavy_step(entity.id) % 2 == 0


func _is_carried_by(slot: int, object_id: StringName) -> bool:
	for object: EntityState in _world.get_carried_objects(slot):
		if object.id == object_id:
			return true
	return false


func _is_adjacent(origin: Vector2i, target: Vector2i) -> bool:
	var difference := target - origin
	return absi(difference.x) + absi(difference.y) == 1


func _first_attack_target_at(floor_number: int, position: Vector2i) -> EntityState:
	var fragile_object: EntityState = null
	for entity: EntityState in _world.get_entities_at(floor_number, position):
		if entity.category == EntityState.Category.CREATURE:
			return entity
		if (
			fragile_object == null
			and entity.category == EntityState.Category.OBJECT
			and (entity.tags.has(&"Fragile") or entity.tags.has(&"Frozen"))
		):
			fragile_object = entity
	return fragile_object


func _is_blocked(floor_number: int, position: Vector2i, moving_id: StringName) -> bool:
	for entity: EntityState in _world.get_entities_at(floor_number, position):
		if entity.id == moving_id:
			continue
		if entity.category == EntityState.Category.CREATURE:
			return true
		if entity.category == EntityState.Category.OBJECT and entity.tags.has(&"Solid"):
			return true
	return false


func _first_step_from(
	start: Vector2i, target: Vector2i, came_from: Dictionary[Vector2i, Vector2i]
) -> Vector2i:
	var step := target
	while came_from[step] != start:
		step = came_from[step]
	return step


func _complete_player_turn(floor_number: int, acting_slot: int) -> void:
	var guard: Dictionary[String, bool] = {}
	_world.complete_turn(floor_number)
	_reactions.resolve_tick(floor_number, guard, _damage_and_resolve_death)
	var slots := _world.get_character_slots_on_floor(floor_number)
	if slots.is_empty():
		_world.set_turn_slot(floor_number, 0)
		return
	var able_after := _able_character_slots_on_floor(floor_number)
	var has_higher_able := false
	for candidate: int in able_after:
		if candidate > acting_slot:
			has_higher_able = true
			break
	if not has_higher_able:
		_resolve_creature_phase(floor_number)
		if not _world.get_character_slots_on_floor(floor_number).is_empty():
			_reactions.resolve_tick(floor_number, guard, _damage_and_resolve_death)
		var remaining_able := _able_character_slots_on_floor(floor_number)
		_world.set_turn_slot(floor_number, 0 if remaining_able.is_empty() else remaining_able[0])
	else:
		_world.set_turn_slot(floor_number, _next_turn_slot(floor_number, acting_slot))


func _resolve_creature_phase(floor_number: int) -> void:
	var creature_ids: Array[StringName] = []
	for entity: EntityState in _world.get_entities_on_floor(floor_number):
		if entity.category == EntityState.Category.CREATURE and entity.health > 0:
			creature_ids.append(entity.id)
	for creature_id: StringName in creature_ids:
		var creature := _world.get_entity(creature_id)
		if creature == null or creature.health <= 0 or creature.floor_number != floor_number:
			continue
		if creature.tags.has(&"Frozen"):
			continue
		var target_slot := _lowest_adjacent_character_slot(floor_number, creature.position)
		if target_slot != 0:
			var target := _world.get_character(target_slot)
			if target != null:
				_hit_entity(target.id, CREATURE_ATTACK_DAMAGE)
			continue
		var next_step := _creature_step_toward_nearest_player(floor_number, creature)
		if next_step == INVALID_STEP:
			continue
		if _consume_heavy_slow_step(creature):
			continue
		_world.move_entity(creature.id, next_step)
		if _is_heavy_carrier(creature):
			_crush_fragile_objects_at(floor_number, next_step)


func _creature_step_toward_nearest_player(floor_number: int, creature: EntityState) -> Vector2i:
	var best_step := INVALID_STEP
	var best_distance := 0
	for slot: int in _world.get_character_slots_on_floor(floor_number):
		var character := _world.get_character(slot)
		if character == null:
			continue
		var path_result := _find_shortest_path_step(
			floor_number, creature.position, character.position, creature.id
		)
		var step: Vector2i = path_result["step"]
		var distance: int = path_result["distance"]
		if step == INVALID_STEP or distance <= 1:
			continue
		if best_step == INVALID_STEP or distance < best_distance:
			best_step = step
			best_distance = distance
	return best_step


func _find_shortest_path_step(
	floor_number: int, start: Vector2i, target: Vector2i, moving_id: StringName
) -> Dictionary:
	if start == target:
		return {"step": INVALID_STEP, "distance": 0}
	var floor := _floor_definition(floor_number)
	if floor == null or not floor.is_floor_tile(target):
		return {"step": INVALID_STEP, "distance": 0}
	if _is_blocked(floor_number, target, moving_id):
		return {"step": INVALID_STEP, "distance": 0}
	var frontier: Array[Vector2i] = [start]
	var distances: Dictionary[Vector2i, int] = {start: 0}
	var came_from: Dictionary[Vector2i, Vector2i] = {}
	while not frontier.is_empty():
		var current: Vector2i = frontier.pop_front()
		var current_distance: int = distances[current]
		for offset: Vector2i in NEIGHBOR_OFFSETS:
			var next: Vector2i = current + offset
			if distances.has(next):
				continue
			if not floor.is_floor_tile(next):
				continue
			if _is_blocked(floor_number, next, moving_id):
				continue
			came_from[next] = current
			var next_distance := current_distance + 1
			if next == target:
				return {"step": _first_step_from(start, target, came_from), "distance": next_distance}
			distances[next] = next_distance
			frontier.append(next)
	return {"step": INVALID_STEP, "distance": 0}


func _hit_entity(entity_id: StringName, amount: int) -> bool:
	var target := _world.get_entity(entity_id)
	if target == null:
		return false
	if target.tags.has(&"Fragile") or target.tags.has(&"Frozen"):
		if target.category == EntityState.Category.CHARACTER:
			_world.damage_entity(entity_id, target.health)
			_respawn_character(target.owner_slot)
			return true
		_world.remove_entity(entity_id)
		return true
	return _damage_and_resolve_death(entity_id, amount)


func _damage_and_resolve_death(entity_id: StringName, amount: int) -> bool:
	_world.damage_entity(entity_id, amount)
	var damaged := _world.get_entity(entity_id)
	if damaged == null or damaged.health > 0:
		return false
	if damaged.category == EntityState.Category.CREATURE:
		_world.remove_entity(entity_id)
		return true
	if damaged.category == EntityState.Category.CHARACTER:
		_respawn_character(damaged.owner_slot)
		return true
	return false


func _respawn_character(slot: int) -> void:
	var character := _world.get_character(slot)
	if character == null:
		return
	var old_floor := character.floor_number
	var floor_one := _floor_definition(1)
	assert(floor_one != null, "respawn requires Floor 1 definition")
	if floor_one == null:
		return
	_world.clear_tags(character.id)
	_world.restore_character_health(slot)
	_world.move_character_to_floor(slot, 1, floor_one.entrance)
	if old_floor != 1:
		_repair_floor_turn_after_departure(old_floor, slot)
	if _world.get_turn_slot(1) == 0:
		_world.set_turn_slot(1, slot)


func _lowest_adjacent_character_slot(floor_number: int, position: Vector2i) -> int:
	var lowest_slot := 0
	for offset: Vector2i in NEIGHBOR_OFFSETS:
		for entity: EntityState in _world.get_entities_at(floor_number, position + offset):
			if entity.category != EntityState.Category.CHARACTER:
				continue
			if lowest_slot == 0 or entity.owner_slot < lowest_slot:
				lowest_slot = entity.owner_slot
	return lowest_slot


func _snapshot_floor(snapshot: WorldSnapshot, floor_number: int) -> FloorSnapshot:
	for floor: FloorSnapshot in snapshot.floors:
		if floor.number == floor_number:
			return floor
	return null


func _able_character_slots_on_floor(floor_number: int) -> Array[int]:
	var all_slots := _world.get_character_slots_on_floor(floor_number)
	var able: Array[int] = []
	for candidate: int in all_slots:
		var character := _world.get_character(candidate)
		if character != null and not character.tags.has(&"Frozen"):
			able.append(candidate)
	return able if not able.is_empty() else all_slots


func _next_turn_slot(floor_number: int, acting_slot: int) -> int:
	var slots := _able_character_slots_on_floor(floor_number)
	if slots.is_empty():
		return 0
	for candidate: int in slots:
		if candidate > acting_slot:
			return candidate
	return slots[0]


func _accepted(turn_ended: bool) -> ActionOutcome:
	return _outcome(true, "", turn_ended)


func _refusal(message: String, slot: int) -> ActionOutcome:
	return _outcome(false, message, false, slot)


func _silent_refusal() -> ActionOutcome:
	return _outcome(false, "", false)


func _outcome(
	accepted: bool, message: String, turn_ended: bool, message_slot: int = -1
) -> ActionOutcome:
	var outcome := ActionOutcome.new()
	outcome.accepted = accepted
	outcome.message = message
	outcome.message_slot = message_slot
	outcome.turn_ended = turn_ended
	outcome.snapshot = _world.get_snapshot()
	return outcome
