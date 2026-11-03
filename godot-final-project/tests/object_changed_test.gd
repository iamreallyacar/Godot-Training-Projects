extends GdUnitTestSuite
# Checks the one result that says an object's told fields changed, built for each player who looks
# Covers: Requirements/Stats#Stats
# Covers: Requirements/Teams#Display
# Covers: Requirements/Multiplayer#Shared World

const SECOND_MAP: int = 2
const FAR_TILE: Vector2i = Vector2i(40, 40)

var _host: GameHost
var _first: GameClient
var _second: GameClient
var _enemy: GameObject


# A tag telling clients a stat no result type knows of, as a new stat would
class Glowing:
	extends ObjectTag

	var brightness: int = 1


	# Makes the tag
	func _init() -> void:
		super(TagDefinition.from_data({
			"name": &"Glowing",
			"description": "Gives off light.",
			"requires": [],
			"exclusive_group": "",
			"lifetime": "permanent",
			"added_again": "nothing",
			"works_in": [Location.EVERYWHERE],
			"properties": {},
			"reacts_to": [],
		}))


	# Returns what clients are told about this tag
	func told_to_clients(_object: GameObject) -> Dictionary:
		return {"brightness": brightness}


# Starts every test with two clients on the start map, beside the enemy
func before_test() -> void:
	_host = GameHost.new(TestContent.world())
	_first = GameClient.new()
	_second = GameClient.new()
	_host.join(_first)
	_host.join(_second)
	_enemy = _host.world.start_map().objects[1]


# Returns the character in a slot
func _character(slot: int) -> GameObject:
	return _host.world.player_in_slot(slot)


# Has slot 1's character carry out a step, as the turn cycle runs it
func _act(on_step: Callable) -> void:
	var action: TestActions.Scripted = TestActions.Scripted.new()
	action.on_step = on_step
	var actor: ActorTag = _character(1).tag(ActorTag.NAME)
	actor.controller.action = action
	_host.advance(0.0)


# Returns what a client knows about an object
func _entry(client: GameClient, id: int) -> Dictionary:
	for entry: Dictionary in client.objects:
		if entry["id"] == id:
			return entry
	assert(false, "The client does not know object %d" % id)
	return {}


func test_damage_reaches_every_client_on_the_map() -> void:
	_act(func(context: ActionContext) -> void:
		context.raise(_enemy, HealthTag.DAMAGED, {"amount": 2}, null)
	)
	assert_int(_entry(_first, _enemy.id)["hp"]).is_equal(4)
	assert_int(_entry(_second, _enemy.id)["hp"]).is_equal(4)


func test_a_client_on_another_map_hears_no_change() -> void:
	_host.world.move(_character(2), Place.on_map(SECOND_MAP, FAR_TILE, _character(2).location))
	var heard: Array[int] = []
	_second.object_changed.connect(heard.append)
	_act(func(context: ActionContext) -> void:
		context.raise(_enemy, HealthTag.DAMAGED, {"amount": 2}, null)
	)
	assert_array(heard).is_empty()


func test_max_hp_on_a_client_updates_too() -> void:
	var attributes: AttributesTag = _enemy.tag(AttributesTag.NAME)
	var before: int = Stats.max_hp(_enemy)
	_act(func(context: ActionContext) -> void:
		attributes.changes[AttributesTag.END] = 1
		context.tell_changed(_enemy)
	)
	assert_int(_entry(_first, _enemy.id)["max_hp"]).is_equal(before + Stats.MAX_HP_PER_END)
	assert_str(TagHover.describe(_entry(_first, _enemy.id))).contains("/ %d" % (before + Stats.MAX_HP_PER_END))


func test_a_new_stat_needs_no_new_result_type() -> void:
	var glowing: Glowing = Glowing.new()
	_enemy.add_tag(glowing)
	_act(func(context: ActionContext) -> void:
		glowing.brightness = 7
		context.tell_changed(_enemy)
	)
	assert_int(_entry(_first, _enemy.id)["brightness"]).is_equal(7)


func test_how_an_object_is_seen_is_told_to_each_client_as_it_sees_it() -> void:
	var actor: ActorTag = _enemy.tag(ActorTag.NAME)
	_act(func(context: ActionContext) -> void:
		actor.group = _group_of(2)
		context.tell_changed(_enemy)
	)
	assert_int(_entry(_first, _enemy.id)["seen_as"]).is_equal(Relations.Seen.FRIENDLY)
	assert_int(_entry(_second, _enemy.id)["seen_as"]).is_equal(Relations.Seen.OWN_GROUP)


# Returns the group of the player in a slot
func _group_of(slot: int) -> StringName:
	var actor: ActorTag = _character(slot).tag(ActorTag.NAME)
	return actor.group


func test_a_client_says_when_an_object_changed() -> void:
	var heard: Array[int] = []
	_first.object_changed.connect(heard.append)
	_act(func(context: ActionContext) -> void: context.tell_changed(_enemy))
	assert_array(heard).is_equal([_enemy.id])


func test_a_change_leaves_what_it_does_not_name_alone() -> void:
	var client: GameClient = GameClient.new()
	client.receive_player(1)
	client.receive_map({"map_id": 1, "size": 50, "biome": "Field", "terrain": PackedByteArray(), "objects": [{"id": 2, "tile": Vector2i(1, 1), "hp": 5}]})
	client.receive_result({"type": "object_changed", "id": 2, "fields": {"hp": 3}})
	assert_object(client.tile_of(2)).is_equal(Vector2i(1, 1))
	assert_int(client.objects[0]["hp"]).is_equal(3)


func test_the_map_redraws_for_a_change() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	var scene: Node = runner.scene()
	TestContent.use_in(scene)
	scene.call("start_game", false)
	var client: GameClient = scene.get("client")
	var map_view: MapView = scene.get("map_view")
	assert_bool(client.object_changed.is_connected(map_view._on_object_changed)).is_true()
