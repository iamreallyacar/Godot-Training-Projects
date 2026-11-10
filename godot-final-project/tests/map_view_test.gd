extends GdUnitTestSuite
# Checks that the view keeps what it draws alive, has a tile for every ground and varies how grass looks
# Covers: Requirements/World#Terrain

const SPRITE: String = "res://assets/characters/character_test_placeholder.png"


func test_sprite_stays_loaded_after_first_use() -> void:
	var view: MapView = auto_free(MapView.new())
	var first: Texture2D = view.sprite_texture(SPRITE)
	var second: Texture2D = view.sprite_texture(SPRITE)
	assert_object(first).is_not_null()
	assert_object(second).is_same(first)


func test_each_ground_has_its_own_tiles() -> void:
	var view: MapView = auto_free(MapView.new())
	var ground_of_texture: Dictionary[Texture2D, int] = {}
	for ground: int in Terrain.Ground.values():
		for texture: Texture2D in _textures_drawn_for(view, ground):
			assert_bool(ground_of_texture.has(texture)).is_false()
			ground_of_texture[texture] = ground
	assert_int(ground_of_texture.size()).is_greater_equal(Terrain.Ground.size())


func test_grass_is_drawn_in_three_variants() -> void:
	var view: MapView = auto_free(MapView.new())
	assert_int(_textures_drawn_for(view, Terrain.Ground.GRASS).size()).is_equal(3)


func test_a_tile_always_gets_the_same_variant() -> void:
	var first_view: MapView = auto_free(MapView.new())
	var second_view: MapView = auto_free(MapView.new())
	for x: int in 20:
		var tile: Vector2i = Vector2i(x, 7)
		assert_object(second_view.tile_texture(Terrain.Ground.GRASS, tile)) \
			.is_same(first_view.tile_texture(Terrain.Ground.GRASS, tile))


func test_a_ground_with_no_tile_fails() -> void:
	var view: MapView = auto_free(MapView.new())
	await assert_error(func() -> void: view.tile_texture(99, Vector2i.ZERO)) \
		.is_runtime_error("Assertion failed: No tile is drawn for ground 99")


# Every texture a ground is drawn with across a 20 by 20 patch of tiles
func _textures_drawn_for(view: MapView, ground: int) -> Array[Texture2D]:
	var textures: Array[Texture2D] = []
	for y: int in 20:
		for x: int in 20:
			var texture: Texture2D = view.tile_texture(ground, Vector2i(x, y))
			if not textures.has(texture):
				textures.append(texture)
	return textures
