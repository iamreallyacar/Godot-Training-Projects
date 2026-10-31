extends GdUnitTestSuite
# Checks that a new game is built from content data
# Covers: Requirements/Objects#Content Entries
# Covers: Requirements/Objects#Location
# Covers: Requirements/Species#Base Stats
# Covers: Requirements/Stats#Attributes
# Covers: Requirements/Characters#Characters

var _world: GameWorld
var _enemy: GameObject


# Starts every test on a new game
func before_test() -> void:
	_world = NewGame.start()
	_enemy = _world.map.objects[1]


func test_a_new_game_has_the_player_and_one_enemy() -> void:
	assert_array(_world.map.objects).contains_exactly([_world.player, _enemy])


func test_the_player_has_the_human_starting_attributes() -> void:
	assert_int(Stats.attribute(_world.player, AttributesTag.DEX)).is_equal(8)
	assert_int(Stats.attribute(_world.player, AttributesTag.WIL)).is_equal(7)
	assert_int(Stats.attribute(_world.player, AttributesTag.SPD)).is_equal(100)


func test_a_full_hp_character_has_its_max_hp() -> void:
	var health: HealthTag = _enemy.tag(HealthTag.NAME)
	assert_int(health.hp).is_equal(6)
	assert_int(Stats.max_hp(_enemy)).is_equal(6)


func test_the_player_max_hp_uses_the_human_flat_value() -> void:
	assert_int(Stats.max_hp(_world.player)).is_equal(44)


func test_characters_stand_on_their_tiles() -> void:
	assert_int(_world.player.location).is_equal(Location.Kind.STANDING)
	assert_int(_enemy.location).is_equal(Location.Kind.STANDING)


func test_the_species_tag_gives_name_and_sprite() -> void:
	assert_str(Properties.string_value(_enemy, PropertyCatalog.NAME)).is_equal("Slime")
	assert_bool(ResourceLoader.exists(Properties.string_value(_enemy, PropertyCatalog.SPRITE))).is_true()


func test_the_enemy_is_the_players_enemy() -> void:
	assert_bool(Relations.is_enemy(_world.player, _enemy)).is_true()


func test_the_enemy_is_not_in_the_players_way() -> void:
	assert_int(_enemy.tile.y).is_not_equal(_world.player.tile.y)
	assert_int(_enemy.tile.x).is_not_equal(_world.player.tile.x)
