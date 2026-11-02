extends GdUnitTestSuite
# Checks world systems, and Relations as the first of them: state outside objects with its own save and checks
# Covers: Requirements/Teams#Relations
# Covers: Requirements/Save and Load#Save Contents

const PLAYER_ONE: StringName = &"Player 1"
const HOSTILE: StringName = Relations.DEFAULT_HOSTILE
const NEUTRAL: StringName = Relations.DEFAULT_NEUTRAL
const FRIENDLY: Relations.Relation = Relations.Relation.FRIENDLY
const ENEMY: Relations.Relation = Relations.Relation.ENEMY
const SAVED_AT: String = "2026-11-02 12:00:00"

var _content: Dictionary
var _world: GameWorld
var _player: GameObject
var _enemy: GameObject


class HearingSystem:
	extends WorldSystem

	var heard: Array[int] = []

	func save_key() -> String:
		return "hearing"

	func heard_events() -> Array[StringName]:
		return [HealthTag.DAMAGED]

	func react(event: GameEvent, _context: ActionContext) -> void:
		heard.append(event.object.id)


func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	_world = NewGame.from_content(_content)
	_player = _world.player_in_slot(1)
	_enemy = _world.start_map().objects[1]


# Returns a save as a load reads it, where JSON has turned it into plain data
func _saved() -> Dictionary:
	var data: Dictionary = JSON.parse_string(JSON.stringify(WorldSave.to_data(_world, SAVED_AT)))
	return data


func _problems_with_relations(value: Variant) -> Array[String]:
	var save: Dictionary = _saved()
	save["systems"][Relations.KEY] = value
	return WorldSave.problems(save, _content)


func _changed_entry(first: Variant, second: Variant, relation: Variant) -> Dictionary:
	return {"first": first, "second": second, "relation": relation}


func _hurt(object: GameObject) -> void:
	var context: ActionContext = ActionContext.new(_world)
	context.raise(object, HealthTag.DAMAGED, {"amount": 0}, null)
	context.run()


func test_a_changed_relation_holds_both_ways() -> void:
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	assert_int(_world.relations.between(PLAYER_ONE, HOSTILE)).is_equal(FRIENDLY)
	assert_int(_world.relations.between(HOSTILE, PLAYER_ONE)).is_equal(FRIENDLY)


func test_changing_one_relation_leaves_the_others() -> void:
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	assert_int(_world.relations.between(&"Player 2", HOSTILE)).is_equal(ENEMY)


func test_a_relation_can_change_back() -> void:
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	_world.relations.change(HOSTILE, PLAYER_ONE, ENEMY)
	assert_int(_world.relations.between(PLAYER_ONE, HOSTILE)).is_equal(ENEMY)


func test_a_group_has_no_relation_to_change_with_itself() -> void:
	await assert_error(func() -> void: _world.relations.change(HOSTILE, HOSTILE, ENEMY)) \
		.is_runtime_error("Assertion failed: A group's relation with itself cannot change")


func test_a_relation_cannot_change_for_a_group_that_does_not_exist() -> void:
	await assert_error(func() -> void: _world.relations.change(&"Mystery", HOSTILE, ENEMY)) \
		.is_runtime_error("Assertion failed: There is no group Mystery")


func test_worlds_do_not_share_their_relations() -> void:
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	assert_int(NewGame.from_content(_content).relations.between(PLAYER_ONE, HOSTILE)).is_equal(ENEMY)


func test_rules_read_a_changed_relation() -> void:
	assert_bool(MoveAction.can_enter(_world, _player, _enemy.tile)).is_false()
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	assert_bool(MoveAction.can_enter(_world, _player, _enemy.tile)).is_true()
	var click: Click = Click.new(_world, _player, Interaction.LEFT, _enemy.tile, _enemy)
	assert_object(InteractionCatalog.chosen(click)).is_instanceof(WalkInteraction)


func test_changing_a_relation_tells_those_on_the_map_how_they_see_its_groups_now() -> void:
	var context: ActionContext = ActionContext.new(_world)
	context.change_relation(PLAYER_ONE, HOSTILE, FRIENDLY)
	var told_about_enemy: Array[Dictionary] = context.results.filter(
		func(result: Dictionary) -> bool: return result["id"] == _enemy.id
	)
	assert_int(told_about_enemy.size()).is_equal(1)
	assert_str(told_about_enemy[0]["type"]).is_equal("object_changed")
	assert_int(told_about_enemy[0]["fields"]["seen_as"]).is_equal(Relations.Seen.FRIENDLY)


func test_a_changed_relation_survives_saving_and_loading() -> void:
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	_world.relations.change(NEUTRAL, HOSTILE, ENEMY)
	var loaded: GameWorld = WorldSave.from_data(_saved(), _content)
	assert_int(loaded.relations.between(PLAYER_ONE, HOSTILE)).is_equal(FRIENDLY)
	assert_int(loaded.relations.between(NEUTRAL, HOSTILE)).is_equal(ENEMY)
	assert_bool(loaded.relations.is_enemy(loaded.player_in_slot(1), loaded.start_map().objects[1])).is_false()


func test_default_relations_are_not_saved() -> void:
	assert_array(_saved()["systems"][Relations.KEY]["changed"]).is_empty()


func test_a_save_passes_its_own_checks_with_a_changed_relation() -> void:
	_world.relations.change(PLAYER_ONE, HOSTILE, FRIENDLY)
	assert_array(WorldSave.problems(_saved(), _content)).is_empty()


func test_a_save_must_hold_every_system() -> void:
	var save: Dictionary = _saved()
	var systems: Dictionary = save["systems"]
	systems.erase(Relations.KEY)
	assert_array(WorldSave.problems(save, _content)).is_equal(["The save's systems must have exactly the keys [\"relations\", \"clock\"]"])


func test_a_save_must_hold_no_unknown_system() -> void:
	var save: Dictionary = _saved()
	save["systems"]["mystery"] = {}
	assert_array(WorldSave.problems(save, _content)).is_equal(["The save's systems must have exactly the keys [\"relations\", \"clock\"]"])


func test_relations_data_must_have_its_keys() -> void:
	assert_array(_problems_with_relations({})).is_equal(["The relations must have exactly the keys [\"changed\"]"])


func test_changed_relations_must_be_a_list() -> void:
	assert_array(_problems_with_relations({"changed": 1})).is_equal(["The changed relations must be a list"])


func test_a_changed_relation_must_have_its_keys() -> void:
	assert_array(_problems_with_relations({"changed": [{"first": "Player 1"}]})) \
		.is_equal(["A changed relation must have exactly the keys [\"first\", \"relation\", \"second\"]"])


func test_a_changed_relation_must_name_real_groups() -> void:
	var entry: Dictionary = _changed_entry("Mystery", "Default Hostile", "Friendly")
	assert_array(_problems_with_relations({"changed": [entry]})).is_equal(["A changed relation names an unknown group"])


func test_a_changed_relation_must_name_text_groups() -> void:
	var entry: Dictionary = _changed_entry(1.0, "Default Hostile", "Friendly")
	assert_array(_problems_with_relations({"changed": [entry]})).is_equal(["A changed relation names an unknown group"])


func test_a_changed_relation_must_name_two_groups() -> void:
	var entry: Dictionary = _changed_entry("Default Hostile", "Default Hostile", "Friendly")
	assert_array(_problems_with_relations({"changed": [entry]})).is_equal(["A changed relation must name two different groups"])


func test_a_changed_relation_must_be_a_real_relation() -> void:
	var entry: Dictionary = _changed_entry("Player 1", "Default Hostile", "Sulking")
	assert_array(_problems_with_relations({"changed": [entry]})).is_equal(["A changed relation must be one of [\"Friendly\", \"Neutral\", \"Enemy\"]"])


func test_a_pair_is_listed_once_whichever_way_round() -> void:
	var entries: Array = [
		_changed_entry("Player 1", "Default Hostile", "Friendly"),
		_changed_entry("Default Hostile", "Player 1", "Neutral"),
	]
	assert_array(_problems_with_relations({"changed": entries})).is_equal(["A pair of groups is listed twice in the changed relations"])


func test_a_system_hears_its_events_from_any_object() -> void:
	var system: HearingSystem = HearingSystem.new()
	_world.add_system(system)
	_hurt(_enemy)
	_hurt(_player)
	assert_array(system.heard).is_equal([_enemy.id, _player.id])


func test_a_world_keeps_one_system_for_each_key() -> void:
	_world.add_system(HearingSystem.new())
	await assert_error(func() -> void: _world.add_system(HearingSystem.new())) \
		.is_runtime_error("Assertion failed: There already is a world system hearing")


func test_a_new_world_has_relations_among_its_systems() -> void:
	assert_array(_world.systems()).contains([_world.relations])
