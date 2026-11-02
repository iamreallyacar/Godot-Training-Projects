extends GdUnitTestSuite
# Checks that a world comes back from a save as it was
# Covers: Requirements/Save and Load#Save Contents
# Covers: Requirements/Turn Rules#Next Turn
# Covers: Requirements/Multiplayer#Character Slots
# Covers: Requirements/Objects#Tags

const SAVED_AT: String = "2026-11-01 12:00:00"
const SECOND_MAP: int = 2
const FOREST_TILE: Vector2i = Vector2i(10, 12)

# A float JSON brings back exactly; most come back a few 1e-12 away
const EXACT_TICKS: float = 1234.5

var _content: Dictionary
var _world: GameWorld


# Starts every test with a player on each of two maps
func before_test() -> void:
	_content = ContentFile.load_folder(ContentFile.FOLDER)
	_world = NewGame.from_content(_content)
	NewGame.add_player(_world, 2)
	_world.move(_world.player_in_slot(2), Place.on_map(SECOND_MAP, FOREST_TILE, _world.player_in_slot(2).location))


# Returns a world as a save file would bring it back
func _reloaded(world: GameWorld) -> GameWorld:
	return WorldSave.from_data(_as_read(world), _content)


# Returns a world's save data as it is read from a file
func _as_read(world: GameWorld) -> Dictionary:
	var read: Dictionary = JSON.parse_string(SaveFolder.text(WorldSave.to_data(world, SAVED_AT)))
	return read


# Returns the first object on a map with a tag
func _with_tag(world: GameWorld, map_id: int, tag_name: StringName) -> GameObject:
	for object: GameObject in world.map_with_id(map_id).objects:
		if object.has_tag(tag_name) and not world.players().has(object):
			return object
	assert(false, "Map %d has no object with tag %s" % [map_id, tag_name])
	return null


# Returns the names of an object's tags in order
func _tag_names(object: GameObject) -> Array[StringName]:
	var names: Array[StringName] = []
	for held: ObjectTag in object.tags():
		names.append(held.tag_name)
	return names


# Returns the object on a world's maps with an id
func _object(world: GameWorld, id: int) -> GameObject:
	for map_id: int in world.map_ids():
		for object: GameObject in world.map_with_id(map_id).objects:
			if object.id == id:
				return object
	assert(false, "No object has id %d" % id)
	return null


func test_a_reloaded_world_saves_to_the_same_text() -> void:
	var enemy: GameObject = _with_tag(_world, SECOND_MAP, HealthTag.NAME)
	_world.remove(enemy)
	var actor: ActorTag = _world.player_in_slot(2).tag(ActorTag.NAME)
	actor.next_turn = EXACT_TICKS
	var saved: String = SaveFolder.text(WorldSave.to_data(_world, SAVED_AT))
	var again: String = SaveFolder.text(WorldSave.to_data(_reloaded(_world), SAVED_AT))
	assert_str(again).is_equal(saved)


func test_a_save_records_its_version_and_when_it_was_saved() -> void:
	var data: Dictionary = WorldSave.to_data(_world, SAVED_AT)
	assert_int(data["version"]).is_equal(WorldSave.VERSION)
	assert_str(data["saved_at"]).is_equal(SAVED_AT)


func test_players_keep_their_slots_maps_and_tiles() -> void:
	var loaded: GameWorld = _reloaded(_world)
	assert_int(loaded.player_in_slot(1).id).is_equal(_world.player_in_slot(1).id)
	assert_int(loaded.player_in_slot(2).map_id).is_equal(SECOND_MAP)
	assert_object(loaded.player_in_slot(2).tile).is_equal(FOREST_TILE)
	var actor: ActorTag = loaded.player_in_slot(2).tag(ActorTag.NAME)
	assert_str(actor.group).is_equal("Player 2")


func test_maps_keep_their_ids_sizes_and_biomes() -> void:
	var loaded: GameWorld = _reloaded(_world)
	assert_array(loaded.map_ids()).is_equal(_world.map_ids())
	assert_str(loaded.map_with_id(SECOND_MAP).biome).is_equal("Forest")
	assert_int(loaded.map_with_id(SECOND_MAP).size).is_equal(GameWorld.WILD_MAP_SIZE)


func test_a_map_keeps_its_objects_in_arrival_order() -> void:
	var loaded: GameWorld = _reloaded(_world)
	for map_id: int in _world.map_ids():
		var saved_ids: Array = _world.map_with_id(map_id).objects.map(func(o: GameObject) -> int: return o.id)
		var loaded_ids: Array = loaded.map_with_id(map_id).objects.map(func(o: GameObject) -> int: return o.id)
		assert_array(loaded_ids).is_equal(saved_ids)


func test_objects_keep_how_they_are_on_their_tile() -> void:
	var loaded: GameWorld = _reloaded(_world)
	assert_int(loaded.player_in_slot(1).location).is_equal(Location.Kind.STANDING)
	assert_int(_with_tag(loaded, 1, MapExitTag.NAME).location).is_equal(Location.Kind.FIXED)


func test_a_defeated_enemy_stays_gone_and_its_id_is_not_given_out_again() -> void:
	var enemy: GameObject = _with_tag(_world, SECOND_MAP, HealthTag.NAME)
	_world.remove(enemy)
	var loaded: GameWorld = _reloaded(_world)
	assert_array(loaded.map_with_id(SECOND_MAP).objects.map(func(o: GameObject) -> int: return o.id)) \
		.not_contains([enemy.id])
	assert_int(NewGame.add_player(loaded, 3).id).is_equal(NewGame.add_player(_world, 3).id)


func test_hurt_objects_keep_their_hp() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var health: HealthTag = enemy.tag(HealthTag.NAME)
	health.hp = 1
	var loaded: HealthTag = _object(_reloaded(_world), enemy.id).tag(HealthTag.NAME)
	assert_int(loaded.hp).is_equal(1)


func test_next_turn_comes_back_closer_than_the_turn_cycle_can_tell() -> void:
	var enemy: GameObject = _with_tag(_world, 1, ActorTag.NAME)
	var actor: ActorTag = enemy.tag(ActorTag.NAME)
	actor.next_turn = 10000.0 / 7.0
	var loaded: ActorTag = _object(_reloaded(_world), enemy.id).tag(ActorTag.NAME)
	assert_float(loaded.next_turn).is_equal_approx(10000.0 / 7.0, TurnCycle.READY_SNAP_TICKS)


func test_attribute_changes_are_kept() -> void:
	var player: GameObject = _world.player_in_slot(1)
	var attributes: AttributesTag = player.tag(AttributesTag.NAME)
	attributes.changes[AttributesTag.STR] = -2
	var level: int = Stats.attribute(player, AttributesTag.STR)
	assert_int(Stats.attribute(_reloaded(_world).player_in_slot(1), AttributesTag.STR)).is_equal(level)


func test_an_exit_still_leads_where_it_led() -> void:
	var exit: MapExitTag = _with_tag(_world, 1, MapExitTag.NAME).tag(MapExitTag.NAME)
	var loaded: MapExitTag = _with_tag(_reloaded(_world), 1, MapExitTag.NAME).tag(MapExitTag.NAME)
	assert_int(loaded.map_id).is_equal(exit.map_id)
	assert_object(loaded.tile).is_equal(exit.tile)


func test_tags_keep_the_order_they_were_added_in() -> void:
	var player: GameObject = _world.player_in_slot(1)
	var order: Array[StringName] = _tag_names(player)
	assert_array(_tag_names(_reloaded(_world).player_in_slot(1))).is_equal(order)


func test_the_save_lists_tags_in_order_as_an_array() -> void:
	var data: Dictionary = WorldSave.to_data(_world, SAVED_AT)
	var first_object: Dictionary = data["objects"][0]
	var first_tag: Dictionary = first_object["tags"][0]
	assert_str(first_tag["tag"]).is_equal(_tag_names(_world.start_map().objects[0])[0])


func test_random_numbers_carry_on_from_where_they_were() -> void:
	_world.rng.seed = 987654321987654321
	_world.rng.randi()
	var loaded: GameWorld = _reloaded(_world)
	assert_int(loaded.rng.seed).is_equal(_world.rng.seed)
	for draw: int in 8:
		assert_int(loaded.rng.randi()).is_equal(_world.rng.randi())


func test_the_world_seed_and_next_map_id_come_back() -> void:
	_world.world_seed = 123456789
	_world.next_map_id = 9
	var loaded: GameWorld = _reloaded(_world)
	assert_int(loaded.world_seed).is_equal(123456789)
	assert_int(loaded.next_map_id).is_equal(9)


func test_a_tag_keeps_its_own_properties() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var species: ObjectTag = enemy.tag(&"Slime")
	species.give_properties({PropertyCatalog.NAME: "Big Slime"})
	var loaded: GameObject = _object(_reloaded(_world), enemy.id)
	assert_str(Properties.string_value(loaded, PropertyCatalog.NAME)).is_equal("Big Slime")
	assert_str(Properties.string_value(loaded, PropertyCatalog.SPRITE)) \
		.is_equal(Properties.string_value(enemy, PropertyCatalog.SPRITE))


func test_only_a_tags_own_properties_are_saved() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var species: ObjectTag = enemy.tag(&"Slime")
	species.give_properties({PropertyCatalog.NAME: "Big Slime"})
	var data: Dictionary = WorldSave.to_data(_world, SAVED_AT)
	var saved_enemy: Dictionary = data["objects"][1]
	for saved_tag: Dictionary in saved_enemy["tags"]:
		var own: Dictionary = saved_tag["properties"]
		var expected: Array = [PropertyCatalog.NAME] if saved_tag["tag"] == "Slime" else []
		assert_array(own.keys()).is_equal(expected)


func test_merged_values_are_calculated_not_saved() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var saved: Dictionary = _as_read(_world)
	var changed: Dictionary = _content.duplicate(true)
	for tag_data: Dictionary in changed["tags"]:
		if tag_data["name"] == "Slime":
			tag_data["properties"]["max_hp_flat"] = 40
	var loaded: GameWorld = WorldSave.from_data(saved, changed)
	assert_int(Stats.max_hp(_object(loaded, enemy.id))).is_equal(Stats.max_hp(enemy) + 40)


func test_a_loaded_world_can_still_build_a_new_character() -> void:
	var character: GameObject = NewGame.add_player(_reloaded(_world), 3)
	assert_bool(character.has_tag(CharacterTag.NAME)).is_true()


func test_a_player_with_no_slot_fails() -> void:
	await assert_error(func() -> void: _world.slot_of(_world.start_map().objects[1])) \
		.is_runtime_error("Assertion failed: Object %d has no slot" % _world.start_map().objects[1].id)


func test_the_save_lists_every_object_flat_with_its_place() -> void:
	var data: Dictionary = WorldSave.to_data(_world, SAVED_AT)
	var objects: Array = data["objects"]
	var map: Dictionary = data["maps"][0]
	assert_int(objects.size()).is_equal(_world.objects().size())
	assert_bool(map.has("objects")).is_false()
	var player: Dictionary = objects[0]
	assert_str(player["place"]["kind"]).is_equal("map")
	assert_str(player["place"]["location"]).is_equal("standing")


func test_each_map_keeps_its_arrival_order() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	_world.move(enemy, Place.on_map(SECOND_MAP, FOREST_TILE, enemy.location))
	_world.move(enemy, Place.on_map(GameWorld.START_MAP, enemy.tile, enemy.location))
	var ids: Array = _world.start_map().objects.map(func(object: GameObject) -> int: return object.id)
	var loaded: GameMap = _reloaded(_world).start_map()
	assert_array(loaded.objects.map(func(object: GameObject) -> int: return object.id)).is_equal(ids)


func test_the_indexes_are_built_again_on_loading() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var loaded: GameWorld = _reloaded(_world)
	var map: GameMap = loaded.start_map()
	assert_array(map.objects_at(enemy.tile)).contains([_object(loaded, enemy.id)])
	assert_array(map.actors()).contains([_object(loaded, enemy.id)])


func test_an_object_in_a_container_comes_back_in_it() -> void:
	var trail: GameObject = _with_tag(_world, 1, MapExitTag.NAME)
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	_world.move(trail, Place.in_container(enemy.id, 2, Location.Kind.EQUIPPED))
	var loaded: GameWorld = _reloaded(_world)
	var holder: GameObject = _object(loaded, enemy.id)
	assert_array(holder.equipped()).contains([loaded.object_with_id(trail.id)])
	assert_int(loaded.object_with_id(trail.id).place.slot).is_equal(2)


func test_an_object_nowhere_stays_nowhere_and_keeps_where_it_comes_back_to() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var tile: Vector2i = enemy.tile
	_world.move(enemy, Place.nowhere(enemy.place))
	var loaded: GameObject = _reloaded(_world).object_with_id(enemy.id)
	assert_bool(loaded.place.is_nowhere()).is_true()
	assert_object(loaded.place.returns_to.tile).is_equal(tile)


func test_a_floor_and_an_edge_are_saved() -> void:
	var enemy: GameObject = _with_tag(_world, 1, HealthTag.NAME)
	var wall_place: Place = Place.on_map(enemy.map_id, enemy.tile, Location.Kind.FIXED, Place.FIRST_FLOOR, Place.Edge.VERTICAL)
	_world.move(enemy, wall_place)
	var loaded: Place = _object(_reloaded(_world), enemy.id).place
	assert_int(loaded.floor_number).is_equal(Place.FIRST_FLOOR)
	assert_int(loaded.edge).is_equal(Place.Edge.VERTICAL)
