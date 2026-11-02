extends GdUnitTestSuite
# Checks that the ground and obstacles decide who can stand where, and that clients and saves hold the terrain
# Covers: Requirements/World#Terrain
# Covers: Requirements/Tools#Tools
# Covers: Requirements/Save and Load#Save Contents

const TILE: Vector2i = Vector2i(10, 10)

var _host: GameHost
var _world: GameWorld
var _client: GameClient
var _player: GameObject
var _map: GameMap


# Starts every test with the player on open ground, a step from TILE
func before_test() -> void:
	_host = GameHost.new(NewGame.start())
	_world = _host.world
	_client = GameClient.new()
	_host.join(_client)
	_player = _world.player_in_slot(1)
	_map = _world.start_map()
	_world.move(_player, _player.place.at_tile(TILE + Vector2i.LEFT))


func _step() -> MoveAction:
	return MoveAction.new(Vector2i.RIGHT)


func test_water_cannot_be_walked_on() -> void:
	_map.set_ground(TILE, Terrain.Ground.WATER)
	assert_bool(_step().can_apply(_world, _player)).is_false()


func test_grass_and_forest_floor_can_be_walked_on() -> void:
	_map.set_ground(TILE, Terrain.Ground.FOREST_FLOOR)
	assert_bool(_step().can_apply(_world, _player)).is_true()
	_map.set_ground(TILE, Terrain.Ground.GRASS)
	assert_bool(_step().can_apply(_world, _player)).is_true()


func test_an_obstacle_keeps_everyone_off_its_tile() -> void:
	_world.place(_world.builder.build("tree"), _map.id, TILE)
	assert_bool(_step().can_apply(_world, _player)).is_false()


func test_an_obstacle_that_is_not_fixed_blocks_nothing() -> void:
	var tree: GameObject = _world.builder.build("tree")
	_world.add(tree)
	_world.move(tree, Place.on_map(_map.id, TILE, Location.Kind.ITEM))
	assert_bool(_step().can_apply(_world, _player)).is_true()


func test_a_walk_goes_around_water() -> void:
	for y: int in range(TILE.y - 1, TILE.y + 2):
		_map.set_ground(Vector2i(TILE.x, y), Terrain.Ground.WATER)
	var path: Array[Vector2i] = Pathfinding.path_towards(_world, _player, TILE + Vector2i.RIGHT)
	assert_int(path.size()).is_greater(2)
	assert_vector(path[-1]).is_equal(TILE + Vector2i.RIGHT)
	for tile: Vector2i in path:
		assert_bool(Terrain.is_walkable(_map.ground_at(tile))).is_true()


func test_a_walk_to_water_stops_beside_it() -> void:
	_map.set_ground(TILE, Terrain.Ground.WATER)
	assert_array(Pathfinding.path_towards(_world, _player, TILE)).is_empty()


func test_a_tile_outside_the_map_has_no_ground() -> void:
	await assert_error(func() -> void: _map.ground_at(Vector2i(-1, 0))) \
		.is_runtime_error("Assertion failed: Tile (-1, 0) is outside a 50 x 50 map")


func test_no_tile_gets_a_ground_that_does_not_exist() -> void:
	await assert_error(func() -> void: _map.set_ground(TILE, 99)) \
		.is_runtime_error("Assertion failed: There is no ground 99")


func test_a_client_knows_the_ground_of_its_map() -> void:
	_map.set_ground(TILE, Terrain.Ground.WATER)
	_client.receive_map(_world.snapshot_for(_player))
	assert_int(_client.ground_at(TILE)).is_equal(Terrain.Ground.WATER)
	assert_int(_client.ground_at(TILE + Vector2i.RIGHT)).is_equal(_map.ground_at(TILE + Vector2i.RIGHT))


func test_a_client_changing_maps_gets_that_maps_ground() -> void:
	_world.map_with_id(2).set_ground(TILE, Terrain.Ground.WATER)
	_world.move(_player, Place.on_map(2, TILE + Vector2i.LEFT, _player.location))
	_client.receive_result({"type": "changed_map", "id": _player.id, "snapshot": _world.snapshot_for(_player)})
	assert_int(_client.ground_at(TILE)).is_equal(Terrain.Ground.WATER)


func test_terrain_comes_back_from_a_save() -> void:
	_map.set_ground(TILE, Terrain.Ground.WATER)
	var loaded: GameWorld = _saved_and_loaded()
	assert_array(loaded.start_map().terrain).is_equal(_map.terrain)
	assert_int(loaded.start_map().ground_at(TILE)).is_equal(Terrain.Ground.WATER)


func test_trees_come_back_from_a_save_still_in_the_way() -> void:
	_world.place(_world.builder.build("tree"), _map.id, TILE)
	var loaded: GameWorld = _saved_and_loaded()
	var player: GameObject = loaded.player_in_slot(1)
	assert_bool(_step().can_apply(loaded, player)).is_false()


func test_a_generated_world_comes_back_from_a_save_the_same() -> void:
	var generated: GameWorld = NewGame.generated(ContentFile.load_folder(ContentFile.FOLDER))
	_world = generated
	var loaded: GameWorld = _saved_and_loaded()
	assert_int(loaded.world_seed).is_equal(generated.world_seed)
	for map_id: int in generated.map_ids():
		var saved_map: GameMap = generated.map_with_id(map_id)
		var loaded_map: GameMap = loaded.map_with_id(map_id)
		assert_array(loaded_map.terrain).is_equal(saved_map.terrain)
		assert_int(loaded_map.objects.size()).is_equal(saved_map.objects.size())
		assert_vector(loaded_map.objects[-1].tile).is_equal(saved_map.objects[-1].tile)


func test_a_click_on_a_tree_walks_up_to_it() -> void:
	var tree: GameObject = _world.builder.build("tree")
	_world.place(tree, _map.id, TILE + Vector2i(3, 0))
	var turns: TurnCycle = TurnCycle.new(_world)
	var click: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": tree.tile, "focus": tree.id}
	turns.set_action(_player, ActionCatalog.make(click))
	for _turn: int in 5:
		turns.advance(0.2)
	assert_vector(_player.tile).is_equal(tree.tile + Vector2i.LEFT)


func _saved_and_loaded() -> GameWorld:
	var data: Dictionary = WorldSave.to_data(_world, "2026-11-02 12:00:00")
	var content: Dictionary = ContentFile.load_folder(ContentFile.FOLDER)
	return WorldSave.from_data(JSON.parse_string(JSON.stringify(data)), content)
