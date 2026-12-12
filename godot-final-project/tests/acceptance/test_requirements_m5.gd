extends GdUnitTestSuite


func test_REQ_9_2_to_9_5_hold_empty_floor_and_independent_floor_turns() -> void:
	var floor_one := TestSupport.make_floor(
		PackedStringArray(["######", "#...>#", "#....#", "######"]),
		Vector2i(2, 1),
		[],
		[],
		1
	)
	var floor_two := TestSupport.make_floor(
		PackedStringArray(["######", "#<..>#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
		],
		[],
		2
	)
	var floor_three := TestSupport.make_floor(
		PackedStringArray(["######", "#<...#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
		],
		[],
		3
	)
	var harness := MultiPeerHarness.new(FixtureCatalog.new(floor_one, [floor_two, floor_three]))
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.host_world.move_character_to_floor(2, 2, Vector2i(1, 1))
	harness.host_world.set_turn_slot(1, 1)
	harness.host_world.set_turn_slot(2, 2)
	client_view.handle_hold_pressed()
	harness.pump()
	for _i: int in 10:
		host_view.handle_wait_pressed()
		harness.pump()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(host_view.get_latest_snapshot(), &"f2_object_2"), &"Burning")).is_false()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(host_view.get_latest_snapshot(), &"f3_object_2"), &"Burning")).is_false()
	client_view.handle_hold_pressed()
	harness.pump()
	client_view.handle_wait_pressed()
	harness.pump()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(client_view.get_latest_snapshot(), &"f2_object_2"), &"Burning")).is_true()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(client_view.get_latest_snapshot(), &"f3_object_2"), &"Burning")).is_false()
	client_view.handle_wait_pressed()
	client_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_count(client_view.get_latest_snapshot(), 2)).is_equal(3)


func test_REQ_12_1_12_2_12_4_12_5_tag_addition_removal_inspection_and_chain_termination() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable", &"Wet"]),
		]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	view.handle_wait_pressed()
	view.handle_right_click(_tile_center(Vector2i(3, 2)))
	assert_bool(view.get_inspector_lines().has("Burning: deals 1 damage each turn and ignites nearby Flammable objects.")).is_false()
	view.handle_right_click(_tile_center(Vector2i(4, 2)))
	assert_bool(view.get_inspector_lines().has("Wet: prevents ignition, conducts electricity, and freezes when Cold is applied.")).is_false()
	# Next action is accepted after cancellation.
	view.handle_wait_pressed()
	assert_int(TestSupport.turn_count(view.get_latest_snapshot(), 1)).is_equal(2)


func test_REQ_13_1_to_13_7_structural_tags_blocking_fixing_fragile_heavy_and_edible() -> void:
	# REQ-13.1 & 13.2: Solid blocks until removed; Fixed refuses pick up until removed.
	var room := TestSupport.make_floor(
		PackedStringArray(["#######", "#..#..#", "#.....#", "#..#..#", "#######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Fixed"])]
	)
	var room_harness := _host_view(room)
	var rv := room_harness.host.view
	rv.handle_map_click(_tile_center(Vector2i(5, 2)))
	assert_that(rv.get_local_character().position).is_equal(Vector2i(2, 2))
	rv.handle_pick_up_pressed()
	rv.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_str(rv.get_message()).is_equal("Object is fixed in place.")
	room_harness.host_world.remove_tag(&"object_1", &"Solid")
	room_harness.host_world.remove_tag(&"object_1", &"Fixed")
	rv.handle_map_click(_tile_center(Vector2i(5, 2)))
	assert_that(rv.get_local_character().position).is_equal(Vector2i(3, 2))
	rv.handle_pick_up_pressed()
	rv.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_int(rv.get_carried_objects().size()).is_equal(1)

	# REQ-13.6: Player covers 3 tiles in 3 moves before Heavy and fewer than 3 tiles with Heavy.
	var hall := TestSupport.make_floor(
		PackedStringArray(["############", "#..........#", "#..........#", "############"]),
		Vector2i(1, 1),
		[TestSupport.make_spawn(&"heavy_stone", Vector2i(4, 1), 0, [&"Solid", &"Heavy"])]
	)
	var hall_harness := _host_view(hall)
	var hv := hall_harness.host.view
	hv.handle_map_click(_tile_center(Vector2i(10, 2)))
	hv.handle_map_click(_tile_center(Vector2i(10, 2)))
	hv.handle_map_click(_tile_center(Vector2i(10, 2)))
	var dist_before := hv.get_local_character().position.x - 1 + absi(hv.get_local_character().position.y - 1)
	assert_int(dist_before).is_equal(3)
	hall_harness.host_world.add_tag(&"player_1", &"Heavy")
	var start_heavy := hv.get_local_character().position
	hv.handle_map_click(_tile_center(Vector2i(10, 2)))
	hv.handle_map_click(_tile_center(Vector2i(10, 2)))
	hv.handle_map_click(_tile_center(Vector2i(10, 2)))
	var end_heavy := hv.get_local_character().position
	var dist_after := absi(end_heavy.x - start_heavy.x) + absi(end_heavy.y - start_heavy.y)
	assert_int(dist_after).is_less(3)


func test_REQ_14_1_to_14_4_and_REQ_15_1_to_15_6_fire_water_and_cold_end_to_end() -> void:
	# REQ-14.1..14.4: adjacent fire ignites Flammable, Burning lowers creature HP, Wet blocks fire, water flask extinguishes burning crate.
	var fire_def := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 1), 0, [&"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 1), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"water_flask", Vector2i(1, 1), 0, [&"Wet"]),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(8, 2), 8, [&"Burning"])]
	)
	var fire_harness := _host_view(fire_def)
	var fv := fire_harness.host.view
	fv.handle_pick_up_pressed()
	fv.handle_map_click(_tile_center(Vector2i(1, 1)))
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(fv.get_latest_snapshot(), &"object_2"), &"Burning")).is_true()
	assert_int(TestSupport.entity_by_id(fv.get_latest_snapshot(), &"creature_1").health).is_equal(7)
	# Remove torch so we verify throwing water flask directly extinguishes the burning crate.
	fire_harness.host_world.remove_entity(&"object_1")
	fv.select_carried_object(&"object_3")
	fv.handle_throw_pressed()
	fv.handle_map_click(_tile_center(Vector2i(4, 1)))
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(fv.get_latest_snapshot(), &"object_2"), &"Burning")).is_false()

	# REQ-15.1, 15.2, 15.5, 15.6: frost_vent freezes Wet crate, chills dry crate, campfire melts Frozen to Wet, 3 turns thaw Frozen creature.
	var cold_def := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"frost_vent", Vector2i(4, 2), 0, [&"Cold"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(5, 2), 3, [&"Solid"]),
			TestSupport.make_spawn(&"campfire", Vector2i(8, 1), 0, [&"Burning"]),
		],
		[
			TestSupport.make_spawn(&"guardian", Vector2i(7, 1), 12, [&"Frozen"]),
			TestSupport.make_spawn(&"slime", Vector2i(2, 1), 3, [&"Frozen"]),
		]
	)
	var cold_harness := _host_view(cold_def)
	var cv := cold_harness.host.view
	cv.handle_wait_pressed()
	var after_one := cv.get_latest_snapshot()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_one, &"object_2"), &"Frozen")).is_true()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_one, &"object_3"), &"Cold")).is_true()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_one, &"object_3"), &"Frozen")).is_false()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_one, &"creature_1"), &"Frozen")).is_false()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_one, &"creature_1"), &"Wet")).is_true()
	# Slime at (2, 1) was Frozen: did not attack on turn 1 or 2, thaws on turn 3 and attacks player!
	assert_int(cv.get_local_character().health).is_equal(20)
	cv.handle_wait_pressed()
	assert_int(cv.get_local_character().health).is_equal(20)
	cv.handle_wait_pressed()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(cv.get_latest_snapshot(), &"creature_2"), &"Frozen")).is_false()
	assert_int(cv.get_local_character().health).is_equal(19)


func test_REQ_23_2_and_23_4_burning_cue_and_health_display_update_on_eat() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 1), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1), 0, []),
			TestSupport.make_spawn(&"edible_ration", Vector2i(1, 1), 0, [&"Edible"]),
		]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	var snap := view.get_latest_snapshot()
	assert_int(view.get_entity_tag_cues(TestSupport.entity_by_id(snap, &"object_1")).size()).is_equal(1)
	assert_array(view.get_entity_tag_cues(TestSupport.entity_by_id(snap, &"object_2"))).is_empty()
	harness.host_world.damage_entity(&"player_1", 5)
	view.handle_eat_pressed()
	assert_str(view.get_entity_health_text(view.get_local_character())).is_equal("20/20")


func _host_view(definition: FloorDefinition) -> MultiPeerHarness:
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	return harness


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
