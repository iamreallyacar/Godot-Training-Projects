extends GdUnitTestSuite
# Checks that a player who leaves takes their character off the map, keeps its slot and is saved
# Covers: Requirements/Multiplayer#Character Slots
# Covers: Requirements/Multiplayer#Shared World
# Covers: Requirements/Save and Load#Save Contents
# Covers: Requirements/Turn Rules#When Time Moves

const STEP_RIGHT: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_SECONDS: float = 0.2
const SAVED_AT: String = "2026-11-01 12:00:00"
const SECOND_MAP: int = 2
const FOREST_TILE: Vector2i = Vector2i(5, 6)

var _content: Dictionary
var _host: GameHost
var _first: GameClient
var _second: GameClient
var _character: GameObject


# Starts every test with two clients, and the second one's character at hand
func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	_host = GameHost.new(NewGame.from_content(_content))
	_first = _joined_client()
	_second = _joined_client()
	_character = _host.world.player_in_slot(2)


# Returns a client that has joined the host
func _joined_client() -> GameClient:
	var client: GameClient = GameClient.new()
	_host.join(client)
	return client


# Returns the object ids a client knows
func _ids(client: GameClient) -> Array:
	return client.objects.map(func(entry: Dictionary) -> int: return entry["id"])


# Takes the second client's character through the exit, to a tile of the Forest map
func _send_second_to_forest() -> void:
	for object: GameObject in _host.world.start_map().objects:
		if object.has_tag(MapExitTag.NAME):
			_host.world.move(_character, _character.place.at_tile(object.tile + Vector2i.LEFT))
	_second.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)
	_host.world.move(_character, _character.place.at_tile(FOREST_TILE))


# Sets the Next Turn of a character
func _set_next_turn(character: GameObject, ticks: float) -> void:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	actor.next_turn = ticks


func test_a_player_who_leaves_takes_their_character_off_the_map() -> void:
	_host.leave(_second)
	assert_int(_character.map_id).is_equal(GameObject.NO_MAP)
	assert_bool(_host.world.start_map().objects.has(_character)).is_false()


func test_the_others_on_the_map_see_the_character_go() -> void:
	_host.leave(_second)
	assert_array(_ids(_first)).not_contains([_character.id])


func test_a_client_on_another_map_hears_nothing_of_it() -> void:
	_send_second_to_forest()
	var third: GameClient = _joined_client()
	var removed: Array[int] = []
	_second.object_removed.connect(removed.append)
	_host.leave(third)
	assert_array(removed).is_empty()


func test_the_character_stays_in_its_slot() -> void:
	_host.leave(_second)
	assert_bool(_host.world.has_player(2)).is_true()
	assert_object(_host.world.player_in_slot(2)).is_same(_character)


func test_leaving_frees_the_slot_for_the_next_to_join() -> void:
	_host.leave(_second)
	var next: GameClient = _joined_client()
	assert_int(next.player_id).is_equal(_character.id)


func test_the_character_comes_back_where_it_left() -> void:
	_send_second_to_forest()
	_host.leave(_second)
	var next: GameClient = _joined_client()
	assert_int(next.map_id).is_equal(SECOND_MAP)
	assert_object(next.player_tile()).is_equal(FOREST_TILE)
	assert_bool(_host.world.map_with_id(SECOND_MAP).objects.has(_character)).is_true()


func test_clients_on_the_map_see_the_character_come_back() -> void:
	_host.leave(_second)
	_joined_client()
	assert_array(_ids(_first)).contains([_character.id])


func test_a_returning_client_controls_the_character() -> void:
	_host.leave(_second)
	var next: GameClient = _joined_client()
	var tile: Vector2i = next.player_tile()
	next.send_action(STEP_RIGHT)
	assert_object(next.player_tile()).is_equal(tile + Vector2i.RIGHT)


func test_a_client_that_left_no_longer_controls_anything() -> void:
	var tile: Vector2i = _character.tile
	_host.leave(_second)
	_second.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)
	assert_object(_character.place.returns_to.tile).is_equal(tile)


func test_a_client_that_left_hears_nothing_more() -> void:
	_host.leave(_second)
	var heard: Array[int] = []
	_second.object_moved.connect(heard.append)
	_first.send_action(STEP_RIGHT)
	assert_array(heard).is_empty()


func test_a_queued_action_goes_with_the_player() -> void:
	_set_next_turn(_character, 100.0)
	_second.send_action(STEP_RIGHT)
	var tile: Vector2i = _character.tile
	_host.leave(_second)
	_host.advance(ONE_TURN_SECONDS)
	var next: GameClient = _joined_client()
	_host.advance(ONE_TURN_SECONDS)
	assert_object(next.player_tile()).is_equal(tile)


func test_time_goes_on_without_a_character_that_left_while_paying() -> void:
	_set_next_turn(_character, 100.0)
	_host.leave(_second)
	_first.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)
	assert_bool(_first.player_ready).is_true()


func test_a_character_off_the_map_does_not_slow_the_others() -> void:
	var cycle: TurnCycle = TurnCycle.new(_host.world)
	_host.leave(_second)
	assert_array(cycle.actors_on(_host.world.map_ids()).filter(
		func(actor: GameObject) -> bool: return actor == _character
	)).is_empty()
	assert_array(_host.world.players_on_maps()).is_equal([_host.world.player_in_slot(1)])


func test_a_returning_character_still_pays_what_it_owed() -> void:
	_set_next_turn(_character, 100.0)
	_host.leave(_second)
	var next: GameClient = _joined_client()
	assert_bool(next.player_ready).is_false()
	_host.advance(ONE_TURN_SECONDS)
	assert_bool(next.player_ready).is_true()


func test_a_joining_client_that_can_act_is_told_so() -> void:
	assert_bool(_second.player_ready).is_true()


func test_there_is_a_free_slot_until_four_play_and_again_after_one_leaves() -> void:
	assert_bool(_host.has_free_slot()).is_true()
	_joined_client()
	var fourth: GameClient = _joined_client()
	assert_bool(_host.has_free_slot()).is_false()
	_host.leave(fourth)
	assert_bool(_host.has_free_slot()).is_true()


func test_a_character_off_the_map_is_saved_where_it_left() -> void:
	_send_second_to_forest()
	_host.leave(_second)
	var saved: Variant = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_host.world, SAVED_AT)))
	assert_array(WorldSave.problems(saved, _content)).is_empty()
	var loaded: GameWorld = WorldSave.from_data(saved, _content)
	var back: Place = loaded.player_in_slot(2).place.returns_to
	assert_int(back.map_id).is_equal(SECOND_MAP)
	assert_object(back.tile).is_equal(FOREST_TILE)
	assert_int(back.location).is_equal(Location.Kind.STANDING)


func test_saving_leaves_a_character_off_the_map_off_it() -> void:
	_host.leave(_second)
	WorldSave.to_data(_host.world, SAVED_AT)
	assert_int(_character.map_id).is_equal(GameObject.NO_MAP)


func test_a_character_saved_off_the_map_comes_back_on_joining_a_loaded_world() -> void:
	_send_second_to_forest()
	_host.leave(_second)
	var saved: Variant = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_host.world, SAVED_AT)))
	var host: GameHost = GameHost.new(WorldSave.from_data(saved, _content))
	host.join(GameClient.new())
	var next: GameClient = GameClient.new()
	host.join(next)
	assert_int(next.map_id).is_equal(SECOND_MAP)
	assert_object(next.player_tile()).is_equal(FOREST_TILE)


func test_the_hosts_character_is_on_its_map_after_a_load_even_if_saved_off_it() -> void:
	_host.leave(_first)
	var saved: Variant = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_host.world, SAVED_AT)))
	var host: GameHost = GameHost.new(WorldSave.from_data(saved, _content))
	assert_int(host.world.player_in_slot(1).map_id).is_equal(GameWorld.START_MAP)
