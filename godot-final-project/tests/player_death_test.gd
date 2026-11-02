extends GdUnitTestSuite
# Checks that a player who dies wakes up on their fixed spot, whole and ready, and that the fight is over
# Covers: Requirements/Death#Player Death
# Covers: Requirements/Death#Defeat and Drops
# Covers: Requirements/Turn Rules#Next Turn
# Covers: Requirements/Turn Rules#Multiplayer and Defeat

const SECOND_MAP: int = 2
const FAR_TILE: Vector2i = Vector2i(5, 5)
const MORE_THAN_ANY_HP: int = 1000

var _host: GameHost
var _world: GameWorld
var _client: GameClient
var _player: GameObject


# Starts every test with one client whose player stands far from the fixed spot
func before_test() -> void:
	_host = GameHost.new(NewGame.start())
	_world = _host.world
	_client = GameClient.new()
	_host.join(_client)
	_player = _world.player_in_slot(1)
	_world.move(_player, _player.place.at_tile(FAR_TILE))


# Deals every Actor whose turn starts more damage than it has HP
class DeadlyTurns:
	extends EventListener


	func react(event: GameEvent, context: ActionContext) -> void:
		context.raise(event.object, HealthTag.DAMAGED, {"amount": MORE_THAN_ANY_HP}, null)


# Deals a character more damage than it has HP and returns what clients are told
func _kill(character: GameObject) -> Array[Dictionary]:
	var context: ActionContext = ActionContext.new(_world)
	context.raise(character, HealthTag.DAMAGED, {"amount": MORE_THAN_ANY_HP}, null)
	context.run()
	return context.results


# Deals a character more damage than it has HP and sends clients what they are told
func _kill_and_tell(character: GameObject) -> void:
	_host.call("_tell_results", _kill(character))


func _hp(character: GameObject) -> int:
	var health: HealthTag = character.tag(HealthTag.NAME)
	return health.hp


func _actor(character: GameObject) -> ActorTag:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	return actor


func _start_tile(slot: int) -> Vector2i:
	return NewGame.start_tile(_world.start_map(), slot)


func _types(results: Array[Dictionary]) -> Array[String]:
	var types: Array[String] = []
	for result: Dictionary in results:
		var result_type: String = result["type"]
		types.append(result_type)
	return types


func test_a_player_who_dies_wakes_on_their_fixed_spot() -> void:
	_kill(_player)
	assert_int(_player.map_id).is_equal(GameWorld.START_MAP)
	assert_object(_player.tile).is_equal(_start_tile(1))


func test_a_player_who_dies_stays_in_the_world_and_their_slot() -> void:
	_kill(_player)
	assert_bool(_world.has_object(_player.id)).is_true()
	assert_object(_world.player_in_slot(1)).is_same(_player)


func test_a_player_who_dies_wakes_with_full_hp() -> void:
	_kill(_player)
	assert_int(_hp(_player)).is_equal(Stats.max_hp(_player))


func test_a_player_who_dies_can_act_at_once() -> void:
	_actor(_player).next_turn = 300.0
	_kill(_player)
	assert_float(_actor(_player).next_turn).is_equal(0.0)


func test_death_clears_the_queued_action() -> void:
	_actor(_player).controller.action = WaitAction.new()
	_kill(_player)
	assert_object(_actor(_player).controller.action).is_null()


func test_a_client_hears_it_is_ready_after_waking() -> void:
	_client.player_ready = false
	_kill_and_tell(_player)
	assert_bool(_client.player_ready).is_true()


func test_a_client_sees_its_player_whole_on_the_fixed_spot_on_the_same_map() -> void:
	_kill_and_tell(_player)
	assert_object(_client.player_tile()).is_equal(_start_tile(1))
	assert_int(_client.player_entry()["hp"]).is_equal(Stats.max_hp(_player))


func test_a_player_who_dies_on_another_map_wakes_on_the_start_map() -> void:
	_world.move(_player, Place.on_map(SECOND_MAP, FAR_TILE, _player.location))
	_client.receive_map(_world.snapshot_for(_player))
	_kill_and_tell(_player)
	assert_int(_player.map_id).is_equal(GameWorld.START_MAP)
	assert_int(_client.map_id).is_equal(GameWorld.START_MAP)
	assert_object(_client.player_tile()).is_equal(_start_tile(1))
	assert_int(_client.player_entry()["hp"]).is_equal(Stats.max_hp(_player))


func test_players_on_the_map_left_see_the_player_go_and_those_on_the_start_map_arrive() -> void:
	var watcher_client: GameClient = GameClient.new()
	_host.join(watcher_client)
	var watcher: GameObject = _world.player_in_slot(2)
	_world.move(_player, Place.on_map(SECOND_MAP, FAR_TILE, _player.location))
	var third_client: GameClient = GameClient.new()
	_host.join(third_client)
	var third: GameObject = _world.player_in_slot(3)
	_world.move(third, Place.on_map(SECOND_MAP, FAR_TILE, third.location))
	third_client.receive_map(_world.snapshot_for(third))
	_client.receive_map(_world.snapshot_for(_player))
	watcher_client.receive_map(_world.snapshot_for(watcher))

	_kill_and_tell(_player)
	var ids_left_behind: Array = third_client.objects.map(func(entry: Dictionary) -> int: return entry["id"])
	var ids_where_it_woke: Array = watcher_client.objects.map(func(entry: Dictionary) -> int: return entry["id"])
	assert_bool(ids_left_behind.has(_player.id)).is_false()
	assert_bool(ids_where_it_woke.has(_player.id)).is_true()


func test_each_slot_has_its_own_fixed_spot() -> void:
	_host.join(GameClient.new())
	var second: GameObject = _world.player_in_slot(2)
	_world.move(second, second.place.at_tile(FAR_TILE))
	_kill(second)
	assert_object(second.tile).is_equal(_start_tile(2))


func test_a_player_can_die_twice() -> void:
	_kill(_player)
	_world.move(_player, _player.place.at_tile(FAR_TILE))
	_kill(_player)
	assert_object(_player.tile).is_equal(_start_tile(1))
	assert_int(_hp(_player)).is_equal(Stats.max_hp(_player))


func test_a_player_who_dies_on_the_fixed_spot_stays_there_whole() -> void:
	_world.move(_player, _player.place.at_tile(_start_tile(1)))
	_kill(_player)
	assert_object(_player.tile).is_equal(_start_tile(1))
	assert_int(_hp(_player)).is_equal(Stats.max_hp(_player))


func test_a_blow_from_an_enemy_turn_kills_a_player_and_the_client_can_act() -> void:
	var slime: GameObject = _world.builder.build("slime")
	_world.place(slime, GameWorld.START_MAP, FAR_TILE + Vector2i.RIGHT)
	var health: HealthTag = _player.tag(HealthTag.NAME)
	health.hp = 1
	_world.rng.seed = 7
	for _turn: int in 100:
		if _player.tile != FAR_TILE:
			break
		_client.send_action({"type": "click", "button": "left", "tile": FAR_TILE, "focus": 0})
		_host.advance(0.2)
	assert_object(_player.tile).is_equal(_start_tile(1))
	assert_int(_hp(_player)).is_equal(Stats.max_hp(_player))
	assert_bool(_client.player_ready).is_true()


func test_a_dead_players_action_does_not_run_when_their_turn_start_kills_them() -> void:
	var turns: TurnCycle = TurnCycle.new(_world)
	var action: TestActions.Scripted = TestActions.Scripted.new()
	_world.subscribe(ActorTag.TURN_STARTED, DeadlyTurns.new())
	turns.set_action(_player, action)
	turns.advance(0.0)
	assert_int(action.steps_taken).is_equal(0)
	assert_object(_player.tile).is_equal(_start_tile(1))
	assert_float(_actor(_player).next_turn).is_equal(0.0)


func test_a_defeated_npc_still_leaves_the_game() -> void:
	var enemy: GameObject = _world.start_map().objects[1]
	var results: Array[Dictionary] = _kill(enemy)
	assert_bool(_world.has_object(enemy.id)).is_false()
	assert_array(_types(results)).contains(["removed"])


func test_a_save_after_a_death_loads_with_the_player_on_the_fixed_spot() -> void:
	_kill(_player)
	var data: Dictionary = WorldSave.to_data(_world, "2026-11-02 12:00:00")
	var content: Dictionary = ContentFile.load_folder(ContentFile.FOLDER)
	var loaded: GameWorld = WorldSave.from_data(JSON.parse_string(JSON.stringify(data)), content)
	assert_object(loaded.player_in_slot(1).tile).is_equal(_start_tile(1))


func test_a_player_wakes_beside_their_spot_if_an_enemy_stands_on_it() -> void:
	var slime: GameObject = _world.builder.build("slime")
	_world.place(slime, GameWorld.START_MAP, _start_tile(1))
	_kill(_player)
	assert_object(_player.tile).is_not_equal(_start_tile(1))
	assert_int(Pathfinding.tiles_apart(_player.tile, _start_tile(1))).is_equal(1)


func test_a_player_does_not_wake_on_an_exit() -> void:
	var map: GameMap = _world.start_map()
	var slime: GameObject = _world.builder.build("slime")
	_world.place(slime, GameWorld.START_MAP, _start_tile(1))
	for object: GameObject in map.objects:
		if object.works(MapExitTag.NAME):
			_world.move(object, object.place.at_tile(_start_tile(1) + Vector2i(-1, -1)))
	_kill(_player)
	assert_object(MapExits.exit_at(map, _player.tile)).is_null()
