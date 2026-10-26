extends Node2D
class_name Maps

# Every map in the world. Only maps with a player on them are loaded as a World and take turns;
# the rest wait as saved data, frozen until a player enters (host only).
# A client only ever has the map its own player is on

# Emitted after a character is added to any loaded map, in spawn order
signal character_spawned(character: Character)
# Emitted just before a character is removed from any loaded map
signal character_removed(character: Character)
# Emitted after every map is unloaded, before the world is rebuilt (e.g. when loading a save)
signal cleared
# Emitted on the host after the host's own character leaves one map for another
signal host_changed_map
# Emitted after a player character transfers to another map, preserving its instance identity
signal player_changed_map(character: Character, old_world: World, new_world: World)
# Emitted when the player designates a new home settlement (CLM-8)
signal home_settlement_changed(new_home_id: String)
# Emitted when a settlement is claimed by a faction (CLM-1)
signal settlement_claimed(map_id: String, faction: String)
# Emitted on the host when a player is defeated and wakes up at home (DTH-1, DTH-2)
signal player_defeated(character: Character)

const WORLD_SCENE: PackedScene = preload("res://scenes/game/world.tscn")

# The map new characters and new games start on
const HOME_MAP_ID: String = "home_settlement"
# The map players travel between maps on
const WORLD_MAP_ID: String = "world_map"

# The scene each hand-made map's tiles come from. A world-map tile whose type is listed here leads to that map
const MAP_SCENES: Dictionary[String, String] = {
	HOME_MAP_ID: "res://scenes/maps/home_settlement.tscn",
	WORLD_MAP_ID: "res://scenes/maps/world_map.tscn",
}
# The scene generated maps are built on; World fills its tiles
const GENERATED_MAP_SCENE: String = "res://scenes/maps/generated_map.tscn"

# How many turns one step on the world map takes (WLM-3 test)
const WORLD_MAP_TURNS_PER_STEP: int = 5

# Base world danger level when reputation is 0 (MAP-12)
const BASE_DANGER_LEVEL: int = 1
# Amount of reputation required per increase in danger level (MAP-12)
const REPUTATION_PER_DANGER_LEVEL: int = 100
# Minimum danger rating for wild maps (MAP-14)
const MIN_WILD_DANGER: int = 1
# Maximum fluctuation above or below overall danger level for wild maps (MAP-13)
const WILD_DANGER_FLUCTUATION: int = 5
# Danger rating for settlement maps and tiles (MAP-15)
const SETTLEMENT_DANGER: int = 0

# Saved data of maps that aren't loaded, by map ID (host only)
var stored_maps: Dictionary[String, Dictionary] = {}
# Current week tracked for weekly danger recalculations and resets
var current_week: int = 0
# Reference to world clock if available
var world_clock: WorldClock
# The map ID of the player's designated home settlement (CLM-8, HOM-1)
var home_settlement_id: String = HOME_MAP_ID


# ==============================================================================
# Loaded Maps
# ==============================================================================

# Returns a loaded map, or null if it isn't loaded
func get_world(map_id: String) -> World:
	return get_node_or_null(NodePath(map_id)) as World


# Returns every loaded map
func get_worlds() -> Array[World]:
	var worlds: Array[World] = []
	for child in get_children():
		var world := child as World
		if world:
			worlds.append(world)
	return worlds


# Returns the map an entity is on
func world_of(entity: Entity) -> World:
	var node: Node = entity.get_parent()
	while node and not node is World:
		node = node.get_parent()
	return node as World


# Host: loads a map from its saved data, or builds it new if it has never been entered.
# A new generated map needs its type and world-map tile in new_map_info
func load_map(map_id: String, new_map_info: Dictionary = {}) -> World:
	var world: World = get_world(map_id)
	if world:
		return world

	# A map that has been entered before comes back as it was
	if stored_maps.has(map_id):
		world = _add_world(map_id, stored_maps[map_id])
		world.load_data(stored_maps[map_id])
		stored_maps.erase(map_id)
		return world

	# A map seen for the first time starts from its creation info, with home placed on its world tile
	var info: Dictionary = new_map_info.duplicate()
	if map_id == HOME_MAP_ID:
		var home_tile: Vector2i = _find_world_tile(HOME_MAP_ID)
		info.merge({"world_tile_x": home_tile.x, "world_tile_y": home_tile.y, "danger_rating": SETTLEMENT_DANGER})
	elif not info.has("danger_rating"):
		var tile := Vector2i(SaveReader.read_int(info, "world_tile_x", 0, "Map"), SaveReader.read_int(info, "world_tile_y", 0, "Map"))
		var map_type: String = SaveReader.read_string(info, "type", "", "Map")
		info["danger_rating"] = get_tile_danger_rating(tile, map_type)
	world = _add_world(map_id, info)
	world.spawn_starting_entities(MapGenerator.get_starting_entities(map_id, world.danger_rating))
	return world


# Host: saves a map and unloads it, so it stops taking turns until a player enters again.
# A map whose weekly reset came while players were on it is forgotten instead, so it is generated again next time
func unload_map(world: World, free_now: bool = false) -> void:
	# If the world was freed, is queued for deletion, or has players again, do not unload
	if not is_instance_valid(world) or world.is_queued_for_deletion() or not world.players.is_empty():
		return
	if not world.reset_due:
		stored_maps[world.map_id] = world.save(false)
	_remove_world(world, free_now)


# Creates a World for a map from its saved data or new map info, with its tiles but nothing on it yet
func _add_world(map_id: String, info: Dictionary) -> World:
	var map_type: String = SaveReader.read_string(info, "type", "", "Map")
	var default_scene: String = GENERATED_MAP_SCENE if map_type != "" else MAP_SCENES.get(map_id, "")
	var world_tile := Vector2i(SaveReader.read_int(info, "world_tile_x", 0, "Map"), SaveReader.read_int(info, "world_tile_y", 0, "Map"))

	# Build the world from the info, falling back to the map scene known for this id
	var world: World = WORLD_SCENE.instantiate()
	var default_danger: int = SETTLEMENT_DANGER if is_settlement(map_id) else MIN_WILD_DANGER
	var danger_rating: int = SaveReader.read_int(info, "danger_rating", default_danger, "Map")
	world.setup(map_id, SaveReader.read_string(info, "scene", default_scene, "Map"), map_type, world_tile, danger_rating)
	world.reset_due = SaveReader.read_bool(info, "reset_due", false, "Map")
	if map_id == WORLD_MAP_ID:
		world.is_world_map = true
		world.turns_per_step = WORLD_MAP_TURNS_PER_STEP

	# Pass the world's events on, so listeners only need to watch Maps
	world.character_spawned.connect(character_spawned.emit)
	world.character_removed.connect(character_removed.emit)
	world.edge_exited.connect(_on_world_edge_exited.bind(world))
	world.enter_requested.connect(_on_world_enter_requested.bind(world))
	world.player_defeated.connect(_on_world_player_defeated)
	add_child(world)
	return world


# Returns the world-map tile whose type is map_type, or the world map's centre if there is none
func _find_world_tile(map_type: String) -> Vector2i:
	var scene: PackedScene = load(MAP_SCENES[WORLD_MAP_ID])
	var tiles: TileMapLayer = scene.instantiate()
	var found: Vector2i = tiles.get_used_rect().get_center()
	for cell in tiles.get_used_cells():
		var tile_data: TileData = tiles.get_cell_tile_data(cell)
		if tile_data and str(tile_data.get_custom_data("map_type")) == map_type:
			found = cell
			break
	tiles.free()
	return found


# Removes a World and everything on it
func _remove_world(world: World, free_now: bool = false) -> void:
	world.clear()
	# Removed straight away, so a new World for the same map can take its name this frame
	remove_child(world)
	# Godot remembers which object received a node's messages until that object is freed. A client frees its old
	# map at once, or the host's next message for the same map would still reach the removed one (BUG-6).
	# The host can't always: it may be removing a map in the middle of that map's own code, such as a defeat
	if free_now:
		world.free()
	else:
		world.queue_free()


# Unloads every map and forgets the stored ones
func clear(free_now: bool = false) -> void:
	for world in get_worlds():
		_remove_world(world, free_now)
	stored_maps.clear()
	cleared.emit()


# Host: starts a new world
func start_new() -> void:
	clear()
	home_settlement_id = HOME_MAP_ID
	load_map(HOME_MAP_ID)


# ==============================================================================
# Players
# ==============================================================================

# Returns every player character on any loaded map, by slot
func get_players() -> Dictionary[int, Character]:
	var players: Dictionary[int, Character] = {}
	for world in get_worlds():
		players.merge(world.players)
	return players


# Returns the character a slot is playing, or null if it isn't in the world
func get_player(slot: int) -> Character:
	for world in get_worlds():
		if world.players.has(slot):
			return world.players[slot]
	return null


# Calculates the overall world danger level based on the lowest player reputation (MAP-12)
func get_overall_danger_level() -> int:
	# Fetch all players currently loaded across maps
	var players: Dictionary[int, Character] = get_players()
	if players.is_empty():
		return BASE_DANGER_LEVEL

	# Find the lowest reputation among all active players
	var min_reputation: int = -1
	for p: Character in players.values():
		if min_reputation == -1 or p.reputation < min_reputation:
			min_reputation = p.reputation

	# Compute overall danger level from the lowest reputation
	return calculate_danger_level_from_reputation(maxi(0, min_reputation))


# Computes danger level from a given reputation value (MAP-12)
static func calculate_danger_level_from_reputation(rep: int) -> int:
	# Calculate base danger plus 1 per 100 reputation using float division to avoid integer division warning (BUG-9)
	return BASE_DANGER_LEVEL + int(float(rep) / float(REPUTATION_PER_DANGER_LEVEL))


# Returns the current week from the clock or the stored week count
func get_current_week() -> int:
	# Query world clock if available
	if world_clock:
		return world_clock.get_week()
	return current_week


# Returns true if the map type or ID represents a settlement (MAP-15)
static func is_settlement(type_or_id: String) -> bool:
	# Check whether the identifier corresponds to a settlement
	return type_or_id == HOME_MAP_ID or type_or_id == "settlement" or type_or_id.begins_with("settlement_")


# Computes the wild tile danger fluctuation for a given tile coordinate and week (MAP-13)
static func get_wild_danger_offset(tile: Vector2i, week: int) -> int:
	# Combine coordinates and week into a deterministic pseudo-random offset between -5 and 5
	var hash_input: int = hash(Vector3i(tile.x, tile.y, week))
	return (absi(hash_input) % (WILD_DANGER_FLUCTUATION * 2 + 1)) - WILD_DANGER_FLUCTUATION


# Returns the danger rating of a tile on the world map for the current week (MAP-3, MAP-13, MAP-14, MAP-15)
func get_tile_danger_rating(tile: Vector2i, map_type: String) -> int:
	# Settlements always have Danger 0 (MAP-15)
	if is_settlement(map_type):
		return SETTLEMENT_DANGER

	# Wild maps fluctuate between -5 and +5 of the overall danger level, with minimum 1 (MAP-13, MAP-14)
	var overall: int = get_overall_danger_level()
	var week: int = get_current_week()
	var offset: int = get_wild_danger_offset(tile, week)
	return maxi(MIN_WILD_DANGER, overall + offset)


# Returns true if a map (loaded or stored) is a claimed settlement (TRM-2, CLM-7)
func is_settlement_map(target_map_id: String, map_info: Dictionary = {}) -> bool:
	# Static settlement id check
	if is_settlement(target_map_id):
		return true

	# Check loaded world if present
	var world: World = get_world(target_map_id)
	if world:
		return world.is_settlement

	# Check map_info or stored maps dictionary
	var info: Dictionary = map_info if not map_info.is_empty() else stored_maps.get(target_map_id, {})
	if SaveReader.read_bool(info, "is_settlement", false, "Map") or not SaveReader.read_string(info, "owning_faction", "", "Map").is_empty():
		return true

	# Not a settlement
	return false


# Returns true if a map is a settlement owned by the player (CLM-1, CLM-8)
func is_player_settlement(target_map_id: String) -> bool:
	# Home settlement is player-owned by default
	if target_map_id == HOME_MAP_ID:
		return true

	# Check loaded world if present
	var world: World = get_world(target_map_id)
	if world:
		return world.is_settlement and world.owning_faction == World.FACTION_PLAYER

	# Check stored map data
	if stored_maps.has(target_map_id):
		var info: Dictionary = stored_maps[target_map_id]
		return SaveReader.read_string(info, "owning_faction", "", "Map") == World.FACTION_PLAYER

	# Not a player settlement
	return false


# Host: claims a map as a settlement owned by a faction (CLM-1, TRM-2)
func claim_settlement(target_map_id: String, faction: String = World.FACTION_PLAYER) -> bool:
	# If the world is currently loaded, update its live properties
	var world: World = get_world(target_map_id)
	if world:
		world.set_owning_faction(faction)
	elif stored_maps.has(target_map_id):
		stored_maps[target_map_id]["is_settlement"] = true
		stored_maps[target_map_id]["owning_faction"] = faction
		stored_maps[target_map_id]["danger_rating"] = SETTLEMENT_DANGER
	else:
		world = load_map(target_map_id)
		world.set_owning_faction(faction)

	# Emit signal notifying that the settlement has been claimed
	settlement_claimed.emit(target_map_id, faction)
	return true


# Host: designates a player-owned settlement as the Home Settlement (CLM-8)
func set_home_settlement(target_map_id: String) -> bool:
	# Verify that the target map is a player-owned settlement
	if not is_player_settlement(target_map_id):
		push_warning("[Maps] Cannot designate %s as home: not a player-owned settlement" % target_map_id)
		return false

	# If unchanged, do nothing
	if home_settlement_id == target_map_id:
		return true

	# Update designated home settlement and notify listeners
	home_settlement_id = target_map_id
	home_settlement_changed.emit(home_settlement_id)
	return true


# Host: puts a player character on the map named in its data, sending that map to the player first
func spawn_player(data: Dictionary) -> Character:
	var target_map: String = SaveReader.read_string(data, "map", home_settlement_id, "Player")
	var world: World = load_map(target_map)

	# The player's computer gets the map before the character lands on it
	var peer_id: int = Network.get_peer_id(SaveReader.read_int(data, "slot", 0, "Player"))
	if peer_id != 0 and peer_id != multiplayer.get_unique_id():
		_client_enter_map.rpc_id(peer_id, world.map_id, world.save())

	# Every player arrives here, so this is the one place that keeps them off tiles they can't share (BUG-3)
	# If no coordinate is provided, spawn at the center of the home settlement (HOM-3)
	var default_tile: Vector2i = world.get_entry_tile(Vector2i.ZERO)
	var target_tile: Vector2i = default_tile
	if data.has("grid_x") or data.has("grid_y"):
		target_tile = Vector2i(SaveReader.read_int(data, "grid_x", default_tile.x, "Player"), SaveReader.read_int(data, "grid_y", default_tile.y, "Player"))
	var team: int = SaveReader.read_int(data, "team", Character.Team.PLAYER, "Player")
	var free_tile: Vector2i = world.find_free_tile_near(target_tile, team as Character.Team)
	data = data.merged({"grid_x": free_tile.x, "grid_y": free_tile.y}, true)

	# Put the player in the world and show the map they are on
	var character := world.spawn_entity(data) as Character
	if character == null:
		push_error("[Maps] Player data didn't make a character: %s" % data)
	_update_visible_map()
	return character


# Host: takes a player character out of the world, returning its data with the map it was on.
# A map left with no players is unloaded
func despawn_player(slot: int) -> Dictionary:
	var character: Character = get_player(slot)
	if character == null:
		push_error("[Maps] No player in slot %d to despawn" % slot)
		return {}

	# Save the player before removing them, and forget the map once no player is left on it.
	# Defer unloading so an acting character isn't destroyed mid-turn on the call stack
	var world: World = world_of(character)
	var data: Dictionary = save_player(character)
	world.despawn_entity(character.entity_id)
	if world.players.is_empty():
		unload_map.call_deferred(world)
	_update_visible_map()
	return data


# Host: moves a player character to a tile on another map, transferring the existing instance
func move_player(character: Character, map_id: String, tile: Vector2i) -> void:
	if character == null:
		return

	var old_world: World = world_of(character)
	var target_world: World = load_map(map_id)
	if target_world == null:
		push_error("[Maps] Cannot move player to unknown map: %s" % map_id)
		return

	# Find a free tile near the target location on the target world
	var free_tile: Vector2i = target_world.find_free_tile_near(tile, character.team)

	# If the character is already on this map, simply reposition it
	if old_world == target_world:
		character.snap_to_tile(free_tile)
		if multiplayer and multiplayer.is_server():
			target_world._send_to_map_peers(target_world._client_move_character, [character.entity_id, free_tile, 0.0])
		return

	# The player's computer gets the map before the character lands on it
	var peer_id: int = Network.get_peer_id(character.slot)
	if peer_id != 0 and peer_id != multiplayer.get_unique_id():
		_client_enter_map.rpc_id(peer_id, target_world.map_id, target_world.save(false))

	# Remove character from old world without destroying the node
	if old_world != null:
		old_world.transfer_character_out(character)

	# Add character to new world preserving identity and reparenting
	target_world.transfer_character_in(character, free_tile)

	# If the old map is now empty of players, unload it
	if old_world != null and old_world.players.is_empty():
		unload_map.call_deferred(old_world)

	# Update visibility so the local player's current map is visible
	_update_visible_map()

	# Notify listeners that the player moved to a new map
	player_changed_map.emit(character, old_world, target_world)
	if character.slot == Network.HOST_SLOT:
		host_changed_map.emit()


# Host: shows only the map this computer's player is on, since every loaded map sits in the same place
func _update_visible_map() -> void:
	for world in get_worlds():
		world.visible = world.players.has(Network.local_slot)


# Returns a player character's data, with the map it is on
func save_player(character: Character) -> Dictionary:
	var data: Dictionary = character.save()
	data["map"] = world_of(character).map_id
	return data


# ==============================================================================
# Travel
# ==============================================================================

# Host: a player stepped off a map's edge, so it goes to that map's world-map tile.
# It enters the next map on the edge it left by, unless it moves first
func _on_world_edge_exited(character: Character, side: Vector2i, world: World) -> void:
	character.entry_side = side
	move_player(character, WORLD_MAP_ID, world.world_tile)


# Host: a player on the world map enters the map of its tile, generating it the first time
func _on_world_enter_requested(character: Character, world_map: World) -> void:
	var tile: Vector2i = character.grid_pos
	var map_type: String = world_map.get_map_type_at(tile)
	if map_type.is_empty():
		return

	# Hand-made maps have their own ID; every other tile has its own generated map
	var map_id: String = map_type
	var new_map_info: Dictionary = {}
	if not MAP_SCENES.has(map_type):
		map_id = "%s_%d_%d" % [map_type, tile.x, tile.y]
		var danger: int = get_tile_danger_rating(tile, map_type)
		new_map_info = {"type": map_type, "world_tile_x": tile.x, "world_tile_y": tile.y, "danger_rating": danger}

	# Load the map and place the player on the side they came in from
	var world: World = load_map(map_id, new_map_info)
	move_player(character, map_id, world.get_entry_tile(character.entry_side))


# Host: a defeated player wakes up at full HP in the centre of their designated home settlement, keeping its items (DTH-1, DTH-3, CLM-8).
# Leaving the map removes it from the fight, which ends its queued action (DTH-2)
func _on_world_player_defeated(character: Character) -> void:
	# They wake up rested: full HP, and able to act straight away (DTH-4)
	character.set_hp(character.get_max_hp())
	character.current_energy = 0
	character.entry_side = Vector2i.ZERO
	player_defeated.emit(character)
	var home: World = load_map(home_settlement_id)
	move_player(character, home_settlement_id, home.get_entry_tile(Vector2i.ZERO))


# ==============================================================================
# Weekly Reset
# ==============================================================================

# Host: at the start of a week, every generated map resets completely. Maps with players on them reset once they all leave.
# Claimed settlements do not reset weekly (CLM-7)
func reset_generated_maps(week: int = 0) -> void:
	# Update the current week counter
	current_week = week

	# Non-server peers do not perform map reset logic
	if is_inside_tree() and multiplayer and not multiplayer.is_server():
		return

	# keys() returns a copy, so erasing inside the loop is safe
	for map_id: String in stored_maps.keys():
		# Claimed settlements do not reset weekly (CLM-7)
		if is_settlement_map(map_id, stored_maps[map_id]):
			continue
		if not SaveReader.read_string(stored_maps[map_id], "type", "", "Map").is_empty():
			stored_maps.erase(map_id)
	for world in get_worlds():
		# Claimed settlements do not reset weekly (CLM-7)
		if is_settlement_map(world.map_id):
			continue
		if not world.map_type.is_empty():
			world.reset_due = true
			world.wipe_unclaimed_player_structures()


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns every map's part of a save, loaded or not. Player characters are left out, since Slots saves those
func save() -> Dictionary:
	var map_data: Dictionary = stored_maps.duplicate()
	for world in get_worlds():
		map_data[world.map_id] = world.save(false)
	return {
		"maps": map_data,
		"current_week": current_week,
		"home_settlement_id": home_settlement_id,
	}


# Replaces every map with the ones in a save. Maps load again as players enter them
func load_data(data: Dictionary) -> void:
	clear()
	# Restore the tracked week number and home settlement (HOM-1, CLM-8)
	current_week = SaveReader.read_int(data, "current_week", 0, "Maps")
	home_settlement_id = SaveReader.read_string(data, "home_settlement_id", HOME_MAP_ID, "Maps")
	var map_data: Dictionary = SaveReader.read_dict(data, "maps", "Save")
	for map_id: Variant in map_data:
		# Each map must be a Dictionary under its ID
		if not (map_id is String and map_data[map_id] is Dictionary):
			push_warning("[Save] Skipped a bad map: %s" % [map_id])
			continue
		stored_maps[map_id] = map_data[map_id]


# ==============================================================================
# Network Sync
# ==============================================================================

# Client: this computer's player is entering a map, so replace the current one with the host's copy
@rpc("authority", "call_remote", "reliable")
func _client_enter_map(map_id: String, world_data: Dictionary) -> void:
	# Logged so a missing map can be traced to the last change (BUG-6)
	print("[Sync] Entering map %s (replacing %s)" % [map_id, get_worlds().map(func(w: World) -> String: return w.map_id)])
	for world in get_worlds():
		_remove_world(world, true)
	var world: World = _add_world(map_id, world_data)
	world.load_data(world_data)
