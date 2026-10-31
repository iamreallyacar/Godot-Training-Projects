extends GdUnitTestSuite
# Checks that a save that cannot be loaded says why and never becomes a world
# Covers: Requirements/Save and Load#Loading
# Covers: Requirements/Objects#Tags

const SAVED_AT: String = "2026-11-01 12:00:00"
const PLAYER_ACTOR_TAG: int = 1

var _content: Dictionary
var _save: Dictionary


# Starts every test with a good save, as it is read from a file
func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	var world: GameWorld = NewGame.from_content(_content)
	NewGame.add_player(world, 2)
	_save = JSON.parse_string(SaveFolder.text(WorldSave.to_data(world, SAVED_AT)))


# Returns the save data of the slot 1 player
func _player() -> Dictionary:
	var player: Dictionary = _save["maps"][0]["objects"][0]
	return player


# Returns the slot 1 player's saved tags
func _player_tags() -> Array:
	var tags: Array = _player()["tags"]
	return tags


# Returns one of the slot 1 player's saved tags
func _player_tag(tag_name: String) -> Dictionary:
	for saved_tag: Dictionary in _player_tags():
		if saved_tag["tag"] == tag_name:
			return saved_tag
	assert(false, "The player has no saved tag %s" % tag_name)
	return {}


# Checks that the save has exactly the given problem
func _assert_only_problem(problem: String) -> void:
	assert_array(WorldSave.problems(_save, _content)).is_equal([problem])


# Checks that the save has a problem among others
func _assert_has_problem(problem: String) -> void:
	assert_array(WorldSave.problems(_save, _content)).contains([problem])


func test_a_good_save_has_no_problems() -> void:
	assert_array(WorldSave.problems(_save, _content)).is_empty()


func test_something_other_than_a_save_is_refused() -> void:
	assert_array(WorldSave.problems(null, _content)).is_equal(["This file is not a save"])
	assert_array(WorldSave.problems([1, 2], _content)).is_equal(["This file is not a save"])


func test_a_save_with_no_version_is_refused() -> void:
	_save.erase("version")
	_assert_only_problem("This save has no version")


func test_a_save_from_another_version_is_refused() -> void:
	_save["version"] = WorldSave.VERSION + 1
	_assert_only_problem("This save has version %d, and this game loads version %d" % [
		WorldSave.VERSION + 1, WorldSave.VERSION
	])


func test_another_version_is_refused_before_its_shape_is_looked_at() -> void:
	_save = {"version": WorldSave.VERSION + 1, "something_new": true}
	assert_int(WorldSave.problems(_save, _content).size()).is_equal(1)


func test_a_missing_key_is_refused() -> void:
	_save.erase("slots")
	_assert_only_problem("The save must have exactly the keys %s" % [SaveChecks.KEYS])


func test_random_state_must_be_whole_numbers_in_text() -> void:
	_save["rng"]["state"] = 12.0
	_assert_only_problem("The save's random state must be two whole numbers in text")


func test_map_ids_must_run_from_one_in_order() -> void:
	_save["maps"][1]["id"] = 5
	_assert_has_problem("Map 2 in the list has id 5")


func test_an_object_off_its_map_is_refused() -> void:
	_player()["tile"] = [GameWorld.WILD_MAP_SIZE, 0]
	_assert_only_problem("Object 1: its tile is not on its map")


func test_an_unknown_location_is_refused() -> void:
	_player()["location"] = "floating"
	_assert_only_problem("Object 1: there is no location floating")


func test_two_objects_with_one_id_are_refused() -> void:
	_save["maps"][0]["objects"][1]["id"] = 1
	_assert_has_problem("Two objects have id 1")


func test_the_next_id_must_be_above_every_object() -> void:
	_save["next_object_id"] = 1
	_assert_has_problem("Object 1 has an id the world would give out again")


func test_an_unknown_tag_is_refused() -> void:
	_player_tag("Attributes")["tag"] = "Gone"
	_assert_has_problem("Object 1 lists unknown tag Gone")


func test_a_tag_listed_twice_is_refused() -> void:
	_player_tags().append(_player_tag("Health"))
	_assert_has_problem("Object 1 lists tag Health twice")


func test_a_tag_before_what_it_requires_is_refused() -> void:
	_player_tags().reverse()
	_assert_has_problem("Object 1: tag Actor comes before Attributes, which it requires")


func test_a_saved_object_must_still_have_a_name() -> void:
	_player_tags().erase(_player_tag("Human"))
	_assert_has_problem("Object 1 has no name when STANDING")


func test_a_saved_own_property_must_be_right() -> void:
	_player_tag("Health")["properties"] = {"unknown": 1}
	_assert_has_problem("Object 1: property unknown states no merge rule")


func test_a_tag_missing_its_saved_value_is_refused() -> void:
	_player_tag("Health")["values"] = {}
	_assert_only_problem("Object 1: Health needs hp and nothing else")


func test_negative_hp_is_refused() -> void:
	_player_tag("Health")["values"]["hp"] = -1
	_assert_only_problem("Object 1: hp must be a whole number of at least 0")


func test_an_actor_missing_next_turn_is_refused() -> void:
	var values: Dictionary = _player_tag("Actor")["values"]
	values.erase("next_turn")
	_assert_only_problem("Object 1: Actor needs a next_turn and a group and nothing else")


func test_negative_next_turn_is_refused() -> void:
	_player_tag("Actor")["values"]["next_turn"] = -1.0
	_assert_only_problem("Object 1: next_turn must be a number of at least 0")


func test_an_unknown_group_is_refused() -> void:
	_player_tag("Actor")["values"]["group"] = "Nobody"
	_assert_has_problem("Object 1: there is no group Nobody")


func test_attributes_must_list_their_changes() -> void:
	_player_tag("Attributes")["values"] = {}
	_assert_only_problem("Object 1: Attributes needs its changes")


func test_a_slot_outside_the_game_is_refused() -> void:
	_save["slots"][0]["slot"] = GameWorld.MAX_PLAYERS + 1
	_assert_has_problem("There is no character slot %d" % (GameWorld.MAX_PLAYERS + 1))


func test_two_slots_with_one_number_are_refused() -> void:
	_save["slots"][1]["slot"] = 1
	_assert_has_problem("Slot 1 is listed twice")


func test_a_slot_with_a_missing_character_is_refused() -> void:
	_save["slots"][0]["object"] = 999
	_assert_has_problem("Slot 1 names object 999, which is not in the save")


func test_one_character_in_two_slots_is_refused() -> void:
	_save["slots"][1]["object"] = _save["slots"][0]["object"]
	_assert_has_problem("Object 1 is in two slots")


func test_a_slots_character_must_be_in_that_players_group() -> void:
	_player_tag("Actor")["values"]["group"] = "Player 2"
	_assert_has_problem("Slot 1 holds object 1, which is not in group Player 1")


func test_loading_a_bad_save_stops() -> void:
	_save["version"] = WorldSave.VERSION + 1
	var message: String = "This save has version %d, and this game loads version %d" % [
		WorldSave.VERSION + 1, WorldSave.VERSION
	]
	await assert_error(func() -> void: WorldSave.from_data(_save, _content)) \
		.is_runtime_error("Assertion failed: This save cannot be loaded:\n%s" % message)
