extends GdUnitTestSuite
# Checks that the Game Screen shows the player's HP, from what the client was told
# Covers: Requirements/User Interface#HUD

const FRAMES_TO_SETTLE: int = 2

var _runner: GdUnitSceneRunner
var _scene: Node
var _hud: Hud
var _client: GameClient


# Starts every test in a fresh game in the real scene
func before_test() -> void:
	_runner = scene_runner("res://scenes/main.tscn")
	_scene = _runner.scene()
	TestContent.use_in(_scene)
	_scene.call("start_game", false)
	_hud = _scene.get_node("Interface/Hud")
	_client = _scene.get("client")


func _set_player_hp(hp: int) -> void:
	_client.receive_result({"type": "object_changed", "id": _client.player_id, "fields": {"hp": hp}})


func test_the_hp_bar_shows_hp_and_max_hp() -> void:
	var hp: int = _client.player_entry()["hp"]
	var max_hp: int = _client.player_entry()["max_hp"]
	assert_float(_hud.max_value).is_equal(float(max_hp))
	assert_float(_hud.value).is_equal(float(hp))
	assert_str(_hud.hp_label.text).is_equal("HP %d / %d" % [hp, max_hp])


func test_the_hp_bar_follows_the_players_hp() -> void:
	_set_player_hp(12)
	assert_float(_hud.value).is_equal(12.0)
	assert_str(_hud.hp_label.text).contains("HP 12 /")


func test_the_hp_bar_ignores_other_objects() -> void:
	var before: float = _hud.value
	var other_id: int = _client.objects[1]["id"]
	_client.receive_result({"type": "object_changed", "id": other_id, "fields": {"hp": 1}})
	assert_float(_hud.value).is_equal(before)


func test_the_hp_bar_shows_after_a_new_map_arrives() -> void:
	var snapshot: Dictionary = {"map_id": 2, "size": 50, "biome": "Forest", "terrain": _client.map_terrain, "objects": _client.objects.duplicate(true)}
	snapshot["objects"][0]["hp"] = 3
	_client.receive_map(snapshot)
	assert_float(_hud.value).is_equal(3.0)


func test_the_hp_bar_shows_only_in_a_game() -> void:
	assert_bool(_hud.visible).is_true()
	_scene.call("_show_title")
	assert_bool(_hud.visible).is_false()


func test_the_hp_bar_stays_on_screen_above_the_bottom_center() -> void:
	await _runner.simulate_frames(FRAMES_TO_SETTLE)
	var center_x: float = _hud.get_global_rect().get_center().x
	assert_float(center_x).is_equal_approx(_hud.get_viewport_rect().size.x / 2.0, 1.0)
	assert_bool(_hud.get_viewport_rect().encloses(_hud.get_global_rect())).is_true()
