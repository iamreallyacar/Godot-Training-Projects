extends GdUnitTestSuite


func test_SYS_24_all_five_floors_match_fixed_sizes_contents_and_repeatability() -> void:
	var catalog_a := DungeonCatalog.new()
	var catalog_b := DungeonCatalog.new()
	var harness_a := _start_host(catalog_a)
	var harness_b := _start_host(catalog_b)
	var snap_a := harness_a.view.get_latest_snapshot()
	var snap_b := harness_b.view.get_latest_snapshot()
	assert_object(snap_a).is_not_null()
	assert_object(snap_b).is_not_null()
	if snap_a == null or snap_b == null:
		return
	assert_int(snap_a.floors.size()).is_equal(5)
	assert_that(catalog_a.get_floor(1).size).is_equal(Vector2i(16, 12))
	assert_that(catalog_a.get_floor(2).size).is_equal(Vector2i(18, 12))
	assert_that(catalog_a.get_floor(3).size).is_equal(Vector2i(18, 14))
	assert_that(catalog_a.get_floor(4).size).is_equal(Vector2i(20, 14))
	assert_that(catalog_a.get_floor(5).size).is_equal(Vector2i(20, 14))
	assert_that(catalog_a.get_floor(1).tiles).is_equal(catalog_b.get_floor(1).tiles)
	assert_that(catalog_a.get_floor(5).tiles).is_equal(catalog_b.get_floor(5).tiles)
	assert_int(_count_kind(TestSupport.floor_of(snap_a, 2), &"metal_grate")).is_equal(4)
	assert_int(_count_kind(TestSupport.floor_of(snap_a, 3), &"explosive_keg")).is_equal(2)
	assert_int(_count_kind(TestSupport.floor_of(snap_a, 4), &"hungry_beast")).is_equal(2)
	assert_int(_count_kind(TestSupport.floor_of(snap_a, 5), &"guardian")).is_equal(1)


func test_SYS_8_stairs_transition_in_same_move_and_status_area_shows_floor_three_of_five() -> void:
	var catalog := DungeonCatalog.new()
	var harness := _start_host(catalog)
	var view := harness.view
	# Step from Floor 1 onto stairs-down -> Floor 2 stairs-up in one move.
	harness.world.move_entity(&"player_1", Vector2i(13, 10))
	view.handle_map_click(_tile_center(Vector2i(14, 10)))
	assert_int(view.get_local_character().floor_number).is_equal(2)
	assert_that(view.get_local_character().position).is_equal(Vector2i(1, 1))
	assert_str(view.get_floor_status_text()).is_equal("Floor 2/5")
	# Step from Floor 2 onto stairs-down -> Floor 3 stairs-up in one move.
	harness.world.move_entity(&"player_1", Vector2i(15, 10))
	view.handle_map_click(_tile_center(Vector2i(16, 10)))
	assert_int(view.get_local_character().floor_number).is_equal(3)
	assert_that(view.get_local_character().position).is_equal(Vector2i(1, 1))
	assert_str(view.get_floor_status_text()).is_equal("Floor 3/5")
	# Verify a visible Label in the status area shows "Floor 3/5".
	var found_floor_label := false
	for node: Node in view.find_children("*", "Label", true, false):
		var label := node as Label
		if label.text == "Floor 3/5":
			found_floor_label = true
			break
	assert_bool(found_floor_label).is_true()


func test_SYS_9_floor_five_goal_shows_victory_to_every_peer_while_session_stays_open() -> void:
	var catalog := DungeonCatalog.new()
	var harness := MultiPeerHarness.new(catalog)
	var host_view := harness.attach_view(harness.host)
	auto_free(host_view)
	host_view.host_session()
	var client := harness.make_client()
	var client_view := harness.attach_view(client)
	auto_free(client_view)
	client_view.join_session("")
	harness.pump()
	harness.host_world.move_character_to_floor(1, 5, Vector2i(17, 12))
	harness.host_world.set_turn_slot(1, 2)
	harness.host_world.set_turn_slot(5, 1)
	host_view.handle_wait_pressed()
	harness.pump()
	host_view.handle_map_click(_tile_center(Vector2i(18, 12)))
	harness.pump()
	var expected := "Victory! The goal was reached, and the dungeon stays open."
	assert_str(host_view.get_victory_message()).is_equal(expected)
	assert_str(client_view.get_victory_message()).is_equal(expected)
	# Verify both peers show a visible victory label in the UI.
	for peer_view: GameView in [host_view, client_view]:
		var found := false
		for node: Node in peer_view.find_children("*", "Label", true, false):
			var label := node as Label
			if label.text == expected and label.visible:
				found = true
				break
		assert_bool(found).is_true()
	# Subsequent action completes normally.
	host_view.handle_map_click(_tile_center(Vector2i(17, 12)))
	harness.pump()
	assert_that(host_view.get_local_character().position).is_equal(Vector2i(17, 12))


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)


func _start_host(catalog: DungeonCatalog) -> SessionHarness:
	var harness := TestSupport.make_session_harness(catalog)
	auto_free(harness.view)
	harness.view.host_session()
	return harness


func _count_kind(floor: FloorSnapshot, kind: StringName) -> int:
	if floor == null:
		return 0
	var count := 0
	for entity: EntityState in floor.entities:
		if entity.kind == kind:
			count += 1
	return count
