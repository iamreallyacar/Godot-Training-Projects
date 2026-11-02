class_name TagCatalog
extends RefCounted
# Knows every tag that exists and gives them to objects with the tags they require

var _definitions: Dictionary[StringName, TagDefinition] = {}

# Makes a mechanic tag from its values, by tag name; a content tag has none
var _factories: Dictionary[StringName, Callable] = {}

# Says what is wrong with a tag's values in a content entry, by tag name, for a tag that takes any
var _value_checks: Dictionary[StringName, Callable] = {}

# Says what is wrong with a tag's values in a save, for a tag whose saved state differs from its content
var _saved_value_checks: Dictionary[StringName, Callable] = {}


# Makes a catalog that knows every mechanic tag
func _init() -> void:
	_add_mechanic_tag(AttributesTag.DEFINITION, AttributesTag.from_values)
	_add_mechanic_tag(ActorTag.DEFINITION, ActorTag.from_values)
	_add_mechanic_tag(HealthTag.DEFINITION, HealthTag.from_values)
	_add_mechanic_tag(CharacterTag.DEFINITION, CharacterTag.from_values)
	_add_mechanic_tag(MapExitTag.DEFINITION, MapExitTag.from_values)
	_add_mechanic_tag(ObstacleTag.DEFINITION, ObstacleTag.from_values)
	_value_checks[AttributesTag.NAME] = AttributesTag.value_problems
	_value_checks[ActorTag.NAME] = ActorTag.value_problems
	_value_checks[MapExitTag.NAME] = MapExitTag.value_problems
	_saved_value_checks[AttributesTag.NAME] = AttributesTag.saved_value_problems
	_saved_value_checks[ActorTag.NAME] = ActorTag.saved_value_problems
	_saved_value_checks[HealthTag.NAME] = HealthTag.saved_value_problems


# Adds a tag that is plain data, such as a species
func add_content_tag(definition: TagDefinition) -> void:
	assert(not _definitions.has(definition.name), "Tag %s is declared twice" % definition.name)
	_definitions[definition.name] = definition


# Returns whether a tag exists
func knows(tag_name: StringName) -> bool:
	return _definitions.has(tag_name)


# Returns a tag's declaration
func definition(tag_name: StringName) -> TagDefinition:
	assert(knows(tag_name), "No tag is called %s" % tag_name)
	return _definitions[tag_name]


# Returns what is wrong with a tag's values in a content entry; a new object's state is not content
func value_problems(tag_name: StringName, values: Dictionary) -> Array[String]:
	if _value_checks.has(tag_name):
		var found: Array[String] = _value_checks[tag_name].call(values)
		return found
	if values.is_empty():
		return []
	if _factories.has(tag_name):
		return ["%s takes no values from content data" % tag_name]
	return ["Content tag %s keeps no values" % tag_name]


# Returns what is wrong with a tag's values in a save
func saved_value_problems(tag_name: StringName, values: Dictionary) -> Array[String]:
	if _saved_value_checks.has(tag_name):
		var found: Array[String] = _saved_value_checks[tag_name].call(values)
		return found
	return value_problems(tag_name, values)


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


# Gives an object its saved tags in their saved order, which is what decides event order. Unlike give,
# nothing is brought along: a missing requirement fails, and on_created never runs
func restore(object: GameObject, entries: Array[Dictionary]) -> void:
	for entry: Dictionary in entries:
		var tag_name: StringName = entry["tag"]
		object.add_tag(_make(tag_name, entry))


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
