class_name ObjectTag
extends RefCounted
# One object's copy of a tag (see Requirements/Objects.md). A mechanic tag extends this with its own
# state; a content tag is this class alone, so a species or trait needs no code

var definition: TagDefinition
var tag_name: StringName
var required_tags: Array[StringName]

# What this tag gives its object: the declared properties, with this copy's own on top
var properties: Dictionary[StringName, Variant]

# The properties this copy has on top of the declared ones; a save holds only these, so what a tag
# declares always comes from content data
var own_properties: Dictionary[StringName, Variant] = {}


# Makes a tag from its declaration
func _init(new_definition: TagDefinition) -> void:
	definition = new_definition
	tag_name = definition.name
	required_tags = definition.requires
	properties = definition.properties


# Puts this copy's own property values on top of the declared ones
func give_properties(own: Dictionary[StringName, Variant]) -> void:
	own_properties = own
	properties = definition.properties.merged(own, true)


# Returns whether this tag works in a location
func works_at(location: Location.Kind) -> bool:
	return definition.works_in.has(location)


# Fills this tag's values when a new object is created, once it has all its tags; never on loading
func on_created(_object: GameObject) -> void:
	pass


# Reacts to an event this tag declares in reacts_to; every such tag says how
func react(event_name: StringName, _object: GameObject, _data: Dictionary, _context: ActionContext) -> void:
	assert(false, "Tag %s declares event %s but does not react to it" % [tag_name, event_name])


# Returns what clients are told about this tag, beyond its name and description
func told_to_clients(_object: GameObject) -> Dictionary:
	return {}


# Returns this tag's own state as plain data; content, saves and from_values share this shape
func to_values() -> Dictionary:
	return {}
