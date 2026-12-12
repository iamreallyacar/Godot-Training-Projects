class_name TagReactionResolver
extends RefCounted

const NEIGHBOR_OFFSETS: Array[Vector2i] = [
	Vector2i(0, -1),
	Vector2i(1, 0),
	Vector2i(0, 1),
	Vector2i(-1, 0),
]
const BURNING_DAMAGE := 1
const FROZEN_DURATION_TURNS := 3

var _world: WorldState


func _init(world: WorldState) -> void:
	_world = world


func resolve_tick(
	floor_number: int,
	guard: Dictionary[String, bool],
	damage_callback: Callable
) -> void:
	_apply_tile_contact(floor_number, guard)
	_run_reaction_chain(floor_number, guard)
	_apply_burning_damage(floor_number, guard, damage_callback)


func _apply_tile_contact(floor_number: int, guard: Dictionary[String, bool]) -> void:
	var entities := _non_carried_on_floor(floor_number)
	for entity: EntityState in entities:
		if (
			entity.category != EntityState.Category.CHARACTER
			and entity.category != EntityState.Category.CREATURE
		):
			continue
		var tile_entities := _world.get_entities_at(floor_number, entity.position)
		for other: EntityState in tile_entities:
			if other.id == entity.id or other.category != EntityState.Category.OBJECT:
				continue
			if other.kind == &"water_puddle" and other.tags.has(&"Wet"):
				if _mark_once(guard, "tile_contact_wet", entity.id):
					_world.add_tag(entity.id, &"Wet")
		for other: EntityState in tile_entities:
			if other.id == entity.id or other.category != EntityState.Category.OBJECT:
				continue
			if other.tags.has(&"Burning") and not entity.tags.has(&"Wet"):
				if _mark_once(guard, "tile_contact_burning", entity.id):
					_world.add_tag(entity.id, &"Burning")


func _run_reaction_chain(floor_number: int, guard: Dictionary[String, bool]) -> void:
	var changed := true
	while changed:
		changed = false
		if _melt_frozen_near_burning(floor_number, guard):
			changed = true
		if _cancel_same_entity_burning_and_wet(floor_number, guard):
			changed = true
		if _cancel_adjacent_burning_and_wet(floor_number, guard):
			changed = true
		if _spread_burning_to_flammable(floor_number, guard):
			changed = true
		if _freeze_wet_near_cold(floor_number, guard):
			changed = true
		if _chill_dry_near_cold(floor_number, guard):
			changed = true
	_tick_frozen_timers(floor_number, guard)


func _melt_frozen_near_burning(floor_number: int, guard: Dictionary[String, bool]) -> bool:
	var changed := false
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if not entity.tags.has(&"Frozen"):
			continue
		if entity.tags.has(&"Burning"):
			if _mark_once(guard, "melt_frozen", entity.id):
				_world.remove_tag(entity.id, &"Frozen")
				_world.remove_tag(entity.id, &"Cold")
				_world.add_tag(entity.id, &"Wet")
				if _mark_once(guard, "extinguish_burning", entity.id):
					_world.remove_tag(entity.id, &"Burning")
				changed = true
			continue
		var fire_source := _first_partner_with_tag(
			floor_number, entity, &"Burning", "extinguish_burning", guard
		)
		if fire_source == null:
			continue
		if (
			_mark_once(guard, "melt_frozen", entity.id)
			and _mark_once(guard, "extinguish_burning", fire_source.id)
		):
			_world.remove_tag(entity.id, &"Frozen")
			_world.remove_tag(entity.id, &"Cold")
			_world.add_tag(entity.id, &"Wet")
			_world.remove_tag(fire_source.id, &"Burning")
			changed = true
	return changed


func _freeze_wet_near_cold(floor_number: int, guard: Dictionary[String, bool]) -> bool:
	var changed := false
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if not entity.tags.has(&"Wet") or entity.tags.has(&"Frozen"):
			continue
		if _is_marked(guard, "melt_frozen", entity.id):
			continue
		var has_cold := entity.tags.has(&"Cold") or _has_adjacent_or_same_tile_tag(
			floor_number, entity, &"Cold"
		)
		if not has_cold:
			continue
		if _mark_once(guard, "freeze_wet", entity.id):
			_world.remove_tag(entity.id, &"Wet")
			if entity.kind != &"frost_vent" and entity.kind != &"frost_flask":
				_world.remove_tag(entity.id, &"Cold")
			_world.add_tag(entity.id, &"Frozen")
			_world.set_tag_timer(entity.id, &"Frozen", FROZEN_DURATION_TURNS)
			changed = true
	return changed


func _chill_dry_near_cold(floor_number: int, guard: Dictionary[String, bool]) -> bool:
	var changed := false
	for source: EntityState in _non_carried_on_floor(floor_number):
		if not source.tags.has(&"Cold"):
			continue
		if _is_marked(guard, "chill_dry", source.id):
			continue
		for tile: Vector2i in _same_and_adjacent_tiles(source.position):
			for candidate: EntityState in _world.get_entities_at(floor_number, tile):
				if candidate.id == source.id:
					continue
				if (
					candidate.tags.has(&"Cold")
					or candidate.tags.has(&"Wet")
					or candidate.tags.has(&"Frozen")
				):
					continue
				if _is_marked(guard, "freeze_wet", candidate.id):
					continue
				if _mark_once(guard, "chill_dry", candidate.id):
					_world.add_tag(candidate.id, &"Cold")
					changed = true
	return changed


func _tick_frozen_timers(floor_number: int, guard: Dictionary[String, bool]) -> void:
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if not entity.tags.has(&"Frozen"):
			continue
		if _is_marked(guard, "freeze_wet", entity.id):
			continue
		if not _mark_once(guard, "thaw_tick", entity.id):
			continue
		var remaining := _world.get_tag_timer(entity.id, &"Frozen")
		if remaining <= 0:
			remaining = FROZEN_DURATION_TURNS
		remaining -= 1
		if remaining <= 0:
			_world.remove_tag(entity.id, &"Frozen")
		else:
			_world.set_tag_timer(entity.id, &"Frozen", remaining)


func _has_adjacent_or_same_tile_tag(
	floor_number: int, target: EntityState, tag: StringName
) -> bool:
	for tile: Vector2i in _same_and_adjacent_tiles(target.position):
		for candidate: EntityState in _world.get_entities_at(floor_number, tile):
			if candidate.id != target.id and candidate.tags.has(tag):
				return true
	return false


func _cancel_same_entity_burning_and_wet(
	floor_number: int, guard: Dictionary[String, bool]
) -> bool:
	var changed := false
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if not entity.tags.has(&"Burning") or not entity.tags.has(&"Wet"):
			continue
		var extinguished := _mark_once(guard, "extinguish_burning", entity.id)
		var evaporated := _mark_once(guard, "evaporate_wet", entity.id)
		if extinguished:
			_world.remove_tag(entity.id, &"Burning")
			changed = true
		if evaporated:
			_world.remove_tag(entity.id, &"Wet")
			changed = true
	return changed


func _cancel_adjacent_burning_and_wet(
	floor_number: int, guard: Dictionary[String, bool]
) -> bool:
	var changed := false
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if not entity.tags.has(&"Burning"):
			continue
		var wet_partner := _first_partner_with_tag(floor_number, entity, &"Wet", "evaporate_wet", guard)
		if wet_partner == null:
			continue
		if (
			_mark_once(guard, "extinguish_burning", entity.id)
			and _mark_once(guard, "evaporate_wet", wet_partner.id)
		):
			_world.remove_tag(entity.id, &"Burning")
			_world.remove_tag(wet_partner.id, &"Wet")
			changed = true
	return changed


func _spread_burning_to_flammable(floor_number: int, guard: Dictionary[String, bool]) -> bool:
	var changed := false
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if not entity.tags.has(&"Burning"):
			continue
		for tile: Vector2i in _same_and_adjacent_tiles(entity.position):
			for candidate: EntityState in _world.get_entities_at(floor_number, tile):
				if candidate.id == entity.id or candidate.category != EntityState.Category.OBJECT:
					continue
				if not candidate.tags.has(&"Flammable"):
					continue
				if candidate.tags.has(&"Burning") or candidate.tags.has(&"Wet"):
					continue
				if _is_marked(guard, "evaporate_wet", candidate.id):
					continue
				if _mark_once(guard, "ignite_flammable", candidate.id):
					_world.add_tag(candidate.id, &"Burning")
					changed = true
	return changed


func _apply_burning_damage(
	floor_number: int,
	guard: Dictionary[String, bool],
	damage_callback: Callable
) -> void:
	var actor_ids: Array[StringName] = []
	for entity: EntityState in _non_carried_on_floor(floor_number):
		if (
			entity.category == EntityState.Category.CHARACTER
			or entity.category == EntityState.Category.CREATURE
		):
			actor_ids.append(entity.id)
	for actor_id: StringName in actor_ids:
		var actor := _world.get_entity(actor_id)
		if actor == null or actor.floor_number != floor_number:
			continue
		if not actor.tags.has(&"Burning"):
			continue
		if _mark_once(guard, "burning_damage", actor.id):
			damage_callback.call(actor.id, BURNING_DAMAGE)


func _first_partner_with_tag(
	floor_number: int,
	source: EntityState,
	tag: StringName,
	guard_effect: String,
	guard: Dictionary[String, bool]
) -> EntityState:
	for tile: Vector2i in _same_and_adjacent_tiles(source.position):
		for candidate: EntityState in _world.get_entities_at(floor_number, tile):
			if candidate.id == source.id:
				continue
			if candidate.tags.has(tag) and not _is_marked(guard, guard_effect, candidate.id):
				return candidate
	return null


func _same_and_adjacent_tiles(origin: Vector2i) -> Array[Vector2i]:
	var tiles: Array[Vector2i] = [origin]
	for offset: Vector2i in NEIGHBOR_OFFSETS:
		tiles.append(origin + offset)
	return tiles


func _non_carried_on_floor(floor_number: int) -> Array[EntityState]:
	var entities: Array[EntityState] = []
	for entity: EntityState in _world.get_entities_on_floor(floor_number):
		if entity.carrier_slot == -1:
			entities.append(entity)
	return entities


func _mark_once(guard: Dictionary[String, bool], effect: String, entity_id: StringName) -> bool:
	var key := "%s:%s" % [effect, String(entity_id)]
	if guard.has(key):
		return false
	guard[key] = true
	return true


func _is_marked(guard: Dictionary[String, bool], effect: String, entity_id: StringName) -> bool:
	return guard.has("%s:%s" % [effect, String(entity_id)])
