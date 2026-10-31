class_name GameObject
extends RefCounted
# A thing in the game world (see Requirements/Objects.md). Tags are added when the slice needs them

var id: int = 0
var tile: Vector2i = Vector2i.ZERO
var sprite: String

var _tags: Dictionary[StringName, ObjectTag] = {}


# Makes an object that is not on a map yet
func _init(sprite_path: String) -> void:
	sprite = sprite_path


# Gives this object a tag; required tags come first, as a tag's values cannot be made up here
func add_tag(new_tag: ObjectTag) -> void:
	assert(not has_tag(new_tag.tag_name), "Object already has tag %s" % new_tag.tag_name)
	for required: StringName in new_tag.required_tags:
		assert(has_tag(required), "Tag %s requires tag %s" % [new_tag.tag_name, required])
	_tags[new_tag.tag_name] = new_tag


# Returns whether this object has a tag
func has_tag(tag_name: StringName) -> bool:
	return _tags.has(tag_name)


# Returns one of this object's tags
func tag(tag_name: StringName) -> ObjectTag:
	assert(has_tag(tag_name), "Object has no tag %s" % tag_name)
	return _tags[tag_name]


# Returns what clients are told about this object
func snapshot() -> Dictionary:
	return {"id": id, "tile": tile, "sprite": sprite}
