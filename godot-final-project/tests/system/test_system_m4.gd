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
