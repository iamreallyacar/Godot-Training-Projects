class_name ContentEntryChecks
extends RefCounted
# Checks that each content entry would become a working object, and that placements name real ones

const NO_ENTRY: Dictionary = {"properties": {}, "values": {}}


# Returns what is wrong with every object and placement. An off-map placement stops at GameWorld.move instead,
# as these checks do not know the map size, and NewGame.PLAYER_ENTRY stops at ObjectBuilder.build
static func problems(files: Dictionary, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	var ids: Array[String] = []
	for object: Dictionary in ContentFile.all(files, "objects"):
		var id: String = object["id"]
		var tag_entries: Array = object["tags"]
		ids.append(id)
		found.append_array(_object_problems(id, tag_entries, catalog))
	for placement: Dictionary in ContentFile.all(files, "new_game"):
		var entry: String = placement["entry"]
		if not ids.has(entry):
			found.append("A placement names unknown object %s" % entry)
	return found


# Returns what is wrong with one object
static func _object_problems(id: String, tag_entries: Array, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = listing_problems(id, tag_entries, catalog)
	if not found.is_empty():
		return found

	# The object is what it lists and all that requires, as TagCatalog.give will make it
	var listed: Dictionary[StringName, Dictionary] = {}
	for tag_entry: Dictionary in tag_entries:
		listed[tag_entry["tag"]] = tag_entry
	var tag_names: Array[StringName] = []
	for tag_name: StringName in listed:
		_add_with_requirements(tag_name, catalog, tag_names)

	# Each tag's values come from the entry, or are empty for a tag only required
	for tag_name: StringName in tag_names:
		var values: Dictionary = listed.get(tag_name, NO_ENTRY)["values"]
		for problem: String in catalog.value_problems(tag_name, values):
			found.append("Object %s: %s" % [id, problem])
	found.append_array(working_problems(id, tag_names, listed, catalog))
	return found


# Returns what would stop an object with these tags working; a saved object must pass this too
static func working_problems(
	id: String, tag_names: Array[StringName], listed: Dictionary[StringName, Dictionary], catalog: TagCatalog
) -> Array[String]:
	var found: Array[String] = _group_problems(id, tag_names, catalog)
	found.append_array(_location_problems(id, _given(tag_names, listed, catalog), catalog))
	return found


# Returns what is wrong with the tags an object lists
static func listing_problems(id: String, tag_entries: Array, catalog: TagCatalog) -> Array[String]:
	if tag_entries.is_empty():
		return ["Object %s lists no tags" % id]
	var found: Array[String] = []
	var seen: Array[String] = []
	for tag_entry: Dictionary in tag_entries:
		var tag_name: String = tag_entry["tag"]
		if not catalog.knows(tag_name):
			found.append("Object %s lists unknown tag %s" % [id, tag_name])
		elif seen.has(tag_name):
			found.append("Object %s lists tag %s twice" % [id, tag_name])
		seen.append(tag_name)
		var properties: Dictionary = tag_entry["properties"]
		found.append_array(ContentTagChecks.check_properties("Object %s" % id, properties))
	return found


# Adds a tag after the tags it requires
static func _add_with_requirements(
	tag_name: StringName, catalog: TagCatalog, tag_names: Array[StringName]
) -> void:
	if tag_names.has(tag_name):
		return
	for required: StringName in catalog.definition(tag_name).requires:
		_add_with_requirements(required, catalog, tag_names)
	tag_names.append(tag_name)


# Returns the exclusive groups that hold two of an object's tags
static func _group_problems(id: String, tag_names: Array[StringName], catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	var by_group: Dictionary[StringName, StringName] = {}
	for tag_name: StringName in tag_names:
		var group: StringName = catalog.definition(tag_name).exclusive_group
		if group.is_empty():
			continue
		if by_group.has(group):
			found.append("Object %s: %s and %s are both in exclusive group %s" % [id, by_group[group], tag_name, group])
		by_group[group] = tag_name
	return found


# Returns what each tag gives this object, its entry's own values on top of the declared ones
static func _given(
	tag_names: Array[StringName], listed: Dictionary[StringName, Dictionary], catalog: TagCatalog
) -> Dictionary[StringName, Dictionary]:
	var given: Dictionary[StringName, Dictionary] = {}
	for tag_name: StringName in tag_names:
		var own: Dictionary = listed.get(tag_name, NO_ENTRY)["properties"]
		given[tag_name] = catalog.definition(tag_name).properties.merged(PropertyCatalog.read_all(own), true)
	return given


# Returns what would go wrong in each place the object can be. Only working tags count, so one tag
# may name the object on the ground and another when it is worn
static func _location_problems(
	id: String, given: Dictionary[StringName, Dictionary], catalog: TagCatalog
) -> Array[String]:
	var found: Array[String] = []
	for kind: Location.Kind in Location.Kind.values():
		if kind == Location.Kind.UNPLACED:
			continue
		for property: StringName in PropertyCatalog.exclusive_properties():
			var givers: Array[StringName] = _givers(property, kind, given, catalog)
			var problem: String = _giver_problem(id, property, kind, givers)
			if not problem.is_empty() and not found.has(problem):
				found.append(problem)
	return found


# Returns the working tags that give a property in a location
static func _givers(
	property: StringName,
	kind: Location.Kind,
	given: Dictionary[StringName, Dictionary],
	catalog: TagCatalog
) -> Array[StringName]:
	var givers: Array[StringName] = []
	for tag_name: StringName in given:
		if catalog.definition(tag_name).works_in.has(kind) and given[tag_name].has(property):
			givers.append(tag_name)
	return givers


# Returns the problem with an exclusive property's givers; the name and sprite need exactly one
static func _giver_problem(
	id: String, property: StringName, kind: Location.Kind, givers: Array[StringName]
) -> String:
	if givers.is_empty():
		return "Object %s has no %s when %s" % [id, property, Location.Kind.find_key(kind)]
	if givers.size() > 1:
		return "Object %s: %s and %s both give exclusive property %s" % [id, givers[0], givers[1], property]
	return ""
