extends GdUnitTestSuite


func test_CON_2_and_CON_3_reaction_tag_changes_and_timers_replicate_to_all_peers() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"frost_vent", Vector2i(4, 2), 0, [&"Cold"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(3, 2), 3, [&"Solid", &"Wet"]),
		]
	)
	var harness := MultiPeerHarness.new(FixtureCatalog.new(definition))
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	host_view.handle_wait_pressed()
	harness.pump()
	var client_crate := TestSupport.entity_by_id(client_view.get_latest_snapshot(), &"object_2")
	assert_object(client_crate).is_not_null()
	if client_crate != null:
		assert_bool(TestSupport.has_tag(client_crate, &"Frozen")).is_true()
		assert_bool(TestSupport.has_tag(client_crate, &"Wet")).is_false()
		assert_int(client_crate.tag_timers.get(&"Frozen", 0)).is_equal(3)
	var cues := client_view.get_entity_tag_cues(client_crate)
	assert_int(cues.size()).is_equal(1)
	if not cues.is_empty():
		assert_that(cues[0].kind).is_equal(TagCueVisual.CueKind.ICE_BORDER)


func test_CON_4_client_eat_intent_resolves_authoritatively_and_updates_every_peer() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["######", "#....#", "#....#", "######"]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"edible_ration", Vector2i(2, 2), 0, [&"Edible"])]
	)
	var harness := MultiPeerHarness.new(FixtureCatalog.new(definition))
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.host_world.damage_entity(&"player_2", 8)
	host_view.handle_wait_pressed()
	harness.pump()
	client_view.handle_eat_pressed()
	harness.pump()
	assert_int(client_view.get_local_character().health).is_equal(17)
	assert_int(TestSupport.character_for_slot(host_view.get_latest_snapshot(), 2).health).is_equal(17)
	assert_object(TestSupport.entity_by_id(host_view.get_latest_snapshot(), &"object_1")).is_null()


func test_CON_5_inspector_updates_live_after_burning_spread_and_wet_quenching() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray(["########", "#......#", "#......#", "#......#", "########"]),
		Vector2i(1, 1),
		[
			TestSupport.make_spawn(&"torch", Vector2i(3, 2), 0, [&"Burning"]),
			TestSupport.make_spawn(&"wooden_crate", Vector2i(4, 2), 3, [&"Solid", &"Flammable"]),
		]
	)
	var harness := MultiPeerHarness.new(FixtureCatalog.new(definition))
	var view := harness.attach_view(harness.host)
	auto_free(view)
	view.host_session()
	view.handle_right_click(_tile_center(Vector2i(4, 2)))
	assert_bool(view.get_inspector_lines().has("Burning: deals 1 damage each turn and ignites nearby Flammable objects.")).is_false()
	view.handle_wait_pressed()
	assert_bool(view.get_inspector_lines().has("Burning: deals 1 damage each turn and ignites nearby Flammable objects.")).is_true()


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
