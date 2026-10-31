class_name SaveObjectChecks
extends RefCounted
# Checks one saved object: it must be one the game can place and run, as a content entry must

const KEYS: Array[String] = ["id", "location", "tags", "tile"]
const TAG_KEYS: Array[String] = ["properties", "tag", "values"]


# Returns what is wrong with a saved object on a map of some size
static func problems(value: Variant, map_size: int, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = SaveChecks.key_problems("An object", value, KEYS)
	if not found.is_empty():
		return found
	var object: Dictionary = value
	if not SaveChecks.is_whole_from(object["id"], 1):
		return ["An object needs a whole id of at least 1"]
	var id: String = str(SaveChecks.whole(object["id"]))
	found.append_array(_place_problems(id, object, map_size))
	found.append_array(_tag_list_problems(id, object["tags"], catalog))
	return found


# Returns what is wrong with where an object is
static func _place_problems(id: String, object: Dictionary, map_size: int) -> Array[String]:
	var found: Array[String] = []
	if not _is_tile(object["tile"], map_size):
		found.append("Object %s: its tile is not on its map" % id)
	if not object["location"] is String or not Location.NAMES.has(object["location"]):
		found.append("Object %s: there is no location %s" % [id, object["location"]])
	return found


# Returns whether a value is two whole numbers inside a map
static func _is_tile(value: Variant, map_size: int) -> bool:
	if not value is Array:
		return false
	var numbers: Array = value
	return numbers.size() == 2 and numbers.all(func(number: Variant) -> bool:
		return SaveChecks.is_whole_from(number, 0) and SaveChecks.whole(number) < map_size
	)


# Returns what is wrong with an object's tags; each stage relies on the one before it
static func _tag_list_problems(id: String, value: Variant, catalog: TagCatalog) -> Array[String]:
	if not value is Array:
		return ["Object %s must list its tags" % id]
	var tag_entries: Array = value
	var found: Array[String] = _entry_shape_problems(id, tag_entries)
	if found.is_empty():
		found = ContentEntryChecks.listing_problems(id, tag_entries, catalog)
	if found.is_empty():
		found = _order_problems(id, tag_entries, catalog)
	if found.is_empty():
		found = _value_problems(id, tag_entries, catalog)
	if found.is_empty():
		found = _working_problems(id, tag_entries, catalog)
	return found


# Returns what is wrong with the shape of each saved tag
static func _entry_shape_problems(id: String, tag_entries: Array) -> Array[String]:
	var found: Array[String] = []
	for value: Variant in tag_entries:
		var shape: Array[String] = SaveChecks.key_problems("A tag of object %s" % id, value, TAG_KEYS)
		if not shape.is_empty():
			found.append_array(shape)
			continue
		var entry: Dictionary = value
		if not entry["tag"] is String or not entry["properties"] is Dictionary or not entry["values"] is Dictionary:
			found.append("A tag of object %s needs a name, properties and values" % id)
	return found


# Returns the tags that come before what they require: tags go back in saved order, and none is added for them
static func _order_problems(id: String, tag_entries: Array, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	var seen: Array[StringName] = []
	for entry: Dictionary in tag_entries:
		var tag_name: StringName = entry["tag"]
		for required: StringName in catalog.definition(tag_name).requires:
			if not seen.has(required):
				found.append("Object %s: tag %s comes before %s, which it requires" % [id, tag_name, required])
		seen.append(tag_name)
	return found


# Returns what is wrong with each tag's saved values
static func _value_problems(id: String, tag_entries: Array, catalog: TagCatalog) -> Array[String]:
	var found: Array[String] = []
	for entry: Dictionary in tag_entries:
		var tag_name: StringName = entry["tag"]
		var values: Dictionary = entry["values"]
		for problem: String in catalog.saved_value_problems(tag_name, values):
			found.append("Object %s: %s" % [id, problem])
	return found


# Returns what would stop the object working, by the rules content entries pass
static func _working_problems(id: String, tag_entries: Array, catalog: TagCatalog) -> Array[String]:
	var tag_names: Array[StringName] = []
	var listed: Dictionary[StringName, Dictionary] = {}
	for entry: Dictionary in tag_entries:
		var tag_name: StringName = entry["tag"]
		tag_names.append(tag_name)
		listed[tag_name] = entry
	return ContentEntryChecks.working_problems(id, tag_names, listed, catalog)
