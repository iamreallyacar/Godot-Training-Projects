extends GdUnitTestSuite
# Checks that a right click on an Enemy chases it and fights it until the fight is over
# Covers: Requirements/Auto Combat#Auto Combat
# Covers: Requirements/Auto Combat#Auto Combat Preferences
# Covers: Requirements/Turn Rules#Player Actions Over Several Turns
# Covers: Requirements/Controls#Pathfinding
# Covers: Requirements/Objects#Click Resolution

const PLAYER_TILE: Vector2i = Vector2i(10, 10)
const ONE_TURN_SECONDS: float = 0.2
const MOST_TURNS: int = 200
const FAR_TILE: Vector2i = Vector2i(40, 40)

var _world: GameWorld
var _turns: TurnCycle
var _player: GameObject
var _control: Controller


# Starts every test with the player alone on open ground
func before_test() -> void:
	_world = TestContent.world()
	_turns = TurnCycle.new(_world)
	TestActions.remove_npcs(_world)
	_player = _world.player_in_slot(1)
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	_control = actor.controller
	_world.move(_player, _player.place.at_tile(PLAYER_TILE))


# Puts an enemy on a tile that does nothing of its own, so only the player's action moves things
func _enemy_at(tile: Vector2i) -> GameObject:
	var enemy: GameObject = _world.builder.build("slime")
	var actor: ActorTag = enemy.tag(ActorTag.NAME)
	actor.controller = StandingStill.new()
	_world.place(enemy, GameWorld.START_MAP, tile)
	return enemy


# An Actor that only waits
class StandingStill:
	extends Controller


	func next_action(_world: GameWorld, _actor: GameObject) -> Action:
		return WaitAction.new()


func _right_click(target: GameObject) -> void:
	var click: Dictionary = {"type": "click", "button": Interaction.RIGHT, "tile": target.tile, "focus": target.id}
	_turns.set_action(_player, ActionCatalog.make(click))


func _attacks_in(results: Array[Dictionary]) -> Array[Dictionary]:
	return results.filter(func(result: Dictionary) -> bool: return result["type"] == "attacked" and result["id"] == _player.id)


# Lets turns pass until the player has no action left, and returns what clients heard
func _until_over() -> Array[Dictionary]:
	var results: Array[Dictionary] = []
	for _turn: int in MOST_TURNS:
		results.append_array(_turns.advance(ONE_TURN_SECONDS))
		if _control.action == null:
			return results
	assert_bool(false).override_failure_message("Auto Combat did not end").is_true()
	return results


func test_a_right_click_on_an_enemy_offers_auto_combat() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i.RIGHT)
	var click: Click = Click.read(_world, _player, Interaction.RIGHT, enemy.tile, enemy.id)
	assert_object(InteractionCatalog.chosen(click)).is_same(InteractionCatalog.find(AutoCombatInteraction.NAME))


func test_a_right_click_on_an_empty_tile_does_nothing() -> void:
	var click: Dictionary = {"type": "click", "button": Interaction.RIGHT, "tile": PLAYER_TILE + Vector2i.RIGHT, "focus": 0}
	assert_bool(ActionCatalog.make(click).can_apply(_world, _player)).is_false()


func test_a_neighbour_is_attacked_until_it_is_defeated() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i.RIGHT)
	_right_click(enemy)
	var attacks: Array[Dictionary] = _attacks_in(_until_over())
	assert_bool(_world.has_object(enemy.id)).is_false()
	assert_int(attacks.size()).is_greater(0)


func test_a_far_target_is_chased_and_then_attacked() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(4, 0))
	_right_click(enemy)
	var attacks: Array[Dictionary] = _attacks_in(_until_over())
	assert_int(attacks.size()).is_greater(0)
	assert_bool(_world.has_object(enemy.id)).is_false()
	assert_int(Pathfinding.tiles_apart(_player.tile, PLAYER_TILE + Vector2i(4, 0))).is_equal(1)


func test_each_step_and_each_attack_costs_one_turn() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(2, 0))
	_right_click(enemy)
	_turns.advance(0.0)
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	assert_float(actor.next_turn).is_equal(100.0)
	assert_vector(_player.tile).is_equal(PLAYER_TILE + Vector2i.RIGHT)
	_turns.advance(ONE_TURN_SECONDS)
	assert_float(actor.next_turn).is_equal(100.0)


func test_it_follows_a_target_that_moves() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(3, 0))
	_right_click(enemy)
	_turns.advance(0.0)
	_world.move(enemy, enemy.place.at_tile(PLAYER_TILE + Vector2i(1, 5)))
	for _turn: int in 4:
		_turns.advance(ONE_TURN_SECONDS)
	assert_int(Pathfinding.tiles_apart(_player.tile, enemy.tile)).is_equal(1)


func test_a_target_out_of_sight_is_followed_to_where_it_was_seen_and_no_further() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(3, 0))
	_right_click(enemy)
	_turns.advance(0.0)
	_world.move(enemy, enemy.place.at_tile(FAR_TILE))
	_until_over()
	assert_vector(_player.tile).is_equal(PLAYER_TILE + Vector2i(3, 0))


func test_a_target_that_leaves_the_map_is_followed_to_where_it_was_seen() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(3, 0))
	_right_click(enemy)
	_turns.advance(0.0)
	_world.move(enemy, Place.on_map(2, PLAYER_TILE, enemy.location))
	_until_over()
	assert_vector(_player.tile).is_equal(PLAYER_TILE + Vector2i(3, 0))


func test_a_chase_stops_at_no_cost_when_it_cannot_get_closer() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(3, 0))
	var map: GameMap = _world.start_map()
	for y: int in GameWorld.WILD_MAP_SIZE:
		map.set_ground(Vector2i(PLAYER_TILE.x + 1, y), Terrain.Ground.WATER)
	_right_click(enemy)
	_turns.advance(0.0)
	var actor: ActorTag = _player.tag(ActorTag.NAME)
	assert_object(_control.action).is_null()
	assert_float(actor.next_turn).is_equal(0.0)
	assert_vector(_player.tile).is_equal(PLAYER_TILE)


func test_a_left_click_interrupts_auto_combat() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i(4, 0))
	_right_click(enemy)
	_turns.advance(0.0)
	var click: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": PLAYER_TILE + Vector2i(-3, 0), "focus": 0}
	_turns.set_action(_player, ActionCatalog.make(click))
	assert_array(_attacks_in(_until_over())).is_empty()
	assert_vector(_player.tile).is_equal(PLAYER_TILE + Vector2i(-3, 0))


func test_a_step_by_key_interrupts_auto_combat() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i.RIGHT)
	_right_click(enemy)
	_turns.advance(0.0)
	_turns.set_action(_player, ActionCatalog.make({"type": "move", "direction": Vector2i.LEFT}))
	_turns.advance(ONE_TURN_SECONDS)
	assert_vector(_player.tile).is_equal(PLAYER_TILE + Vector2i.LEFT)
	assert_object(_control.action).is_null()


func test_death_stops_auto_combat() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i.RIGHT)
	_right_click(enemy)
	_turns.advance(0.0)
	var context: ActionContext = ActionContext.new(_world)
	context.raise(_player, HealthTag.DAMAGED, {"amount": 1000}, null)
	context.run()
	assert_object(_control.action).is_null()
	assert_bool(_world.has_object(enemy.id)).is_true()


func test_the_client_is_told_it_is_ready_when_the_target_is_gone() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i.RIGHT)
	_right_click(enemy)
	var ready_results: Array[Dictionary] = _until_over().filter(func(result: Dictionary) -> bool: return result["type"] == "ready")
	assert_int(ready_results.size()).is_greater(0)
	assert_int(ready_results[-1]["id"]).is_equal(_player.id)


func test_the_fight_is_the_same_rules_as_a_left_click() -> void:
	var enemy: GameObject = _enemy_at(PLAYER_TILE + Vector2i.RIGHT)
	_right_click(enemy)
	var attack: Dictionary = _attacks_in(_turns.advance(0.0))[0]
	assert_int(attack["target"]).is_equal(enemy.id)
	assert_bool(attack.has("hit")).is_true()
