class_name ContentShapeChecks
extends RefCounted
# Checks that content files have the keys and types the other checks and the game read

const FILE_TYPES: Dictionary[String, int] = {
	"tags": TYPE_ARRAY,
	"objects": TYPE_ARRAY,
	"new_game": TYPE_ARRAY,
	"retired_ids": TYPE_ARRAY,
}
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


# Returns what is wrong with the shape of one file
static func _file_problems(path: String, file: Variant) -> Array[String]:
	if not file is Dictionary:
		return ["%s: is not a JSON object" % path]
	var read: Dictionary = file
	var found: Array[String] = _key_problems(path, read, FILE_TYPES)
	if not found.is_empty():
		return found

	# The lists are there, so what is in them can be looked at
	var tags: Array = read["tags"]
	var objects: Array = read["objects"]
	var placements: Array = read["new_game"]
	var retired_ids: Array = read["retired_ids"]
	found.append_array(_tag_problems(path, tags))
	found.append_array(_object_problems(path, objects))
	found.append_array(_placement_problems(path, placements))
	found.append_array(_retired_problems(path, retired_ids))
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


# Returns what is wrong with the tag declarations; TagDefinition says what a declaration has
static func _tag_problems(path: String, tags: Array) -> Array[String]:
	var found: Array[String] = []
	for index: int in tags.size():
		var where: String = "%s, tag %d" % [path, index]
		var item_problems: Array[String] = _item_problems(where, tags[index], TagDefinition.DATA_TYPES)
		found.append_array(item_problems)
		if item_problems.is_empty() and tags[index]["name"] == "":
			found.append("%s: has an empty name" % where)
	return found


# Returns what is wrong with the objects and the tags they list
static func _object_problems(path: String, objects: Array) -> Array[String]:
	var found: Array[String] = []
	for index: int in objects.size():
		var where: String = "%s, object %d" % [path, index]
		var item_problems: Array[String] = _item_problems(where, objects[index], OBJECT_TYPES)
		found.append_array(item_problems)
		if not item_problems.is_empty():
			continue

		# The object has the right keys, so its own fields can be read
		var object: Dictionary = objects[index]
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


# Returns what is wrong with the objects a new game places
static func _placement_problems(path: String, placements: Array) -> Array[String]:
	var found: Array[String] = []
	for index: int in placements.size():
		var where: String = "%s, placement %d" % [path, index]
		var item_problems: Array[String] = _item_problems(where, placements[index], PLACEMENT_TYPES)
		found.append_array(item_problems)
		if not item_problems.is_empty():
			continue

		# The placement has the right keys, so its fields can be read
		var offset: Array = placements[index]["offset"]
		var map: float = placements[index]["map"]
		if not _is_offset(offset):
			found.append("%s: offset must be two whole numbers" % where)
		if not PropertyCatalog.is_whole(map) or not NewGame.has_map(int(map)):
			found.append("%s: there is no map %s" % [where, map])
	return found


# Returns whether a value is two whole numbers
static func _is_offset(value: Array) -> bool:
	return value.size() == 2 and PropertyCatalog.is_whole(value[0]) and PropertyCatalog.is_whole(value[1])


# Returns what is wrong with the list of retired ids
static func _retired_problems(path: String, retired_ids: Array) -> Array[String]:
	var found: Array[String] = []
	for retired: Variant in retired_ids:
		if not retired is String:
			found.append("%s: retired id %s is not text" % [path, retired])
	return found
