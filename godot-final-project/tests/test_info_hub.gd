extends GdUnitTestSuite

# Tests for Info Hub character prioritization (GSC-16), stacking count (GSC-17), and team colors (TEM-7)

const INFO_HUB_SCENE: PackedScene = preload("res://scenes/ui/info_hub.tscn")
const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

var _hub: InfoHub
var _world: World
var _maps: Maps


# Sets up an InfoHub instance and a mock World before each test
func before_test() -> void:
	_hub = INFO_HUB_SCENE.instantiate()
	add_child(_hub)

	# Set up world with a test map
	_world = WORLD_SCENE.instantiate()
	_world.setup("test_map", Maps.GENERATED_MAP_SCENE, "plains", Vector2i.ZERO)
	add_child(_world)
	_hub.world = _world


# Frees any instantiated nodes after each test
func after_test() -> void:
	if is_instance_valid(_hub):
		_hub.free()
	if is_instance_valid(_world):
		_world.free()
	if is_instance_valid(_maps):
		_maps.free()


# Helper to spawn a character on the world at a given position and team
func _add_char(character_name: String, team: Character.Team, tile: Vector2i, slot: int = 0) -> Character:
	var character: Character = _world.spawn_entity({
		"kind": Character.KIND,
		"name": character_name,
		"team": team,
		"slot": slot,
		"grid_x": tile.x,
		"grid_y": tile.y
	}) as Character
	return character


# Single character shows name without stacking count and applies team color
func test_single_character_display() -> void:
	var _player: Character = _add_char("Hero", Character.Team.PLAYER, Vector2i(1, 1), 1)

	# Update the hub for the player's tile
	_hub.update_tile(Vector2i(1, 1))

	# Panel should be visible with player name and ally color
	assert_bool(_hub.panel.visible).is_true()
	assert_str(_hub.name_label.text).is_equal("Hero")
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_ALLY)


# Priority order selects Hostile over Neutral on the same tile (GSC-16)
func test_priority_hostile_over_neutral() -> void:
	var _neutral: Character = _add_char("Merchant", Character.Team.NEUTRAL, Vector2i(2, 2))
	var _enemy: Character = _add_char("Goblin", Character.Team.HOSTILE, Vector2i(2, 2))

	# Hovering tile (2, 2) should pick Goblin
	_hub.update_tile(Vector2i(2, 2))

	# Name should be Goblin with (+1 more) and enemy color
	assert_str(_hub.name_label.text).is_equal("Goblin (+1 more)")
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_ENEMY)


# Priority order selects Neutral over Friendly on the same tile (GSC-16)
func test_priority_neutral_over_friendly() -> void:
	var _friendly: Character = _add_char("Ally", Character.Team.FRIENDLY, Vector2i(3, 3))
	var _neutral: Character = _add_char("Villager", Character.Team.NEUTRAL, Vector2i(3, 3))

	# Hovering tile (3, 3) should pick Villager
	_hub.update_tile(Vector2i(3, 3))

	# Name should be Villager with (+1 more) and neutral color
	assert_str(_hub.name_label.text).is_equal("Villager (+1 more)")
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_NEUTRAL)


# Priority order selects Friendly over Player on the same tile (GSC-16)
func test_priority_friendly_over_player() -> void:
	var _player: Character = _add_char("Hero", Character.Team.PLAYER, Vector2i(4, 4), 1)
	var _companion: Character = _add_char("Companion", Character.Team.FRIENDLY, Vector2i(4, 4))

	# Hovering tile (4, 4) should pick Companion
	_hub.update_tile(Vector2i(4, 4))

	# Name should be Companion with (+1 more) and ally color
	assert_str(_hub.name_label.text).is_equal("Companion (+1 more)")
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_ALLY)


# Count of additional characters correctly formats for multiple characters (GSC-17)
func test_stacking_count_multiple_characters() -> void:
	var _c1: Character = _add_char("Neutral A", Character.Team.NEUTRAL, Vector2i(5, 5))
	var _c2: Character = _add_char("Neutral B", Character.Team.NEUTRAL, Vector2i(5, 5))
	var _enemy: Character = _add_char("Orc", Character.Team.HOSTILE, Vector2i(5, 5))

	# 3 characters on tile (5, 5), Orc is highest priority
	_hub.update_tile(Vector2i(5, 5))

	# Should display Orc (+2 more)
	assert_str(_hub.name_label.text).is_equal("Orc (+2 more)")


# Team colors correctly match TEM-7: allies green, enemies red, neutrals white
func test_team_colors_match_tem_7() -> void:
	var _ally: Character = _add_char("Ally", Character.Team.FRIENDLY, Vector2i(1, 0))
	var _enemy: Character = _add_char("Enemy", Character.Team.HOSTILE, Vector2i(2, 0))
	var _neutral: Character = _add_char("Neutral", Character.Team.NEUTRAL, Vector2i(3, 0))

	# Ally color
	_hub.update_tile(Vector2i(1, 0))
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_ALLY)

	# Enemy color
	_hub.update_tile(Vector2i(2, 0))
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_ENEMY)

	# Neutral color
	_hub.update_tile(Vector2i(3, 0))
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_NEUTRAL)


# Color updates dynamically when character changes team
func test_color_updates_on_team_changed() -> void:
	var neutral: Character = _add_char("NeutralNPC", Character.Team.NEUTRAL, Vector2i(6, 6))
	_hub.update_tile(Vector2i(6, 6))
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_NEUTRAL)

	# Character changes to Hostile (e.g. attacked by player)
	neutral.set_team(Character.Team.HOSTILE)
	assert_that(_hub.name_label.get_theme_color("font_color")).is_equal(InfoHub.COLOR_ENEMY)
	assert_str(_hub.team_label.text).is_equal("Hostile")


# Empty tile hides the info hub panel
func test_empty_tile_hides_panel() -> void:
	var _player: Character = _add_char("Hero", Character.Team.PLAYER, Vector2i(1, 1), 1)
	_hub.update_tile(Vector2i(1, 1))
	assert_bool(_hub.panel.visible).is_true()

	# Move hover to empty tile
	_hub.update_tile(Vector2i(99, 99))
	assert_bool(_hub.panel.visible).is_false()


# On the world map, entity hover is suppressed and standing tile danger is shown (WLM-26, WMS-6, WMS-7)
func test_world_map_suppresses_entity_hover_and_shows_standing_danger() -> void:
	# Configure world as world map and set up maps manager
	_world.is_world_map = true
	_maps = Maps.new()
	add_child(_maps)
	_hub.maps = _maps

	# Spawn player and enemy on the world map
	var _player: Character = _add_char("Hero", Character.Team.PLAYER, Vector2i(1, 1), 1)
	var _enemy: Character = _add_char("Goblin", Character.Team.HOSTILE, Vector2i(5, 5))

	# Hovering over enemy tile (5, 5) does not display enemy info (WMS-7)
	_hub.update_tile(Vector2i(5, 5))

	# Standing tile (1, 1) danger rating is displayed instead (WLM-26, WMS-6)
	var expected_danger: int = _maps.get_tile_danger_rating(Vector2i(1, 1), "")
	assert_bool(_hub.panel.visible).is_true()
	assert_str(_hub.name_label.text).is_equal("Danger: %d" % expected_danger)
	assert_bool(_hub.team_label.visible).is_false()
	assert_bool(_hub.hp_label.visible).is_false()


# On the world map, standing on a settlement tile displays Danger: 0 (MAP-15, WMS-6)
func test_world_map_settlement_tile_shows_danger_zero() -> void:
	# Set up world map using real world map scene which has home settlement tile
	_world.free()
	_maps = Maps.new()
	add_child(_maps)
	_world = _maps.load_map(Maps.WORLD_MAP_ID)
	_hub.set_world(_world, _maps)

	# Find home settlement tile from the world map
	var home_tile: Vector2i = Vector2i.ZERO
	for cell: Vector2i in _world.tile_map.get_used_cells():
		if _world.get_map_type_at(cell) == Maps.HOME_MAP_ID:
			home_tile = cell
			break

	# Spawn player on the settlement tile and update hub
	var _player: Character = _add_char("Hero", Character.Team.PLAYER, home_tile, 1)
	_hub.update_tile(home_tile)

	# Displays Danger: 0 for settlement (MAP-15, WMS-6)
	assert_bool(_hub.panel.visible).is_true()
	assert_str(_hub.name_label.text).is_equal("Danger: 0")
	assert_bool(_hub.team_label.visible).is_false()
	assert_bool(_hub.hp_label.visible).is_false()


# Moving to a new tile on the world map updates the danger rating display (WMS-6)
func test_world_map_player_movement_updates_danger() -> void:
	# Configure world map and maps manager
	_world.is_world_map = true
	_maps = Maps.new()
	add_child(_maps)
	_hub.maps = _maps

	# Spawn player at tile (1, 1)
	var player: Character = _add_char("Hero", Character.Team.PLAYER, Vector2i(1, 1), 1)
	_hub.update_tile(Vector2i(1, 1))
	var initial_danger: int = _maps.get_tile_danger_rating(Vector2i(1, 1), "")
	assert_str(_hub.name_label.text).is_equal("Danger: %d" % initial_danger)

	# Player moves to tile (10, 10)
	player.grid_pos = Vector2i(10, 10)
	_hub.update_tile(Vector2i(99, 99))
	var new_danger: int = _maps.get_tile_danger_rating(Vector2i(10, 10), "")
	assert_str(_hub.name_label.text).is_equal("Danger: %d" % new_danger)


# Transitioning from world map back to normal map restores character hover display
func test_transition_from_world_map_restores_character_hover() -> void:
	# Configure world map first
	_world.is_world_map = true
	_maps = Maps.new()
	add_child(_maps)
	_hub.maps = _maps

	# Spawn player and enemy
	var _player: Character = _add_char("Hero", Character.Team.PLAYER, Vector2i(1, 1), 1)
	var _enemy: Character = _add_char("Goblin", Character.Team.HOSTILE, Vector2i(2, 2))
	_hub.update_tile(Vector2i(2, 2))
	assert_str(_hub.name_label.text).starts_with("Danger:")

	# Switch world map off (entering a regular map)
	_world.is_world_map = false
	_hub.update_tile(Vector2i(2, 2))

	# Normal character info should be restored with team and HP labels visible
	assert_str(_hub.name_label.text).is_equal("Goblin")
	assert_str(_hub.team_label.text).is_equal("Hostile")
	assert_bool(_hub.team_label.visible).is_true()
	assert_bool(_hub.hp_label.visible).is_true()
