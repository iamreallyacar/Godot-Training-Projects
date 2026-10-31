class_name TagDefinition
extends RefCounted
# What a tag declares, shared by every object that has it (see Requirements/Objects.md, Tags).
# Code tags and content tags are both read by from_data, so both pass the same checks

enum Lifetime { PERMANENT, TEMPORARY, REMOVABLE }
enum AddedAgain { NOTHING, RESET_DURATION, ADD_STACK }

const DATA_KEYS: Array[String] = [
	"name", "description", "requires", "exclusive_group", "lifetime", "added_again",
	"works_in", "properties", "reacts_to",
]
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
	for key: String in DATA_KEYS:
		assert(data.has(key), "Tag declaration is missing %s" % key)
	for key: String in data:
		assert(DATA_KEYS.has(key), "Tag declaration has unknown key %s" % key)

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
	definition._check()
	return definition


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


# Stops on a declaration the game cannot use; lifetime and stacking are only declared until a
# status effect needs them (see Lifetime in Documentation/Architecture.md)
func _check() -> void:
	assert(not description.is_empty(), "Tag %s needs a description" % name)
	assert(not works_in.is_empty(), "Tag %s works in no location" % name)
	assert(lifetime != Lifetime.TEMPORARY, "Tag %s is temporary, which nothing needs yet" % name)
	assert(
		added_again == AddedAgain.NOTHING,
		"Tag %s resets or stacks when added again, which nothing needs yet" % name
	)
