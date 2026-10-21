extends GdUnitTestSuite

# Saving a map then loading it gives back the same map

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

var _worlds: Array[World] = []


# Frees every map a test made
func after_test() -> void:
	for world in _worlds:
		world.free()
	_worlds.clear()


# Makes an empty generated plains map in the scene tree
func _make_world() -> World:
	var world: World = WORLD_SCENE.instantiate()
	world.setup("test_plains", Maps.GENERATED_MAP_SCENE, "plains", Vector2i(3, 4))
	add_child(world)
	_worlds.append(world)
	return world


# Every entity comes back with the same id, place, HP and pile size
func test_save_then_load_keeps_entities() -> void:
	var original: World = _make_world()
	var hostile := original.spawn_entity({"kind": Character.KIND, "team": Character.Team.HOSTILE, "grid_x": 4, "grid_y": 6}) as Character
	hostile.set_hp(42)
	original.drop_items_at("wood", 7, Vector2i(2, 2))

	# Load the save into a second map, the way a stored map is loaded again
	var loaded: World = _make_world()
	loaded.load_data(original.save())
	var loaded_entity: Entity = loaded.entities.get(hostile.entity_id)
	var loaded_hostile := loaded_entity as Character
	assert_object(loaded_hostile).is_not_null()
	assert_vector(loaded_hostile.grid_pos).is_equal(Vector2i(4, 6))
	assert_int(loaded_hostile.hp).is_equal(42)
	assert_int(loaded.get_ground_items_at(Vector2i(2, 2))[0].count).is_equal(7)


# A loaded map never hands out an id the saved map already used
func test_ids_are_not_reused() -> void:
	var original: World = _make_world()
	original.drop_items_at("wood", 1, Vector2i(1, 1))
	original.drop_items_at("wood", 1, Vector2i(2, 2))

	# The next entity on the loaded map gets a new id
	var loaded: World = _make_world()
	loaded.load_data(original.save())
	var new_entity: Entity = loaded.spawn_entity({"kind": GroundItem.KIND, "item": "wood", "count": 1, "grid_x": 3, "grid_y": 3})
	assert_int(new_entity.entity_id).is_greater_equal(original.next_entity_id)


# Saves for the save file leave players out, since Slots saves them
func test_players_are_left_out_of_saves() -> void:
	var world: World = _make_world()
	world.spawn_entity({"kind": Character.KIND, "team": Character.Team.PLAYER, "slot": 1, "grid_x": 1, "grid_y": 1})
	world.spawn_entity({"kind": Character.KIND, "team": Character.Team.HOSTILE, "grid_x": 2, "grid_y": 2})
	var entity_data: Dictionary = world.save(false)["entities"]
	assert_int(entity_data.size()).is_equal(1)


# The map's own info comes back too
func test_map_info_is_saved() -> void:
	var data: Dictionary = _make_world().save()
	assert_str(SaveReader.read_string(data, "type", "", "Test")).is_equal("plains")
	assert_int(SaveReader.read_int(data, "world_tile_x", 0, "Test")).is_equal(3)
	assert_int(SaveReader.read_int(data, "world_tile_y", 0, "Test")).is_equal(4)
