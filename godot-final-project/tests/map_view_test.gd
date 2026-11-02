extends GdUnitTestSuite
# Checks that the view keeps what it draws alive and has a tile for every ground
# Covers: Requirements/World#Terrain

const SPRITE: String = "res://assets/characters/character_test_placeholder.png"


func test_sprite_stays_loaded_after_first_use() -> void:
	var view: MapView = auto_free(MapView.new())
	var first: Texture2D = view.sprite_texture(SPRITE)
	var second: Texture2D = view.sprite_texture(SPRITE)
	assert_object(first).is_not_null()
	assert_object(second).is_same(first)


func test_each_ground_has_its_own_tile() -> void:
	var view: MapView = auto_free(MapView.new())
	var drawn: Dictionary[Texture2D, bool] = {}
	for ground: int in Terrain.Ground.values():
		drawn[view.tile_texture(ground)] = true
	assert_int(drawn.size()).is_equal(Terrain.Ground.size())


func test_a_ground_with_no_tile_fails() -> void:
	var view: MapView = auto_free(MapView.new())
	await assert_error(func() -> void: view.tile_texture(99)) \
		.is_runtime_error("Assertion failed: No tile is drawn for ground 99")
