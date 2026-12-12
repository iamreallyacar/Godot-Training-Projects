class_name SessionCodec
extends RefCounted


static func encode_message(message: Dictionary) -> PackedByteArray:
	return JSON.stringify(message).to_utf8_buffer()


static func decode_message(payload: PackedByteArray) -> Dictionary:
	var json := JSON.new()
	if json.parse(payload.get_string_from_utf8()) != OK:
		return {}
	var parsed: Variant = json.data
	if not (parsed is Dictionary):
		return {}
	var data: Dictionary = parsed
	return data


static func encode_outcome(outcome: ActionOutcome) -> PackedByteArray:
	var fields: Dictionary = {
		"accepted": outcome.accepted,
		"message": outcome.message,
		"message_slot": outcome.message_slot,
		"turn_ended": outcome.turn_ended,
		"snapshot": _encode_snapshot(outcome.snapshot),
	}
	return encode_message({"type": "outcome", "outcome": fields})


static func decode_outcome(payload: PackedByteArray) -> ActionOutcome:
	var data := decode_message(payload)
	if data.is_empty() or not data.has("outcome"):
		return null
	var fields_value: Variant = data.get("outcome")
	if not (fields_value is Dictionary):
		return null
	var fields: Dictionary = fields_value
	if not _outcome_is_valid(fields):
		push_warning("Dropped malformed session outcome.")
		return null
	var outcome := ActionOutcome.new()
	outcome.accepted = _to_bool(fields.get("accepted", false))
	outcome.message = str(fields.get("message", ""))
	outcome.message_slot = _to_int(fields.get("message_slot", -1))
	outcome.turn_ended = _to_bool(fields.get("turn_ended", false))
	outcome.snapshot = _decode_snapshot(fields.get("snapshot"))
	return outcome


static func _encode_snapshot(snapshot: WorldSnapshot) -> Dictionary:
	if snapshot == null:
		return {"floors": [], "victory_reached": false}
	var floors: Array[Dictionary] = []
	for floor: FloorSnapshot in snapshot.floors:
		var entities: Array[Dictionary] = []
		for entity: EntityState in floor.entities:
			entities.append({
				"id": String(entity.id),
				"kind": String(entity.kind),
				"category": int(entity.category),
				"floor_number": entity.floor_number,
				"position": [entity.position.x, entity.position.y],
				"health": entity.health,
				"max_health": entity.max_health,
				"tags": _encode_tags(entity.tags),
				"tag_timers": _encode_tag_timers(entity.tag_timers),
				"owner_slot": entity.owner_slot,
				"carrier_slot": entity.carrier_slot,
			})
		floors.append({
			"number": floor.number,
			"turn_count": floor.turn_count,
			"turn_slot": floor.turn_slot,
			"held_slots": floor.held_slots.duplicate(),
			"entities": entities,
		})
	return {"floors": floors, "victory_reached": snapshot.victory_reached}


static func _encode_tags(tags: Array[StringName]) -> Array[String]:
	var names: Array[String] = []
	for tag: StringName in tags:
		names.append(String(tag))
	return names


static func _encode_tag_timers(timers: Dictionary[StringName, int]) -> Dictionary[String, int]:
	var encoded: Dictionary[String, int] = {}
	for tag: StringName in timers:
		encoded[String(tag)] = timers[tag]
	return encoded


static func _decode_snapshot(value: Variant) -> WorldSnapshot:
	var snapshot := WorldSnapshot.new()
	var floors: Array[FloorSnapshot] = []
	if not (value is Dictionary):
		snapshot.floors = floors
		return snapshot
	var data: Dictionary = value
	snapshot.victory_reached = _to_bool(data.get("victory_reached", false))
	var floor_values: Variant = data.get("floors", [])
	if not (floor_values is Array):
		snapshot.floors = floors
		return snapshot
	var floor_items: Array = floor_values
	for floor_value: Variant in floor_items:
		if not (floor_value is Dictionary):
			continue
		var floor_data: Dictionary = floor_value
		var floor := FloorSnapshot.new()
		floor.number = _to_int(floor_data.get("number", 0))
		floor.turn_count = _to_int(floor_data.get("turn_count", 0))
		floor.turn_slot = _to_int(floor_data.get("turn_slot", 0))
		floor.held_slots = _decode_int_array(floor_data.get("held_slots", []))
		floor.entities = _decode_entities(floor_data.get("entities", []))
		floors.append(floor)
	snapshot.floors = floors
	return snapshot


static func _decode_int_array(value: Variant) -> Array[int]:
	var values: Array[int] = []
	if not (value is Array):
		return values
	var items: Array = value
	for item: Variant in items:
		values.append(_to_int(item))
	return values


static func _decode_entities(value: Variant) -> Array[EntityState]:
	var entities: Array[EntityState] = []
	if not (value is Array):
		return entities
	var items: Array = value
	for item: Variant in items:
		if not (item is Dictionary):
			continue
		var data: Dictionary = item
		var entity := EntityState.new()
		entity.id = StringName(str(data.get("id", "")))
		entity.kind = StringName(str(data.get("kind", "")))
		entity.category = _to_int(data.get("category", EntityState.Category.OBJECT))
		entity.floor_number = _to_int(data.get("floor_number", 0))
		entity.position = _decode_position(data.get("position", []))
		entity.health = _to_int(data.get("health", 0))
		entity.max_health = _to_int(data.get("max_health", 0))
		entity.tags = _decode_tags(data.get("tags", []))
		entity.tag_timers = _decode_tag_timers(data.get("tag_timers", {}))
		entity.owner_slot = _to_int(data.get("owner_slot", -1))
		entity.carrier_slot = _to_int(data.get("carrier_slot", -1))
		entities.append(entity)
	return entities


static func _decode_position(value: Variant) -> Vector2i:
	if not (value is Array):
		return Vector2i.ZERO
	var coords: Array = value
	if coords.size() < 2:
		return Vector2i.ZERO
	return Vector2i(_to_int(coords[0]), _to_int(coords[1]))


static func _decode_tags(value: Variant) -> Array[StringName]:
	var tags: Array[StringName] = []
	if not (value is Array):
		return tags
	var items: Array = value
	for item: Variant in items:
		tags.append(StringName(str(item)))
	return tags


static func _decode_tag_timers(value: Variant) -> Dictionary[StringName, int]:
	var timers: Dictionary[StringName, int] = {}
	if not (value is Dictionary):
		return timers
	var raw: Dictionary = value
	for key: Variant in raw:
		timers[StringName(str(key))] = _to_int(raw[key])
	return timers

static func _outcome_is_valid(fields: Dictionary) -> bool:
	if not _is_bool(fields.get("accepted")):
		return false
	if not (fields.get("message") is String):
		return false
	if not _is_number(fields.get("message_slot")):
		return false
	if not _is_bool(fields.get("turn_ended")):
		return false
	return _snapshot_is_valid(fields.get("snapshot"))


static func _snapshot_is_valid(value: Variant) -> bool:
	if not (value is Dictionary):
		return false
	var data: Dictionary = value
	if not _is_bool(data.get("victory_reached")):
		return false
	var floors_value: Variant = data.get("floors")
	if not (floors_value is Array):
		return false
	var floors: Array = floors_value
	for floor_value: Variant in floors:
		if not (floor_value is Dictionary):
			return false
		var floor: Dictionary = floor_value
		if not _is_number(floor.get("number")):
			return false
		if not _is_number(floor.get("turn_count")):
			return false
		if not _is_number(floor.get("turn_slot")):
			return false
		if not _is_number_array(floor.get("held_slots")):
			return false
		var entities_value: Variant = floor.get("entities")
		if not (entities_value is Array):
			return false
		var entities: Array = entities_value
		for entity_value: Variant in entities:
			if not _entity_is_valid(entity_value):
				return false
	return true


static func _entity_is_valid(value: Variant) -> bool:
	if not (value is Dictionary):
		return false
	var data: Dictionary = value
	if not (data.get("id") is String):
		return false
	if not (data.get("kind") is String):
		return false
	if not _is_number(data.get("category")):
		return false
	if not _is_number(data.get("floor_number")):
		return false
	if not _is_number(data.get("health")):
		return false
	if not _is_number(data.get("max_health")):
		return false
	if not _is_number(data.get("owner_slot")):
		return false
	if not _is_number(data.get("carrier_slot")):
		return false
	if not _position_is_valid(data.get("position")):
		return false
	if data.has("tag_timers") and not _is_timer_dictionary(data.get("tag_timers")):
		return false
	return _is_string_array(data.get("tags"))


static func _position_is_valid(value: Variant) -> bool:
	if not (value is Array):
		return false
	var coords: Array = value
	return coords.size() >= 2 and _is_number(coords[0]) and _is_number(coords[1])


static func _is_number(value: Variant) -> bool:
	return value is int or value is float


static func _is_bool(value: Variant) -> bool:
	return value is bool


static func _is_number_array(value: Variant) -> bool:
	if not (value is Array):
		return false
	var items: Array = value
	for item: Variant in items:
		if not _is_number(item):
			return false
	return true


static func _is_string_array(value: Variant) -> bool:
	if not (value is Array):
		return false
	var items: Array = value
	for item: Variant in items:
		if not (item is String):
			return false
	return true


static func _is_timer_dictionary(value: Variant) -> bool:
	if not (value is Dictionary):
		return false
	var raw: Dictionary = value
	for key: Variant in raw:
		if not (key is String) or not _is_number(raw[key]):
			return false
	return true


static func _to_int(value: Variant) -> int:
	if value is int:
		var integer: int = value
		return integer
	if value is float:
		var number: float = value
		return int(number)
	push_warning("Dropped non-numeric session value.")
	return 0


static func _to_bool(value: Variant) -> bool:
	if value is bool:
		var flag: bool = value
		return flag
	push_warning("Dropped non-boolean session value.")
	return false
