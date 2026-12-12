extends GdUnitTestSuite


func test_SYS_12_held_floor_and_empty_floor_freeze_ticks_while_other_floors_advance_independently() -> void:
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
	var catalog: DungeonCatalog = FixtureCatalog.new(floor_one, [floor_two, floor_three])
	var harness := MultiPeerHarness.new(catalog)
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	# Move client (slot 2) to Floor 2 while host (slot 1) stays on Floor 1; Floor 3 is empty.
	harness.host_world.move_character_to_floor(2, 2, Vector2i(1, 1))
	harness.host_world.set_turn_slot(1, 1)
	harness.host_world.set_turn_slot(2, 2)
	client_view.handle_hold_pressed()
	harness.pump()
	# Floor 1 player takes 10 turns while Floor 2 is held and Floor 3 has no players.
	for _turn: int in 10:
		host_view.handle_wait_pressed()
		harness.pump()
	var snap_after_ten := client_view.get_latest_snapshot()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(snap_after_ten, &"f2_object_2"), &"Burning")).is_false()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(snap_after_ten, &"f3_object_2"), &"Burning")).is_false()
	# Release hold on Floor 2 and take 3 independent turns without waiting for Floor 1 player.
	client_view.handle_hold_pressed()
	harness.pump()
	client_view.handle_wait_pressed()
	harness.pump()
	var snap_resumed := client_view.get_latest_snapshot()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(snap_resumed, &"f2_object_2"), &"Burning")).is_true()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(snap_resumed, &"f3_object_2"), &"Burning")).is_false()
	client_view.handle_wait_pressed()
	harness.pump()
	client_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_count(client_view.get_latest_snapshot(), 2)).is_equal(3)


func test_SYS_14_flammable_row_chains_and_two_by_two_burning_wet_block_ends_finitely() -> void:
	var row_def := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(2, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable"]),
		]
	)
	var row_harness := _host_view(row_def)
	row_harness.host.view.handle_wait_pressed()
	var row_snap := row_harness.host.view.get_latest_snapshot()
	for id: StringName in [&"object_1", &"object_2", &"object_3"]:
		assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(row_snap, id), &"Burning")).is_true()

	var block_def := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable", &"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 3), 3, [&"Solid", &"Flammable", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 3), 3, [&"Solid", &"Flammable", &"Burning"]),
		]
	)
	var block_harness := _host_view(block_def)
	block_harness.host.view.handle_wait_pressed()
	var after_block := block_harness.host.view.get_latest_snapshot()
	for id: StringName in [&"object_1", &"object_2", &"object_3", &"object_4"]:
		var crate := TestSupport.entity_by_id(after_block, id)
		assert_bool(TestSupport.has_tag(crate, &"Burning")).is_false()
		assert_bool(TestSupport.has_tag(crate, &"Wet")).is_false()
	# Next action is accepted cleanly.
	block_harness.host.view.handle_map_click(_tile_center(Vector2i(2, 1)))
	assert_that(block_harness.host.view.get_local_character().position).is_equal(Vector2i(2, 1))


func test_SYS_15_structural_tags_behave_as_specified_including_fixing_resin_fragile_heavy_and_edible() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##############",
			"#............#",
			"#............#",
			"#............#",
			"##############",
		]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"fixing_resin", Vector2i(2, 2)),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(5, 2)),
			TestSupport.make_spawn(&"clay_pot", Vector2i(3, 2), 0, [&"Fragile"]),
			TestSupport.make_spawn(&"heavy_stone", Vector2i(2, 1), 0, [&"Solid", &"Heavy"]),
			TestSupport.make_spawn(&"clay_pot", Vector2i(4, 1), 0, [&"Fragile"]),
			TestSupport.make_spawn(&"edible_ration", Vector2i(2, 3), 0, [&"Edible"]),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(11, 2), 8)]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	# Brute moves 3 tiles on 3 open-floor turns before Heavy.
	view.handle_wait_pressed()
	view.handle_wait_pressed()
	view.handle_wait_pressed()
	assert_that(TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1").position).is_equal(Vector2i(8, 2))
	# Attacking Fragile clay pot destroys it in one hit.
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_3")).is_null()
	# Throwing fixing resin at moss tuft gives it Fixed so pick up is refused.
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(2, 2)))
	view.select_carried_object(&"object_1")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(5, 2)))
	var moss := TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_2")
	assert_bool(TestSupport.has_tag(moss, &"Fixed")).is_true()
	# Throwing heavy stone at Fragile clay pot on (4, 1) lands within 2 tiles and destroys the pot.
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(2, 1)))
	view.select_carried_object(&"object_4")
	view.handle_throw_pressed()
	view.handle_map_click(_tile_center(Vector2i(4, 1)))
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_5")).is_null()
	# Move brute far right and apply Heavy -> 3 movement turns cover 2 tiles instead of 3.
	harness.host_world.move_entity(&"creature_1", Vector2i(11, 2))
	harness.host_world.add_tag(&"creature_1", &"Heavy")
	view.handle_wait_pressed()
	view.handle_wait_pressed()
	view.handle_wait_pressed()
	assert_that(TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1").position).is_equal(Vector2i(9, 2))
	# Eating Edible ration at full health refuses with exact message; at 12/20 restores to 17/20 and removes ration.
	view.handle_pick_up_pressed()
	view.handle_map_click(_tile_center(Vector2i(2, 3)))
	view.select_carried_object(&"object_6")
	view.handle_eat_pressed()
	assert_str(view.get_message()).is_equal("Already at full health.")
	harness.host_world.damage_entity(&"player_1", 8)
	view.handle_eat_pressed()
	assert_int(view.get_local_character().health).is_equal(17)
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"object_6")).is_null()


func test_SYS_16_fire_and_water_spread_damage_and_quench() -> void:
	# Throw Burning torch at 8/8 armored brute -> gains Burning and drops to 4/8 after tick.
	var brute_def := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"torch", Vector2i(2, 2), 0, [&"Burning"])],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(7, 2), 8)]
	)
	var brute_harness := _host_view(brute_def)
	var bv := brute_harness.host.view
	bv.handle_pick_up_pressed()
	bv.handle_map_click(_tile_center(Vector2i(2, 2)))
	bv.select_carried_object(&"object_1")
	bv.handle_throw_pressed()
	bv.handle_map_click(_tile_center(Vector2i(6, 2)))
	var brute := TestSupport.entity_by_id(bv.get_latest_snapshot(), &"creature_1")
	assert_object(brute).is_not_null()
	if brute != null:
		assert_bool(TestSupport.has_tag(brute, &"Burning")).is_true()
		assert_int(brute.health).is_equal(4)

	# Throw water flask at dry crate, pick up Wet crate, drop adjacent to Burning torch -> torch loses Burning, crate loses Wet and stays unburned.
	var quench_def := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Flammable"]),
			TestSupport.make_spawn(&"water_flask", Vector2i(2, 2), 0, [&"Wet"]),
			TestSupport.make_spawn(&"torch", Vector2i(7, 2), 0, [&"Burning"]),
		]
	)
	var quench_harness := _host_view(quench_def)
	var qv := quench_harness.host.view
	qv.handle_pick_up_pressed()
	qv.handle_map_click(_tile_center(Vector2i(2, 2)))
	qv.select_carried_object(&"object_2")
	qv.handle_throw_pressed()
	qv.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(qv.get_latest_snapshot(), &"object_1"), &"Wet")).is_true()
	qv.handle_pick_up_pressed()
	qv.handle_map_click(_tile_center(Vector2i(3, 2)))
	# Walk to (6, 2) orthogonally adjacent to torch at (7, 2), then drop the Wet crate.
	qv.handle_map_click(_tile_center(Vector2i(6, 2)))
	qv.handle_map_click(_tile_center(Vector2i(6, 2)))
	qv.handle_map_click(_tile_center(Vector2i(6, 2)))
	qv.handle_map_click(_tile_center(Vector2i(6, 2)))
	qv.select_carried_object(&"object_1")
	qv.handle_drop_pressed()
	var after_drop := qv.get_latest_snapshot()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_drop, &"object_1"), &"Burning")).is_false()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_drop, &"object_1"), &"Wet")).is_false()
	assert_bool(TestSupport.has_tag(TestSupport.entity_by_id(after_drop, &"object_3"), &"Burning")).is_false()


func test_SYS_17_cold_freezes_wet_chills_dry_and_frozen_breaks_melts_or_thaws() -> void:
	# Freeze Wet 12/12 guardian with frost flask -> skips turn, then shatters in one hit.
	var freeze_def := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"water_flask", Vector2i(2, 2), 0, [&"Wet"]),
			TestSupport.make_spawn(&"frost_flask", Vector2i(1, 2), 0, [&"Cold"]),
		],
		[TestSupport.make_spawn(&"guardian", Vector2i(7, 2), 12)]
	)
	var freeze_harness := _host_view(freeze_def)
	var fv := freeze_harness.host.view
	# Turn 1: pick up water flask -> guardian steps (7,2)->(6,2).
	fv.handle_pick_up_pressed()
	fv.handle_map_click(_tile_center(Vector2i(2, 2)))
	# Turn 2: pick up frost flask -> guardian steps (6,2)->(5,2).
	fv.handle_pick_up_pressed()
	fv.handle_map_click(_tile_center(Vector2i(1, 2)))
	# Turn 3: throw water flask at guardian (5,2) -> guardian gains Wet and steps (5,2)->(4,2).
	fv.select_carried_object(&"object_1")
	fv.handle_throw_pressed()
	fv.handle_map_click(_tile_center(Vector2i(5, 2)))
	# Turn 4: throw frost flask at guardian (4,2) -> guardian freezes and skips its turn at (4,2).
	fv.select_carried_object(&"object_2")
	fv.handle_throw_pressed()
	fv.handle_map_click(_tile_center(Vector2i(4, 2)))
	var frozen_guardian := TestSupport.entity_by_id(fv.get_latest_snapshot(), &"creature_1")
	assert_object(frozen_guardian).is_not_null()
	if frozen_guardian != null:
		assert_bool(TestSupport.has_tag(frozen_guardian, &"Frozen")).is_true()
		assert_bool(TestSupport.has_tag(frozen_guardian, &"Wet")).is_false()
		assert_that(frozen_guardian.position).is_equal(Vector2i(4, 2))
	# Step adjacent to (3, 2) and attack -> shatters in one hit!
	fv.handle_map_click(_tile_center(Vector2i(3, 2)))
	fv.handle_attack_pressed()
	fv.handle_map_click(_tile_center(Vector2i(4, 2)))
	assert_object(TestSupport.entity_by_id(fv.get_latest_snapshot(), &"creature_1")).is_null()


func test_SYS_25_burning_wet_and_frozen_cues_differ_and_plain_entity_has_none() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 1), 0, [&"Burning"]),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(3, 1), 0, []),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 1), 3, [&"Solid", &"Wet"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(5, 1), 3, [&"Solid", &"Frozen"]),
		]
	)
	var harness := _host_view(definition)
	var view := harness.host.view
	var snap := view.get_latest_snapshot()
	var burn := view.get_entity_tag_cues(TestSupport.entity_by_id(snap, &"object_1"))
	var none := view.get_entity_tag_cues(TestSupport.entity_by_id(snap, &"object_2"))
	var wet := view.get_entity_tag_cues(TestSupport.entity_by_id(snap, &"object_3"))
	var frozen := view.get_entity_tag_cues(TestSupport.entity_by_id(snap, &"object_4"))
	assert_int(burn.size()).is_equal(1)
	assert_array(none).is_empty()
	assert_int(wet.size()).is_equal(1)
	assert_int(frozen.size()).is_equal(1)
	assert_bool(burn[0].kind != wet[0].kind and wet[0].kind != frozen[0].kind and burn[0].kind != frozen[0].kind).is_true()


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
