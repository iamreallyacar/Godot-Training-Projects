extends RefCounted
class_name TestHelpers

# Shared helpers for tests: builds characters and world fixtures for tests

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")
const GENERATED_MAP_SCENE: String = "res://scenes/maps/generated_map.tscn"


# Returns a character outside the scene tree with the given Speed. slot 0 makes an NPC, 1 to 4 a player
static func make_character(speed: int, slot: int = 0, entity_id: int = 1) -> Character:
	var character: Character = Character.new()
	character.current_stats = {Stats.SPEED: speed}
	character.slot = slot
	character.entity_id = entity_id
	return character


# Builds a clean World instance with a generated map added to the scene tree
static func create_test_world(test_suite: Node, biome: String = "plains") -> World:
	var world: World = WORLD_SCENE.instantiate()
	world.setup("test_world", GENERATED_MAP_SCENE, biome, Vector2i.ZERO, 0)
	test_suite.add_child(world)
	return world


# Spawns a standardized test character on the world
static func spawn_test_character(world: World, grid_pos: Vector2i, slot: int = 1, team: Character.Team = Character.Team.PLAYER) -> Character:
	var char_data: Dictionary = {
		"kind": Character.KIND,
		"species": "placeholder",
		"class": "placeholder",
		"slot": slot,
		"hp": 100,
		"team": team,
		"grid_x": grid_pos.x,
		"grid_y": grid_pos.y,
	}
	return world.spawn_entity(char_data) as Character
