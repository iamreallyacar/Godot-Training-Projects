extends GdUnitTestSuite

const MAIN_SCENE: PackedScene = preload("res://main.tscn")


func test_SYS_1_host_session_spawns_single_player_at_floor_one_entrance_full_health() -> void:
	var harness := _start_host(DungeonCatalog.new())
	assert_that(harness.view.get_screen()).is_equal(GameView.Screen.SESSION)
	var character := harness.view.get_local_character()
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(2, 9))
	assert_int(character.health).is_equal(20)
	assert_int(character.max_health).is_equal(20)
	assert_that(harness.network.get_role()).is_equal(NetworkSession.SessionRole.HOST)
	var characters := TestSupport.entities_with_category(
		harness.view.get_latest_snapshot(),
		EntityState.Category.CHARACTER
	)
	assert_int(characters.size()).is_equal(1)


func test_SYS_2_reachable_click_moves_one_tile_and_ends_turn() -> void:
	var harness := _start_host(DungeonCatalog.new())
	harness.view.handle_map_click(_tile_center(Vector2i(5, 9)))
	var character := harness.view.get_local_character()
	assert_object(character).is_not_null()
	if character == null:
		return
	assert_that(character.position).is_equal(Vector2i(3, 9))
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(1)


func test_SYS_2_blocked_click_shows_no_reachable_path_without_turn() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	harness.view.handle_map_click(_tile_center(Vector2i(0, 0)))
	assert_str(harness.view.get_message()).is_equal("No reachable path.")
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(0)
	var after := harness.view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_SYS_2_outside_click_is_ignored_without_turn() -> void:
	var harness := _start_host(DungeonCatalog.new())
	assert_array(harness.network.poll_updates()).is_empty()
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	harness.view.handle_map_click(GameView.MAP_ORIGIN - Vector2(20, 20))
	assert_array(harness.network.poll_updates()).is_empty()
	assert_str(harness.view.get_message()).is_empty()
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(0)
	var after := harness.view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_SYS_4_wait_passes_one_turn_without_moving_and_allows_next_action() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	harness.view.handle_wait_pressed()
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(1)
	var after_wait := harness.view.get_local_character()
	assert_object(after_wait).is_not_null()
	if after_wait != null:
		assert_that(after_wait.position).is_equal(before_position)
	harness.view.handle_map_click(_tile_center(Vector2i(5, 9)))
	var after_move := harness.view.get_local_character()
	assert_object(after_move).is_not_null()
	if after_move != null:
		assert_that(after_move.position).is_equal(Vector2i(3, 9))
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(2)


func test_SYS_24_floor_one_matches_fixed_layout_and_starting_contents() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var render_state := harness.view.get_render_state()
	assert_object(render_state).is_not_null()
	if render_state == null:
		return
	assert_object(render_state.floor).is_not_null()
	assert_object(render_state.snapshot).is_not_null()
	if render_state.floor == null or render_state.snapshot == null:
		return
	assert_that(render_state.floor.size).is_equal(Vector2i(16, 12))
	assert_that(render_state.floor.entrance).is_equal(Vector2i(2, 9))
	assert_that(render_state.floor.tiles[10][14]).is_equal(">")
	assert_int(render_state.snapshot.floors.size()).is_equal(5)
	var floor_one := TestSupport.floor_of(render_state.snapshot, 1)
	assert_object(floor_one).is_not_null()
	if floor_one == null:
		return
	var floor_one_snapshot := WorldSnapshot.new()
	var single_floor: Array[FloorSnapshot] = [floor_one]
	floor_one_snapshot.floors = single_floor
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"campfire").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"torch").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"wooden_crate").size()).is_equal(2)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"water_puddle").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"water_flask").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"edible_ration").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"clay_pot").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"heavy_stone").size()).is_equal(1)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"moss_tuft").size()).is_equal(2)
	assert_int(TestSupport.entities_of_kind(floor_one_snapshot, &"slime").size()).is_equal(2)
	var campfire := TestSupport.entities_of_kind(floor_one_snapshot, &"campfire")
	if not campfire.is_empty():
		assert_array(campfire[0].tags).contains_exactly([&"Burning", &"Fixed"])
	var crates := TestSupport.entities_of_kind(floor_one_snapshot, &"wooden_crate")
	for crate: EntityState in crates:
		assert_int(crate.health).is_equal(3)
		assert_int(crate.max_health).is_equal(3)
		assert_array(crate.tags).contains_exactly([&"Solid", &"Flammable"])
	for entity: EntityState in floor_one.entities:
		assert_bool(render_state.floor.is_floor_tile(entity.position)).is_true()


func test_SYS_28_project_uses_godot_4_7_2_gl_compatibility_and_boots_main_scene() -> void:
	var version: Dictionary = Engine.get_version_info()
	assert_str(str(version["string"])).contains("4.7.2")
	var renderer: String = str(ProjectSettings.get_setting("rendering/renderer/rendering_method"))
	assert_str(renderer).is_equal("gl_compatibility")
	var root: Node = MAIN_SCENE.instantiate()
	auto_free(root)
	add_child(root)
	await get_tree().process_frame
	var game_view: GameView = null
	for node: Node in root.find_children("*", "", true, false):
		if node is GameView:
			game_view = node as GameView
			break
	assert_object(game_view).is_not_null()
	if game_view != null:
		assert_that(game_view.get_screen()).is_equal(GameView.Screen.TITLE)


func test_SYS_2_solid_crate_blocks_the_only_opening_to_a_room() -> void:
	var definition := TestSupport.make_floor(
		PackedStringArray([
			"##########",
			"#....#...#",
			"#........#",
			"#....#...#",
			"##########",
		]),
		Vector2i(2, 2),
		[TestSupport.make_spawn(&"wooden_crate", Vector2i(5, 2), 3, [&"Solid", &"Flammable"])]
	)
	var catalog: DungeonCatalog = FixtureCatalog.new(definition)
	var harness := _start_host(catalog)
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	harness.view.handle_map_click(_tile_center(Vector2i(8, 2)))
	assert_str(harness.view.get_message()).is_equal("No reachable path.")
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(0)
	var after := harness.view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)


func test_SYS_29_host_refusal_keeps_the_single_peer_snapshot_unchanged() -> void:
	var harness := _start_host(DungeonCatalog.new())
	var before := harness.view.get_local_character()
	assert_object(before).is_not_null()
	if before == null:
		return
	var before_position := before.position
	harness.view.handle_map_click(_tile_center(Vector2i(6, 5)))
	assert_str(harness.view.get_message()).is_equal("No reachable path.")
	assert_int(TestSupport.turn_count(harness.view.get_latest_snapshot(), 1)).is_equal(0)
	var after := harness.view.get_local_character()
	assert_object(after).is_not_null()
	if after != null:
		assert_that(after.position).is_equal(before_position)
	var render_character := TestSupport.character_for_slot(harness.view.get_latest_snapshot(), 1)
	assert_object(render_character).is_not_null()
	if render_character != null:
		assert_that(render_character.position).is_equal(before_position)


func _start_host(catalog: DungeonCatalog) -> SessionHarness:
	var harness := TestSupport.make_session_harness(catalog)
	auto_free(harness.view)
	harness.view.host_session()
	return harness


func _tile_center(tile: Vector2i) -> Vector2:
	return GameView.MAP_ORIGIN + Vector2(
		tile.x * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0,
		tile.y * GameView.TILE_SIZE + GameView.TILE_SIZE / 2.0
	)
