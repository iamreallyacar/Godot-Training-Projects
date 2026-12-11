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
