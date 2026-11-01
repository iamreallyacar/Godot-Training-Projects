extends GdUnitTestSuite
# Checks that two clients on two maps can defeat an enemy, save, reload and see the same state
# Covers: Requirements/Save and Load#Saving
# Covers: Requirements/Save and Load#Save Contents
# Covers: Requirements/Save and Load#Loading
# Covers: Requirements/Turn Rules#When Time Moves
# Covers: Requirements/Multiplayer#Character Slots

const STEP_RIGHT: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_SECONDS: float = 0.2
const SAVED_AT: String = "2026-11-01 12:00:00"
const SECOND_MAP: int = 2
const MAX_BLOWS: int = 2000

var _content: Dictionary
var _host: GameHost
var _first: GameClient
var _second: GameClient


# Starts every test with two clients, the second on the Forest map
func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	_host = GameHost.new(NewGame.from_content(_content))
	_first = _joined_client()
	_second = _joined_client()
	_take_exit(_second, 2)


# Returns a client that has joined the host
func _joined_client() -> GameClient:
	var client: GameClient = GameClient.new()
	_host.join(client)
	return client


# Returns the object on a map with a tag that is no player
func _with_tag(map_id: int, tag_name: StringName) -> GameObject:
	for object: GameObject in _host.world.map_with_id(map_id).objects:
		if object.has_tag(tag_name) and not _host.world.is_player(object):
			return object
	assert(false, "Map %d has no object with tag %s" % [map_id, tag_name])
	return null


# Takes a client's player through the start map's exit and lets it finish paying
func _take_exit(client: GameClient, slot: int) -> void:
	var character: GameObject = _host.world.player_in_slot(slot)
	_host.world.move(character, character.place.at_tile(_with_tag(GameWorld.START_MAP, MapExitTag.NAME).tile + Vector2i.LEFT))
	client.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)


# Walks a client's player up to an enemy with real actions, so the client knows where it stands
func _walk_beside(client: GameClient, enemy: GameObject) -> void:
	while maxi(absi(enemy.tile.x - client.player_tile().x), absi(enemy.tile.y - client.player_tile().y)) > 1:
		client.send_action({"type": "move", "direction": (enemy.tile - client.player_tile()).sign()})
		_host.advance(ONE_TURN_SECONDS)


# Hits an enemy with real actions until it is gone
func _defeat(client: GameClient, slot: int, enemy: GameObject) -> void:
	_walk_beside(client, enemy)
	for blow: int in MAX_BLOWS:
		if enemy.map_id == GameObject.NO_MAP:
			return
		client.send_action({"type": "click", "button": Interaction.LEFT, "tile": enemy.tile, "focus": enemy.id})
		_host.advance(ONE_TURN_SECONDS)
	assert(false, "The enemy outlasted %d blows" % MAX_BLOWS)


# Returns a save of the host's world as read from a file
func _save() -> Variant:
	return JSON.parse_string(SaveFolder.text(WorldSave.to_data(_host.world, SAVED_AT)))


# Loads saved data into the host
func _load(saved: Variant) -> void:
	_host.load_world(WorldSave.from_data(saved, _content))


# Returns what a client knows, leaving nothing out, in a form that compares
func _known(client: GameClient) -> Array:
	return [client.map_id, client.map_biome, client.player_id, client.objects.duplicate(true)]


# Sets the Next Turn of a character
func _set_next_turn(character: GameObject, ticks: float) -> void:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	actor.next_turn = ticks


func test_two_clients_on_two_maps_defeat_an_enemy_save_reload_and_see_the_same_state() -> void:
	var enemy: GameObject = _with_tag(SECOND_MAP, HealthTag.NAME)
	_defeat(_second, 2, enemy)
	_host.advance(ONE_TURN_SECONDS)
	var saved: Variant = _save()
	var first_knew: Array = _known(_first)
	var second_knew: Array = _known(_second)

	# What happens after the save must not survive the load, and the second client comes back by joining
	_first.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)
	_load(saved)
	assert_array(_known(_first)).is_equal(first_knew)
	assert_array(_known(_joined_client())).is_equal(second_knew)
	assert_bool(_host.world.map_with_id(SECOND_MAP).objects.any(func(o: GameObject) -> bool: return o.id == enemy.id)) \
		.is_false()


func test_loading_sends_away_every_client_but_the_hosts_own() -> void:
	var dropped: Array[GameClient] = []
	_host.client_dropped.connect(dropped.append)
	_load(_save())
	assert_array(dropped).is_equal([_second])
	assert_int(_first.player_id).is_equal(_host.world.player_in_slot(1).id)


func test_a_client_sent_away_by_a_load_controls_nothing() -> void:
	_load(_save())
	var tile: Vector2i = _host.world.player_in_slot(2).place.returns_to.tile
	_second.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)
	assert_object(_host.world.player_in_slot(2).place.returns_to.tile).is_equal(tile)


func test_a_character_with_no_online_player_is_off_the_map_after_a_load() -> void:
	_load(_save())
	assert_int(_host.world.player_in_slot(2).map_id).is_equal(GameObject.NO_MAP)
	assert_bool(_host.has_free_slot()).is_true()


func test_a_new_host_can_start_from_a_loaded_world() -> void:
	var saved: Variant = _save()
	var loaded: GameHost = GameHost.new(WorldSave.from_data(saved, _content))
	var client: GameClient = GameClient.new()
	loaded.join(client)
	assert_int(client.player_id).is_equal(_first.player_id)


func test_loading_clears_queued_actions() -> void:
	var saved: Variant = _save()
	var character: GameObject = _host.world.player_in_slot(1)
	_set_next_turn(character, 100.0)
	_first.send_action(STEP_RIGHT)
	var tile: Vector2i = _first.player_tile()
	_load(saved)
	_host.advance(ONE_TURN_SECONDS)
	assert_object(_first.player_tile()).is_equal(tile)


func test_a_player_ready_when_saved_is_told_so_after_the_load() -> void:
	var saved: Variant = _save()
	_first.player_ready = false
	_load(saved)
	assert_bool(_first.player_ready).is_true()


func test_a_player_still_paying_when_saved_is_not_ready_until_paid() -> void:
	_set_next_turn(_host.world.player_in_slot(1), 100.0)
	var saved: Variant = _save()
	_first.player_ready = true
	_load(saved)
	assert_bool(_first.player_ready).is_false()
	_host.advance(ONE_TURN_SECONDS)
	assert_bool(_first.player_ready).is_true()


func test_a_client_moved_to_its_saved_map_hears_that_map() -> void:
	var saved: Variant = _save()
	_take_exit(_first, 1)
	assert_int(_first.map_id).is_equal(SECOND_MAP)
	_load(saved)
	assert_int(_first.map_id).is_equal(GameWorld.START_MAP)
	var heard: Array[int] = []
	_first.object_moved.connect(heard.append)
	_first.send_action(STEP_RIGHT)
	assert_array(heard).is_equal([_first.player_id])


func test_the_hosts_client_still_acts_through_the_host_after_a_load() -> void:
	_load(_save())
	var tile: Vector2i = _first.player_tile()
	_first.send_action(STEP_RIGHT)
	assert_object(_first.player_tile()).is_equal(tile + Vector2i.RIGHT)


func test_a_new_host_keeps_every_saved_character_but_slot_1_off_the_map() -> void:
	var loaded: GameHost = GameHost.new(WorldSave.from_data(_save(), _content))
	assert_int(loaded.world.player_in_slot(2).map_id).is_equal(GameObject.NO_MAP)
	assert_int(loaded.world.player_in_slot(1).map_id).is_not_equal(GameObject.NO_MAP)


func test_a_saved_character_with_no_client_is_there_for_the_next_to_join() -> void:
	var saved: Variant = _save()
	var loaded: GameHost = GameHost.new(WorldSave.from_data(saved, _content))
	var client: GameClient = GameClient.new()
	var other: GameClient = GameClient.new()
	loaded.join(client)
	loaded.join(other)
	assert_int(other.player_id).is_equal(_second.player_id)
	assert_int(other.map_id).is_equal(SECOND_MAP)
