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
	_world = TestContent.world()
	_enemy = _world.start_map().objects[1]


func test_a_new_game_starts_the_player_beside_one_enemy() -> void:
	assert_array(_world.start_map().objects).contains([_world.player_in_slot(1), _enemy])
	assert_bool(_enemy.has_tag(HealthTag.NAME)).is_true()


func test_the_player_has_the_human_starting_attributes() -> void:
	assert_int(Stats.attribute(_world.player_in_slot(1), AttributesTag.DEX)).is_equal(8)
	assert_int(Stats.attribute(_world.player_in_slot(1), AttributesTag.WIL)).is_equal(7)
	assert_int(Stats.attribute(_world.player_in_slot(1), AttributesTag.SPD)).is_equal(100)


func test_a_full_hp_character_has_its_max_hp() -> void:
	var health: HealthTag = _enemy.tag(HealthTag.NAME)
	assert_int(health.hp).is_equal(6)
	assert_int(Stats.max_hp(_enemy)).is_equal(6)


func test_the_player_max_hp_uses_the_human_flat_value() -> void:
	assert_int(Stats.max_hp(_world.player_in_slot(1))).is_equal(44)


func test_characters_stand_on_their_tiles() -> void:
	assert_int(_world.player_in_slot(1).location).is_equal(Location.Kind.STANDING)
	assert_int(_enemy.location).is_equal(Location.Kind.STANDING)


func test_the_species_tag_gives_name_and_sprite() -> void:
	assert_str(Properties.string_value(_enemy, PropertyCatalog.NAME)).is_equal("Slime")
	assert_bool(ResourceLoader.exists(Properties.string_value(_enemy, PropertyCatalog.SPRITE))).is_true()


func test_the_enemy_is_the_players_enemy() -> void:
	assert_bool(_world.relations.is_enemy(_world.player_in_slot(1), _enemy)).is_true()


func test_the_enemy_is_not_in_the_players_way() -> void:
	assert_int(_enemy.tile.y).is_not_equal(_world.player_in_slot(1).tile.y)
	assert_int(_enemy.tile.x).is_not_equal(_world.player_in_slot(1).tile.x)


func test_the_game_content_passes_every_check() -> void:
	assert_dict(ContentFile.load_folder(ContentFile.FOLDER)["objects"]).contains_keys(
		[NewGame.PLAYER_ENTRY, "slime"]
	)


func test_the_shipped_content_builds_a_new_game() -> void:
	var world: GameWorld = NewGame.from_content(ContentFile.load_folder(ContentFile.FOLDER))
	assert_object(world.player_in_slot(1)).is_not_null()
	assert_int(world.start_map().objects.size()).is_greater(1)


func test_a_new_enemy_needs_only_content_data() -> void:
	var content: Dictionary = TestContent.content()
	content["objects"]["big_slime"] = {"tags": [
		{"tag": "Slime", "properties": {"max_hp_flat": 20.0}, "values": {}},
		{"tag": "Actor", "properties": {}, "values": {"group": "Default Hostile"}},
	]}
	var placements: Array = content["new_game"]
	placements.append({"entry": "big_slime", "map": 1.0, "offset": [-2.0, 1.0]})

	# Nothing but the data above says this object exists
	var world: GameWorld = NewGame.from_content(content)
	var big_slime: GameObject = world.start_map().objects.back()
	var center: Vector2i = world.player_in_slot(1).tile
	assert_int(Stats.max_hp(big_slime)).is_equal(26)
	assert_that(big_slime.tile).is_equal(center + Vector2i(-2, 1))
	assert_bool(world.relations.is_enemy(world.player_in_slot(1), big_slime)).is_true()
