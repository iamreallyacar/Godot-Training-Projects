class_name TagDefinition
extends RefCounted
# What a tag declares, shared by every object that has it (see Requirements/Objects.md, Tags).
# Code tags and content tags are both read by from_data, so both pass the same checks

enum Lifetime { PERMANENT, TEMPORARY, REMOVABLE }
enum AddedAgain { NOTHING, RESET_DURATION, ADD_STACK }


# Every key a declaration has, with its type in plain data
const DATA_TYPES: Dictionary[String, int] = {
	"name": TYPE_STRING,
	"description": TYPE_STRING,
	"requires": TYPE_ARRAY,
	"exclusive_group": TYPE_STRING,
	"lifetime": TYPE_STRING,
	"added_again": TYPE_STRING,
	"works_in": TYPE_ARRAY,
	"properties": TYPE_DICTIONARY,
	"reacts_to": TYPE_ARRAY,
}
const LIFETIMES: Dictionary[String, Lifetime] = {
	"permanent": Lifetime.PERMANENT,
	"temporary": Lifetime.TEMPORARY,
	"removable": Lifetime.REMOVABLE,
}
const ADDED_AGAIN: Dictionary[String, AddedAgain] = {
	"nothing": AddedAgain.NOTHING,
	"reset_duration": AddedAgain.RESET_DURATION,
	"add_stack": AddedAgain.ADD_STACK,
}

var name: StringName
var description: String
var requires: Array[StringName] = []

# Empty for a tag in no exclusive group
var exclusive_group: StringName
var lifetime: Lifetime
var added_again: AddedAgain
var works_in: Array[Location.Kind] = []
var properties: Dictionary[StringName, Variant] = {}
var reacts_to: Array[StringName] = []


# Makes a declaration from plain data; every key is required, as no value can be made up here
static func from_data(data: Dictionary) -> TagDefinition:
	for key: String in DATA_TYPES:
		assert(data.has(key), "Tag declaration is missing %s" % key)
	for key: String in data:
		assert(DATA_TYPES.has(key), "Tag declaration has unknown key %s" % key)
	var problems: Array[String] = data_problems(data)
	assert(problems.is_empty(), "\n".join(problems))

	# The plain values are read one by one, so a wrong type stops here
	var definition: TagDefinition = TagDefinition.new()
	var tag_name: String = data["name"]
	var group: String = data["exclusive_group"]
	var lifetime_name: String = data["lifetime"]
	var added_again_name: String = data["added_again"]
	definition.name = tag_name
	definition.description = data["description"]
	definition.exclusive_group = group
	definition.lifetime = LIFETIMES[lifetime_name]
	definition.added_again = ADDED_AGAIN[added_again_name]
	definition._read_lists(data)
	return definition


# Returns what stops a declaration that has every key. Content checks call this too, so they can
# report a bad declaration instead of stopping. Lifetime and stacking are only declared: temporary tags,
# resetting and stacking stop here until a status effect needs them (see Requirements/Objects.md, Lifetime)
static func data_problems(data: Dictionary) -> Array[String]:
	var tag_name: String = data["name"]
	var lifetime_name: String = data["lifetime"]
	var added_again_name: String = data["added_again"]
	var description_text: String = data["description"]
	var found: Array[String] = _list_problems(data)
	if not found.is_empty():
		return found
	if description_text.is_empty():
		found.append("Tag %s needs a description" % tag_name)
	if not LIFETIMES.has(lifetime_name):
		found.append("Tag %s has no lifetime called %s" % [tag_name, lifetime_name])
	elif LIFETIMES[lifetime_name] == Lifetime.TEMPORARY:
		found.append("Tag %s is temporary, which nothing needs yet" % tag_name)
	if not ADDED_AGAIN.has(added_again_name):
		found.append("Tag %s has no added again rule called %s" % [tag_name, added_again_name])
	elif ADDED_AGAIN[added_again_name] != AddedAgain.NOTHING:
		found.append("Tag %s resets or stacks when added again, which nothing needs yet" % tag_name)

	# Where the tag works is the last thing to read
	var locations: Array = data["works_in"]
	if locations.is_empty():
		found.append("Tag %s works in no location" % tag_name)
	found.append_array(Location.problems(locations))
	return found


# Returns which of a declaration's lists hold anything but names
static func _list_problems(data: Dictionary) -> Array[String]:
	var found: Array[String] = []
	for key: String in ["requires", "works_in", "reacts_to"]:
		var list: Array = data[key]
		for entry: Variant in list:
			if not entry is String and not entry is StringName:
				found.append("Tag %s: %s must be a list of text" % [data["name"], key])
				break
	return found


# Reads the declared lists and properties
func _read_lists(data: Dictionary) -> void:
	var required: Array = data["requires"]
	var locations: Array = data["works_in"]
	var events: Array = data["reacts_to"]
	var declared: Dictionary = data["properties"]
	requires.assign(required)
	works_in = Location.parse(locations)
	reacts_to.assign(events)
	properties = PropertyCatalog.read_all(declared)
