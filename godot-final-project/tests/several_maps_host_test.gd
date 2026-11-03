extends GdUnitTestSuite
# Checks that each client sees only its own player's map, and hears only what happens there
# Covers: Requirements/Multiplayer#Shared World
# Covers: Requirements/Multiplayer#Joining
# Covers: Requirements/World#Entering and Leaving Maps
# Covers: Requirements/Turn Rules#Multiplayer and Defeat

const STEP_RIGHT: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const ONE_TURN_SECONDS: float = 0.2
const SECOND_MAP: int = 2
const MAX_SEEDS: int = 1000

var _host: GameHost
var _first: GameClient
var _second: GameClient
var _exit_tile: Vector2i


# Starts every test with two clients on the start map
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_first = _joined_client()
	_second = _joined_client()
	for object: GameObject in _host.world.start_map().objects:
		if object.has_tag(MapExitTag.NAME):
			_exit_tile = object.tile


# Returns a client that has joined the host
func _joined_client() -> GameClient:
	var client: GameClient = GameClient.new()
	_host.join(client)
	return client


# Returns the character in a slot
func _character(slot: int) -> GameObject:
	return _host.world.player_in_slot(slot)


# Sets the Next Turn of a character
func _set_next_turn(character: GameObject, ticks: float) -> void:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	actor.next_turn = ticks


# Takes a client's player through the exit and lets it finish paying
func _take_exit(client: GameClient, slot: int) -> void:
	_host.world.move(_character(slot), _character(slot).place.at_tile(_exit_tile + Vector2i.LEFT))
	client.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)


# Queues a step through the exit for a character, to happen when time next passes
func _queue_exit(client: GameClient, slot: int) -> void:
	_host.world.move(_character(slot), _character(slot).place.at_tile(_exit_tile + Vector2i.LEFT))
	_set_next_turn(_character(slot), 100.0)
	client.send_action(STEP_RIGHT)


# Returns the ids of the objects a client knows
func _ids(client: GameClient) -> Array[int]:
	var ids: Array[int] = []
	for entry: Dictionary in client.objects:
		var id: int = entry["id"]
		ids.append(id)
	return ids


# Sets the world's random numbers so the next attack on a target deals damage
func _make_next_attack_hit(attacker: GameObject, target: GameObject) -> void:
	for attempt: int in MAX_SEEDS:
		_host.world.rng.seed = attempt
		var state: int = _host.world.rng.state
		var attack: Dictionary = AttackRules.attack(attacker, target, _host.world.rng)
		var damage: int = attack["damage"]
		_host.world.rng.state = state
		if damage > 0:
			return
	assert(false, "No seed made the attack hit")


func test_a_client_is_told_the_map_its_player_reaches() -> void:
	_take_exit(_second, 2)
	assert_int(_second.map_id).is_equal(SECOND_MAP)
	assert_str(_second.map_biome).is_equal(_host.world.map_with_id(SECOND_MAP).biome)
	assert_object(_second.player_tile()).is_equal(_character(2).tile)


func test_a_client_knows_only_what_is_on_its_own_map() -> void:
	_take_exit(_second, 2)
	assert_array(_ids(_second)).not_contains([_first.player_id])
	assert_array(_ids(_first)).not_contains([_second.player_id])
	assert_int(_first.map_id).is_equal(GameWorld.START_MAP)


func test_players_on_two_maps_each_keep_walking() -> void:
	_take_exit(_second, 2)
	var first_start: Vector2i = _first.player_tile()
	var second_start: Vector2i = _second.player_tile()
	_first.send_action(STEP_RIGHT)
	_second.send_action(STEP_RIGHT)
	assert_object(_first.player_tile()).is_equal(first_start + Vector2i.RIGHT)
	assert_object(_second.player_tile()).is_equal(second_start + Vector2i.RIGHT)


func test_a_client_on_another_map_hears_nothing_from_this_one() -> void:
	_take_exit(_second, 2)
	var heard: Array[int] = []
	_second.object_moved.connect(heard.append)
	_first.send_action(STEP_RIGHT)
	assert_array(heard).is_empty()


func test_each_client_is_still_told_when_its_turn_comes() -> void:
	_take_exit(_second, 2)
	_first.send_action(STEP_RIGHT)
	_second.send_action(STEP_RIGHT)
	_host.advance(ONE_TURN_SECONDS)
	assert_bool(_first.player_ready).is_true()
	assert_bool(_second.player_ready).is_true()


func test_clients_on_the_map_left_see_the_player_go() -> void:
	var removed: Array[int] = []
	_first.object_removed.connect(removed.append)
	_take_exit(_second, 2)
	assert_array(removed).is_equal([_second.player_id])


func test_clients_on_the_map_reached_see_the_player_arrive_as_they_see_them() -> void:
	_take_exit(_second, 2)
	var added: Array[int] = []
	_second.object_added.connect(added.append)
	_take_exit(_first, 1)
	assert_array(added).is_equal([_first.player_id])
	assert_int(_second.object_at(_second.tile_of(_first.player_id))["seen_as"]).is_equal(Relations.Seen.FRIENDLY)


func test_two_players_arriving_on_one_tick_are_each_known_once() -> void:
	_queue_exit(_first, 1)
	_queue_exit(_second, 2)
	_host.advance(ONE_TURN_SECONDS)
	assert_int(_ids(_first).count(_second.player_id)).is_equal(1)
	assert_int(_ids(_second).count(_first.player_id)).is_equal(1)
	assert_int(_ids(_first).size()).is_equal(_host.world.map_with_id(SECOND_MAP).objects.size())


func test_a_player_arriving_just_before_an_enemy_falls_hears_it_fall() -> void:
	var enemy: GameObject = null
	for object: GameObject in _host.world.map_with_id(SECOND_MAP).objects:
		if object.has_tag(HealthTag.NAME):
			enemy = object
	var health: HealthTag = enemy.tag(HealthTag.NAME)
	health.hp = 1
	_take_exit(_second, 2)
	_host.world.move(_character(2), _character(2).place.at_tile(enemy.tile + Vector2i.LEFT))
	_queue_exit(_first, 1)
	_set_next_turn(_character(2), 100.0)
	_make_next_attack_hit(_character(2), enemy)
	_second.send_action({"type": "click", "button": Interaction.LEFT, "tile": enemy.tile, "focus": enemy.id})
	_host.advance(ONE_TURN_SECONDS)
	assert_array(_ids(_first)).not_contains([enemy.id])
	assert_int(_first.map_id).is_equal(SECOND_MAP)


func test_a_client_joining_is_not_heard_on_another_map() -> void:
	_take_exit(_second, 2)
	var added: Array[int] = []
	_second.object_added.connect(added.append)
	var third: GameClient = _joined_client()
	assert_array(added).is_empty()
	assert_array(_ids(_first)).contains([third.player_id])
