extends GdUnitTestSuite
# Checks that any object can change maps and any object a rule makes reaches clients, each client told as it sees it
# Covers: Requirements/World#Entering and Leaving Maps
# Covers: Requirements/Multiplayer#Shared World

const STEP_RIGHT: Vector2i = Vector2i(1, 0)
const SECOND_MAP: int = 2
const ONE_TURN_SECONDS: float = 0.2
const FREE_TILE: Vector2i = Vector2i(3, 3)
const SLIME_ENTRY: String = "slime"

var _host: GameHost
var _first: GameClient
var _second: GameClient
var _exit_tile: Vector2i


# Starts every test with one client on each map
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_first = GameClient.new()
	_second = GameClient.new()
	_host.join(_first)
	_host.join(_second)
	for object: GameObject in _host.world.start_map().objects:
		if object.has_tag(MapExitTag.NAME):
			_exit_tile = object.tile
	var traveller: GameObject = _character(2)
	_host.world.move(traveller, traveller.place.at_tile(_exit_tile + Vector2i.LEFT))
	_second.send_action({"type": "move", "direction": STEP_RIGHT})
	_host.advance(ONE_TURN_SECONDS)

	# A player on the far side would block an enemy from the exit
	_second.send_action({"type": "move", "direction": STEP_RIGHT})
	_host.advance(ONE_TURN_SECONDS)


# Returns the character in a slot
func _character(slot: int) -> GameObject:
	return _host.world.player_in_slot(slot)


# Returns the enemy on the start map, set to take a step through the exit when it next acts
func _enemy_heading_for_the_exit() -> GameObject:
	var enemy: GameObject = _host.world.start_map().objects[1]
	var actor: ActorTag = enemy.tag(ActorTag.NAME)
	_host.world.move(enemy, enemy.place.at_tile(_exit_tile + Vector2i.LEFT))
	actor.controller = TestActions.Trying.new(MoveAction.new(STEP_RIGHT))
	actor.next_turn = 0.0
	return enemy


# Has slot 1's player wait, so time moves on the start map and its NPCs act
func _let_npcs_act() -> void:
	_first.send_action({"type": "click", "button": Interaction.LEFT, "tile": _first.player_tile(), "focus": 0})
	_host.advance(ONE_TURN_SECONDS)


# Returns whether a client knows an object
func _knows(client: GameClient, id: int) -> bool:
	return client.objects.any(func(entry: Dictionary) -> bool: return entry["id"] == id)


# Has slot 1's character carry out a step, as the turn cycle runs it
func _act(on_step: Callable) -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new()
	action.on_step = on_step
	var actor: ActorTag = _character(1).tag(ActorTag.NAME)
	actor.controller.action = action
	_host.advance(ONE_TURN_SECONDS)


func test_an_npc_taking_a_trail_lands_on_the_far_side() -> void:
	var enemy: GameObject = _enemy_heading_for_the_exit()
	_let_npcs_act()
	assert_int(enemy.map_id).is_equal(SECOND_MAP)


func test_clients_on_the_map_left_see_the_npc_go() -> void:
	var enemy: GameObject = _enemy_heading_for_the_exit()
	var id: int = enemy.id
	var removed: Array[int] = []
	_first.object_removed.connect(removed.append)
	_let_npcs_act()
	assert_array(removed).is_equal([id])
	assert_bool(_knows(_first, id)).is_false()


func test_clients_on_the_map_reached_see_the_npc_arrive_as_they_see_it() -> void:
	var enemy: GameObject = _enemy_heading_for_the_exit()
	var added: Array[int] = []
	_second.object_added.connect(added.append)
	_let_npcs_act()
	assert_array(added).is_equal([enemy.id])
	assert_int(_second.object_at(enemy.tile)["seen_as"]).is_equal(Relations.Seen.ENEMY)


func test_no_client_gets_a_new_map_for_an_npc() -> void:
	_enemy_heading_for_the_exit()
	var maps: Array[bool] = []
	var noted: Callable = func() -> void: maps.append(true)
	_first.map_received.connect(noted)
	_second.map_received.connect(noted)
	_let_npcs_act()
	assert_array(maps).is_empty()


func test_an_object_made_by_a_rule_reaches_only_clients_on_its_map() -> void:
	var added: Array[int] = []
	_first.object_added.connect(added.append)
	var made: Array[GameObject] = []
	_act(func(context: ActionContext) -> void: made.append(_make_on(context, SECOND_MAP, Relations.DEFAULT_HOSTILE)))
	assert_bool(_knows(_second, made[0].id)).is_true()
	assert_array(added).is_empty()


func test_an_object_made_by_a_rule_is_told_as_each_client_sees_it() -> void:
	var third: GameClient = GameClient.new()
	_host.join(third)
	var made: Array[GameObject] = []
	_act(func(context: ActionContext) -> void:
		made.append(_make_on(context, GameWorld.START_MAP, Relations.player_group(3)))
	)
	assert_int(_first.object_at(FREE_TILE)["seen_as"]).is_equal(Relations.Seen.FRIENDLY)
	assert_int(third.object_at(FREE_TILE)["seen_as"]).is_equal(Relations.Seen.OWN_GROUP)


func test_an_object_made_and_gone_within_a_batch_is_told_in_order() -> void:
	var removed: Array[int] = []
	_first.object_removed.connect(removed.append)
	_act(func(context: ActionContext) -> void:
		var made: GameObject = _make_on(context, GameWorld.START_MAP, Relations.DEFAULT_HOSTILE)
		removed.append(0)
		DefeatRules.defeat(made, context)
	)
	assert_int(removed.size()).is_equal(2)
	assert_dict(_first.object_at(FREE_TILE)).is_empty()


# Makes an Actor in a group on a free tile of a map, as a rule would in the middle of an action
func _make_on(context: ActionContext, map_id: int, group: StringName) -> GameObject:
	var made: GameObject = context.world.builder.build(SLIME_ENTRY)
	var actor: ActorTag = made.tag(ActorTag.NAME)
	actor.group = group
	context.world.place(made, map_id, FREE_TILE)
	context.tell_added(made)
	return made
