extends GdUnitTestSuite

# Tests for home settlement, claimed land, center spawning, and settlement attributes
# (CLM-1, HOM-1, CLM-7, CLM-8, HOM-3, SAT-1, SAT-2, SAT-3, AFL-2, ROL-27)

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

var _maps: Maps
var _worlds: Array[World] = []


# Sets up a clean Maps node before each test
func before_test() -> void:
	_maps = Maps.new()
	add_child(_maps)


# Frees any standalone worlds created in tests
func after_test() -> void:
	if is_instance_valid(_maps):
		_maps.clear(true)
		_maps.free()
	for world in _worlds:
		if is_instance_valid(world):
			world.free()
	_worlds.clear()


# Helper to instantiate and track a standalone World
func _make_world(map_id: String, map_type: String = "plains") -> World:
	var world: World = auto_free(WORLD_SCENE.instantiate())
	world.setup(map_id, Maps.GENERATED_MAP_SCENE, map_type, Vector2i.ZERO)
	add_child(world)
	return world


# Starting settlement is owned by the player faction (CLM-1)
func test_starting_settlement_owned_by_player() -> void:
	# Load the starting home settlement map
	var home_world: World = auto_free(_maps.load_map(Maps.HOME_MAP_ID))

	# Verify ownership and settlement status
	assert_bool(home_world.is_settlement).is_true()
	assert_str(home_world.owning_faction).is_equal(World.FACTION_PLAYER)
	assert_int(home_world.danger_rating).is_equal(Maps.SETTLEMENT_DANGER)


# The starting settlement is the default Home Settlement (HOM-1)
func test_default_home_settlement() -> void:
	# Verify initial home settlement designation
	assert_str(_maps.home_settlement_id).is_equal(Maps.HOME_MAP_ID)


# New games spawn the player at the center of their Home Settlement (HOM-3)
func test_player_spawn_at_home_settlement_center() -> void:
	# Prepare the home settlement map
	var home_world: World = _maps.load_map(Maps.HOME_MAP_ID)
	var expected_center: Vector2i = home_world.get_entry_tile(Vector2i.ZERO)

	# Spawn player with no coordinates (matching a new game character)
	var player_data: Dictionary = {
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
	}
	var player: Character = _maps.spawn_player(player_data)

	# Verify the player is spawned at the center tile of home settlement
	assert_object(player).is_not_null()
	assert_vector(player.grid_pos).is_equal(expected_center)


# The player can designate one settlement as their Home Settlement (CLM-8)
func test_designate_home_settlement_success() -> void:
	# Track home settlement changed signal emissions
	var designated_homes: Array[String] = []
	_maps.home_settlement_changed.connect(func(new_home: String) -> void:
		designated_homes.append(new_home)
	)

	# Claim a generated map for the player
	var outpost_id: String = "outpost_1"
	_maps.claim_settlement(outpost_id, World.FACTION_PLAYER)

	# Designate outpost as the new home settlement
	var success: bool = _maps.set_home_settlement(outpost_id)

	# Verify successful home designation
	assert_bool(success).is_true()
	assert_str(_maps.home_settlement_id).is_equal(outpost_id)
	assert_int(designated_homes.size()).is_equal(1)
	assert_str(designated_homes[0]).is_equal(outpost_id)


# Designating an unowned map as Home Settlement is rejected with a warning (CLM-8)
func test_designate_home_settlement_unowned_rejected() -> void:
	# Attempt to designate an unclaimed wild map as home
	var wild_map_id: String = "wild_forest"
	var success: bool = _maps.set_home_settlement(wild_map_id)

	# Designation should fail and retain current home settlement
	assert_bool(success).is_false()
	assert_str(_maps.home_settlement_id).is_equal(Maps.HOME_MAP_ID)


# Claimed settlements do not reset weekly (CLM-7, WKC-2)
func test_claimed_settlement_does_not_reset_weekly() -> void:
	# Create and claim a generated map
	var colony_id: String = "colony_map"
	var world: World = _maps.load_map(colony_id, {"type": "forest", "world_tile_x": 2, "world_tile_y": 2})
	_maps.claim_settlement(colony_id, World.FACTION_PLAYER)

	# Store an entity on the colony map
	world.drop_items_at("wood", 10, Vector2i(3, 3))

	# Unload the colony map into stored maps
	_maps.unload_map(world, true)
	assert_bool(_maps.stored_maps.has(colony_id)).is_true()

	# Also store a wild, unclaimed generated map
	var wild_id: String = "wild_generated"
	var wild_world: World = _maps.load_map(wild_id, {"type": "desert", "world_tile_x": 4, "world_tile_y": 4})
	_maps.unload_map(wild_world, true)
	assert_bool(_maps.stored_maps.has(wild_id)).is_true()

	# Trigger weekly reset
	_maps.reset_generated_maps(1)

	# The claimed settlement is preserved, while the wild map is erased
	assert_bool(_maps.stored_maps.has(colony_id)).is_true()
	assert_bool(_maps.stored_maps.has(wild_id)).is_false()


# Defeated players respawn at the center of their designated Home Settlement (CLM-8, DTH-1, HOM-3)
func test_defeated_player_respawns_at_designated_home() -> void:
	# Claim a custom settlement and designate it as home
	var second_home_id: String = "coastal_home"
	var second_home_world: World = _maps.load_map(second_home_id, {"type": "plains", "world_tile_x": 1, "world_tile_y": 1})
	_maps.claim_settlement(second_home_id, World.FACTION_PLAYER)
	_maps.set_home_settlement(second_home_id)

	# Spawn player in the wild and defeat them
	var wild_world: World = _maps.load_map("battlefield", {"type": "mountain", "world_tile_x": 8, "world_tile_y": 8})
	var player: Character = _maps.spawn_player({
		"slot": 1,
		"kind": Character.KIND,
		"team": Character.Team.PLAYER,
		"map": "battlefield",
		"grid_x": 5,
		"grid_y": 5,
	})

	# Defeat the player
	player.set_hp(0)
	wild_world.defeat_character(player)

	# Verify player moved to the designated home settlement at its center
	var current_player: Character = _maps.get_player(1)
	assert_object(current_player).is_not_null()
	assert_str(_maps.world_of(current_player).map_id).is_equal(second_home_id)
	assert_vector(current_player.grid_pos).is_equal(second_home_world.get_entry_tile(Vector2i.ZERO))

	# Clean up defeated wild world immediately to prevent orphan detection
	if is_instance_valid(wild_world):
		_maps._remove_world(wild_world, true)


# Settlements track owning Faction and emit signal on change (SAT-1)
func test_settlement_tracks_owning_faction() -> void:
	var world: World = _make_world("test_settlement_faction")

	# Track owning faction signal emissions
	var emitted_factions: Array[String] = []
	world.owning_faction_changed.connect(func(new_faction: String) -> void:
		emitted_factions.append(new_faction)
	)

	# Setting faction claims settlement and sets danger to 0
	world.set_owning_faction("bandits")
	assert_str(world.owning_faction).is_equal("bandits")
	assert_bool(world.is_settlement).is_true()
	assert_int(world.danger_rating).is_equal(Maps.SETTLEMENT_DANGER)
	assert_int(emitted_factions.size()).is_equal(1)
	assert_str(emitted_factions[0]).is_equal("bandits")


# Settlements track current and max Fertility with clamping and signals (SAT-2)
func test_settlement_fertility_clamping_and_signals() -> void:
	var world: World = _make_world("test_fertility")
	world.is_settlement = true

	# Track fertility changes
	var emitted_fertility: Array[Vector2i] = []
	world.fertility_changed.connect(func(curr: int, max_val: int) -> void:
		emitted_fertility.append(Vector2i(curr, max_val))
	)

	# Set new fertility within range
	world.set_fertility(80)
	assert_int(world.current_fertility).is_equal(80)

	# Fertility clamps at max
	world.set_fertility(200)
	assert_int(world.current_fertility).is_equal(world.max_fertility)

	# Fertility clamps at 0
	world.set_fertility(-50)
	assert_int(world.current_fertility).is_equal(0)

	# Modifying fertility adjusts relatively
	world.modify_fertility(40)
	assert_int(world.current_fertility).is_equal(40)

	# Changing max fertility updates cap and clamps current fertility
	world.set_max_fertility(30)
	assert_int(world.max_fertility).is_equal(30)
	assert_int(world.current_fertility).is_equal(30)


# Settlements track Population of resident NPCs (SAT-3, AFL-2)
func test_settlement_population_tracks_residents() -> void:
	var world: World = _make_world("test_population")
	world.is_settlement = true
	assert_int(world.get_current_population()).is_equal(0)

	# Track population changed signals
	var pop_events: Array[Vector2i] = []
	world.population_changed.connect(func(curr: int, max_val: int) -> void:
		pop_events.append(Vector2i(curr, max_val))
	)

	# Spawning an unaffiliated NPC does not increase resident population
	var wanderer := world.spawn_entity({
		"kind": Character.KIND,
		"team": Character.Team.NEUTRAL,
		"resident_status": Character.RESIDENT_STATUS_NONE,
		"grid_x": 1,
		"grid_y": 1,
	}) as Character
	assert_int(world.get_current_population()).is_equal(0)

	# Promoting unaffiliated NPC to resident increases population
	wanderer.set_resident_status(Character.RESIDENT_STATUS_RESIDENT)
	assert_int(world.get_current_population()).is_equal(1)
	assert_bool(pop_events.size() > 0).is_true()

	# Spawning an NPC directly with resident status increases population
	var resident_npc := world.spawn_entity({
		"kind": Character.KIND,
		"team": Character.Team.FRIENDLY,
		"resident_status": Character.RESIDENT_STATUS_RESIDENT,
		"grid_x": 2,
		"grid_y": 2,
	}) as Character
	assert_int(world.get_current_population()).is_equal(2)

	# Removing resident decreases population
	world.despawn_entity(resident_npc.entity_id)
	assert_int(world.get_current_population()).is_equal(1)


# Livestock do not count towards the settlement resident population cap (SAT-3, ROL-27)
func test_livestock_excluded_from_population() -> void:
	var world: World = _make_world("test_livestock")
	world.is_settlement = true

	# Spawn livestock NPC
	var cow := world.spawn_entity({
		"kind": Character.KIND,
		"team": Character.Team.NEUTRAL,
		"resident_status": Character.RESIDENT_STATUS_LIVESTOCK,
		"grid_x": 1,
		"grid_y": 1,
	}) as Character

	# Verify livestock is identified and excluded from population count
	assert_bool(cow.is_livestock()).is_true()
	assert_bool(cow.is_resident()).is_false()
	assert_int(world.get_current_population()).is_equal(0)

	# Demoting resident to livestock removes them from resident count
	var npc := world.spawn_entity({
		"kind": Character.KIND,
		"team": Character.Team.FRIENDLY,
		"resident_status": Character.RESIDENT_STATUS_RESIDENT,
		"grid_x": 2,
		"grid_y": 2,
	}) as Character
	assert_int(world.get_current_population()).is_equal(1)

	# Demote resident to livestock
	npc.set_resident_status(Character.RESIDENT_STATUS_LIVESTOCK)
	assert_int(world.get_current_population()).is_equal(0)


# Settlements, home designation, and resident status persist across save and load (SAT-1, SAT-2, SAT-3, CLM-8)
func test_settlement_and_home_save_and_load() -> void:
	# Configure home settlement and custom settlement attributes
	_maps.claim_settlement("claimed_frontier", World.FACTION_PLAYER)
	_maps.set_home_settlement("claimed_frontier")

	# Customize settlement attributes
	var frontier_world: World = _maps.get_world("claimed_frontier")
	frontier_world.set_fertility(65)
	frontier_world.set_max_fertility(150)
	frontier_world.set_max_population(25)

	# Spawn a resident and a livestock
	frontier_world.spawn_entity({
		"kind": Character.KIND,
		"team": Character.Team.FRIENDLY,
		"resident_status": Character.RESIDENT_STATUS_RESIDENT,
		"grid_x": 3,
		"grid_y": 3,
	})
	frontier_world.spawn_entity({
		"kind": Character.KIND,
		"team": Character.Team.NEUTRAL,
		"resident_status": Character.RESIDENT_STATUS_LIVESTOCK,
		"grid_x": 4,
		"grid_y": 4,
	})

	# Save Maps state
	var saved_data: Dictionary = _maps.save()

	# Create a fresh Maps instance and reload data
	var loaded_maps: Maps = Maps.new()
	add_child(loaded_maps)
	loaded_maps.load_data(saved_data)

	# Verify home settlement ID restoration
	assert_str(loaded_maps.home_settlement_id).is_equal("claimed_frontier")

	# Load restored frontier world and check attributes
	var loaded_frontier: World = loaded_maps.load_map("claimed_frontier")
	assert_bool(loaded_frontier.is_settlement).is_true()
	assert_str(loaded_frontier.owning_faction).is_equal(World.FACTION_PLAYER)
	assert_int(loaded_frontier.current_fertility).is_equal(65)
	assert_int(loaded_frontier.max_fertility).is_equal(150)
	assert_int(loaded_frontier.max_population).is_equal(25)
	assert_int(loaded_frontier.get_current_population()).is_equal(1)

	# Clean up loaded worlds on loaded_maps
	loaded_maps.clear(true)
	loaded_maps.free()
