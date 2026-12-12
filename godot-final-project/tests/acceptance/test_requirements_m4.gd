extends GdUnitTestSuite


func test_REQ_22_1_to_22_7_five_floor_dungeon_is_curated_connected_and_identical_across_sessions() -> void:
	var first_harness := _start_host(DungeonCatalog.new())
	var second_harness := _start_host(DungeonCatalog.new())
	var first_snapshot := first_harness.view.get_latest_snapshot()
	var second_snapshot := second_harness.view.get_latest_snapshot()
	assert_object(first_snapshot).is_not_null()
	assert_object(second_snapshot).is_not_null()
	if first_snapshot == null or second_snapshot == null:
		return
	assert_int(first_snapshot.floors.size()).is_equal(5)
	assert_int(second_snapshot.floors.size()).is_equal(5)
	var catalog := DungeonCatalog.new()
	assert_int(catalog.get_floor_count()).is_equal(5)
	assert_bool(catalog.get_floor(5).is_goal(catalog.get_floor(5).goal)).is_true()

	# REQ-22.3: Floor 2 has Fixed metal door, acid source, water puddle, spark source, Conductive metal object
	var floor_two := TestSupport.floor_of(first_snapshot, 2)
	assert_object(floor_two).is_not_null()
	if floor_two != null:
		var door := _first_kind_on_floor(floor_two, &"metal_door")
		assert_object(door).is_not_null()
		if door != null:
			assert_bool(TestSupport.has_tag(door, &"Fixed")).is_true()
		assert_bool(_has_kind_on_floor(floor_two, &"acid_pool") or _has_kind_on_floor(floor_two, &"acid_vial")).is_true()
		assert_bool(_has_kind_on_floor(floor_two, &"water_puddle")).is_true()
		assert_bool(_has_kind_on_floor(floor_two, &"spark_crystal")).is_true()
		var grate := _first_kind_on_floor(floor_two, &"metal_grate")
		assert_object(grate).is_not_null()
		if grate != null:
			assert_bool(TestSupport.has_tag(grate, &"Conductive")).is_true()

	# REQ-22.4: Floor 3 has cold source, water puddle, Explosive object, and creature with >3 HP
	var floor_three := TestSupport.floor_of(first_snapshot, 3)
	assert_object(floor_three).is_not_null()
	if floor_three != null:
		assert_bool(_has_kind_on_floor(floor_three, &"frost_vent") or _has_kind_on_floor(floor_three, &"frost_flask")).is_true()
		assert_bool(_has_kind_on_floor(floor_three, &"water_puddle")).is_true()
		assert_bool(_has_tag_on_floor(floor_three, &"Explosive")).is_true()
		assert_bool(_has_creature_above_health(floor_three, 3)).is_true()

	# REQ-22.5: Floor 4 has Sticky, Sweet, hungry creature, >3 HP creature, and petrifying source
	var floor_four := TestSupport.floor_of(first_snapshot, 4)
	assert_object(floor_four).is_not_null()
	if floor_four != null:
		assert_bool(_has_tag_on_floor(floor_four, &"Sticky")).is_true()
		assert_bool(_has_tag_on_floor(floor_four, &"Sweet")).is_true()
		assert_bool(_has_kind_on_floor(floor_four, &"hungry_beast")).is_true()
		assert_bool(_has_creature_above_health(floor_four, 3)).is_true()
		assert_bool(_has_kind_on_floor(floor_four, &"petrify_flask")).is_true()

	# REQ-22.6: Floor 5 has fire, water, cold, acid, spark, Sticky, Sweet, petrifying source, guardian, goal
	var floor_five := TestSupport.floor_of(first_snapshot, 5)
	assert_object(floor_five).is_not_null()
	if floor_five != null:
		assert_bool(_has_tag_on_floor(floor_five, &"Burning")).is_true()
		assert_bool(_has_tag_on_floor(floor_five, &"Wet")).is_true()
		assert_bool(_has_tag_on_floor(floor_five, &"Cold")).is_true()
		assert_bool(_has_tag_on_floor(floor_five, &"Acidic")).is_true()
		assert_bool(_has_kind_on_floor(floor_five, &"spark_crystal")).is_true()
		assert_bool(_has_tag_on_floor(floor_five, &"Sticky")).is_true()
		assert_bool(_has_tag_on_floor(floor_five, &"Sweet")).is_true()
		assert_bool(_has_kind_on_floor(floor_five, &"petrify_flask")).is_true()
		assert_bool(_has_kind_on_floor(floor_five, &"guardian")).is_true()

	# REQ-22.7: Separate sessions produce identical Floor 1 and Floor 5 layouts and objects
	assert_str(_floor_signature(TestSupport.floor_of(first_snapshot, 1))).is_equal(
		_floor_signature(TestSupport.floor_of(second_snapshot, 1))
	)
	assert_str(_floor_signature(TestSupport.floor_of(first_snapshot, 5))).is_equal(
		_floor_signature(TestSupport.floor_of(second_snapshot, 5))
	)


func test_REQ_1_4_and_REQ_5_1_to_5_4_stairs_move_between_floors_without_bounce_and_show_floor_status() -> void:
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
	# Place host adjacent to Floor 1 stairs-down (14, 10) while client stays on Floor 1.
	harness.host_world.move_entity(&"player_1", Vector2i(13, 10))
	host_view.handle_map_click(_tile_center(Vector2i(14, 10)))
	harness.pump()
	var host_char := host_view.get_local_character()
	assert_object(host_char).is_not_null()
	if host_char == null:
		return
	assert_int(host_char.floor_number).is_equal(2)
	assert_that(host_char.position).is_equal(Vector2i(1, 1))
	assert_str(host_view.get_floor_status_text()).is_equal("Floor 2/5")
	assert_str(client_view.get_floor_status_text()).is_equal("Floor 1/5")
	# Both players can now take turns independently (REQ-1.4), and waiting on Floor 2 does not bounce back (REQ-5.3).
	host_view.handle_wait_pressed()
	harness.pump()
	assert_int(host_view.get_local_character().floor_number).is_equal(2)
	client_view.handle_wait_pressed()
	harness.pump()
	assert_int(TestSupport.turn_count(client_view.get_latest_snapshot(), 1)).is_equal(1)
	# Stepping off Floor 2 stairs-up and back onto them sends the host back to Floor 1 stairs-down (REQ-5.2, REQ-5.3).
	host_view.handle_map_click(_tile_center(Vector2i(2, 1)))
	harness.pump()
	assert_int(host_view.get_local_character().floor_number).is_equal(2)
	host_view.handle_map_click(_tile_center(Vector2i(1, 1)))
	harness.pump()
	var returned := host_view.get_local_character()
	assert_object(returned).is_not_null()
	if returned != null:
		assert_int(returned.floor_number).is_equal(1)
		assert_that(returned.position).is_equal(Vector2i(14, 10))
	assert_str(host_view.get_floor_status_text()).is_equal("Floor 1/5")


func test_REQ_6_1_to_6_3_reaching_floor_five_goal_shows_victory_to_all_peers_and_play_continues() -> void:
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
	# Move host to Floor 5 next to the goal (18, 12); client stays on Floor 1 with a carried torch.
	harness.host_world.attach_object(&"object_2", 2)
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
	assert_str(host_view.get_message()).is_equal(expected)
	assert_str(client_view.get_message()).is_equal(expected)
	# REQ-6.2: Players can keep moving and inspecting while the session keeps running.
	client_view.handle_map_click(_tile_center(Vector2i(3, 9)))
	harness.pump()
	assert_that(client_view.get_local_character().position).is_equal(Vector2i(3, 9))
	client_view.handle_right_click(_tile_center(Vector2i(6, 5)))
	assert_bool(client_view.get_inspector_lines().has("Wooden crate")).is_true()
	# REQ-6.3: Another player stepping onto the goal later leaves the host unchanged.
	harness.host_world.move_entity(&"f5_creature_1", Vector2i(2, 2))
	var host_pos_before := host_view.get_local_character().position
	var host_hp_before := host_view.get_local_character().health
	harness.host_world.move_character_to_floor(2, 5, Vector2i(17, 12))
	harness.host_world.set_turn_slot(1, 0)
	harness.host_world.set_turn_slot(5, 2)
	client_view.handle_wait_pressed()
	harness.pump()
	host_view.handle_wait_pressed()
	harness.pump()
	client_view.handle_map_click(_tile_center(Vector2i(18, 12)))
	harness.pump()
	assert_that(host_view.get_local_character().position).is_equal(host_pos_before)
	assert_int(host_view.get_local_character().health).is_equal(host_hp_before)
	assert_int(client_view.get_carried_objects().size()).is_equal(1)


func test_REQ_7_1_to_7_3_death_respawns_at_floor_one_entrance_while_other_players_continue() -> void:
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
	# Host on Floor 1 at 1/20 HP next to slime (8, 2); client on Floor 2 at 10/20 HP carrying a wooden crate.
	harness.host_world.attach_object(&"object_3", 2)
	harness.host_world.move_character_to_floor(2, 2, Vector2i(2, 2))
	harness.host_world.damage_entity(&"player_2", 10)
	harness.host_world.set_turn_slot(2, 2)
	harness.host_world.move_entity(&"player_1", Vector2i(7, 2))
	harness.host_world.damage_entity(&"player_1", 19)
	harness.host_world.set_turn_slot(1, 1)
	host_view.handle_wait_pressed()
	harness.pump()
	# REQ-7.1 & REQ-7.3: Host respawns at Floor 1 entrance at 20/20 with no game-over state and can act.
	var respawned := host_view.get_local_character()
	assert_object(respawned).is_not_null()
	if respawned != null:
		assert_int(respawned.floor_number).is_equal(1)
		assert_that(respawned.position).is_equal(Vector2i(2, 9))
		assert_int(respawned.health).is_equal(20)
	assert_that(host_view.get_screen()).is_equal(GameView.Screen.SESSION)
	assert_str(host_view.get_floor_status_text()).is_equal("Floor 1/5")
	# REQ-7.2: Other player keeps Floor 2, 10/20 health, carried crate, and turns.
	var other := client_view.get_local_character()
	assert_object(other).is_not_null()
	if other != null:
		assert_int(other.floor_number).is_equal(2)
		assert_that(other.position).is_equal(Vector2i(2, 2))
		assert_int(other.health).is_equal(10)
	assert_array(client_view.get_carried_labels()).contains_exactly(["Wooden crate"])
	# Both players take their next turns cleanly.
	host_view.handle_map_click(_tile_center(Vector2i(3, 9)))
	client_view.handle_wait_pressed()
	harness.pump()
	assert_that(host_view.get_local_character().position).is_equal(Vector2i(3, 9))
	assert_int(TestSupport.turn_count(client_view.get_latest_snapshot(), 2)).is_equal(1)


func test_REQ_8_1_to_8_3_host_reset_restores_dungeon_allows_repeat_victory_and_refuses_joiners() -> void:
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
	# Mutate dungeon, carry objects, kill creature, damage players, and reach victory on Floor 5.
	harness.host_world.remove_entity(&"creature_1")
	harness.host_world.add_tag(&"object_10", &"Burning")
	harness.host_world.attach_object(&"object_2", 1)
	harness.host_world.damage_entity(&"player_1", 6)
	harness.host_world.damage_entity(&"player_2", 9)
	harness.host_world.move_character_to_floor(1, 5, Vector2i(17, 12))
	harness.host_world.move_character_to_floor(2, 2, Vector2i(4, 4))
	harness.host_world.set_turn_slot(1, 0)
	harness.host_world.set_turn_slot(2, 2)
	harness.host_world.set_turn_slot(5, 1)
	host_view.handle_wait_pressed()
	harness.pump()
	host_view.handle_map_click(_tile_center(Vector2i(18, 12)))
	harness.pump()
	assert_str(host_view.get_victory_message()).is_not_empty()
	# REQ-8.3: Joining player has no reset control and a reset request leaves everything unchanged.
	assert_object(TestSupport.find_button_containing(client_view, "Reset")).is_null()
	client.network.send_reset()
	harness.pump()
	assert_str(client_view.get_message()).is_equal("Only the host can reset the dungeon.")
	assert_str(host_view.get_victory_message()).is_not_empty()
	assert_object(TestSupport.entity_by_id(host_view.get_latest_snapshot(), &"creature_1")).is_null()
	# REQ-8.1: Host confirms reset via mouse buttons -> all 5 floors, creatures, objects, tags, and players restore.
	var reset_button := TestSupport.find_button_containing(host_view, "Reset Dungeon")
	assert_object(reset_button).is_not_null()
	if reset_button != null:
		reset_button.pressed.emit()
	var confirm_button := TestSupport.find_button_containing(host_view, "Confirm Reset")
	assert_object(confirm_button).is_not_null()
	if confirm_button != null:
		confirm_button.pressed.emit()
	harness.pump()
	assert_str(host_view.get_victory_message()).is_empty()
	assert_str(client_view.get_victory_message()).is_empty()
	assert_object(TestSupport.entity_by_id(host_view.get_latest_snapshot(), &"creature_1")).is_not_null()
	var moss := TestSupport.entity_by_id(host_view.get_latest_snapshot(), &"object_10")
	assert_object(moss).is_not_null()
	if moss != null:
		assert_array(moss.tags).is_empty()
	for peer_view: GameView in [host_view, client_view]:
		var character := peer_view.get_local_character()
		assert_object(character).is_not_null()
		if character != null:
			assert_int(character.floor_number).is_equal(1)
			assert_that(character.position).is_equal(Vector2i(2, 9))
			assert_int(character.health).is_equal(20)
		assert_array(peer_view.get_carried_objects()).is_empty()
	# REQ-8.2: Goal can be reached again after reset to show victory once more.
	harness.host_world.move_character_to_floor(1, 5, Vector2i(17, 12))
	harness.host_world.set_turn_slot(1, 2)
	harness.host_world.set_turn_slot(5, 1)
	host_view.handle_wait_pressed()
	harness.pump()
	host_view.handle_map_click(_tile_center(Vector2i(18, 12)))
	harness.pump()
	assert_str(host_view.get_victory_message()).is_equal(
		"Victory! The goal was reached, and the dungeon stays open."
	)
	assert_str(client_view.get_victory_message()).is_equal(
		"Victory! The goal was reached, and the dungeon stays open."
	)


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


func _first_kind_on_floor(floor: FloorSnapshot, kind: StringName) -> EntityState:
	for entity: EntityState in floor.entities:
		if entity.kind == kind:
			return entity
	return null


func _has_kind_on_floor(floor: FloorSnapshot, kind: StringName) -> bool:
	return _first_kind_on_floor(floor, kind) != null


func _has_tag_on_floor(floor: FloorSnapshot, tag: StringName) -> bool:
	for entity: EntityState in floor.entities:
		if TestSupport.has_tag(entity, tag):
			return true
	return false


func _has_creature_above_health(floor: FloorSnapshot, threshold: int) -> bool:
	for entity: EntityState in floor.entities:
		if entity.category == EntityState.Category.CREATURE and entity.max_health > threshold:
			return true
	return false


func _floor_signature(floor: FloorSnapshot) -> String:
	if floor == null:
		return ""
	var parts := PackedStringArray()
	for entity: EntityState in floor.entities:
		parts.append(
			"%s:%s@%d,%d:%d:%s" % [
				entity.id,
				entity.kind,
				entity.position.x,
				entity.position.y,
				entity.max_health,
				str(entity.tags),
			]
		)
	return "|".join(parts)
