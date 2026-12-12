extends GdUnitTestSuite


func test_REQ_2_3_attack_lowers_an_adjacent_creature_health_and_keeps_the_player_in_place() -> void:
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
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	var brute := TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")
	assert_object(brute).is_not_null()
	if brute != null:
		assert_int(brute.health).is_equal(5)
		assert_int(brute.max_health).is_equal(8)
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_REQ_2_4_attack_on_a_creature_at_one_health_removes_it_from_the_floor() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 1)]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")).is_null()


func test_REQ_2_5_creature_turn_lowers_an_adjacent_full_health_player() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	var before := view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	assert_int(before.health).is_equal(20)
	view.handle_wait_pressed()
	var after := view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_int(after.health).is_equal(19)


func test_REQ_3_1_pick_up_carries_an_object_from_the_character_tile_and_clears_the_tile() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(2, 2), 0, [&"Burning"])]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(2, 2)))
	assert_array(view.get_carried_labels()).contains_exactly(["Torch"])
	var tile_entities := harness.host_world.get_entities_at(1, Vector2i(2, 2))
	for entity: EntityState in tile_entities:
		assert_bool(entity.id == &"object_1").is_false()


func test_REQ_3_2_drop_places_a_carried_object_on_the_character_tile_and_clears_the_carry() -> void:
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
	view.select_carried_object(&"object_1")
	view.handle_drop_pressed()
	assert_array(view.get_carried_objects()).is_empty()
	var dropped := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_1")
	assert_object(dropped).is_not_null()
	if dropped != null:
		assert_that(dropped.position).is_equal(Vector2i(2, 2))


func test_REQ_3_3_throw_lands_on_a_blocking_creature_or_on_the_target_and_damages_the_landing_creature() -> void:
	var blocked_definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(4, 2), 8)]
	)
	var blocked_harness := _host_view(blocked_definition)
	var blocked_view := blocked_harness.host.view
	assert_object(blocked_view).is_not_null()
	if blocked_view == null:
		return
	blocked_view.handle_pick_up_pressed()
	blocked_view.handle_map_click(_tile_center(Vector2i(3, 2)))
	blocked_view.select_carried_object(&"object_1")
	blocked_view.handle_throw_pressed()
	blocked_view.handle_map_click(_tile_center(Vector2i(6, 2)))
	var brute := TestSupport.entity_by_id(blocked_view.get_latest_snapshot(), &"creature_1")
	var thrown := TestSupport.entity_by_id(blocked_view.get_latest_snapshot(), &"object_1")
	assert_object(brute).is_not_null()
	assert_object(thrown).is_not_null()
	if brute != null:
		assert_int(brute.health).is_equal(5)
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(4, 2))
	var clear_definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#........#",
			"#........#",
			"#........#",
			"##########",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 2))]
	)
	var clear_harness := _host_view(clear_definition)
	var clear_view := clear_harness.host.view
	assert_object(clear_view).is_not_null()
	if clear_view == null:
		return
	clear_view.handle_pick_up_pressed()
	clear_view.handle_map_click(_tile_center(Vector2i(3, 2)))
	clear_view.select_carried_object(&"object_1")
	clear_view.handle_throw_pressed()
	clear_view.handle_map_click(_tile_center(Vector2i(6, 2)))
	var landed := TestSupport.entity_by_id(clear_view.get_latest_snapshot(), &"object_1")
	assert_object(landed).is_not_null()
	if landed != null:
		assert_that(landed.position).is_equal(Vector2i(6, 2))


func test_REQ_3_4_cancel_keeps_a_carried_object_and_passes_no_turn() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "##########"]),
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
	var before_turn_count := TestSupport.turn_count(view.get_latest_snapshot(), 1)
	view.handle_throw_pressed()
	view.handle_cancel_pressed()
	assert_int(view.get_carried_objects().size()).is_equal(1)
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(before_turn_count)


func test_REQ_3_5_every_carried_object_is_listed_and_can_be_chosen() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(1, 2)),
		]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(1, 2)))
	assert_array(view.get_carried_labels()).contains_exactly(["Torch", "Moss tuft"])
	view.select_carried_object(&"object_1")
	assert_that(view.get_selected_object_id()).is_equal(&"object_1")
	view.select_carried_object(&"object_2")
	assert_that(view.get_selected_object_id()).is_equal(&"object_2")


func test_REQ_4_1_inspection_shows_name_health_and_every_tag_line() -> void:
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


func test_REQ_4_2_inspection_shows_name_with_no_tag_lines_for_untagged_object() -> void:
	var harness := _host_view(DungeonCatalog.new().get_floor_one())
	var view := harness.host.view
	assert_object(view).is_not_null()
	if view == null:
		return
	view.handle_right_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_inspector_lines()).contains_exactly(["Moss tuft"])


func test_REQ_4_3_inspection_lists_a_tag_gained_during_play() -> void:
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


func test_REQ_23_1_two_different_kinds_show_different_visible_shapes() -> void:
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
	assert_bool(slime.shape != EntityVisual.Shape.NEUTRAL).is_true()
	assert_bool(crate.shape != EntityVisual.Shape.NEUTRAL).is_true()
	assert_bool(slime.shape != crate.shape).is_true()
	assert_bool(slime.color != crate.color).is_true()


func _host_view(definition: FloorDefinition) -> MultiPeerHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	return harness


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
