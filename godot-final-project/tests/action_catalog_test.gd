extends GdUnitTestSuite
# Checks that the catalog turns a checked message into its action
# Covers: Requirements/Multiplayer#Host Controls

const MOVE: Dictionary = {"type": "move", "direction": Vector2i(1, 0)}
const CLICK: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": Vector2i(1, 2), "focus": 0}


func test_every_type_a_client_can_send_is_known() -> void:
	assert_bool(ActionCatalog.exists("move")).is_true()
	assert_bool(ActionCatalog.exists("click")).is_true()


func test_a_type_nothing_registered_is_unknown() -> void:
	assert_bool(ActionCatalog.exists("teleport")).is_false()


func test_a_wait_is_not_something_a_client_can_send() -> void:
	assert_bool(ActionCatalog.exists("wait")).is_false()


func test_a_message_makes_the_action_of_its_type() -> void:
	assert_bool(ActionCatalog.make(MOVE) is MoveAction).is_true()
	assert_bool(ActionCatalog.make(CLICK) is ClickAction).is_true()


func test_a_step_and_a_click_cost_one_turn() -> void:
	var world: GameWorld = TestContent.world()
	var player: GameObject = world.player_in_slot(1)
	assert_int(ActionCatalog.make(MOVE).cost(world, player)).is_equal(1)
	assert_int(ActionCatalog.make(CLICK).cost(world, player)).is_equal(1)


func test_a_step_and_a_click_end_after_one_step() -> void:
	var world: GameWorld = TestContent.world()
	var player: GameObject = world.player_in_slot(1)
	assert_bool(ActionCatalog.make(MOVE).step(ActionContext.new(world), player)).is_false()
	var own_tile: Dictionary = {"type": "click", "button": Interaction.LEFT, "tile": player.tile, "focus": 0}
	assert_bool(ActionCatalog.make(own_tile).step(ActionContext.new(world), player)).is_false()


func test_making_an_action_of_an_unknown_type_is_a_mistake() -> void:
	await assert_error(func() -> void: ActionCatalog.make({"type": "teleport"})).is_runtime_error(
		"Assertion failed: Unknown action type teleport"
	)


func test_the_catalog_checks_a_message_with_its_own_class() -> void:
	assert_array(ActionCatalog.problems(MOVE)).is_empty()
	assert_array(ActionCatalog.problems({"type": "click"})).is_not_empty()
