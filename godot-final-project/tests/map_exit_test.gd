extends GdUnitTestSuite
# Checks the second map and the exits between it and the start map
# Covers: Requirements/World#Map Properties
# Covers: Requirements/World#Map Sizes
# Covers: Requirements/World#Entering and Leaving Maps
# Covers: Requirements/Turn Rules#Next Turn
# Covers: Requirements/Teams#Tiles
# Covers: Requirements/Objects#Location

const STEP_RIGHT: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const STEP_LEFT: Dictionary = {"type": "move", "direction": Vector2i(-1, 0)}
const SECOND_MAP: int = 2

var _world: GameWorld
var _player: GameObject
var _exit: GameObject


# Starts every test with the player one step left of the start map's exit
func before_test() -> void:
	_world = TestContent.world()
	_player = _world.player_in_slot(1)
	_exit = _exit_on(_world.start_map())
	_world.move(_player, _player.place.at_tile(_exit.tile + Vector2i.LEFT))


# Returns the one exit on a map
func _exit_on(map: GameMap) -> GameObject:
	var exits: Array[GameObject] = []
	for object: GameObject in map.objects:
		if object.has_tag(MapExitTag.NAME):
			exits.append(object)
	assert(exits.size() == 1, "Map %d has %d exits" % [map.id, exits.size()])
	return exits[0]


# Returns where an exit leads
func _exit_tag(exit: GameObject) -> MapExitTag:
	var tag: MapExitTag = exit.tag(MapExitTag.NAME)
	return tag


# Returns an exit entry's values with one changed
func _values_with(key: String, value: Variant) -> Dictionary:
	var values: Dictionary = {"map": 1.0, "tile": [1.0, 2.0]}
	values[key] = value
	return values


func test_a_new_game_has_a_second_wild_map() -> void:
	var second: GameMap = _world.map_with_id(SECOND_MAP)
	assert_int(second.size).is_equal(50)
	assert_str(second.biome).is_not_equal(_world.start_map().biome)


func test_the_start_map_has_one_exit_leading_to_the_second_map() -> void:
	assert_int(_exit_tag(_exit).map_id).is_equal(SECOND_MAP)
	assert_bool(_world.map_with_id(SECOND_MAP).is_inside(_exit_tag(_exit).tile)).is_true()


func test_the_second_map_has_an_exit_back_to_the_start_map() -> void:
	var back: GameObject = _exit_on(_world.map_with_id(SECOND_MAP))
	assert_int(_exit_tag(back).map_id).is_equal(GameWorld.START_MAP)
	assert_object(_exit_tag(back).tile).is_equal(_exit.tile)


func test_an_exit_is_fixed_to_its_tile() -> void:
	assert_int(_exit.location).is_equal(Location.Kind.FIXED)
	assert_bool(_exit.works(MapExitTag.NAME)).is_true()


func test_the_second_map_has_an_enemy_from_content_data() -> void:
	var enemies: int = 0
	for object: GameObject in _world.map_with_id(SECOND_MAP).objects:
		if object.has_tag(CharacterTag.NAME) and _world.relations.is_enemy(_player, object):
			enemies += 1
	assert_int(enemies).is_greater(0)


func test_stepping_onto_an_exit_moves_the_player_to_where_it_leads() -> void:
	TestActions.apply(_world, _player, STEP_RIGHT)
	assert_int(_player.map_id).is_equal(SECOND_MAP)
	assert_object(_player.tile).is_equal(_exit_tag(_exit).tile)
	assert_array(_world.map_with_id(SECOND_MAP).objects).contains([_player])
	assert_array(_world.start_map().objects).not_contains([_player])


func test_arriving_on_an_exit_does_not_take_it() -> void:
	TestActions.apply(_world, _player, STEP_RIGHT)
	TestActions.apply(_world, _player, STEP_RIGHT)
	assert_int(_player.map_id).is_equal(SECOND_MAP)


func test_stepping_back_onto_the_second_maps_exit_returns_to_the_start_map() -> void:
	TestActions.apply(_world, _player, STEP_RIGHT)
	TestActions.apply(_world, _player, STEP_RIGHT)
	TestActions.apply(_world, _player, STEP_LEFT)
	assert_int(_player.map_id).is_equal(GameWorld.START_MAP)
	assert_object(_player.tile).is_equal(_exit.tile)


func test_taking_an_exit_costs_the_one_turn_of_the_step_and_keeps_next_turn() -> void:
	var turns: TurnCycle = TurnCycle.new(_world)
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	turns.set_action(_player, ActionCatalog.make(STEP_RIGHT))
	turns.advance(0.0)
	assert_int(_player.map_id).is_equal(SECOND_MAP)
	assert_float(actor.next_turn).is_equal(100.0)


func test_an_enemy_on_the_far_side_blocks_the_exit() -> void:
	var enemy: GameObject = _world.start_map().objects[1]
	_world.move(enemy, Place.on_map(SECOND_MAP, _exit_tag(_exit).tile, enemy.location))
	assert_bool(TestActions.can_apply(_world, _player, STEP_RIGHT)).is_false()


func test_taking_an_exit_tells_the_player_the_new_map_as_they_see_it() -> void:
	var results: Array[Dictionary] = TestActions.apply(_world, _player, STEP_RIGHT)
	assert_str(results[0]["type"]).is_equal("changed_map")
	assert_int(results[0]["id"]).is_equal(_player.id)
	assert_bool(TestActions.hears(results[0], _player)).is_true()
	assert_int(results[0]["snapshot"]["map_id"]).is_equal(SECOND_MAP)


func test_a_step_is_told_to_the_players_on_its_map() -> void:
	_world.move(_player, _player.place.at_tile(Vector2i(1, 1)))
	var results: Array[Dictionary] = TestActions.apply(_world, _player, STEP_RIGHT)
	assert_bool(TestActions.hears(results[0], _player)).is_true()


func test_an_object_on_another_map_cannot_be_clicked() -> void:
	var enemy: GameObject = _world.start_map().objects[1]
	_world.move(_player, Place.on_map(SECOND_MAP, enemy.tile + Vector2i.LEFT, _player.location))
	var click: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": enemy.tile, "focus": enemy.id}
	assert_bool(TestActions.can_apply(_world, _player, click)).is_false()


func test_a_snapshot_tells_the_viewers_own_map() -> void:
	_world.move(_player, Place.on_map(SECOND_MAP, Vector2i(1, 1), _player.location))
	var snapshot: Dictionary = _world.snapshot_for(_player)
	assert_int(snapshot["map_id"]).is_equal(SECOND_MAP)
	assert_str(snapshot["biome"]).is_equal(_world.map_with_id(SECOND_MAP).biome)


# Returns what is wrong with the values of an exit in content data
func _exit_problems(values: Dictionary) -> Array[String]:
	return MapExitTag.VALUES.problems("an exit", values, false)


func test_exit_values_are_a_map_and_a_tile() -> void:
	assert_array(_exit_problems(_values_with("map", 2.0))).is_empty()


func test_an_exit_must_lead_to_a_map_a_new_game_has() -> void:
	assert_array(_exit_problems(_values_with("map", 9.0))) \
		.is_equal(["an exit's map must be a map a new game has"])


func test_an_exit_must_lead_to_a_tile_on_the_map() -> void:
	assert_array(_exit_problems(_values_with("tile", [50.0, 0.0]))) \
		.is_equal(["an exit's tile must be two whole numbers from 0 to 49"])
	assert_array(_exit_problems(_values_with("tile", [1.5, 0.0]))) \
		.is_equal(["an exit's tile must be two whole numbers from 0 to 49"])


func test_an_exit_needs_exactly_a_map_and_a_tile() -> void:
	assert_array(_exit_problems({"map": 1.0})).is_equal(["an exit needs the value tile"])


func test_exit_values_keep_their_shape() -> void:
	var values: Dictionary = {"map": 2.0, "tile": [3.0, 4.0]}
	assert_dict(MapExitTag.from_values(values).to_values()).is_equal(values)


func test_a_placement_must_name_a_map_a_new_game_has() -> void:
	var files: Dictionary = {"a.json": {
		"tags": [], "objects": [], "retired_ids": [],
		"new_game": [{"entry": "blob", "map": 3.0, "offset": [0.0, 0.0]}],
	}}
	assert_array(ContentShapeChecks.problems(files)).is_equal(["a.json, placement 0: there is no map 3.0"])
