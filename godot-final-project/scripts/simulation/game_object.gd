class_name GameObject
extends RefCounted
# A thing in the game world (see [[Requirements/Objects]]). Tags are added when the slice needs them

# What map_id holds for an object on no map; no map has this id
const NO_MAP: int = 0

const PLACE_IS_READ_ONLY: String = "Only GameWorld.move changes a place"

var id: int = 0

# Where this object is; only GameWorld.move writes it
var place: Place = Place.nowhere()

# The objects inside this one; only GameWorld.move changes it
var contents: Array[GameObject] = []

# What place says, for reading; each fails on writing, as a write here would pass the map's indexes by
var map_id: int:
	get:
		return place.map_id
	set(_value):
		assert(false, PLACE_IS_READ_ONLY)

var tile: Vector2i:
	get:
		assert(place.is_on_map(), "Object %d is on no tile" % id)
		return place.tile
	set(_value):
		assert(false, PLACE_IS_READ_ONLY)

var location: Location.Kind:
	get:
		return place.location
	set(_value):
		assert(false, PLACE_IS_READ_ONLY)

var _tags: Dictionary[StringName, ObjectTag] = {}


# Gives this object a tag, with no hooks: this is for creating and loading. A rule in play uses
# GameWorld.gain_tag. Required tags must be here already; TagCatalog.give brings them along
func add_tag(new_tag: ObjectTag) -> void:
	if has_tag(new_tag.tag_name):
		return
	for required: StringName in new_tag.required_tags:
		assert(has_tag(required), "Tag %s requires tag %s" % [new_tag.tag_name, required])
	_check_exclusive_group(new_tag)
	_tags[new_tag.tag_name] = new_tag


# Takes a tag away, with no hooks; a rule in play uses GameWorld.lose_tag
func remove_tag(tag_name: StringName) -> void:
	assert(has_tag(tag_name), "Object has no tag %s" % tag_name)
	for held: ObjectTag in _tags.values():
		assert(
			not held.required_tags.has(tag_name),
			"Tag %s requires tag %s, so %s cannot be lost" % [held.tag_name, tag_name, tag_name]
		)
	_tags.erase(tag_name)


# Returns whether this object has a tag
func has_tag(tag_name: StringName) -> bool:
	return _tags.has(tag_name)


# Returns whether this object has a tag that works where it is now; rules ask this, not has_tag
func works(tag_name: StringName) -> bool:
	return has_tag(tag_name) and _tags[tag_name].works_at(location)


# Returns the tags that work where this object is now, in the order they were added
func working_tags() -> Array[ObjectTag]:
	var working: Array[ObjectTag] = []
	for held: ObjectTag in _tags.values():
		if held.works_at(location):
			working.append(held)
	return working


# Returns every tag this object has, working or not, in the order they were added
func tags() -> Array[ObjectTag]:
	return _tags.values()


# Returns one of this object's tags
func tag(tag_name: StringName) -> ObjectTag:
	assert(has_tag(tag_name), "Object has no tag %s" % tag_name)
	return _tags[tag_name]


# Returns the objects equipped on this object
func equipped() -> Array[GameObject]:
	var worn: Array[GameObject] = []
	for held: GameObject in contents:
		if held.location == Location.Kind.EQUIPPED:
			worn.append(held)
	return worn


# Returns what clients are told about this object
func snapshot() -> Dictionary:
	var told: Dictionary = {
		"id": id,
		"tile": tile,
		"name": Properties.string_value(self, PropertyCatalog.NAME),
		"sprite": Properties.string_value(self, PropertyCatalog.SPRITE),
		"tags": _tag_snapshots(),
	}
	told.merge(told_fields())
	return told


# Returns what each working tag wants clients to know; these are what can change while a client watches
func told_fields() -> Dictionary:
	var fields: Dictionary = {}
	for working: ObjectTag in working_tags():
		fields.merge(working.told_to_clients(self))
	return fields


# Returns every tag's name and description; players can see all of them
func _tag_snapshots() -> Array[Dictionary]:
	var snapshots: Array[Dictionary] = []
	for held: ObjectTag in tags():
		snapshots.append({"name": held.tag_name, "description": held.definition.description})
	return snapshots


# Stops a second tag in an exclusive group; a rule that swaps tags must remove the old one first
func _check_exclusive_group(new_tag: ObjectTag) -> void:
	var group: StringName = new_tag.definition.exclusive_group
	if group.is_empty():
		return
	for held: ObjectTag in _tags.values():
		assert(
			held.definition.exclusive_group != group,
			"Tag %s is in exclusive group %s, where the object has %s" % [new_tag.tag_name, group, held.tag_name]
		)
