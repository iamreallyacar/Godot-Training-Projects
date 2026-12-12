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
const VICTORY_MESSAGE := "Victory! The goal was reached, and the dungeon stays open."

var _catalog: DungeonCatalog
var _world: WorldState
var _floors: Dictionary[int, FloorDefinition] = {}


func _init(catalog: DungeonCatalog, world: WorldState) -> void:
	_catalog = catalog
	_world = world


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
	var first_step := _find_first_step(floor_number, character.position, target, character.id)
	if first_step == INVALID_STEP:
		return _refusal("No reachable path.", slot)
	var floor := _floor_definition(floor_number)
	var stair_floor := _stair_target_floor(floor, first_step)
	if stair_floor != 0:
		var dest_position := _stair_target_position(floor, first_step, stair_floor)
		_transition_character_by_stairs(slot, floor_number, stair_floor, dest_position)
		return _accepted(true)
	_world.move_entity(character.id, first_step)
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
	var floor := _floor_definition(floor_number)
	if floor == null or not floor.is_floor_tile(target) or not _is_adjacent(character.position, target):
		return _refusal("No target in range.", slot)
	var creature := _first_creature_at(floor_number, target)
	if creature == null:
		return _refusal("No target in range.", slot)
	_damage_and_resolve_death(creature.id, ATTACK_DAMAGE)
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
	if not _is_carried_by(slot, object_id):
		return _silent_refusal()
	_world.detach_object(object_id, character.position)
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
	var landing: Vector2i = flight[flight.size() - 1]
	for tile: Vector2i in flight:
		if _tile_blocks_throw(floor_number, tile):
			landing = tile
			break
	_resolve_throw_landing(floor_number, landing, object.tags.duplicate())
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
	_repair_floor_turn_after_departure(source_floor, slot)
	if _world.is_floor_held(dest_floor):
		if dest_had_turn == 0:
			var slots := _world.get_character_slots_on_floor(dest_floor)
			if not slots.is_empty():
				_world.set_turn_slot(dest_floor, slots[0])
		return
	if dest_had_turn == 0:
		_complete_player_turn(dest_floor, slot)
	else:
		_world.complete_turn(dest_floor)
		_world.set_turn_slot(dest_floor, dest_had_turn)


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
	floor_number: int, landing: Vector2i, thrown_tags: Array[StringName]
) -> void:
	var hit: Array[EntityState] = _world.get_entities_at(floor_number, landing)
	var hit_ids: Array[StringName] = []
	for entity: EntityState in hit:
		if entity.category == EntityState.Category.OBJECT:
			continue
		hit_ids.append(entity.id)
	var died_ids: Dictionary[StringName, bool] = {}
	for entity_id: StringName in hit_ids:
		if _damage_and_resolve_death(entity_id, THROW_DAMAGE):
			died_ids[entity_id] = true
	for entity: EntityState in _world.get_entities_at(floor_number, landing):
		if died_ids.has(entity.id):
			continue
		for tag: StringName in thrown_tags:
			_world.add_tag(entity.id, tag)


func _is_carried_by(slot: int, object_id: StringName) -> bool:
	for object: EntityState in _world.get_carried_objects(slot):
		if object.id == object_id:
			return true
	return false


func _is_adjacent(origin: Vector2i, target: Vector2i) -> bool:
	var difference := target - origin
	return absi(difference.x) + absi(difference.y) == 1


func _first_creature_at(floor_number: int, position: Vector2i) -> EntityState:
	for entity: EntityState in _world.get_entities_at(floor_number, position):
		if entity.category == EntityState.Category.CREATURE:
			return entity
	return null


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
	_world.complete_turn(floor_number)
	var slots := _world.get_character_slots_on_floor(floor_number)
	if slots.is_empty():
		_world.set_turn_slot(floor_number, 0)
		return
	if acting_slot == slots[slots.size() - 1]:
		_resolve_creature_phase(floor_number)
		var remaining := _world.get_character_slots_on_floor(floor_number)
		_world.set_turn_slot(floor_number, 0 if remaining.is_empty() else remaining[0])
	else:
		_world.set_turn_slot(floor_number, _next_turn_slot(floor_number, acting_slot))


func _resolve_creature_phase(floor_number: int) -> void:
	var floor := _snapshot_floor(_world.get_snapshot(), floor_number)
	if floor == null:
		return
	for creature: EntityState in floor.entities:
		if creature.category != EntityState.Category.CREATURE or creature.health <= 0:
			continue
		var target_slot := _lowest_adjacent_character_slot(floor_number, creature.position)
		if target_slot == 0:
			continue
		var target := _world.get_character(target_slot)
		if target != null:
			_damage_and_resolve_death(target.id, CREATURE_ATTACK_DAMAGE)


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


func _next_turn_slot(floor_number: int, acting_slot: int) -> int:
	var slots := _world.get_character_slots_on_floor(floor_number)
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
