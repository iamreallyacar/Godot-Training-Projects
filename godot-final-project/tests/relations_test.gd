extends GdUnitTestSuite
# Checks the default relations between groups and what they do on tiles
# Covers: Requirements/Teams#Relations
# Covers: Requirements/Teams#Tiles
# Covers: Requirements/Teams#Groups

const PLAYER_ONE: StringName = &"Player 1"
const PLAYER_TWO: StringName = &"Player 2"
const FRIENDLY: Relations.Relation = Relations.Relation.FRIENDLY
const NEUTRAL: Relations.Relation = Relations.Relation.NEUTRAL
const ENEMY: Relations.Relation = Relations.Relation.ENEMY

var _relations: Relations


func before_test() -> void:
	_relations = Relations.new()


# Returns an object with turns in a group
func _member(group: StringName) -> GameObject:
	var object: GameObject = GameObject.new()
	object.add_tag(AttributesTag.new())
	object.add_tag(ActorTag.new(group))
	return object


func test_players_in_different_groups_are_friendly() -> void:
	assert_int(_relations.between(PLAYER_ONE, PLAYER_TWO)).is_equal(FRIENDLY)


func test_a_player_group_and_default_friendly_are_friendly() -> void:
	assert_int(_relations.between(PLAYER_ONE, Relations.DEFAULT_FRIENDLY)).is_equal(FRIENDLY)


func test_a_player_group_and_default_neutral_are_neutral() -> void:
	assert_int(_relations.between(PLAYER_ONE, Relations.DEFAULT_NEUTRAL)).is_equal(NEUTRAL)


func test_a_player_group_and_default_hostile_are_enemies() -> void:
	assert_int(_relations.between(PLAYER_ONE, Relations.DEFAULT_HOSTILE)).is_equal(ENEMY)
	assert_int(_relations.between(Relations.DEFAULT_HOSTILE, PLAYER_ONE)).is_equal(ENEMY)


func test_default_hostile_and_default_friendly_are_enemies() -> void:
	assert_int(_relations.between(Relations.DEFAULT_HOSTILE, Relations.DEFAULT_FRIENDLY)).is_equal(ENEMY)


func test_default_neutral_is_nobodys_enemy() -> void:
	assert_int(_relations.between(Relations.DEFAULT_NEUTRAL, Relations.DEFAULT_HOSTILE)).is_equal(NEUTRAL)
	assert_int(_relations.between(Relations.DEFAULT_NEUTRAL, Relations.DEFAULT_FRIENDLY)).is_equal(NEUTRAL)


func test_default_hostile_is_not_its_own_enemy() -> void:
	assert_int(_relations.between(Relations.DEFAULT_HOSTILE, Relations.DEFAULT_HOSTILE)).is_not_equal(ENEMY)


func test_an_unknown_group_fails() -> void:
	await assert_error(func() -> void: _relations.between(&"Mystery", PLAYER_ONE)) \
		.is_runtime_error("Assertion failed: There is no group Mystery")


func test_an_object_with_no_group_is_nobodys_enemy() -> void:
	var crate: GameObject = GameObject.new()
	assert_bool(_relations.is_enemy(_member(PLAYER_ONE), crate)).is_false()


func test_a_step_onto_an_enemy_character_is_blocked() -> void:
	var world: GameWorld = TestContent.world()
	var enemy: GameObject = world.start_map().objects[1]
	world.move(world.player_in_slot(1), world.player_in_slot(1).place.at_tile(enemy.tile + Vector2i.LEFT))
	var step: Dictionary = {"type": "move", "direction": Vector2i.RIGHT}
	assert_bool(TestActions.can_apply(world, world.player_in_slot(1), step)).is_false()
	assert_array(TestActions.apply(world, world.player_in_slot(1), step)).is_empty()
	assert_object(world.player_in_slot(1).tile).is_equal(enemy.tile + Vector2i.LEFT)


func test_a_step_onto_a_tile_with_no_enemy_is_free() -> void:
	var world: GameWorld = TestContent.world()
	var enemy: GameObject = world.start_map().objects[1]
	world.move(world.player_in_slot(1), world.player_in_slot(1).place.at_tile(enemy.tile + Vector2i.LEFT + Vector2i.LEFT))
	assert_bool(TestActions.can_apply(world, world.player_in_slot(1), {"type": "move", "direction": Vector2i.RIGHT})).is_true()
