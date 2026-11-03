extends GdUnitTestSuite
# Checks that a player can read every tag an object has, in the real scene
# Covers: Requirements/Objects#Tags
# Covers: Requirements/Controls#Focus

const ENEMY_ENTRY: Dictionary = {
	"id": 2,
	"tile": Vector2i(1, 1),
	"name": "Slime",
	"hp": 4,
	"max_hp": 6,
	"tags": [{"name": "Slime", "description": "Oozes."}, {"name": "Actor", "description": "Takes turns."}],
}


func test_the_text_shows_the_name_hp_and_every_tag_with_its_description() -> void:
	var text: String = TagHover.describe(ENEMY_ENTRY)
	assert_str(text).is_equal("Slime\nHP 4 / 6\nSlime: Oozes.\nActor: Takes turns.")


func test_an_object_without_hp_shows_no_hp_line() -> void:
	var entry: Dictionary = {"name": "Rock", "tags": [{"name": "Rock", "description": "Sits there."}]}
	assert_str(TagHover.describe(entry)).is_equal("Rock\nRock: Sits there.")


func test_a_client_finds_the_object_on_a_tile() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	var enemy: GameObject = host.world.start_map().objects[1]
	var entry: Dictionary = client.object_at(enemy.tile)
	assert_int(entry["id"]).is_equal(enemy.id)


func test_the_players_own_character_is_never_in_focus() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	assert_dict(client.object_at(host.world.player_in_slot(1).tile)).is_empty()


func test_an_empty_tile_has_no_object_in_focus() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	assert_dict(client.object_at(Vector2i(0, 0))).is_empty()


func test_the_tooltip_never_takes_a_click_meant_for_the_map() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	var hover: TagHover = runner.scene().get_node("Interface/TagHover")
	assert_int(hover.mouse_filter).is_equal(Control.MOUSE_FILTER_IGNORE)


func test_the_enemy_is_described_with_its_real_tags_in_the_scene() -> void:
	var runner: GdUnitSceneRunner = scene_runner("res://scenes/main.tscn")
	var scene: Node = runner.scene()
	TestContent.use_in(scene)
	scene.call("start_game", false)
	var client: GameClient = scene.get("client")
	await runner.simulate_frames(1)
	var enemy: Dictionary = client.objects[1]
	var text: String = TagHover.describe(enemy)
	assert_str(text).contains("Slime").contains("HP 6 / 6").contains("Character:").contains("Health:")
