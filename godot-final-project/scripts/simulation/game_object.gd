class_name GameObject
extends RefCounted
# A thing in the game world (see Requirements/Objects.md). Tags are added when the slice needs them

# What map_id holds for an object on no map; no map has this id
const NO_MAP: int = 0

var id: int = 0
var map_id: int = NO_MAP
var tile: Vector2i = Vector2i.ZERO
var location: Location.Kind = Location.Kind.UNPLACED

var _tags: Dictionary[StringName, ObjectTag] = {}


# Gives this object a tag. Required tags must be here already; TagCatalog.give brings them along
func add_tag(new_tag: ObjectTag) -> void:
	if has_tag(new_tag.tag_name):
		return
	for required: StringName in new_tag.required_tags:
		assert(has_tag(required), "Tag %s requires tag %s" % [new_tag.tag_name, required])
	_check_exclusive_group(new_tag)
	_tags[new_tag.tag_name] = new_tag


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


# Returns what clients are told about this object
func snapshot() -> Dictionary:
	var told: Dictionary = {
		"id": id,
		"tile": tile,
		"name": Properties.string_value(self, PropertyCatalog.NAME),
		"sprite": Properties.string_value(self, PropertyCatalog.SPRITE),
		"tags": _tag_snapshots(),
	}

	# Each working tag adds what it wants clients to know
	for working: ObjectTag in working_tags():
		told.merge(working.told_to_clients(self))
	return told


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
