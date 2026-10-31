extends GdUnitTestSuite
# Checks that the view keeps what it draws alive and that the ground shows walking
# Covers: Requirements/World#Wild Map Generation
# Covers: Requirements/World#Map Properties

const SPRITE: String = "res://assets/characters/character_test_placeholder.png"


func test_sprite_stays_loaded_after_first_use() -> void:
	var view: MapView = auto_free(MapView.new())
	var first: Texture2D = view.sprite_texture(SPRITE)
	var second: Texture2D = view.sprite_texture(SPRITE)
	assert_object(first).is_not_null()
	assert_object(second).is_same(first)


func test_a_tile_always_gets_the_same_texture() -> void:
	var view: MapView = auto_free(MapView.new())
	assert_object(view.tile_texture("Field", Vector2i(3, 9))).is_same(view.tile_texture("Field", Vector2i(3, 9)))


func test_the_ground_mixes_both_textures() -> void:
	var view: MapView = auto_free(MapView.new())
	var scattered: int = 0
	for y: int in GameWorld.WILD_MAP_SIZE:
		for x: int in GameWorld.WILD_MAP_SIZE:
			if view.tile_texture("Field", Vector2i(x, y)) == MapView.FOREST_TILE:
				scattered += 1
	var tiles: int = GameWorld.WILD_MAP_SIZE * GameWorld.WILD_MAP_SIZE
	assert_int(scattered).is_between(tiles / MapView.SCATTER_SPACING / 2, tiles / MapView.SCATTER_SPACING * 2)


# Tiles that scatter onto a whole line would look the same after a step along it
func test_scattered_tiles_do_not_line_up() -> void:
	var view: MapView = auto_free(MapView.new())
	var rows: Dictionary[int, bool] = {}
	var columns: Dictionary[int, bool] = {}
	for y: int in GameWorld.WILD_MAP_SIZE:
		for x: int in GameWorld.WILD_MAP_SIZE:
			if view.tile_texture("Field", Vector2i(x, y)) == MapView.FOREST_TILE:
				rows[y] = true
				columns[x] = true
	assert_int(rows.size()).is_greater(GameWorld.WILD_MAP_SIZE / 2)
	assert_int(columns.size()).is_greater(GameWorld.WILD_MAP_SIZE / 2)


func test_each_biome_has_its_own_ground() -> void:
	var view: MapView = auto_free(MapView.new())
	var tile: Vector2i = Vector2i(3, 9)
	assert_object(view.tile_texture("Forest", tile)).is_not_same(view.tile_texture("Field", tile))


func test_a_biome_with_no_ground_fails() -> void:
	var view: MapView = auto_free(MapView.new())
	await assert_error(func() -> void: view.tile_texture("Ocean", Vector2i.ZERO)) \
		.is_runtime_error("Assertion failed: No ground is drawn for biome Ocean")
