class_name Relations
extends WorldSystem
# How groups stand towards each other (see [[Requirements/Teams]]). A relation is its default until something
# changes it, so only the changed pairs are held and saved. Each player's group is named with
# PLAYER_GROUP_PREFIX

enum Relation { FRIENDLY, NEUTRAL, ENEMY }

# How a player sees an object, in the order Focus puts the objects on a tile (see [[Requirements/Controls]])
enum Seen { ENEMY, NEUTRAL, FRIENDLY, OWN_GROUP, NO_GROUP }

const KEY: String = "relations"
const DATA_KEYS: Array[String] = ["changed"]
const CHANGED_KEYS: Array[String] = ["first", "relation", "second"]

# What a save calls each relation; a name stays right if the enum's order changes
const RELATION_NAMES: Dictionary[String, Relation] = {
	"Friendly": Relation.FRIENDLY,
	"Neutral": Relation.NEUTRAL,
	"Enemy": Relation.ENEMY,
}

const DEFAULT_FRIENDLY: StringName = &"Default Friendly"
const DEFAULT_NEUTRAL: StringName = &"Default Neutral"
const DEFAULT_HOSTILE: StringName = &"Default Hostile"
const PLAYER_GROUP_PREFIX: String = "Player "

# The relations changed from their defaults, by _pair_of
var _changed: Dictionary[Array, Relation] = {}


func save_key() -> String:
	return KEY


func to_data() -> Dictionary:
	var changed: Array[Dictionary] = []
	for pair: Array in _changed:
		var relation_name: String = RELATION_NAMES.find_key(_changed[pair])
		var first: StringName = pair[0]
		var second: StringName = pair[1]
		changed.append({"first": String(first), "second": String(second), "relation": relation_name})
	return {"changed": changed}


func data_problems(data: Variant) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("The relations", data, DATA_KEYS)
	if not found.is_empty():
		return found
	var relations: Dictionary = data
	if not relations["changed"] is Array:
		return ["The changed relations must be a list"]
	var entries: Array = relations["changed"]
	var seen_pairs: Array[Array] = []
	for entry: Variant in entries:
		found.append_array(_changed_entry_problems(entry, seen_pairs))
	return found


func load_data(data: Dictionary) -> void:
	var entries: Array = data["changed"]
	for entry: Dictionary in entries:
		var first: StringName = entry["first"]
		var second: StringName = entry["second"]
		var relation_name: String = entry["relation"]
		change(first, second, RELATION_NAMES[relation_name])


# Sets the relation of a pair of groups; a rule goes through ActionContext.change_relation, so clients hear
func change(first: StringName, second: StringName, relation: Relation) -> void:
	assert(exists(first), "There is no group %s" % first)
	assert(exists(second), "There is no group %s" % second)
	assert(first != second, "A group's relation with itself cannot change")
	_changed[_pair_of(first, second)] = relation


func between(first: StringName, second: StringName) -> Relation:
	assert(exists(first), "There is no group %s" % first)
	assert(exists(second), "There is no group %s" % second)
	return _changed.get(_pair_of(first, second), _default_between(first, second))


# An object with no Actor tag has no group
func is_enemy(first: GameObject, second: GameObject) -> bool:
	if not first.has_tag(ActorTag.NAME) or not second.has_tag(ActorTag.NAME):
		return false
	var first_actor: ActorTag = first.tag(ActorTag.NAME)
	var second_actor: ActorTag = second.tag(ActorTag.NAME)
	return between(first_actor.group, second_actor.group) == Relation.ENEMY


func seen_by(viewer: GameObject, object: GameObject) -> Seen:
	if not object.has_tag(ActorTag.NAME):
		return Seen.NO_GROUP
	var viewer_actor: ActorTag = viewer.tag(ActorTag.NAME)
	var object_actor: ActorTag = object.tag(ActorTag.NAME)
	if viewer_actor.group == object_actor.group:
		return Seen.OWN_GROUP
	match between(viewer_actor.group, object_actor.group):
		Relation.ENEMY:
			return Seen.ENEMY
		Relation.NEUTRAL:
			return Seen.NEUTRAL
	return Seen.FRIENDLY


# Returns the group of the player in a slot
static func player_group(slot: int) -> StringName:
	return PLAYER_GROUP_PREFIX + str(slot)


# Returns whether a group exists
static func exists(group: StringName) -> bool:
	return group in [DEFAULT_FRIENDLY, DEFAULT_NEUTRAL, DEFAULT_HOSTILE] or group.begins_with(PLAYER_GROUP_PREFIX)


static func _default_between(first: StringName, second: StringName) -> Relation:
	if first == second:
		return Relation.FRIENDLY
	if first == DEFAULT_NEUTRAL or second == DEFAULT_NEUTRAL:
		return Relation.NEUTRAL
	if first == DEFAULT_HOSTILE or second == DEFAULT_HOSTILE:
		return Relation.ENEMY
	return Relation.FRIENDLY


# A relation is the same both ways, so a pair has one key whichever way round it is named
static func _pair_of(first: StringName, second: StringName) -> Array:
	return [first, second] if String(first) < String(second) else [second, first]


static func _changed_entry_problems(value: Variant, seen_pairs: Array[Array]) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("A changed relation", value, CHANGED_KEYS)
	if not found.is_empty():
		return found
	var entry: Dictionary = value
	if not entry["first"] is String or not entry["second"] is String:
		return ["A changed relation names an unknown group"]
	var first: StringName = entry["first"]
	var second: StringName = entry["second"]
	if not exists(first) or not exists(second):
		return ["A changed relation names an unknown group"]
	if first == second:
		return ["A changed relation must name two different groups"]
	if not entry["relation"] is String or not RELATION_NAMES.has(entry["relation"]):
		found.append("A changed relation must be one of %s" % [RELATION_NAMES.keys()])
	var pair: Array = _pair_of(first, second)
	if seen_pairs.has(pair):
		found.append("A pair of groups is listed twice in the changed relations")
	seen_pairs.append(pair)
	return found
