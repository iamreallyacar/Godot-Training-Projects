class_name TagCatalog
extends RefCounted
# Knows every tag that exists and gives them to objects with the tags they require

var _definitions: Dictionary[StringName, TagDefinition] = {}

# Makes a mechanic tag from its values, by tag name; a content tag has none
var _factories: Dictionary[StringName, Callable] = {}


# Makes a catalog that knows every mechanic tag
func _init() -> void:
	_add_mechanic_tag(AttributesTag.DEFINITION, AttributesTag.from_values)
	_add_mechanic_tag(ActorTag.DEFINITION, ActorTag.from_values)
	_add_mechanic_tag(HealthTag.DEFINITION, HealthTag.from_values)
	_add_mechanic_tag(CharacterTag.DEFINITION, CharacterTag.from_values)


# Adds a tag that is plain data, such as a species
func add_content_tag(definition: TagDefinition) -> void:
	assert(not _definitions.has(definition.name), "Tag %s is declared twice" % definition.name)
	_definitions[definition.name] = definition


# Gives an object tags, each entry being {"tag", "properties", "values"}. A required tag comes from
# its entry if the same list has one; otherwise it is added with no values
func give(object: GameObject, entries: Array[Dictionary]) -> void:
	var by_name: Dictionary[StringName, Dictionary] = {}
	for entry: Dictionary in entries:
		var tag_name: StringName = entry["tag"]
		var values: Dictionary = entry["values"]
		assert(_definitions.has(tag_name), "No tag is called %s" % tag_name)
		assert(_factories.has(tag_name) or values.is_empty(), "Content tag %s keeps no values" % tag_name)
		by_name[tag_name] = entry
	for tag_name: StringName in by_name:
		_give_with_requirements(object, tag_name, by_name)


# Adds a mechanic tag and what makes it
func _add_mechanic_tag(definition: TagDefinition, factory: Callable) -> void:
	add_content_tag(definition)
	_factories[definition.name] = factory


# Gives one tag, after the tags it requires
func _give_with_requirements(
	object: GameObject, tag_name: StringName, by_name: Dictionary[StringName, Dictionary]
) -> void:
	if object.has_tag(tag_name):
		return
	for required: StringName in _definitions[tag_name].requires:
		_give_with_requirements(object, required, by_name)
	var entry: Dictionary = by_name.get(tag_name, {"properties": {}, "values": {}})
	object.add_tag(_make(tag_name, entry))


# Makes one object's copy of a tag
func _make(tag_name: StringName, entry: Dictionary) -> ObjectTag:
	var values: Dictionary = entry["values"]
	var own_properties: Dictionary = entry["properties"]
	var tag: ObjectTag = _new_tag(tag_name, values)
	tag.give_properties(PropertyCatalog.read_all(own_properties))
	return tag


# Makes a tag of the right class
func _new_tag(tag_name: StringName, values: Dictionary) -> ObjectTag:
	if _factories.has(tag_name):
		var made: ObjectTag = _factories[tag_name].call(values)
		return made
	return ObjectTag.new(_definitions[tag_name])
