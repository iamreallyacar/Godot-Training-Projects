class_name ContentFile
extends RefCounted
# Reads content data: every JSON file in one folder (see Requirements/Objects.md, Content Entries)

const FOLDER: String = "res://data/content"


# Returns what is wrong with the content in a folder. Content is outside the code, and an assert stops
# nothing in a release build, so the game asks this first and stops itself
static func problems(folder: String) -> Array[String]:
	var found: Array[String] = []
	var files: Dictionary = _read_folder(folder, found)
	return found if not found.is_empty() else ContentChecks.problems(files)


# Returns all the content in a folder as one, in file name order, or stops if any check fails.
# Objects come back by id, and what only the checks need is left out
static func load_folder(folder: String) -> Dictionary:
	var found: Array[String] = problems(folder)
	assert(found.is_empty(), "Content data has problems:\n%s" % "\n".join(found))
	return _merged(_read_folder(folder, found))


# Returns every file in a folder by path, adding to found what could not be read. Every file is read, as
# a file the game did not look at would be content silently lost
static func _read_folder(folder: String, found: Array[String]) -> Dictionary:
	var file_names: PackedStringArray = DirAccess.get_files_at(folder)
	if file_names.is_empty():
		found.append("Content folder %s holds no content" % folder)
	file_names.sort()
	var files: Dictionary = {}
	for file_name: String in file_names:
		if file_name.ends_with(".json"):
			files[folder.path_join(file_name)] = _read(folder.path_join(file_name), found)
		else:
			found.append("Content folder %s holds %s, which is not a JSON file" % [folder, file_name])
	return files


# Returns what a JSON content file holds, adding to found what stops it being read; the checks decide
# whether its shape is right
static func _read(path: String, found: Array[String]) -> Variant:
	var text: String = FileAccess.get_file_as_string(path)
	if text.is_empty():
		found.append("Content file %s is empty" % path)
		return null
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		found.append("Content file %s line %d: %s" % [path, json.get_error_line() + 1, json.get_error_message()])
	return json.data


# Returns the list under one key from every file
static func all(files: Dictionary, key: String) -> Array:
	var gathered: Array = []
	for file: Dictionary in files.values():
		var part: Array = file.get(key, [])
		gathered.append_array(part)
	return gathered


# Returns checked files as one, with a list for every section. Ids are a field in the files because the JSON
# parser keeps only the last of two equal keys, which would hide a repeated id
static func _merged(files: Dictionary) -> Dictionary:
	var merged: Dictionary = {}
	for section: ContentSection in ContentSections.all():
		var items: Array = all(files, section.key)
		merged[section.key] = _by_id(items) if section.by_id else items
	return merged


# Returns items that have an id by that id
static func _by_id(items: Array) -> Dictionary:
	var by_id: Dictionary = {}
	for item: Dictionary in items:
		by_id[item["id"]] = item
	return by_id
