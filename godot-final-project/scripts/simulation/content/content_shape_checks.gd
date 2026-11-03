class_name ContentShapeChecks
extends RefCounted
# Checks that content files have the keys and types the other checks and the game read

const OBJECT_TYPES: Dictionary[String, int] = {"id": TYPE_STRING, "tags": TYPE_ARRAY}
const TAG_ENTRY_TYPES: Dictionary[String, int] = {
	"tag": TYPE_STRING,
	"properties": TYPE_DICTIONARY,
	"values": TYPE_DICTIONARY,
}
const PLACEMENT_TYPES: Dictionary[String, int] = {
	"entry": TYPE_STRING,
	"map": TYPE_FLOAT,
	"offset": TYPE_ARRAY,
}


# Returns what is wrong with the shape of every file
static func problems(files: Dictionary) -> Array[String]:
	var found: Array[String] = []
	for path: String in files:
		found.append_array(_file_problems(path, files[path]))
	return found


# Returns what is wrong with the shape of one file. A file holds the sections it needs and no others
static func _file_problems(path: String, file: Variant) -> Array[String]:
	if not file is Dictionary:
		return ["%s: is not a JSON object" % path]
	var read: Dictionary = file
	var found: Array[String] = []
	for key: String in read:
		if not ContentSections.has(key):
			found.append("%s: has unknown key %s" % [path, key])
		elif not read[key] is Array:
			found.append("%s: %s has the wrong type" % [path, key])
	if not found.is_empty():
		return found

	# Every section there is a list, so its items can be looked at
	for section: ContentSection in ContentSections.all():
		if read.has(section.key):
			var items: Array = read[section.key]
			found.append_array(_section_problems(path, section, items))
	return found


# Returns what is wrong with the items of one section
static func _section_problems(path: String, section: ContentSection, items: Array) -> Array[String]:
	var found: Array[String] = []
	for index: int in items.size():
		var where: String = "%s, %s %d" % [path, section.item_name, index]
		var item_problems: Array[String] = section.item_problems.call(where, items[index])
		found.append_array(item_problems)
	return found


# Returns which keys of a dictionary are missing, unknown or the wrong type
static func _key_problems(where: String, data: Dictionary, types: Dictionary[String, int]) -> Array[String]:
	var found: Array[String] = []
	for key: String in types:
		if not data.has(key):
			found.append("%s: is missing %s" % [where, key])
		elif typeof(data[key]) != types[key]:
			found.append("%s: %s has the wrong type" % [where, key])
	for key: String in data:
		if not types.has(key):
			found.append("%s: has unknown key %s" % [where, key])
	return found


# Returns what is wrong with one list item of a known shape
static func _item_problems(where: String, item: Variant, types: Dictionary[String, int]) -> Array[String]:
	if not item is Dictionary:
		return ["%s: is not a JSON object" % where]
	var read: Dictionary = item
	return _key_problems(where, read, types)


# Returns what is wrong with a tag declaration; TagDefinition says what one has
static func tag_problems(where: String, tag: Variant) -> Array[String]:
	var found: Array[String] = _item_problems(where, tag, TagDefinition.DATA_TYPES)
	if found.is_empty() and tag["name"] == "":
		found.append("%s: has an empty name" % where)
	return found


# Returns what is wrong with an object and the tags it lists
static func object_problems(where: String, object: Variant) -> Array[String]:
	var found: Array[String] = _item_problems(where, object, OBJECT_TYPES)
	if not found.is_empty():
		return found

	# The object has the right keys, so its own fields can be read
	var tag_entries: Array = object["tags"]
	if object["id"] == "":
		found.append("%s: has an empty id" % where)
	found.append_array(_tag_entry_problems(where, tag_entries))
	return found


# Returns what is wrong with what an object lists for each tag
static func _tag_entry_problems(where: String, tag_entries: Array) -> Array[String]:
	var found: Array[String] = []
	for index: int in tag_entries.size():
		found.append_array(_item_problems("%s, tag %d" % [where, index], tag_entries[index], TAG_ENTRY_TYPES))
	return found


# Returns what is wrong with an object a new game places
static func placement_problems(where: String, placement: Variant) -> Array[String]:
	var found: Array[String] = _item_problems(where, placement, PLACEMENT_TYPES)
	if not found.is_empty():
		return found

	# The placement has the right keys, so its fields can be read
	var offset: Array = placement["offset"]
	var map: float = placement["map"]
	if not _is_offset(offset):
		found.append("%s: offset must be two whole numbers" % where)
	if not PropertyCatalog.is_whole(map) or not NewGame.has_map(int(map)):
		found.append("%s: there is no map %s" % [where, map])
	return found


# Returns whether a value is two whole numbers
static func _is_offset(value: Array) -> bool:
	return value.size() == 2 and PropertyCatalog.is_whole(value[0]) and PropertyCatalog.is_whole(value[1])


# Returns what is wrong with a retired id
static func retired_problems(where: String, retired: Variant) -> Array[String]:
	if not retired is String:
		return ["%s: is not text" % where]
	return []
