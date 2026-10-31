class_name ObjectTag
extends RefCounted
# Gives an object something it is or does (see Requirements/Objects.md). Tags are added when the slice needs them

var tag_name: StringName
var required_tags: Array[StringName]


# Makes a tag with its name and the tags an object needs before it can have this one
func _init(new_name: StringName, new_required_tags: Array[StringName]) -> void:
	tag_name = new_name
	required_tags = new_required_tags
