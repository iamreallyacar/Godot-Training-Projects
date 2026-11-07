class_name GameWorld
extends RefCounted
# The game's state and the rules that change it (see ARCHITECTURE.md). NewGame fills it

const WILD_MAP_SIZE: int = 50
const MAX_PLAYERS: int = 4

# The map a new character starts on
const START_MAP: int = 1

var catalog: TagCatalog = TagCatalog.new()

var relations: Relations = Relations.new()
var clock: WorldClock = WorldClock.new()

# Makes objects from content data; NewGame gives it to the world. It is kept, as a player can join after the
# world is made, and a loaded world gets it from content data too
var builder: ObjectBuilder

# The world's one source of random numbers; rules are handed it (see ARCHITECTURE.md)
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# What the map generator starts from, apart from rng, so play cannot change what is generated
var world_seed: int = 0

# The id the next new map gets; a save keeps it, so an id is never used again
var next_map_id: int = 1

# The id the next new object gets; a save keeps it, so the id of a defeated object is never used again
var next_object_id: int = 1

# The character in each slot, by slot number
var _slots: Dictionary[int, GameObject] = {}

# Every map, by map id
var _maps: Dictionary[int, GameMap] = {}

# The slot of each character in one
var _slot_numbers: Dictionary[GameObject, int] = {}

# The characters in slot order
var _players: Array[GameObject] = []

# Every object in the world, wherever it is, by id
var _objects: Dictionary[int, GameObject] = {}

# Who is subscribed to each event, by event name; code subscribes, so this is not saved
var _listeners: Dictionary[StringName, Array] = {}

# In the order they were added, by save key
var _systems: Dictionary[String, WorldSystem] = {}


func _init() -> void:
	add_system(relations)
	add_system(clock)


func add_system(system: WorldSystem) -> void:
	var key: String = system.save_key()
	assert(not _systems.has(key), "There already is a world system %s" % key)
	_systems[key] = system
	for event_name: StringName in system.heard_events():
		subscribe(event_name, system)


func systems() -> Array[WorldSystem]:
	var all: Array[WorldSystem] = []
	all.assign(_systems.values())
	return all


# Makes a new wild map and returns it
func add_map(biome: String) -> GameMap:
	var map: GameMap = GameMap.new(next_map_id, WILD_MAP_SIZE, biome)
	next_map_id += 1
	_maps[map.id] = map
	return map


# Adds a map from a save, with its id
func add_loaded_map(map: GameMap) -> void:
	assert(not _maps.has(map.id), "There already is a map %d" % map.id)
	_maps[map.id] = map


# Returns every map id in order
func map_ids() -> Array[int]:
	var ids: Array[int] = _maps.keys()
	ids.sort()
	return ids


# Returns the map with an id
func map_with_id(id: int) -> GameMap:
	assert(_maps.has(id), "There is no map %d" % id)
	return _maps[id]


# Returns the map an object is on
func map_of(object: GameObject) -> GameMap:
	assert(object.map_id != GameObject.NO_MAP, "Object %d is on no map" % object.id)
	return map_with_id(object.map_id)


# Returns the map a new character starts on
func start_map() -> GameMap:
	return map_with_id(START_MAP)


# Returns whether an object with an id is in the world
func has_object(id: int) -> bool:
	return _objects.has(id)


# Returns the object with an id
func object_with_id(id: int) -> GameObject:
	assert(_objects.has(id), "No object has id %d" % id)
	return _objects[id]


# Returns every object in the world, wherever it is
func objects() -> Array[GameObject]:
	var all: Array[GameObject] = []
	all.assign(_objects.values())
	return all


# Puts a new object on a tile of a map in the location generation gives it
func place(object: GameObject, map_id: int, tile: Vector2i) -> void:
	add(object)
	move(object, Place.generated(object, map_id, tile))


# Gives a new object its id and takes it into the world, nowhere yet; an id is never given out again
func add(object: GameObject) -> void:
	assert(object.id == 0, "Object %d is in a world already" % object.id)
	object.id = next_object_id
	next_object_id += 1
	_objects[object.id] = object


# Takes in an object from a save, with its id, nowhere yet
func add_loaded(object: GameObject) -> void:
	assert(not _objects.has(object.id), "There already is an object %d" % object.id)
	_objects[object.id] = object


# Gives an object a new place. This is the only way a place changes, so the maps' indexes and the
# containers' contents always agree with it. A bad place stops here, with nothing changed
func move(object: GameObject, where: Place) -> void:
	var problem: String = _move_problem(object, where)
	assert(problem.is_empty(), problem)
	var from: Place = object.place

	# A step on one map keeps the object's arrival, which leaving and coming back would lose
	if from.is_on_map() and where.is_on_map() and from.map_id == where.map_id:
		object.place = where
		map_with_id(where.map_id).shift(object, from)
		return

	# Anything else leaves one place and arrives in another
	_leave(object)
	object.place = where
	if where.is_on_map():
		map_with_id(where.map_id).arrive(object)
	elif where.is_in_container():
		object_with_id(where.container_id).contents.append(object)


# Adds a tag to an object in the world, as a rule in play does. Does nothing if the object has it. Whoever calls
# this tells clients of what changed, as no result is made here
func gain_tag(object: GameObject, new_tag: ObjectTag) -> void:
	if object.has_tag(new_tag.tag_name):
		return
	object.add_tag(new_tag)
	new_tag.on_added(object)
	_tags_changed(object)


# Takes a tag from an object in the world, as a rule in play does. Whoever calls this tells clients too
func lose_tag(object: GameObject, tag_name: StringName) -> void:
	var lost: ObjectTag = object.tag(tag_name)
	object.remove_tag(tag_name)
	lost.on_removed(object)
	_tags_changed(object)


# Takes an object out of the world; what it holds must have gone somewhere first
func remove(object: GameObject) -> void:
	assert(object.contents.is_empty(), "Object %d still holds objects, and nothing says where they go" % object.id)
	move(object, Place.nowhere())
	_objects.erase(object.id)


# Has a listener hear an event from every object, after that object's tags
func subscribe(event_name: StringName, listener: EventListener) -> void:
	assert(not listeners_of(event_name).has(listener), "A listener is already subscribed to %s" % event_name)
	if not _listeners.has(event_name):
		_listeners[event_name] = []
	_listeners[event_name].append(listener)


# Returns who is subscribed to an event, in the order they subscribed
func listeners_of(event_name: StringName) -> Array[EventListener]:
	var listeners: Array[EventListener] = []
	if _listeners.has(event_name):
		listeners.assign(_listeners[event_name])
	return listeners


# Returns the player-controlled characters in slot order
func players() -> Array[GameObject]:
	return _players.duplicate()


# Returns the player-controlled characters that are on a map, in slot order
func players_on_maps() -> Array[GameObject]:
	var on_maps: Array[GameObject] = []
	for player: GameObject in _players:
		if player.map_id != GameObject.NO_MAP:
			on_maps.append(player)
	return on_maps


# Returns the player-controlled characters on a map, in slot order
func players_on(map_id: int) -> Array[GameObject]:
	return players_on_maps().filter(func(player: GameObject) -> bool: return player.map_id == map_id)


# Returns whether a character is in a slot
func is_player(object: GameObject) -> bool:
	return _slot_numbers.has(object)


# Returns whether a character slot holds a character
func has_player(slot: int) -> bool:
	return _slots.has(slot)


# Returns the character in a slot
func player_in_slot(slot: int) -> GameObject:
	assert(has_player(slot), "Slot %d has no character" % slot)
	return _slots[slot]


# Puts a character in an empty slot and makes it that player's group
func assign_slot(slot: int, character: GameObject) -> void:
	assert(slot >= 1 and slot <= MAX_PLAYERS, "There is no character slot %d" % slot)
	assert(not has_player(slot), "Slot %d already has a character" % slot)
	var actor: ActorTag = character.tag(ActorTag.NAME)
	actor.group = Relations.player_group(slot)
	actor.controller = PlayerControl.new()
	_slots[slot] = character
	_slot_numbers[character] = slot
	_players.append(character)
	_players.sort_custom(func(first: GameObject, second: GameObject) -> bool: return slot_of(first) < slot_of(second))


# Returns the slot a character is in
func slot_of(character: GameObject) -> int:
	assert(_slot_numbers.has(character), "Object %d has no slot" % character.id)
	return _slot_numbers[character]


# Returns what a player is told about the map they are on
func snapshot_for(viewer: GameObject) -> Dictionary:
	var map: GameMap = map_of(viewer)
	var object_snapshots: Array[Dictionary] = []
	for object: GameObject in map.objects:
		object_snapshots.append(object_snapshot(viewer, object))
	return {"map_id": map.id, "size": map.size, "biome": map.biome, "terrain": map.terrain, "objects": object_snapshots}


# Returns what a player is told about an object, which depends on who is looking
func object_snapshot(viewer: GameObject, object: GameObject) -> Dictionary:
	var told: Dictionary = object.snapshot()
	told.merge(_viewer_fields(viewer, object))
	return told


# Returns the fields of an object that can change while a player watches, as that player sees it
func told_fields(viewer: GameObject, object: GameObject) -> Dictionary:
	var fields: Dictionary = object.told_fields()
	fields.merge(_viewer_fields(viewer, object))
	return fields


# Returns what a player is told about an object that depends on who is looking
func _viewer_fields(viewer: GameObject, object: GameObject) -> Dictionary:
	return {"seen_as": relations.seen_by(viewer, object), "is_player": is_player(object)}


# Returns why an object cannot go to a place, or nothing if it can
func _move_problem(object: GameObject, where: Place) -> String:
	if _objects.get(object.id) != object:
		return "Object %d is not in this world" % object.id
	if where.is_in_container():
		return _container_problem(object, where)
	if not where.is_on_map():
		return ""

	# The tile must be on the map
	if not _maps.has(where.map_id):
		return "There is no map %d" % where.map_id
	var map: GameMap = _maps[where.map_id]
	return "" if map.is_inside(where.tile) else "Tile %s is outside a %d x %d map" % [where.tile, map.size, map.size]


# Returns why an object cannot go in a container, walking outwards: it must not end up inside itself
func _container_problem(object: GameObject, where: Place) -> String:
	var around: Place = where
	while around.is_in_container():
		if not _objects.has(around.container_id):
			return "No object has id %d" % around.container_id
		var container: GameObject = _objects[around.container_id]
		if container == object:
			return "Object %d would end up inside itself" % object.id
		around = container.place
	return ""


# Takes an object out of the map or the container it is in
func _leave(object: GameObject) -> void:
	var from: Place = object.place
	if from.is_on_map():
		map_with_id(from.map_id).depart(object)
	elif from.is_in_container():
		object_with_id(from.container_id).contents.erase(object)


# Tells an object's tags that the set changed, and its map to check its Actor tag
func _tags_changed(object: GameObject) -> void:
	for held: ObjectTag in object.tags():
		held.on_tags_changed(object)
	if object.place.is_on_map():
		map_with_id(object.map_id).refresh_actor(object)
