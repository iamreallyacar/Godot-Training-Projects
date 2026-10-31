class_name GameWorld
extends RefCounted
# The game's state and the rules that change it (see Documentation/Architecture.md). NewGame fills it

const WILD_MAP_SIZE: int = 50
const MAX_PLAYERS: int = 4

# The map a new character starts on
const START_MAP: int = 1

var catalog: TagCatalog = TagCatalog.new()

# Makes objects from content data; NewGame gives it to the world
var builder: ObjectBuilder

# The world's one source of random numbers; rules are handed it (see Documentation/Architecture.md)
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

# The id the next new object gets; a save keeps it, so the id of a defeated object is never used again
var next_object_id: int = 1

# The character in each slot, by slot number
var _slots: Dictionary[int, GameObject] = {}

# Every map, by map id
var _maps: Dictionary[int, GameMap] = {}

# Where each character taken off the maps left from: its "map" and its "location"
var _left_from: Dictionary[GameObject, Dictionary] = {}


# Makes a new wild map and returns it
func add_map(biome: String) -> GameMap:
	var map: GameMap = GameMap.new(_maps.size() + 1, WILD_MAP_SIZE, biome)
	_maps[map.id] = map
	return map


# Adds a map from a save, with its id and its objects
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


# Puts a new object on a tile of a map and gives it its id; an id is never given out again
func place(object: GameObject, map_id: int, tile: Vector2i) -> void:
	object.id = next_object_id
	next_object_id += 1
	map_with_id(map_id).place(object, tile)


# Moves an object in the world to a tile of a map; it stays the same object, with its Next Turn
func move_to_map(object: GameObject, map_id: int, tile: Vector2i) -> void:
	map_of(object).remove(object)
	map_with_id(map_id).place(object, tile)


# Takes a character off the map until it comes back; it remembers its tile, and this where it was
func take_off_map(character: GameObject) -> void:
	_left_from[character] = {"map": character.map_id, "location": character.location}
	map_of(character).remove(character)


# Puts a character taken off the maps back where it left
func put_back(character: GameObject) -> void:
	assert(_left_from.has(character), "Object %d was not taken off a map" % character.id)
	var left: Dictionary = _left_from[character]
	var map_id: int = left["map"]
	var location: Location.Kind = left["location"]
	_left_from.erase(character)
	map_with_id(map_id).restore(character, character.tile, location)


# Returns the characters that left a map and are not back
func left_from(map_id: int) -> Array[GameObject]:
	var left: Array[GameObject] = []
	for character: GameObject in _left_from:
		if _left_from[character]["map"] == map_id:
			left.append(character)
	return left


# Returns how a character taken off the maps stood on its tile
func location_left(character: GameObject) -> Location.Kind:
	var location: Location.Kind = _left_from[character]["location"]
	return location


# Returns the player-controlled characters in slot order
func players() -> Array[GameObject]:
	var slots: Array[int] = _slots.keys()
	slots.sort()
	var in_order: Array[GameObject] = []
	for slot: int in slots:
		in_order.append(_slots[slot])
	return in_order


# Returns the player-controlled characters that are on a map, in slot order
func players_on_maps() -> Array[GameObject]:
	return players().filter(func(player: GameObject) -> bool: return player.map_id != GameObject.NO_MAP)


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
	_slots[slot] = character


# Returns the slot a character is in
func slot_of(character: GameObject) -> int:
	assert(_slots.values().has(character), "Object %d has no slot" % character.id)
	var slot: int = _slots.find_key(character)
	return slot


# Returns the player in the character slots with an object id
func player_with_id(id: int) -> GameObject:
	for player: GameObject in players():
		if player.id == id:
			return player
	assert(false, "Object %d is no player" % id)
	return null


# Returns what a player is told about the map they are on
func snapshot_for(viewer: GameObject) -> Dictionary:
	var map: GameMap = map_of(viewer)
	var object_snapshots: Array[Dictionary] = []
	for object: GameObject in map.objects:
		object_snapshots.append(object_snapshot(viewer, object))
	return {"map_id": map.id, "size": map.size, "biome": map.biome, "objects": object_snapshots}


# Returns what a player is told about an object, which depends on who is looking
func object_snapshot(viewer: GameObject, object: GameObject) -> Dictionary:
	var told: Dictionary = object.snapshot()
	told["seen_as"] = Relations.seen_by(viewer, object)
	told["is_player"] = players().has(object)
	return told


# Returns whether an action would do anything
func can_apply(actor: GameObject, action: Dictionary) -> bool:
	var action_type: String = action["type"]
	match action_type:
		"move":
			return MoveAction.can_apply(self, actor, action)
		"click":
			return ClickAction.can_apply(self, actor, action)
	assert(false, "Unknown action type %s" % action_type)
	return false


# Carries out an action and returns what clients are told about it
func apply_action(actor: GameObject, action: Dictionary) -> Array[Dictionary]:
	if not can_apply(actor, action):
		return []

	# The action does something, so clients need to hear about it and about all it sets off
	var map_id: int = actor.map_id
	var context: ActionContext = ActionContext.new(self)
	var action_type: String = action["type"]
	match action_type:
		"move":
			MoveAction.apply(context, actor, action)
		"click":
			ClickAction.apply(context, actor, action)
		_:
			assert(false, "Unknown action type %s" % action_type)
	context.run()

	# Only clients on the map it happened on hear it
	for result: Dictionary in context.results:
		result["map"] = map_id
	return context.results


# Takes an object out of the world
func remove(object: GameObject) -> void:
	map_of(object).remove(object)
