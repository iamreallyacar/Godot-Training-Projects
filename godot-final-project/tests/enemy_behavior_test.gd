extends GdUnitTestSuite
# Checks that a computer-controlled character fights an Enemy beside it, through the same path as a player
# Covers: Requirements/NPC AI#Enemy Behavior
# Covers: Requirements/Teams#Fighting
# Covers: Requirements/Teams#Tiles
# Covers: Requirements/NPC AI#Sight

const ONE_TURN_SECONDS: float = 0.2
const WAIT: Dictionary = {"type": "click", "button": "left", "tile": Vector2i(10, 10), "focus": 0}
const PLAYER_TILE: Vector2i = Vector2i(10, 10)
const SLIME_SIGHT: int = 6

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject


# Starts every test with the player alone in a corner of the start map, away from the content's enemies
func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)
	_player = _world.player_in_slot(1)
	_world.move(_player, _player.place.at_tile(PLAYER_TILE))


# Puts a character of a group on the start map
func _place_character(group: StringName, tile: Vector2i) -> GameObject:
	var character: GameObject = _world.builder.build("slime")
	var actor: ActorTag = character.tag(ActorTag.NAME)
	actor.group = group
	_world.place(character, GameWorld.START_MAP, tile)
	return character


# Puts on the start map an Actor in a group that is not a character
func _place_plain_actor(group: StringName, tile: Vector2i) -> GameObject:
	var plain: GameObject = GameObject.new()
	plain.add_tag(AttributesTag.new({AttributesTag.SPD: 100}))
	plain.add_tag(ActorTag.new(group))
	_world.place(plain, GameWorld.START_MAP, tile)
	return plain


# Returns what a character decides
func _choice_of(character: GameObject) -> Action:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	var control: ComputerControl = actor.controller
	return control.choose(_world, character)


# Returns the results of attacks among some results
func _attacks_in(results: Array[Dictionary]) -> Array[Dictionary]:
	return results.filter(func(result: Dictionary) -> bool: return result["type"] == "attacked")


func test_a_character_beside_an_enemy_attacks_it() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	assert_bool(_choice_of(slime) is AttackAction).is_true()


func test_diagonally_is_beside() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(1, 1))
	assert_bool(_choice_of(slime) is AttackAction).is_true()


func test_a_character_two_tiles_away_does_not_attack_but_comes_closer() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(2, 0))
	assert_bool(_choice_of(slime) is MoveAction).is_true()


func test_a_character_does_not_attack_who_is_no_enemy() -> void:
	var neutral: GameObject = _place_character(Relations.DEFAULT_NEUTRAL, PLAYER_TILE + Vector2i.RIGHT)
	assert_bool(_choice_of(neutral) is WaitAction).is_true()


func test_a_friendly_character_fights_a_hostile_one() -> void:
	var friend: GameObject = _place_character(Relations.DEFAULT_FRIENDLY, Vector2i(30, 30))
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, Vector2i(31, 30))
	assert_bool(_choice_of(friend) is AttackAction).is_true()
	assert_bool(_choice_of(slime) is AttackAction).is_true()


func test_an_actor_that_is_no_character_only_waits() -> void:
	var plain: GameObject = _place_plain_actor(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	assert_bool(_choice_of(plain) is WaitAction).is_true()


func test_an_enemy_with_no_health_is_not_attacked() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, Vector2i(30, 30))
	_place_plain_actor(Relations.DEFAULT_FRIENDLY, Vector2i(31, 30))
	assert_bool(_choice_of(slime) is WaitAction).is_true()


func test_of_several_enemies_beside_it_a_character_attacks_the_lowest_id() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	var friend: GameObject = _place_character(Relations.DEFAULT_FRIENDLY, PLAYER_TILE + Vector2i(2, 1))
	assert_int(friend.id).is_greater(_player.id)
	var context: ActionContext = ActionContext.new(_world)
	_choice_of(slime).step(context, slime)
	assert_int(_attacks_in(context.results)[0]["target"]).is_equal(_player.id)


func test_an_attack_on_a_target_that_left_cannot_happen() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	var action: Action = _choice_of(slime)
	assert_bool(action.can_apply(_world, slime)).is_true()
	_world.move(_player, _player.place.at_tile(PLAYER_TILE + Vector2i.LEFT))
	assert_bool(action.can_apply(_world, slime)).is_false()


func test_an_attack_on_a_target_on_another_map_cannot_happen() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	var action: Action = _choice_of(slime)
	_world.move(_player, Place.on_map(2, PLAYER_TILE, _player.location))
	assert_bool(action.can_apply(_world, slime)).is_false()


func test_an_attack_on_a_removed_target_cannot_happen() -> void:
	var friend: GameObject = _place_character(Relations.DEFAULT_FRIENDLY, Vector2i(30, 30))
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, Vector2i(31, 30))
	var action: Action = _choice_of(slime)
	_world.remove(friend)
	assert_bool(action.can_apply(_world, slime)).is_false()


func test_a_ready_enemy_attacks_the_player_when_time_moves() -> void:
	_place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	_turns.set_action(_player, ActionCatalog.make(WAIT))
	var attacks: Array[Dictionary] = _attacks_in(_turns.advance(0.0))
	assert_int(attacks.size()).is_equal(1)
	assert_int(attacks[0]["target"]).is_equal(_player.id)


func test_an_attack_costs_the_enemy_one_turn() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	_turns.set_action(_player, ActionCatalog.make(WAIT))
	_turns.advance(0.0)
	var actor: ActorTag = slime.tag(ActorTag.NAME)
	assert_float(actor.next_turn).is_equal(100.0)


func test_an_enemy_attacks_once_for_each_turn_that_passes() -> void:
	_place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	var attacks: Array[Dictionary] = []
	for _turn: int in 3:
		_turns.set_action(_player, ActionCatalog.make(WAIT))
		attacks.append_array(_attacks_in(_turns.advance(ONE_TURN_SECONDS)))

	# It is ready before time starts, as a new Actor is, so it attacks once more than the player acted
	assert_int(attacks.size()).is_equal(4)


func test_no_attack_comes_while_the_player_gives_no_time() -> void:
	_place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	assert_array(_attacks_in(_turns.advance(ONE_TURN_SECONDS))).is_empty()


func test_a_click_and_an_enemy_turn_tell_clients_alike() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i.RIGHT)
	var click: Dictionary = {"type": "click", "button": "left", "tile": slime.tile, "focus": slime.id}
	var from_player: Array[Dictionary] = _attacks_in(TestActions.apply(_world, _player, click))
	var context: ActionContext = ActionContext.new(_world)
	_choice_of(slime).step(context, slime)
	var from_enemy: Array[Dictionary] = _attacks_in(context.results)
	assert_array(from_enemy[0].keys()).contains_exactly_in_any_order(from_player[0].keys())
	assert_bool(TestActions.hears(from_enemy[0], _player)).is_true()


# Takes one chosen step for a character
func _step(character: GameObject) -> void:
	var context: ActionContext = ActionContext.new(_world)
	var action: Action = _choice_of(character)
	if action.can_apply(_world, character):
		context.perform(action, character)


func _last_seen(character: GameObject) -> Place:
	var actor: ActorTag = character.tag(ActorTag.NAME)
	var control: ComputerControl = actor.controller
	return control.last_seen


func test_each_species_has_a_sight_range() -> void:
	assert_int(Stats.sight_range(_player)).is_greater(0)
	assert_int(Stats.sight_range(_world.builder.build("slime"))).is_greater(0)
	assert_int(Stats.sight_range(_world.builder.build("troll"))).is_greater(0)


func test_a_character_with_no_sight_range_fails() -> void:
	var plain: GameObject = _place_plain_actor(Relations.DEFAULT_HOSTILE, Vector2i(30, 30))
	await assert_error(func() -> void: Stats.sight_range(plain)) \
		.is_runtime_error("Assertion failed: Object %d has no sight range" % plain.id)


func test_a_character_sees_to_the_edge_of_its_circle_and_no_further() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(SLIME_SIGHT, 0))
	var too_far: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(SLIME_SIGHT + 1, 0))
	assert_bool(_choice_of(slime) is MoveAction).is_true()
	assert_bool(_choice_of(too_far) is WaitAction).is_true()


func test_sight_is_a_circle_and_not_a_square() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(SLIME_SIGHT, SLIME_SIGHT))
	assert_bool(_choice_of(slime) is WaitAction).is_true()


func test_a_chase_goes_towards_the_enemy() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(4, 0))
	_step(slime)
	assert_vector(slime.tile).is_equal(PLAYER_TILE + Vector2i(3, 0))


func test_a_chase_ends_in_an_attack() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(4, 0))
	for _turn: int in 3:
		_step(slime)
	assert_bool(_choice_of(slime) is AttackAction).is_true()


func test_a_chase_costs_a_turn_each_step() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(4, 0))
	_turns.set_action(_player, ActionCatalog.make(WAIT))
	_turns.advance(0.0)
	assert_vector(slime.tile).is_equal(PLAYER_TILE + Vector2i(3, 0))
	var actor: ActorTag = slime.tag(ActorTag.NAME)
	assert_float(actor.next_turn).is_equal(100.0)


func test_a_chase_goes_around_what_blocks_it() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(4, 0))
	var map: GameMap = _world.start_map()
	for y: int in range(-1, 2):
		map.set_ground(PLAYER_TILE + Vector2i(3, y), Terrain.Ground.WATER)
	for _turn: int in 5:
		_step(slime)
	assert_int(Pathfinding.tiles_apart(slime.tile, _player.tile)).is_equal(1)


func test_a_character_goes_for_the_nearest_enemy_it_sees() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, Vector2i(30, 30))
	var near: GameObject = _place_character(Relations.DEFAULT_FRIENDLY, Vector2i(33, 30))
	_world.move(_player, _player.place.at_tile(Vector2i(30, 25)))
	_step(slime)
	assert_vector(slime.tile).is_equal(Vector2i(31, 30))
	assert_int(near.id).is_greater(_player.id)


func test_a_character_that_loses_sight_walks_to_where_it_last_saw_the_enemy() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(SLIME_SIGHT, 0))
	_step(slime)
	_world.move(_player, _player.place.at_tile(Vector2i(45, 45)))
	for _turn: int in SLIME_SIGHT - 1:
		_step(slime)
	assert_vector(slime.tile).is_equal(PLAYER_TILE)


func test_a_character_that_reaches_the_tile_and_sees_nothing_stops() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(2, 0))
	_step(slime)
	_world.move(_player, _player.place.at_tile(Vector2i(45, 45)))
	_step(slime)
	_step(slime)
	assert_object(_last_seen(slime)).is_null()
	assert_bool(_choice_of(slime) is WaitAction).is_true()


func test_a_character_that_sees_the_enemy_again_picks_up_the_chase() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(3, 0))
	_step(slime)
	_world.move(_player, _player.place.at_tile(Vector2i(45, 45)))
	_step(slime)
	_world.move(_player, _player.place.at_tile(slime.tile + Vector2i(0, 3)))
	_step(slime)
	assert_vector(_last_seen(slime).tile).is_equal(_player.tile)


func test_a_character_that_cannot_get_to_the_tile_stops_chasing() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(2, 0))
	_step(slime)
	_world.move(_player, _player.place.at_tile(Vector2i(45, 45)))
	_world.start_map().set_ground(PLAYER_TILE, Terrain.Ground.WATER)
	_step(slime)
	assert_object(_last_seen(slime)).is_null()


func test_an_enemy_on_another_map_ends_the_chase_there() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(2, 0))
	_step(slime)
	_world.move(slime, Place.on_map(2, Vector2i(40, 40), slime.location))
	assert_bool(_choice_of(slime) is WaitAction).is_true()
	assert_object(_last_seen(slime)).is_null()


func test_a_chase_does_not_take_an_exit() -> void:
	var trail: GameObject = _world.builder.build("trail_to_forest")
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(2, 0))
	_world.place(trail, GameWorld.START_MAP, PLAYER_TILE)
	_step(slime)
	_world.move(_player, _player.place.at_tile(Vector2i(45, 45)))
	for _turn: int in 4:
		_step(slime)
	assert_int(slime.map_id).is_equal(GameWorld.START_MAP)
	assert_int(Pathfinding.tiles_apart(slime.tile, PLAYER_TILE)).is_equal(1)


func test_two_hostile_characters_cannot_share_a_tile() -> void:
	var first: GameObject = _place_character(Relations.DEFAULT_HOSTILE, Vector2i(30, 30))
	_place_character(Relations.DEFAULT_HOSTILE, Vector2i(31, 30))
	assert_bool(MoveAction.can_enter(_world, first, Vector2i(31, 30))).is_false()


func test_a_friendly_character_can_share_a_tile_with_a_player() -> void:
	var friend: GameObject = _place_character(Relations.DEFAULT_FRIENDLY, PLAYER_TILE + Vector2i.RIGHT)
	assert_bool(MoveAction.can_enter(_world, friend, PLAYER_TILE)).is_true()


func test_a_player_can_flee_and_the_chaser_follows() -> void:
	var slime: GameObject = _place_character(Relations.DEFAULT_HOSTILE, PLAYER_TILE + Vector2i(2, 0))
	for _turn: int in 3:
		_turns.set_action(_player, MoveAction.new(Vector2i.LEFT))
		_turns.advance(ONE_TURN_SECONDS)
	assert_int(Pathfinding.tiles_apart(slime.tile, _player.tile)).is_less_equal(SLIME_SIGHT)
	assert_int(slime.tile.x).is_less(PLAYER_TILE.x + 2)
