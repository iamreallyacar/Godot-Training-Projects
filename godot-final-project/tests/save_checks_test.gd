extends GdUnitTestSuite
# Checks that a save that cannot be loaded says why and never becomes a world
# Covers: Requirements/Save and Load#Loading
# Covers: Requirements/Objects#Tags

const SAVED_AT: String = "2026-11-01 12:00:00"
const PLAYER_ACTOR_TAG: int = 1
const TERRAIN_PROBLEM: String = "Map 1 must have a known ground for each tile, in hexadecimal text"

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
	var player: Dictionary = _save["objects"][0]
	return player


# Returns the save data of the object after the slot 1 player
func _next_object() -> Dictionary:
	var object: Dictionary = _save["objects"][1]
	return object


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


func test_a_map_id_must_be_a_whole_number_from_one() -> void:
	_save["maps"][1]["id"] = 0
	_assert_has_problem("Map 2 in the list has id 0")


func test_map_ids_can_have_gaps() -> void:
	_save["maps"][1]["id"] = 5
	_save["next_map_id"] = 6
	for object: Dictionary in _save["objects"]:
		if object["place"]["kind"] == "map" and object["place"]["map"] == 2.0:
			object["place"]["map"] = 5.0
	assert_array(WorldSave.problems(_save, _content)).is_empty()


func test_two_maps_cannot_share_an_id() -> void:
	_save["maps"][1]["id"] = 1
	_assert_has_problem("Two maps have id 1")


func test_a_map_id_the_world_would_give_out_again_is_refused() -> void:
	_save["next_map_id"] = 2
	_assert_has_problem("Map 2 has an id the world would give out again")


func test_the_next_map_id_must_be_whole() -> void:
	_save["next_map_id"] = "two"
	_assert_only_problem("The save's next_map_id must be a whole number of at least 1")


func test_the_world_seed_must_be_a_whole_number_in_text() -> void:
	_save["world_seed"] = 12.0
	_assert_only_problem("The save's world_seed must be a whole number in text")


func test_terrain_must_cover_every_tile() -> void:
	_save["maps"][0]["terrain"] = "00"
	_assert_has_problem(TERRAIN_PROBLEM)


func test_terrain_must_be_hexadecimal_text() -> void:
	var terrain: String = _save["maps"][0]["terrain"]
	_save["maps"][0]["terrain"] = "z".repeat(terrain.length())
	_assert_has_problem(TERRAIN_PROBLEM)


func test_terrain_must_hold_known_grounds() -> void:
	var terrain: String = _save["maps"][0]["terrain"]
	_save["maps"][0]["terrain"] = "ff".repeat(terrain.length() / 2)
	_assert_has_problem(TERRAIN_PROBLEM)


func test_an_object_off_its_map_is_refused() -> void:
	_player()["place"]["tile"] = [GameWorld.WILD_MAP_SIZE, 0]
	_assert_only_problem("Object 1: its tile is not on its map")


func test_an_unknown_location_is_refused() -> void:
	_player()["place"]["location"] = "floating"
	_assert_only_problem("Object 1: it cannot be here as floating")


func test_an_object_on_a_map_cannot_be_equipped() -> void:
	_player()["place"]["location"] = "equipped"
	_assert_only_problem("Object 1: it cannot be here as equipped")


func test_a_place_with_no_kind_is_refused() -> void:
	_player()["place"] = {"tile": [0, 0]}
	_assert_only_problem("Object 1: its place has no kind this game knows")


func test_a_place_that_is_not_a_dictionary_is_refused() -> void:
	_player()["place"] = "here"
	_assert_only_problem("Object 1: its place has no kind this game knows")


func test_an_unknown_kind_of_place_is_refused() -> void:
	_player()["place"]["kind"] = "limbo"
	_assert_only_problem("Object 1: its place has no kind this game knows")


func test_a_kind_of_place_needs_its_own_keys() -> void:
	_player()["place"]["kind"] = "nowhere"
	_assert_has_problem("The place of object 1 must have exactly the keys [\"kind\", \"returns_to\"]")


func test_a_place_on_a_map_the_save_does_not_have_is_refused() -> void:
	_player()["place"]["map"] = 9
	_assert_only_problem("Object 1: its map 9 is not in the save")


func test_a_floor_that_does_not_exist_is_refused() -> void:
	_player()["place"]["floor"] = 2
	_assert_only_problem("Object 1: there is no floor 2")


func test_an_edge_that_does_not_exist_is_refused() -> void:
	_player()["place"]["edge"] = "corner"
	_assert_only_problem("Object 1: there is no edge corner")


func test_a_container_the_save_does_not_have_is_refused() -> void:
	_next_object()["place"] = {"kind": "container", "container": 99, "slot": 0, "location": "container"}
	_assert_only_problem("Object 2: its container 99 is not in the save")


func test_a_container_slot_must_be_a_whole_number() -> void:
	_next_object()["place"] = {"kind": "container", "container": 1, "slot": 0.5, "location": "container"}
	_assert_only_problem("Object 2: its slot must be a whole number")


func test_an_object_in_a_container_cannot_be_standing() -> void:
	_next_object()["place"] = {"kind": "container", "container": 1, "slot": 0, "location": "standing"}
	_assert_only_problem("Object 2: it cannot be here as standing")


func test_containers_cannot_go_round_in_a_loop() -> void:
	var third: Dictionary = _save["objects"][2]
	_next_object()["place"] = {"kind": "container", "container": third["id"], "slot": 0, "location": "container"}
	third["place"] = {"kind": "container", "container": 2, "slot": 0, "location": "container"}
	_assert_has_problem("Object 2: its containers go round in a loop")


func test_nowhere_cannot_lead_back_to_nowhere() -> void:
	_next_object()["place"] = {"kind": "nowhere", "returns_to": {"kind": "nowhere", "returns_to": null}}
	_assert_only_problem("Object 2: nowhere cannot lead back to nowhere")


func test_where_nowhere_leads_back_to_must_be_a_good_place() -> void:
	var place: Dictionary = _next_object()["place"]
	var back: Dictionary = place.duplicate()
	back["map"] = 9
	_next_object()["place"] = {"kind": "nowhere", "returns_to": back}
	_assert_only_problem("Object 2: its map 9 is not in the save")


func test_a_slots_character_must_be_able_to_come_to_a_map() -> void:
	_player()["place"] = {"kind": "nowhere", "returns_to": null}
	_assert_has_problem("Slot 1 holds object 1, which cannot come to a map")


func test_a_slots_character_cannot_be_in_a_container() -> void:
	_player()["place"] = {"kind": "container", "container": 2, "slot": 0, "location": "equipped"}
	_assert_has_problem("Slot 1 holds object 1, which cannot come to a map")


func test_two_objects_with_one_id_are_refused() -> void:
	_next_object()["id"] = 1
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
