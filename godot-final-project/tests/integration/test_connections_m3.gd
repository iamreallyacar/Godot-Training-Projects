extends GdUnitTestSuite


func test_CON_1_rules_engine_uses_catalog_layout_to_gate_m3_attack_and_throw_targets() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 2))],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	var attack_outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(attack_outcome.accepted).is_true()
	assert_object(TestSupport.entity_by_id(attack_outcome.snapshot, &"creature_1")).is_null()
	harness.world.attach_object(&"object_1", 1)
	var wall_outcome := harness.rules.request_throw(1, &"object_1", Vector2i(0, 2))
	assert_bool(wall_outcome.accepted).is_false()
	assert_int(harness.world.get_entity(&"object_1").carrier_slot).is_equal(1)


func test_CON_2_rules_engine_m3_actions_persist_in_world_state() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["##########", "#........#", "#........#", "#........#", "##########"]),
		Vector2i(2, 2),
		[
			TestSupport.make_spawn(&"moss_tuft", Vector2i(1, 2)),
			TestSupport.make_spawn(&"moss_tuft", Vector2i(2, 2)),
		],
		[TestSupport.make_spawn(&"armored_brute", Vector2i(3, 2), 8)]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	harness.rules.admit_player(1)
	var attack_outcome := harness.rules.request_attack(1, Vector2i(3, 2))
	assert_bool(attack_outcome.accepted).is_true()
	var brute := harness.world.get_entity(&"creature_1")
	assert_object(brute).is_not_null()
	if brute != null:
		assert_int(brute.health).is_equal(5)
	var pick_up_outcome := harness.rules.request_pick_up(1, &"object_1")
	assert_bool(pick_up_outcome.accepted).is_true()
	assert_int(harness.world.get_carried_objects(1).size()).is_equal(1)
	var throw_outcome := harness.rules.request_throw(1, &"object_1", Vector2i(2, 3))
	assert_bool(throw_outcome.accepted).is_true()
	var thrown := harness.world.get_entity(&"object_1")
	assert_object(thrown).is_not_null()
	if thrown != null:
		assert_that(thrown.position).is_equal(Vector2i(2, 3))
		assert_int(thrown.carrier_slot).is_equal(-1)


func test_CON_3_game_view_receives_m3_attack_and_inspection_results_from_network_session() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 3), 3, [&"Solid", &"Flammable"])],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_attack_pressed()
	view.handle_map_click(_tile_center(Vector2i(3, 2)))
	assert_object(TestSupport.entity_by_id(view.get_latest_snapshot(), &"creature_1")).is_null()
	view.handle_right_click(_tile_center(Vector2i(3, 3)))
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Wooden crate",
		"3/3",
		"Solid: blocks movement into its tile.",
		"Flammable: catches Burning from nearby fire.",
	])


func test_CON_4_network_session_delivers_m3_intents_to_rules_engine_and_queues_outcomes() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "########"]),
		Vector2i(2, 2),
		[],
		[TestSupport.make_spawn(&"slime", Vector2i(3, 2), 3)]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := TestSupport.make_engine_harness(catalog)
	var result := harness.network.host_session()
	assert_bool(result.ok).is_true()
	harness.network.poll_updates()
	var sent := harness.network.send_attack(Vector2i(3, 2))
	assert_bool(sent).is_true()
	var updates := harness.network.poll_updates()
	assert_int(updates.size()).is_equal(1)
	assert_object(TestSupport.entity_by_id(harness.world.get_snapshot(), &"creature_1")).is_null()


func test_CON_5_game_view_reads_kind_names_and_tag_lines_from_catalog_for_inspection() -> void:
	var catalog := DungeonCatalog.new()
	var harness := MultiPeerHarness.new(catalog)
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(6, 5)))
	assert_array(view.get_inspector_lines()).contains_exactly([
		"Wooden crate",
		"3/3",
		"Solid: blocks movement into its tile.",
		"Flammable: catches Burning from nearby fire.",
	])
	view.handle_right_click(_tile_center(Vector2i(3, 2)))
	assert_array(view.get_inspector_lines()).contains_exactly(["Moss tuft"])


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
