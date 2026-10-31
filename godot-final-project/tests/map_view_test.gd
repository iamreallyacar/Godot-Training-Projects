extends GdUnitTestSuite
# Checks that the view keeps what it draws alive


func test_sprite_stays_loaded_after_first_use() -> void:
	var view: MapView = auto_free(MapView.new())
	var first: Texture2D = view.sprite_texture(GameWorld.PLAYER_SPRITE)
	var second: Texture2D = view.sprite_texture(GameWorld.PLAYER_SPRITE)
	assert_object(first).is_not_null()
	assert_object(second).is_same(first)
