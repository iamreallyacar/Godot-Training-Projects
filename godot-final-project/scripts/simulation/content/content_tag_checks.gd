class_name ContentTagChecks
extends RefCounted
# Checks content tag declarations and teaches them to the catalog the entry checks use


# Returns what is wrong with every declaration; on no problems, the catalog knows every tag
static func problems(files: Dictionary, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	var tags: Array = ContentFile.all(files, "tags")
	var definitions: Array[TagDefinition] = []
	for tag: Dictionary in tags:
		var tag_name: String = tag["name"]
		var properties: Dictionary = tag["properties"]
		var declaration_problems: Array[String] = check_properties("Tag %s" % tag_name, properties)
		declaration_problems.append_array(TagDefinition.data_problems(tag))
		found.append_array(declaration_problems)
		if not declaration_problems.is_empty():
			continue

		# Nothing is left for from_data to stop on
		var definition: TagDefinition = TagDefinition.from_data(tag)
		catalog.add_content_tag(definition)
		definitions.append(definition)
	if not found.is_empty():
		return found

	# Every tag is known now, so what they name can be looked up
	for definition: TagDefinition in definitions:
		found.append_array(_definition_problems(definition, catalog))
	return found


# Returns what is wrong with properties, a tag's or an entry's own, each problem naming their owner
static func check_properties(owner: String, properties: Dictionary) -> Array[String]:
	var found: Array[String] = PropertyCatalog.problems(owner, properties)
	if not found.is_empty():
		return found

	# The values have the right types, so what they name can be looked up
	var read: Dictionary[StringName, Variant] = PropertyCatalog.read_all(properties)
	if read.has(PropertyCatalog.SPRITE):
		var sprite: String = read[PropertyCatalog.SPRITE]
		if not ResourceLoader.exists(sprite):
			found.append("%s: sprite %s does not exist" % [owner, sprite])
	if read.has(PropertyCatalog.INTERACTIONS):
		var interactions: Array[StringName] = read[PropertyCatalog.INTERACTIONS]
		for interaction: StringName in interactions:
			if not InteractionCatalog.exists(interaction):
				found.append("%s: there is no interaction %s" % [owner, interaction])
	return found


# Returns what is wrong with what one declaration names
static func _definition_problems(definition: TagDefinition, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	for event: StringName in definition.reacts_to:
		found.append("Tag %s reacts to %s, but only a mechanic tag can react" % [definition.name, event])
	for required: StringName in definition.requires:
		if not catalog.knows(required):
			found.append("Tag %s requires unknown tag %s" % [definition.name, required])
	var through: StringName = _loop_through(definition.name, definition.name, catalog, [])
	if not through.is_empty():
		found.append("Tag %s requires itself through %s" % [definition.name, through])
	return found


# Returns the tag that leads back to start, or nothing if there is no loop
static func _loop_through(
	start: StringName, current: StringName, catalog: TagCatalog, visited: Array[StringName]
) -> StringName:
	visited.append(current)
	for required: StringName in catalog.definition(current).requires:
		if required == start:
			return current
		if visited.has(required) or not catalog.knows(required):
			continue
		var through: StringName = _loop_through(start, required, catalog, visited)
		if not through.is_empty():
			return through
	return &""
