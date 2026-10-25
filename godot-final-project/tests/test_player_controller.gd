extends GdUnitTestSuite

# Tests for PlayerController target selection and action requests

var _world: World
var _player: Character
var _controller: PlayerController


# Fresh world, player, and controller before each test
func before_test() -> void:
	_world = auto_free(World.new())
	_player = auto_free(TestHelpers.make_character(100, 1, 1))
	_player.hp = 10
	_player.team = Character.Team.PLAYER
	_player.grid_pos = Vector2i(2, 2)
	_world._register_entity(_player)

	_controller = auto_free(PlayerController.new())
	_controller.world = _world
	_controller.character = _player


# Returns an attackable enemy when only a hostile is on the tile
func test_find_attackable_finds_hostile() -> void:
	# Spawn a hostile enemy on neighbouring tile
	var enemy: Character = auto_free(TestHelpers.make_character(100, 0, 2))
	enemy.hp = 10
	enemy.team = Character.Team.HOSTILE
	enemy.grid_pos = Vector2i(3, 2)
	_world._register_entity(enemy)

	# Finding attackable at enemy's tile returns the enemy
	var target: Character = _controller._find_attackable_at(Vector2i(3, 2))
	assert_object(target).is_equal(enemy)


# Hostile enemies are preferred over neutrals sharing the same tile
func test_find_attackable_prefers_hostile_over_neutral() -> void:
	# Add a neutral character on the target tile
	var neutral: Character = auto_free(TestHelpers.make_character(100, 0, 2))
	neutral.hp = 10
	neutral.team = Character.Team.NEUTRAL
	neutral.grid_pos = Vector2i(3, 2)
	_world._register_entity(neutral)

	# Add a hostile enemy on the same tile
	var enemy: Character = auto_free(TestHelpers.make_character(100, 0, 3))
	enemy.hp = 10
	enemy.team = Character.Team.HOSTILE
	enemy.grid_pos = Vector2i(3, 2)
	_world._register_entity(enemy)

	# Hostile enemy is picked first
	var target: Character = _controller._find_attackable_at(Vector2i(3, 2))
	assert_object(target).is_equal(enemy)


# Neutrals can be targeted by a player-side character when no enemies are present
func test_find_attackable_returns_neutral_when_no_hostiles() -> void:
	# Place neutral on tile
	var neutral: Character = auto_free(TestHelpers.make_character(100, 0, 2))
	neutral.hp = 10
	neutral.team = Character.Team.NEUTRAL
	neutral.grid_pos = Vector2i(4, 4)
	_world._register_entity(neutral)

	# Player-side controller can target the neutral
	var target: Character = _controller._find_attackable_at(Vector2i(4, 4))
	assert_object(target).is_equal(neutral)


# Neutrals cannot be targeted if the character is not on player side
func test_find_attackable_skips_neutral_for_non_player_side() -> void:
	# Make character neutral
	_player.team = Character.Team.NEUTRAL

	# Place another neutral on tile
	var neutral: Character = auto_free(TestHelpers.make_character(100, 0, 2))
	neutral.hp = 10
	neutral.team = Character.Team.NEUTRAL
	neutral.grid_pos = Vector2i(4, 4)
	_world._register_entity(neutral)

	# Non-player side cannot target neutral
	var target: Character = _controller._find_attackable_at(Vector2i(4, 4))
	assert_object(target).is_null()


# Self and friendly allies on a tile are never attackable targets
func test_find_attackable_skips_self_and_friendlies() -> void:
	# Self on player tile is skipped
	assert_object(_controller._find_attackable_at(Vector2i(2, 2))).is_null()

	# Friendly ally on another tile is skipped
	var ally: Character = auto_free(TestHelpers.make_character(100, 0, 2))
	ally.hp = 10
	ally.team = Character.Team.FRIENDLY
	ally.grid_pos = Vector2i(1, 1)
	_world._register_entity(ally)
	assert_object(_controller._find_attackable_at(Vector2i(1, 1))).is_null()



# Defeated enemies are skipped and cannot be targeted
func test_find_attackable_skips_defeated_enemies() -> void:
	# Add a defeated hostile enemy
	var dead_enemy: Character = auto_free(TestHelpers.make_character(100, 0, 2))
	dead_enemy.team = Character.Team.HOSTILE
	dead_enemy.grid_pos = Vector2i(3, 2)
	dead_enemy.hp = 0
	_world._register_entity(dead_enemy)

	# Defeated character is ignored
	var target: Character = _controller._find_attackable_at(Vector2i(3, 2))
	assert_object(target).is_null()


# Empty tiles return null
func test_find_attackable_on_empty_tile_returns_null() -> void:
	assert_object(_controller._find_attackable_at(Vector2i(10, 10))).is_null()


# Idle input produces a zero movement vector
func test_movement_direction_returns_zero_when_idle() -> void:
	assert_vector(_controller._get_movement_direction()).is_equal(Vector2i.ZERO)


# When character is animating movement, new steps are blocked
func test_animating_movement_blocks_new_step() -> void:
	# Add tile map and player to scene tree so tweens can run
	var tile_map: TileMapLayer = auto_free(TileMapLayer.new())
	_player.tile_map = tile_map
	add_child(_player)

	# Start a movement animation on player
	_player.move_to_tile(Vector2i(2, 3))
	assert_bool(_player.is_animating_movement()).is_true()

	# Process input with controller while animating
	var requested_actions: Array[Action] = []
	_controller.action_requested.connect(func(action: Action) -> void: requested_actions.append(action))
	_controller._process(0.1)

	# No action is emitted while animating
	assert_array(requested_actions).is_empty()
