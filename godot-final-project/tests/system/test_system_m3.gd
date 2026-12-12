extends GdUnitTestSuite


func test_SYS_3_one_attack_removes_a_full_health_slime_and_a_one_health_slime() -> void:
	var full_harness := _host_view(_slime_floor(3))
	var full_view := full_harness.host.view
	assert_object(full_view).is_not_null()
	if full_view == null:
		return
	full_view.handle_attack_pressed()
	full_view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(full_view.get_latest_snapshot(), &"creature_1")).is_null()
	var weak_harness := _host_view(_slime_floor(1))
	var weak_view := weak_harness.host.view
	assert_object(weak_view).is_not_null()
	if weak_view == null:
		return
	weak_view.handle_attack_pressed()
	weak_view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(weak_view.get_latest_snapshot(), &"creature_1")).is_null()


func test_SYS_3_armored_brute_drops_to_five_of_eight_and_stays_on_its_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(3, 2), 8)]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	var brute := TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")
	assert_object(brute).is_not_null()
	if brute == null:
		return
	assert_int(brute.health).is_equal(5)
	assert_int(brute.max_health).is_equal(8)
	assert_that(brute.position).is_equal(Vector2i(3, 2))


func test_SYS_3_creature_turn_damages_an_adjacent_player() -> void:
	var harness := _host_view(_slime_floor(3))
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_wait_pressed()
	var character := view.get_local_character()
	assert_object(character).is_not_null()
	if character != null:
		assert_int(character.health).is_equal(19)
		assert_int(character.max_health).is_equal(20)


func test_SYS_3_attack_on_empty_tile_shows_no_target_in_range_without_turn() -> void:
	var harness := _host_view(TestSupport.open_room(8, 8, Vector2i(2, 2)))
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_str(view.get_message()).is_equal("No target in range.")
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(0)


func test_SYS_5_pick_up_and_drop_move_an_object_and_end_turns() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"])]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_carried_labels()).contains_exactly(["Torch"])
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)
	view.select_carried_object(&"object_1")
	view.handle_drop_pressed()
	assert_array(view.get_carried_objects()).is_empty()
	var dropped := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")
	assert_object(dropped).is_not_null()
	if dropped != null:
		assert_that(dropped.position).is_equal(Vector2i(2, 2))
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(2)


func test_SYS_5_fixed_object_and_fifth_object_are_refused_without_turn() -> void:
	var objects: Array[EntitySpawn] = []
	for _index: int in 5:
		objects.append(TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 2)))
	objects.append(TestSupport.make_spawn(&"metal_door", Vector2i(1, 2), 6, [&"Solid", &"Fixed"]))
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		objects
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	for _index: int in 4:
		view.handle_pick_up_pressed()
		view.handle_map_click(_tile_center(Vector2i(2, 2)))
	assert_int(view.get_carried_objects().size()).is_equal(4)
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(2, 2)))
	assert_str(view.get_message()).is_equal("Carry limit reached (4 objects).")
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(1, 2)))
	assert_str(view.get_message()).is_equal("Object is fixed in place.")
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(4)


func test_SYS_6_throw_lands_on_a_blocker_damages_it_and_transfers_tags() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(4, 2)),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(5, 2), 8)]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(6, 2)))
	var brute := TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")
	var moss := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_2")
	var torch := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")
	assert_object(brute).is_not_null()
	assert_object(moss).is_not_null()
	assert_object(torch).is_not_null()
	if brute != null:
		assert_int(brute.health).is_equal(4)
		assert_that(brute.position).is_equal(Vector2i(3, 2))
		assert_array(brute.tags).contains_exactly([&"Burning"])
	if moss != null:
		assert_array(moss.tags).contains_exactly([&"Burning"])
	if torch != null:
		assert_that(torch.position).is_equal(Vector2i(4, 2))
		assert_array(torch.tags).contains_exactly([&"Burning"])


func test_SYS_6_throw_range_limit_and_cancel_keep_the_object_carried_without_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"############",
			"#..........#",
			"#..........#",
			"#..........#",
			"############",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(9, 2)))
	assert_str(view.get_message()).is_equal("Target out of range.")
	assert_int(view.get_carried_objects().size()).is_equal(1)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)
	view.handle_throw_pressed()
	view.handle_cancel_pressed()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	assert_int(view.get_carried_objects().size()).is_equal(1)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(1)


func test_SYS_7_inspection_shows_name_health_and_exact_tag_lines() -> void:
	var harness := _host_view(DungeonCatalog.new().get_floor_one())
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_right_click(_tile_center(Vector2i(6, 5)))
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Wooden crate",
		"3/3",
		"Solid: blocks movement into its tile.",
		"Flammable: catches Burning from nearby fire.",
	])
	view.handle_right_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_inspector_lines()).contains_exactly(["Moss tuft"])


func test_SYS_7_inspection_lists_a_tag_added_during_play() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(5, 2)),
		]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(5, 2)))
	view.handle_right_click(_tile_center(Vector2i(5, 2)))
	var lines := view.get_inspector_lines()
	assert_bool(lines.has("Moss tuft")).is_true()
	assert_int(_count_line(lines, "Burning: deals 1 damage each turn and ignites nearby Flammable objects.")).is_equal(2)


func test_SYS_25_distinct_shapes_and_numeric_health_are_shown() -> void:
	var harness := _host_view(DungeonCatalog.new().get_floor_one())
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	var slime := view.get_entity_visual(&"slime")
	var crate := view.get_entity_visual(&"wooden_crate")
	assert_object(slime).is_not_null()
	assert_object(crate).is_not_null()
	if slime == null or crate == null:
		return
	assert_bool(slime.shape != crate.shape).is_true()
	assert_bool(slime.color != crate.color).is_true()
	var brute := EntityState.new()
	brute.kind = &"armored_brute"
	brute.health = 5
	brute.max_health = 8
	assert_str(view.get_entity_health_text(brute)).is_equal("5/8")
	var torch := EntityState.new()
	torch.kind = &"torch"
	torch.max_health = 0
	assert_str(view.get_entity_health_text(torch)).is_empty()


func test_SYS_27_mouse_controls_reach_attack_pick_up_drop_throw_cancel_and_inspect() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(1, 2), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"torch", Vector2i(2, 3), 0, [&"Burning"]),
			TestSupport.make_spawn(&"metal_door", Vector2i(2, 1), 6, [&"Solid", &"Fixed"]),
		],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	var attack_button := TestSupport.find_button_containing(view, "Attack")
	var pick_up_button := TestSupport.find_button_containing(view, "Pick Up")
	var drop_button := TestSupport.find_button_containing(view, "Drop")
	var throw_button := TestSupport.find_button_containing(view, "Throw")
	var cancel_button := TestSupport.find_button_containing(view, "Cancel")
	assert_object(attack_button).is_not_null()
	assert_object(pick_up_button).is_not_null()
	assert_object(drop_button).is_not_null()
	assert_object(throw_button).is_not_null()
	assert_object(cancel_button).is_not_null()
	if (
		attack_button == null
		or pick_up_button == null
		or drop_button == null
		or throw_button == null
		or cancel_button == null
	):
		return
	attack_button.pressed.emit()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.ATTACK)
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")).is_null()
	pick_up_button.pressed.emit()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.PICK_UP)
	view.handle_map_click(_tile_center(Vector2i(2, 1)))
	assert_str(view.get_message()).is_equal("Object is fixed in place.")
	pick_up_button.pressed.emit()
	view.handle_map_click(_tile_center(Vector2i(2, 3)))
	assert_int(view.get_carried_objects().size()).is_equal(1)
	view.select_carried_object(&"object_2")
	drop_button.pressed.emit()
	assert_array(view.get_carried_objects()).is_empty()
	var dropped := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_2")
	assert_object(dropped).is_not_null()
	if dropped != null:
		assert_that(dropped.position).is_equal(Vector2i(2, 2))
	pick_up_button.pressed.emit()
	view.handle_map_click(_tile_center(Vector2i(2, 2)))
	view.select_carried_object(&"object_2")
	throw_button.pressed.emit()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.THROW)
	view.handle_map_click(_tile_center(Vector2i(2, 3)))
	assert_array(view.get_carried_objects()).is_empty()
	var thrown := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_2")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(2, 3))
	pick_up_button.pressed.emit()
	cancel_button.pressed.emit()
	assert_that(view.get_target_mode()).is_equal(GameView.TargetMode.NONE)
	view.handle_right_click(_tile_center(Vector2i(1, 2)))
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Wooden crate",
		"3/3",
		"Solid: blocks movement into its tile.",
		"Flammable: catches Burning from nearby fire.",
		"Burning: deals 1 damage each turn and ignites nearby Flammable objects.",
	])


func _host_view(definition: FloorDefinition) -> MultiPeerHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	return harness


func _slime_floor(health: int) -> FloorDefinition:
	return TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), health)]
	)


func _count_line(lines: Array[String], expected: String) -> int:
	var count := 0
	for line: String in lines:
		if line == expected:
			count += 1
	return count


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
