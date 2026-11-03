extends GdUnitTestSuite
# Checks that each client is told how its own player sees every object, and what that decides
# Covers: Requirements/Controls#Focus
# Covers: Requirements/Teams#Display
# Covers: Requirements/Teams#Relations

const SEEN: Dictionary = {
	"enemy": Relations.Seen.ENEMY,
	"neutral": Relations.Seen.NEUTRAL,
	"friendly": Relations.Seen.FRIENDLY,
	"own": Relations.Seen.OWN_GROUP,
	"none": Relations.Seen.NO_GROUP,
}
const TILE: Vector2i = Vector2i(4, 4)


# Returns an object with turns in a group
func _member(group: StringName) -> GameObject:
	var object: GameObject = GameObject.new()
	object.add_tag(AttributesTag.new())
	object.add_tag(ActorTag.new(group))
	return object


# Returns what a client entry needs for focus
func _entry(id: int, seen: Relations.Seen) -> Dictionary:
	return {"id": id, "tile": TILE, "sprite": "x", "seen_as": seen}


# Returns a client whose player is object 1, told about some entries
func _client_with(entries: Array[Dictionary]) -> GameClient:
	var client: GameClient = GameClient.new()
	client.receive_player(1)
	client.receive_map({"map_id": 1, "size": 50, "biome": "Field", "terrain": PackedByteArray(), "objects": entries})
	return client


func test_a_viewer_sees_groups_by_relation() -> void:
	var viewer: GameObject = _member(&"Player 1")
	assert_int(Relations.new().seen_by(viewer, _member(&"Default Hostile"))).is_equal(SEEN["enemy"])
	assert_int(Relations.new().seen_by(viewer, _member(&"Default Neutral"))).is_equal(SEEN["neutral"])
	assert_int(Relations.new().seen_by(viewer, _member(&"Player 2"))).is_equal(SEEN["friendly"])
	assert_int(Relations.new().seen_by(viewer, _member(&"Player 1"))).is_equal(SEEN["own"])


func test_a_viewer_sees_no_group_on_an_object_with_none() -> void:
	assert_int(Relations.new().seen_by(_member(&"Player 1"), GameObject.new())).is_equal(SEEN["none"])


func test_a_player_group_is_named_by_its_slot() -> void:
	assert_str(Relations.player_group(3)).is_equal("Player 3")


func test_a_snapshot_holds_size_and_objects() -> void:
	var world: GameWorld = TestContent.world()
	var player: GameObject = world.player_in_slot(1)
	var snapshot: Dictionary = world.snapshot_for(player)
	var objects: Array = snapshot["objects"]
	var entry: Dictionary = objects[0]
	assert_int(snapshot["size"]).is_equal(50)
	assert_int(objects.size()).is_equal(3)
	assert_int(entry["id"]).is_equal(player.id)
	assert_object(entry["tile"]).is_equal(player.tile)


func test_each_client_is_told_its_own_view_of_the_same_object() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var first: GameClient = GameClient.new()
	var second: GameClient = GameClient.new()
	host.join(first)
	host.join(second)
	var told_to_first: Dictionary = host.world.object_snapshot(host.world.player_in_slot(1), host.world.player_in_slot(2))
	var told_to_second: Dictionary = host.world.object_snapshot(host.world.player_in_slot(2), host.world.player_in_slot(2))
	assert_int(told_to_first["seen_as"]).is_equal(SEEN["friendly"])
	assert_int(told_to_second["seen_as"]).is_equal(SEEN["own"])


func test_the_map_a_client_receives_is_seen_by_its_own_player() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	assert_int(client.objects[0]["seen_as"]).is_equal(SEEN["own"])
	assert_int(client.objects[1]["seen_as"]).is_equal(SEEN["enemy"])


func test_a_client_is_told_which_objects_are_players() -> void:
	var host: GameHost = GameHost.new(TestContent.world())
	var client: GameClient = GameClient.new()
	host.join(client)
	assert_bool(client.objects[0]["is_player"]).is_true()
	assert_bool(client.objects[1]["is_player"]).is_false()


func test_focus_goes_to_enemy_then_neutral_then_friendly_then_no_group() -> void:
	var entries: Array[Dictionary] = [
		_entry(2, Relations.Seen.NO_GROUP),
		_entry(3, Relations.Seen.FRIENDLY),
		_entry(4, Relations.Seen.NEUTRAL),
		_entry(5, Relations.Seen.ENEMY),
	]
	assert_int(_client_with(entries).object_at(TILE)["id"]).is_equal(5)
	entries.pop_back()
	assert_int(_client_with(entries).object_at(TILE)["id"]).is_equal(4)
	entries.pop_back()
	assert_int(_client_with(entries).object_at(TILE)["id"]).is_equal(3)


func test_own_group_comes_after_friendly_and_before_no_group() -> void:
	var entries: Array[Dictionary] = [_entry(2, Relations.Seen.NO_GROUP), _entry(3, Relations.Seen.OWN_GROUP)]
	assert_int(_client_with(entries).object_at(TILE)["id"]).is_equal(3)
	entries.append(_entry(4, Relations.Seen.FRIENDLY))
	assert_int(_client_with(entries).object_at(TILE)["id"]).is_equal(4)


func test_the_map_draws_the_first_object_on_top() -> void:
	var entries: Array[Dictionary] = [_entry(2, Relations.Seen.FRIENDLY), _entry(3, Relations.Seen.ENEMY)]
	var drawn: Array[Dictionary] = _client_with(entries).objects_in_draw_order()
	assert_int(drawn[0]["id"]).is_equal(2)
	assert_int(drawn[1]["id"]).is_equal(3)


func test_player_names_are_blue_whatever_the_relation() -> void:
	var own: Dictionary = {"seen_as": Relations.Seen.OWN_GROUP, "is_player": true}
	var friend: Dictionary = {"seen_as": Relations.Seen.FRIENDLY, "is_player": true}
	assert_object(TagHover.name_color(own)).is_equal(TagHover.PLAYER_COLOR)
	assert_object(TagHover.name_color(friend)).is_equal(TagHover.PLAYER_COLOR)


func test_other_names_follow_the_relation() -> void:
	var colors: Dictionary = {
		Relations.Seen.ENEMY: TagHover.ENEMY_COLOR,
		Relations.Seen.NEUTRAL: TagHover.NEUTRAL_COLOR,
		Relations.Seen.FRIENDLY: TagHover.FRIENDLY_COLOR,
		Relations.Seen.OWN_GROUP: TagHover.FRIENDLY_COLOR,
		Relations.Seen.NO_GROUP: TagHover.NEUTRAL_COLOR,
	}
	for seen: Relations.Seen in colors:
		var entry: Dictionary = {"seen_as": seen, "is_player": false}
		assert_object(TagHover.name_color(entry)).is_equal(colors[seen])


func test_the_shown_text_colors_only_the_name() -> void:
	var entry: Dictionary = {
		"name": "Slime",
		"seen_as": Relations.Seen.ENEMY,
		"is_player": false,
		"tags": [{"name": "Slime", "description": "Oozes."}],
	}
	var color: String = TagHover.ENEMY_COLOR.to_html(false)
	assert_str(TagHover.rich_text(entry)).is_equal("[color=#%s]Slime[/color]\nSlime: Oozes." % color)
