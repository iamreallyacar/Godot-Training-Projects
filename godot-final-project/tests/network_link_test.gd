extends GdUnitTestSuite
# Checks the real ENet connection: both ends in this process, talking over a real local port
# Covers: Requirements/Multiplayer#Joining
# Covers: Requirements/Multiplayer#Character Slots
# Covers: Requirements/Multiplayer#Shared World
# Covers: Requirements/Multiplayer#Host Controls
# Covers: Requirements/Save and Load#Loading
# Covers: Requirements/World#Terrain

const PORT: int = 27760
const STEP_RIGHT: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_SECONDS: float = 0.2
const MAX_FRAMES: int = 300
const SAVED_AT: String = "2026-11-01 12:00:00"
const TILE_REQUEST: Dictionary = {"type": "interactions", "tile": Vector2i(0, 0), "focus": 0}
const BAD_MESSAGES: Array[Dictionary] = [
	{},
	{"kind": 5},
	{"kind": "shout"},
	{"kind": "action"},
	{"kind": "action", "action": "not a dictionary"},
	{"kind": "request", "request": ["not", "a", "dictionary"]},
	{"kind": "request", "request": {}, "extra": 1},
]

var _content: Dictionary
var _identity: Dictionary
var _host: GameHost
var _link: HostLink
var _own: GameClient
var _joiners: Array[ClientLink] = []
var _closed: Array[String] = []


# Starts every test with a host open for joining, with the host's own client in slot 1
func before_test() -> void:
	_content = TestContent.content()
	_identity = JoinCheck.identity(_content)
	_host = GameHost.new(NewGame.from_content(_content))
	_own = GameClient.new()
	_host.join(_own)
	_link = HostLink.new(_host, _identity)
	assert_int(_link.open(PORT)).is_equal(OK)
	_joiners.clear()
	_closed.clear()


# Closes the port, so the next test can open it
func after_test() -> void:
	for joiner: ClientLink in _joiners:
		joiner.close()
	_link.close()


# Starts connecting a new client
func _connect(identity: Dictionary = _identity) -> ClientLink:
	var joiner: ClientLink = ClientLink.new()
	joiner.closed.connect(_closed.append)
	assert_int(joiner.open("", PORT, identity)).is_equal(OK)
	_joiners.append(joiner)
	return joiner


# Polls both ends until a condition holds; a real connection takes a few frames
func _until(condition: Callable) -> void:
	for frame: int in MAX_FRAMES:
		if condition.call():
			return
		_link.poll()
		for joiner: ClientLink in _joiners:
			joiner.poll()
		_host.advance(0.0)
		await get_tree().process_frame
		OS.delay_msec(1)
	fail("Waited %d frames for a condition" % MAX_FRAMES)


# Returns a client that has joined and has its map
func _joined() -> ClientLink:
	var joiner: ClientLink = _connect()
	await _until(joiner.client.has_map)
	return joiner


func test_a_client_joins_over_a_real_connection_and_receives_the_world_state() -> void:
	var joiner: ClientLink = await _joined()
	assert_int(joiner.client.player_id).is_equal(_host.world.player_in_slot(2).id)
	assert_int(joiner.client.map_id).is_equal(GameWorld.START_MAP)
	assert_int(joiner.client.objects.size()).is_equal(_host.world.start_map().objects.size())


func test_a_joining_client_says_when_it_has_joined() -> void:
	var joiner: ClientLink = _connect()
	var joined: Array[bool] = []
	joiner.joined.connect(func() -> void: joined.append(true))
	await _until(joiner.client.has_map)
	assert_array(joined).has_size(1)


func test_the_joining_client_controls_its_own_player_through_the_host() -> void:
	var joiner: ClientLink = await _joined()
	await _until(func() -> bool: return joiner.client.player_ready)
	var character: GameObject = _host.world.player_in_slot(2)
	var tile: Vector2i = character.tile
	joiner.client.send_action(STEP_RIGHT)
	await _until(func() -> bool: return joiner.client.player_tile() == tile + Vector2i.RIGHT)
	assert_object(character.tile).is_equal(tile + Vector2i.RIGHT)
	assert_object(_host.world.player_in_slot(1).tile).is_equal(_own.player_tile())


func test_the_host_and_the_client_see_each_others_moves() -> void:
	var joiner: ClientLink = await _joined()
	var own_tile: Vector2i = _own.player_tile()
	_own.send_action(STEP_RIGHT)
	await _until(func() -> bool: return joiner.client.tile_of(_own.player_id) == own_tile + Vector2i.RIGHT)


func test_a_bad_action_over_the_connection_changes_nothing_and_the_game_goes_on() -> void:
	var joiner: ClientLink = await _joined()
	var character: GameObject = _host.world.player_in_slot(2)
	var tile: Vector2i = character.tile
	joiner.client.send_action({"type": "move", "direction": Vector2i(40, 0)})
	joiner.client.send_action({"type": "shout"})
	joiner.client.send_action(STEP_RIGHT)
	await _until(func() -> bool: return joiner.client.player_tile() == tile + Vector2i.RIGHT)
	assert_object(character.tile).is_equal(tile + Vector2i.RIGHT)


func test_bytes_no_game_would_send_change_nothing_and_the_game_goes_on() -> void:
	var rogue: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	assert_int(rogue.create_client("127.0.0.1", PORT)).is_equal(OK)
	await _until(func() -> bool:
		rogue.poll()
		return rogue.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
	)
	rogue.set_target_peer(MultiplayerPeer.TARGET_PEER_SERVER)
	rogue.put_packet(PackedByteArray([255, 255, 255, 255, 1, 2]))
	rogue.put_var(["not", "an", "action"])
	var object: Node = auto_free(Node.new())
	rogue.put_var(object)
	rogue.poll()
	var joiner: ClientLink = await _joined()
	assert_bool(joiner.client.has_map()).is_true()
	rogue.close()


func test_messages_of_the_wrong_shape_change_nothing_and_the_game_goes_on() -> void:
	var rogue: ENetMultiplayerPeer = await _rogue_with_a_slot()
	for bad: Dictionary in BAD_MESSAGES:
		rogue.put_var(bad)
	rogue.poll()
	var joiner: ClientLink = await _joined()
	var replied: Array[Dictionary] = []
	joiner.client.ask(TILE_REQUEST, replied.append)
	await _until(func() -> bool: return not replied.is_empty())
	rogue.close()


func test_a_request_is_answered_over_a_real_connection() -> void:
	var joiner: ClientLink = await _joined()
	var enemy: GameObject = _host.world.start_map().objects[1]
	var replied: Array[Dictionary] = []
	var request: Dictionary = {"type": "interactions", "tile": enemy.tile, "focus": enemy.id}
	joiner.client.ask(request, replied.append)
	await _until(func() -> bool: return not replied.is_empty())
	assert_array(replied[0]["left"]).is_equal(["Attack"])


func test_a_bad_request_over_the_connection_changes_nothing_and_the_game_goes_on() -> void:
	var joiner: ClientLink = await _joined()
	var replied: Array[Dictionary] = []
	joiner.client.send_request({"type": "interactions", "tile": "here", "focus": 0, "number": 1})
	joiner.client.send_request({"type": "shout", "number": 2})
	joiner.client.ask(TILE_REQUEST, replied.append)
	await _until(func() -> bool: return not replied.is_empty())


func test_an_npc_changing_maps_reaches_a_client_over_the_connection() -> void:
	var joiner: ClientLink = await _joined()
	var enemy: GameObject = _host.world.start_map().objects[1]
	var map_id: int = joiner.client.map_id
	var traveller: ActorTag = enemy.tag(ActorTag.NAME)
	var exit: GameObject = _exit_on_start_map()
	_host.world.move(enemy, enemy.place.at_tile(exit.tile + Vector2i.LEFT))
	traveller.controller = TestActions.Trying.new(MoveAction.new(Vector2i.RIGHT))
	joiner.client.send_action(STEP_RIGHT)
	await _until(func() -> bool:
		return not joiner.client.objects.any(func(entry: Dictionary) -> bool: return entry["id"] == enemy.id)
	)
	assert_int(joiner.client.map_id).is_equal(map_id)


# Returns the exit on the start map
func _exit_on_start_map() -> GameObject:
	for object: GameObject in _host.world.start_map().objects:
		if object.has_tag(MapExitTag.NAME):
			return object
	assert(false, "The start map has no exit")
	return null


# Returns a peer that has connected and sends whatever a test gives it
func _rogue_with_a_slot() -> ENetMultiplayerPeer:
	var rogue: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	assert_int(rogue.create_client("127.0.0.1", PORT)).is_equal(OK)
	await _until(func() -> bool:
		rogue.poll()
		return rogue.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED
	)
	rogue.set_target_peer(MultiplayerPeer.TARGET_PEER_SERVER)
	return rogue


func test_a_client_with_another_game_version_is_refused_with_a_message() -> void:
	var other: Dictionary = _identity.duplicate()
	other["version"] = "0.0.0-other"
	var joiner: ClientLink = _connect(other)
	await _until(func() -> bool: return not _closed.is_empty())
	var version: String = _identity["version"]
	assert_str(_closed[0]).contains("0.0.0-other").contains(version)
	assert_bool(joiner.client.has_map()).is_false()
	assert_bool(_host.world.has_player(2)).is_false()


func test_a_client_with_other_content_data_is_refused_with_a_message() -> void:
	var other: Dictionary = _identity.duplicate()
	other["content_hash"] = "not the same"
	var joiner: ClientLink = _connect(other)
	await _until(func() -> bool: return not _closed.is_empty())
	assert_str(_closed[0]).contains("content data")
	assert_bool(joiner.client.has_map()).is_false()
	assert_bool(_host.world.has_player(2)).is_false()


func test_a_refused_client_does_not_use_a_slot() -> void:
	_connect({"version": "0.0.0-other", "content_hash": ""})
	await _until(func() -> bool: return not _closed.is_empty())
	await _joined()
	assert_int(_host.world.player_in_slot(2).id).is_greater(0)


func test_a_fifth_player_is_told_the_game_is_full_and_nobody_stops() -> void:
	for client: int in 3:
		await _joined()
	var fifth: ClientLink = _connect()
	await _until(func() -> bool: return not _closed.is_empty())
	assert_str(_closed[0]).is_equal(HostLink.SESSION_FULL)
	assert_bool(fifth.client.has_map()).is_false()
	assert_bool(_host.has_free_slot()).is_false()


func test_a_disconnect_takes_the_character_off_the_map_and_frees_its_slot() -> void:
	var joiner: ClientLink = await _joined()
	var character: GameObject = _host.world.player_in_slot(2)
	joiner.close()
	_joiners.clear()
	await _until(func() -> bool: return character.map_id == GameObject.NO_MAP)
	assert_bool(_host.world.has_player(2)).is_true()
	assert_array(_own.objects.filter(func(entry: Dictionary) -> bool: return entry["id"] == character.id)).is_empty()
	var next: ClientLink = await _joined()
	assert_int(next.client.player_id).is_equal(character.id)


func test_a_character_whose_player_disconnected_is_still_saved() -> void:
	var joiner: ClientLink = await _joined()
	var character: GameObject = _host.world.player_in_slot(2)
	joiner.close()
	_joiners.clear()
	await _until(func() -> bool: return character.map_id == GameObject.NO_MAP)
	var saved: Variant = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_host.world, SAVED_AT)))
	assert_array(WorldSave.problems(saved, _content)).is_empty()
	assert_int(WorldSave.from_data(saved, _content).player_in_slot(2).id).is_equal(character.id)


func test_loading_sends_clients_away_with_a_message_and_they_can_join_again() -> void:
	var joiner: ClientLink = await _joined()
	var character: int = joiner.client.player_id
	var saved: Variant = JSON.parse_string(SaveFolder.text(WorldSave.to_data(_host.world, SAVED_AT)))
	_host.load_world(WorldSave.from_data(saved, _content))
	await _until(func() -> bool: return not _closed.is_empty())
	assert_str(_closed[0]).is_equal(HostLink.HOST_LOADED)
	_joiners.clear()
	var again: ClientLink = await _joined()
	assert_int(again.client.player_id).is_equal(character)


func test_when_the_host_leaves_clients_are_told() -> void:
	await _joined()
	_link.close()
	var joiner: ClientLink = _joiners[0]
	for frame: int in MAX_FRAMES:
		if not _closed.is_empty():
			break
		joiner.poll()
		await get_tree().process_frame
	assert_array(_closed).is_equal([ClientLink.HOST_LEFT])


func test_a_port_in_use_is_reported_not_stopped_on() -> void:
	assert_int(HostLink.new(_host, _identity).open(PORT)).is_not_equal(OK)


func test_an_address_that_cannot_be_used_is_reported_not_stopped_on() -> void:
	var joiner: ClientLink = ClientLink.new()
	assert_int(joiner.open("no.such.host.invalid", PORT, _identity)).is_not_equal(OK)


func test_a_generated_map_reaches_a_joiner_whole() -> void:
	var world: GameWorld = NewGame.generated(_content)
	_host.load_world(world)
	var joiner: ClientLink = _connect()
	await _until(func() -> bool: return joiner.client.has_map())
	assert_array(joiner.client.map_terrain).is_equal(world.start_map().terrain)
	assert_int(joiner.client.objects.size()).is_equal(world.start_map().objects.size())
