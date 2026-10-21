extends GdUnitTestSuite

# Placing characters on free tiles (BUG-3)

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

var _world: World


# A generated 50 x 50 plains map with nothing on it, in the scene tree so its entities are ready
func before_test() -> void:
	_world = WORLD_SCENE.instantiate()
	_world.setup("test_plains", Maps.GENERATED_MAP_SCENE, "plains", Vector2i.ZERO)
	add_child(_world)


# Frees the map after each test
func after_test() -> void:
	_world.free()


# Adds a character of a team on a tile
func _add_character(team: Character.Team, tile: Vector2i) -> Character:
	return _world.spawn_entity({"kind": "character", "team": team, "grid_x": tile.x, "grid_y": tile.y}) as Character


# An empty tile is free
func test_empty_tile_is_used() -> void:
	assert_vector(_world.find_free_tile_near(Vector2i(10, 10), Character.Team.PLAYER)).is_equal(Vector2i(10, 10))


# A player never lands on a hostile's tile, but right beside it
func test_hostile_tile_is_avoided() -> void:
	_add_character(Character.Team.HOSTILE, Vector2i(10, 10))

	# The player is moved to a tile next to it
	var tile: Vector2i = _world.find_free_tile_near(Vector2i(10, 10), Character.Team.PLAYER)
	assert_vector(tile).is_not_equal(Vector2i(10, 10))
	assert_int(absi(tile.x - 10) + absi(tile.y - 10)).is_equal(1)


# Players may share a tile with other players
func test_player_tile_can_be_shared() -> void:
	_add_character(Character.Team.PLAYER, Vector2i(10, 10))
	assert_vector(_world.find_free_tile_near(Vector2i(10, 10), Character.Team.PLAYER)).is_equal(Vector2i(10, 10))


# A tile off the map is moved onto the map first
func test_off_map_tile_is_clamped() -> void:
	assert_vector(_world.find_free_tile_near(Vector2i(-5, 3), Character.Team.PLAYER)).is_equal(Vector2i(0, 3))


# A corner surrounded by hostiles still finds the nearest free tile
func test_blocked_corner_searches_further() -> void:
	for tile: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1)]:
		_add_character(Character.Team.HOSTILE, tile)

	# The nearest free tiles are two steps from the corner
	var found: Vector2i = _world.find_free_tile_near(Vector2i(0, 0), Character.Team.PLAYER)
	assert_int(found.x + found.y).is_equal(2)


# Team rules: enemies and two hostiles can't share; everyone else can
func test_team_sharing_rules() -> void:
	assert_bool(Character.can_teams_share_tile(Character.Team.PLAYER, Character.Team.HOSTILE)).is_false()
	assert_bool(Character.can_teams_share_tile(Character.Team.HOSTILE, Character.Team.HOSTILE)).is_false()
	assert_bool(Character.can_teams_share_tile(Character.Team.PLAYER, Character.Team.NEUTRAL)).is_true()
	assert_bool(Character.can_teams_share_tile(Character.Team.FRIENDLY, Character.Team.PLAYER)).is_true()
