extends GdUnitTestSuite


func test_world_state_seed_floor_creates_one_object_entity_per_object_spawn_with_health_and_tags() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"water_puddle", Vector2i(3, 1), 0, [&"Wet"]),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	var snapshot := world.get_snapshot()
	var floor := TestSupport.floor_of(snapshot, 1)
	assert_object(floor).is_not_null()
	if floor == null:
		return
	var objects := _objects(floor.entities)
	assert_int(objects.size()).is_equal(2)
	if objects.size() != 2:
		return
	assert_that(objects[0].id).is_equal(&"object_1")
	assert_that(objects[0].kind).is_equal(&"wooden_crate")
	assert_that(objects[0].category).is_equal(EntityState.Category.OBJECT)
	assert_that(objects[0].floor_number).is_equal(1)
	assert_that(objects[0].position).is_equal(Vector2i(2, 1))
	assert_int(objects[0].health).is_equal(3)
	assert_int(objects[0].max_health).is_equal(3)
	assert_array(objects[0].tags).contains_exactly([&"Solid", &"Flammable"])
	assert_that(objects[1].id).is_equal(&"object_2")
	assert_that(objects[1].kind).is_equal(&"water_puddle")
	assert_int(objects[1].health).is_equal(0)
	assert_array(objects[1].tags).contains_exactly([&"Wet"])


func test_world_state_seed_floor_creates_one_creature_entity_per_creature_spawn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[],
		[
			TestSupport.make_spawn(&"slime", Vector2i(2, 1), 3),
			TestSupport.make_spawn(&"slime", Vector2i(3, 1), 3),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	var snapshot := world.get_snapshot()
	var floor := TestSupport.floor_of(snapshot, 1)
	assert_object(floor).is_not_null()
	if floor == null:
		return
	var creatures := _creatures(floor.entities)
	assert_int(creatures.size()).is_equal(2)
	if creatures.size() != 2:
		return
	assert_that(creatures[0].id).is_equal(&"creature_1")
	assert_that(creatures[0].kind).is_equal(&"slime")
	assert_that(creatures[0].category).is_equal(EntityState.Category.CREATURE)
	assert_that(creatures[0].position).is_equal(Vector2i(2, 1))
	assert_int(creatures[0].health).is_equal(3)
	assert_int(creatures[0].max_health).is_equal(3)
	assert_that(creatures[1].id).is_equal(&"creature_2")
	assert_that(creatures[1].position).is_equal(Vector2i(3, 1))


func test_world_state_seed_floor_starts_the_floor_turn_count_at_zero() -> void:
	var definition := TestSupport.open_room(5, 5, Vector2i(1, 1))
	var world := WorldState.new()
	world.seed_floor(definition)
	var snapshot := world.get_snapshot()
	assert_int(TestSupport.turn_count(snapshot, 1)).is_equal(0)


func test_world_state_seed_floor_replaces_an_existing_floor_with_a_fresh_entity_set_and_turn_count() -> void:
	var first_definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid"])]
	)
	var second_definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1))]
	)
	var world := WorldState.new()
	world.seed_floor(first_definition)
	world.complete_turn(1)
	world.complete_turn(1)
	world.seed_floor(second_definition)
	var snapshot := world.get_snapshot()
	var floor := TestSupport.floor_of(snapshot, 1)
	assert_object(floor).is_not_null()
	if floor == null:
		return
	assert_int(floor.turn_count).is_equal(0)
	assert_int(floor.entities.size()).is_equal(1)
	if floor.entities.size() != 1:
		return
	assert_that(floor.entities[0].kind).is_equal(&"moss_tuft")
	assert_that(floor.entities[0].position).is_equal(Vector2i(3, 1))


func test_world_state_get_entities_at_returns_every_entity_on_one_tile_and_empty_for_empty_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 2)),
			TestSupport.make_spawn(&"torch", Vector2i(2, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"water_puddle", Vector2i(3, 2), 0, [&"Wet"]),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	var shared_tile := world.get_entities_at(1, Vector2i(2, 2))
	assert_int(shared_tile.size()).is_equal(2)
	if shared_tile.size() != 2:
		return
	assert_that(shared_tile[0].kind).is_equal(&"moss_tuft")
	assert_that(shared_tile[1].kind).is_equal(&"torch")
	assert_array(world.get_entities_at(1, Vector2i(1, 2))).is_empty()
	assert_array(world.get_entities_at(2, Vector2i(2, 2))).is_empty()


func test_world_state_add_character_places_the_slot_character_at_the_entrance_with_full_health() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	var character := world.add_character(1, 1, &"player", definition.entrance, 20)
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.kind).is_equal(&"player")
	assert_that(character.category).is_equal(EntityState.Category.CHARACTER)
	assert_int(character.floor_number).is_equal(1)
	assert_that(character.position).is_equal(Vector2i(2, 3))
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)
	assert_int(character.owner_slot).is_equal(1)


func test_world_state_add_character_assigns_player_slot_ids_and_owner_slot() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	var first := world.add_character(1, 1, &"player", Vector2i(2, 3), 20)
	var second := world.add_character(2, 1, &"player", Vector2i(3, 3), 20)
	assert_object(first).is_not_null()
	assert_object(second).is_not_null()
	if first == null or second == null:
		return
	assert_that(first.id).is_equal(&"player_1")
	assert_int(first.owner_slot).is_equal(1)
	assert_that(second.id).is_equal(&"player_2")
	assert_int(second.owner_slot).is_equal(2)


func test_world_state_get_character_returns_the_character_for_a_slot_and_null_for_unknown_slot() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	var added := world.add_character(1, 1, &"player", Vector2i(2, 3), 20)
	var found := world.get_character(1)
	assert_object(added).is_not_null()
	assert_object(found).is_not_null()
	if added != null and found != null:
		assert_that(found.id).is_equal(added.id)
	assert_object(world.get_character(2)).is_null()


func test_world_state_get_snapshot_includes_characters_with_category_character() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 3), 20)
	var snapshot := world.get_snapshot()
	var characters := TestSupport.entities_with_category(snapshot, EntityState.Category.CHARACTER)
	assert_int(characters.size()).is_equal(1)
	if characters.is_empty():
		return
	assert_that(characters[0].id).is_equal(&"player_1")
	assert_that(characters[0].kind).is_equal(&"player")
	assert_that(characters[0].position).is_equal(Vector2i(2, 3))
	assert_int(characters[0].health).is_equal(20)


func test_world_state_get_snapshot_deep_copies_entities_so_a_later_move_does_not_alter_snapshot() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 3), 20)
	var before_move := world.get_snapshot()
	var before_character := TestSupport.character_for_slot(before_move, 1)
	assert_object(before_character).is_not_null()
	if before_character == null:
		return
	assert_that(before_character.position).is_equal(Vector2i(2, 3))
	world.move_entity(&"player_1", Vector2i(3, 3))
	var stored_character := TestSupport.character_for_slot(before_move, 1)
	assert_object(stored_character).is_not_null()
	if stored_character == null:
		return
	assert_that(stored_character.position).is_equal(Vector2i(2, 3))
	var after_move := world.get_snapshot()
	var moved_character := TestSupport.character_for_slot(after_move, 1)
	assert_object(moved_character).is_not_null()
	if moved_character != null:
		assert_that(moved_character.position).is_equal(Vector2i(3, 3))


func test_world_state_get_snapshot_returns_empty_floor_list_before_any_floor_is_seeded() -> void:
	var world := WorldState.new()
	var snapshot := world.get_snapshot()
	assert_object(snapshot).is_not_null()
	if snapshot == null:
		return
	assert_array(snapshot.floors).is_empty()


func test_world_state_move_entity_updates_position_and_leaves_other_entities_unchanged() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 1), 3, [&"Solid"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(1, 1), 20)
	world.move_entity(&"player_1", Vector2i(2, 1))
	var snapshot := world.get_snapshot()
	var character := TestSupport.character_for_slot(snapshot, 1)
	var crate := TestSupport.entity_by_id(snapshot, &"object_1")
	assert_object(character).is_not_null()
	assert_object(crate).is_not_null()
	if character != null:
		assert_that(character.position).is_equal(Vector2i(2, 1))
	if crate != null:
		assert_that(crate.position).is_equal(Vector2i(3, 1))
		assert_int(crate.health).is_equal(3)
		assert_array(crate.tags).contains_exactly([&"Solid"])


func test_world_state_complete_turn_increments_floor_turn_count_without_changing_positions_or_health() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 1), 3, [&"Solid"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(1, 1), 20)
	var before_turn := world.get_snapshot()
	var before_character := TestSupport.character_for_slot(before_turn, 1)
	var before_crate := TestSupport.entity_by_id(before_turn, &"object_1")
	assert_object(before_character).is_not_null()
	assert_object(before_crate).is_not_null()
	if before_character == null or before_crate == null:
		return
	var before_position := before_character.position
	world.complete_turn(1)
	var after_turn := world.get_snapshot()
	assert_int(TestSupport.turn_count(after_turn, 1)).is_equal(1)
	var after_character := TestSupport.character_for_slot(after_turn, 1)
	var after_crate := TestSupport.entity_by_id(after_turn, &"object_1")
	assert_object(after_character).is_not_null()
	assert_object(after_crate).is_not_null()
	if after_character != null:
		assert_that(after_character.position).is_equal(before_position)
		assert_int(after_character.health).is_equal(20)
	if after_crate != null:
		assert_that(after_crate.position).is_equal(Vector2i(3, 1))
		assert_int(after_crate.health).is_equal(3)


func _objects(entities: Array[EntityState]) -> Array[EntityState]:
	var matches: Array[EntityState] = []
	for entity: EntityState in entities:
		if entity.category == EntityState.Category.OBJECT:
			matches.append(entity)
	return matches


func _creatures(entities: Array[EntityState]) -> Array[EntityState]:
	var matches: Array[EntityState] = []
	for entity: EntityState in entities:
		if entity.category == EntityState.Category.CREATURE:
			matches.append(entity)
	return matches


func test_world_state_seed_floor_starts_turn_slot_at_zero_and_clears_hold_flags() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	assert_int(world.get_turn_slot(1)).is_equal(0)
	assert_bool(world.is_floor_held(1)).is_false()


func test_world_state_set_turn_slot_records_approved_slot_and_zero_clears() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, definition.entrance)
	_add_character(world, 2, definition.entrance)
	world.set_turn_slot(1, 2)
	assert_int(world.get_turn_slot(1)).is_equal(2)
	world.set_turn_slot(1, 0)
	assert_int(world.get_turn_slot(1)).is_equal(0)


func test_world_state_toggle_hold_adds_slot_and_second_toggle_removes() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 2, definition.entrance)
	world.toggle_hold(1, 2)
	assert_bool(world.is_floor_held(1)).is_true()
	assert_array(TestSupport.held_slots(world.get_snapshot(), 1)).contains_exactly([2])
	world.toggle_hold(1, 2)
	assert_bool(world.is_floor_held(1)).is_false()
	assert_array(TestSupport.held_slots(world.get_snapshot(), 1)).is_empty()


func test_world_state_is_floor_held_is_false_with_no_holds_and_true_while_at_least_one_slot_holds() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, definition.entrance)
	_add_character(world, 3, definition.entrance)
	assert_bool(world.is_floor_held(1)).is_false()
	world.toggle_hold(1, 1)
	assert_bool(world.is_floor_held(1)).is_true()
	world.toggle_hold(1, 3)
	assert_bool(world.is_floor_held(1)).is_true()
	world.toggle_hold(1, 1)
	assert_bool(world.is_floor_held(1)).is_true()


func test_world_state_unknown_floor_makes_turn_slot_zero_and_not_held() -> void:
	var world := WorldState.new()
	assert_int(world.get_turn_slot(9)).is_equal(0)
	assert_bool(world.is_floor_held(9)).is_false()


func test_world_state_add_character_does_not_set_floor_turn_slot() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, definition.entrance)
	assert_int(world.get_turn_slot(1)).is_equal(0)


func test_world_state_get_character_slots_on_floor_returns_slots_in_ascending_order() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 3, definition.entrance)
	_add_character(world, 1, definition.entrance)
	_add_character(world, 2, definition.entrance)
	assert_array(world.get_character_slots_on_floor(1)).contains_exactly([1, 2, 3])


func test_world_state_get_character_slots_on_floor_returns_empty_for_no_characters_and_unknown_floor() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	assert_array(world.get_character_slots_on_floor(1)).is_empty()
	assert_array(world.get_character_slots_on_floor(9)).is_empty()


func test_world_state_remove_character_removes_the_character_and_leaves_other_characters_and_entities_unchanged() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#######", "#.....#", "#.....#", "#######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, Vector2i(2, 2))
	_add_character(world, 2, Vector2i(3, 2))
	world.remove_character(2)
	var snapshot := world.get_snapshot()
	assert_object(world.get_character(2)).is_null()
	var remaining := TestSupport.character_for_slot(snapshot, 1)
	assert_object(remaining).is_not_null()
	if remaining != null:
		assert_that(remaining.position).is_equal(Vector2i(2, 2))
		assert_int(remaining.health).is_equal(20)
	var crate := TestSupport.entity_by_id(snapshot, &"object_1")
	assert_object(crate).is_not_null()
	if crate != null:
		assert_that(crate.position).is_equal(Vector2i(4, 2))


func test_world_state_remove_character_clears_removed_slot_hold_and_leaves_turn_slot_unchanged() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, definition.entrance)
	_add_character(world, 2, definition.entrance)
	_add_character(world, 3, definition.entrance)
	world.set_turn_slot(1, 2)
	world.toggle_hold(1, 2)
	world.toggle_hold(1, 3)
	world.remove_character(2)
	assert_int(world.get_turn_slot(1)).is_equal(2)
	assert_array(TestSupport.held_slots(world.get_snapshot(), 1)).contains_exactly([3])


func test_world_state_get_snapshot_includes_floor_turn_slot_and_held_slots() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, definition.entrance)
	_add_character(world, 2, definition.entrance)
	world.set_turn_slot(1, 2)
	world.toggle_hold(1, 1)
	var snapshot := world.get_snapshot()
	assert_int(TestSupport.turn_slot(snapshot, 1)).is_equal(2)
	assert_array(TestSupport.held_slots(snapshot, 1)).contains_exactly([1])


func test_world_state_get_snapshot_deep_copies_held_slots_so_a_later_toggle_does_not_alter_snapshot() -> void:
	var definition := TestSupport.open_room(6, 6, Vector2i(2, 3))
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, definition.entrance)
	_add_character(world, 2, definition.entrance)
	world.toggle_hold(1, 1)
	var before := world.get_snapshot()
	assert_array(TestSupport.held_slots(before, 1)).contains_exactly([1])
	world.toggle_hold(1, 2)
	assert_array(TestSupport.held_slots(before, 1)).contains_exactly([1])
	assert_array(TestSupport.held_slots(world.get_snapshot(), 1)).contains_exactly([1, 2])


func test_world_state_complete_turn_increments_turn_count_without_changing_turn_slot_positions_or_health() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#######", "#.....#", "#.....#", "#######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	_add_character(world, 1, Vector2i(2, 2))
	_add_character(world, 2, Vector2i(3, 2))
	world.set_turn_slot(1, 2)
	var before := world.get_snapshot()
	world.complete_turn(1)
	var after := world.get_snapshot()
	assert_int(TestSupport.turn_count(after, 1)).is_equal(1)
	assert_int(TestSupport.turn_slot(after, 1)).is_equal(2)
	var first_character := TestSupport.character_for_slot(after, 1)
	var second_character := TestSupport.character_for_slot(after, 2)
	assert_object(first_character).is_not_null()
	assert_object(second_character).is_not_null()
	if first_character != null:
		assert_that(first_character.position).is_equal(Vector2i(2, 2))
		assert_int(first_character.health).is_equal(20)
	if second_character != null:
		assert_that(second_character.position).is_equal(Vector2i(3, 2))
		assert_int(second_character.health).is_equal(20)
	assert_int(TestSupport.turn_count(before, 1)).is_equal(0)


func _add_character(world: WorldState, slot: int, position: Vector2i) -> EntityState:
	return world.add_character(slot, 1, &"player", position, 20)


func test_world_state_seed_floor_starts_every_object_with_carrier_slot_minus_one() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1)),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	var snapshot := world.get_snapshot()
	var crate := TestSupport.entity_by_id(snapshot, &"object_1")
	var moss := TestSupport.entity_by_id(snapshot, &"object_2")
	assert_object(crate).is_not_null()
	assert_object(moss).is_not_null()
	if crate != null:
		assert_int(crate.carrier_slot).is_equal(-1)
	if moss != null:
		assert_int(moss.carrier_slot).is_equal(-1)


func test_world_state_attach_object_marks_it_carried_moves_it_and_lists_it() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	var carried := world.get_entity(&"object_1")
	assert_object(carried).is_not_null()
	if carried == null:
		return
	assert_int(carried.carrier_slot).is_equal(1)
	assert_that(carried.position).is_equal(Vector2i(2, 2))
	var carried_objects := world.get_carried_objects(1)
	assert_int(carried_objects.size()).is_equal(1)
	if carried_objects.size() == 1:
		assert_that(carried_objects[0].id).is_equal(&"object_1")


func test_world_state_get_carried_objects_returns_entity_order_and_empty_when_nothing_is_carried() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2)),
			TestSupport.make_spawn(&"water_flask", Vector2i(1, 2), 0, [&"Wet"]),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	world.attach_object(&"object_3", 1)
	var carried := world.get_carried_objects(1)
	assert_int(carried.size()).is_equal(2)
	if carried.size() == 2:
		assert_that(carried[0].id).is_equal(&"object_1")
		assert_that(carried[1].id).is_equal(&"object_3")
	assert_array(world.get_carried_objects(2)).is_empty()


func test_world_state_get_entities_at_omits_a_carried_object() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	assert_array(world.get_entities_at(1, Vector2i(3, 2))).is_empty()
	var character_tile := world.get_entities_at(1, Vector2i(2, 2))
	assert_int(character_tile.size()).is_equal(1)
	if character_tile.size() == 1:
		assert_that(character_tile[0].id).is_equal(&"player_1")


func test_world_state_move_entity_moves_the_character_and_every_object_it_carries() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#######", "#.....#", "#.....#", "#######"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2)),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	world.attach_object(&"object_2", 1)
	world.move_entity(&"player_1", Vector2i(4, 2))
	var torch := world.get_entity(&"object_1")
	var moss := world.get_entity(&"object_2")
	assert_object(torch).is_not_null()
	assert_object(moss).is_not_null()
	if torch != null:
		assert_that(torch.position).is_equal(Vector2i(4, 2))
		assert_array(torch.tags).contains_exactly([&"Burning"])
	if moss != null:
		assert_that(moss.position).is_equal(Vector2i(4, 2))
		assert_int(moss.carrier_slot).is_equal(1)


func test_world_state_get_snapshot_copies_carrier_slot_and_later_attach_does_not_alter_it() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2)),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	var before := world.get_snapshot()
	var carried_before := TestSupport.entity_by_id(before, &"object_1")
	var free_before := TestSupport.entity_by_id(before, &"object_2")
	assert_object(carried_before).is_not_null()
	assert_object(free_before).is_not_null()
	if carried_before != null:
		assert_int(carried_before.carrier_slot).is_equal(1)
	if free_before != null:
		assert_int(free_before.carrier_slot).is_equal(-1)
	world.attach_object(&"object_2", 1)
	var still_carried := TestSupport.entity_by_id(before, &"object_1")
	var still_free := TestSupport.entity_by_id(before, &"object_2")
	assert_object(still_carried).is_not_null()
	assert_object(still_free).is_not_null()
	if still_carried != null:
		assert_int(still_carried.carrier_slot).is_equal(1)
	if still_free != null:
		assert_int(still_free.carrier_slot).is_equal(-1)


func test_world_state_get_entity_returns_the_entity_and_null_for_an_unknown_id() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	var found := world.get_entity(&"object_1")
	assert_object(found).is_not_null()
	if found != null:
		assert_that(found.kind).is_equal(&"wooden_crate")
		assert_int(found.health).is_equal(3)
	assert_object(world.get_entity(&"object_99")).is_null()


func test_world_state_detach_object_clears_the_carrier_and_places_it_on_the_target_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#######", "#.....#", "#.....#", "#######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	world.detach_object(&"object_1", Vector2i(4, 2))
	var detached := world.get_entity(&"object_1")
	assert_object(detached).is_not_null()
	if detached != null:
		assert_int(detached.carrier_slot).is_equal(-1)
		assert_that(detached.position).is_equal(Vector2i(4, 2))
	assert_array(world.get_carried_objects(1)).is_empty()
	var tile := world.get_entities_at(1, Vector2i(4, 2))
	assert_int(tile.size()).is_equal(1)
	if tile.size() == 1:
		assert_that(tile[0].id).is_equal(&"object_1")


func test_world_state_damage_entity_lowers_health_and_clamps_at_zero() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.damage_entity(&"object_1", 1)
	var damaged := world.get_entity(&"object_1")
	assert_object(damaged).is_not_null()
	if damaged != null:
		assert_int(damaged.health).is_equal(2)
	world.damage_entity(&"object_1", 5)
	var destroyed := world.get_entity(&"object_1")
	assert_object(destroyed).is_not_null()
	if destroyed != null:
		assert_int(destroyed.health).is_equal(0)


func test_world_state_remove_entity_removes_an_object_or_creature_and_leaves_others() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1)),
		],
		[TestSupport.make_spawn(&"slime", Vector2i(1, 2), 3)]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.remove_entity(&"object_1")
	world.remove_entity(&"creature_1")
	assert_object(world.get_entity(&"object_1")).is_null()
	assert_object(world.get_entity(&"creature_1")).is_null()
	var moss := world.get_entity(&"object_2")
	assert_object(moss).is_not_null()
	if moss != null:
		assert_that(moss.kind).is_equal(&"moss_tuft")
		assert_that(moss.position).is_equal(Vector2i(3, 1))


func test_world_state_add_tag_appends_a_missing_tag_once_and_keeps_tag_order() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 1))]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_tag(&"object_1", &"Solid")
	world.add_tag(&"object_1", &"Burning")
	world.add_tag(&"object_1", &"Solid")
	var tagged := world.get_entity(&"object_1")
	assert_object(tagged).is_not_null()
	if tagged != null:
		assert_array(tagged.tags).contains_exactly([&"Solid", &"Burning"])


func test_world_state_remove_character_removes_its_carried_objects_with_it() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2)),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(1, 1), 3, [&"Solid"]),
		]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.attach_object(&"object_1", 1)
	world.attach_object(&"object_2", 1)
	world.remove_character(1)
	assert_object(world.get_entity(&"object_1")).is_null()
	assert_object(world.get_entity(&"object_2")).is_null()
	var crate := world.get_entity(&"object_3")
	assert_object(crate).is_not_null()
	if crate != null:
		assert_that(crate.position).is_equal(Vector2i(1, 1))


func test_world_state_seed_floor_assigns_unique_ids_across_five_floors() -> void:
	var catalog := DungeonCatalog.new()
	var world := WorldState.new()
	for floor: FloorDefinition in catalog.get_all_floors():
		world.seed_floor(floor)
	var snapshot := world.get_snapshot()
	assert_int(snapshot.floors.size()).is_equal(5)
	var seen: Dictionary[StringName, bool] = {}
	for floor: FloorSnapshot in snapshot.floors:
		for entity: EntityState in floor.entities:
			assert_bool(seen.has(entity.id)).is_false()
			seen[entity.id] = true


func test_world_state_move_character_to_floor_moves_carried_objects_and_clears_old_hold() -> void:
	var catalog := DungeonCatalog.new()
	var world := WorldState.new()
	world.seed_floor(catalog.get_floor_one())
	world.seed_floor(catalog.get_floor_two())
	world.add_character(1, 1, &"player", Vector2i(2, 9), 20)
	world.attach_object(&"object_2", 1)
	world.toggle_hold(1, 1)
	world.move_character_to_floor(1, 2, Vector2i(1, 1))
	var character := world.get_character(1)
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.floor_number).is_equal(2)
		assert_that(character.position).is_equal(Vector2i(1, 1))
	var carried := world.get_carried_objects(1)
	assert_int(carried.size()).is_equal(1)
	if carried.size() == 1:
		assert_int(carried[0].floor_number).is_equal(2)
		assert_that(carried[0].position).is_equal(Vector2i(1, 1))
	assert_bool(world.is_floor_held(1)).is_false()
	assert_array(world.get_character_slots_on_floor(1)).is_empty()
	assert_array(world.get_character_slots_on_floor(2)).contains_exactly([1])


func test_world_state_victory_reached_and_restore_health_are_reflected_in_snapshot() -> void:
	var world := WorldState.new()
	world.seed_floor(TestSupport.open_room(5, 5, Vector2i(2, 2)))
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.damage_entity(&"player_1", 15)
	world.restore_character_health(1)
	assert_int(world.get_character(1).health).is_equal(20)
	assert_bool(world.get_snapshot().victory_reached).is_false()
	world.set_victory_reached(true)
	assert_bool(world.get_snapshot().victory_reached).is_true()


func test_world_state_remove_tag_clear_tags_and_timers_are_deep_copied_in_snapshots() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["#####", "#...#", "#...#", "#####"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 1), 3, [&"Solid", &"Flammable"])]
	)
	var world := WorldState.new()
	world.seed_floor(definition)
	world.add_tag(&"object_1", &"Frozen")
	world.set_tag_timer(&"object_1", &"Frozen", 3)
	assert_int(world.get_tag_timer(&"object_1", &"Frozen")).is_equal(3)
	var before := world.get_snapshot()
	world.remove_tag(&"object_1", &"Frozen")
	assert_bool(world.get_entity(&"object_1").tags.has(&"Frozen")).is_false()
	assert_int(world.get_tag_timer(&"object_1", &"Frozen")).is_equal(0)
	var snap_crate := TestSupport.entity_by_id(before, &"object_1")
	assert_object(snap_crate).is_not_null()
	if snap_crate != null:
		assert_bool(snap_crate.tags.has(&"Frozen")).is_true()
		assert_int(snap_crate.tag_timers.get(&"Frozen", 0)).is_equal(3)
	world.clear_tags(&"object_1")
	assert_array(world.get_entity(&"object_1").tags).is_empty()


func test_world_state_heal_entity_clamps_to_max_health_and_heavy_step_cadence_tracks_moves() -> void:
	var world := WorldState.new()
	world.seed_floor(TestSupport.open_room(5, 5, Vector2i(2, 2)))
	world.add_character(1, 1, &"player", Vector2i(2, 2), 20)
	world.damage_entity(&"player_1", 8)
	world.heal_entity(&"player_1", 5)
	assert_int(world.get_character(1).health).is_equal(17)
	world.heal_entity(&"player_1", 10)
	assert_int(world.get_character(1).health).is_equal(20)
	assert_int(world.advance_heavy_step(&"player_1")).is_equal(1)
	assert_int(world.advance_heavy_step(&"player_1")).is_equal(2)
	world.reset_heavy_step(&"player_1")
	assert_int(world.get_character(1).heavy_step_count).is_equal(0)
