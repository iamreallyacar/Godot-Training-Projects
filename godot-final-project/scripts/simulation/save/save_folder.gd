class_name SaveFolder
extends RefCounted
# Reads and writes save files (see [[Requirements/Save and Load]]). What a save holds is WorldSave's

const FOLDER: String = "user://saves"
const NAME_PREFIX: String = "save_"
const FILE_EXTENSION: String = ".json"
const TEMPORARY_EXTENSION: String = ".tmp"

var _folder: String


# Returns a save as text; without full precision, Next Turn would lose digits
static func text(data: Dictionary) -> String:
	return JSON.stringify(data, "\t", true, true)


# Makes a folder of saves, creating it if it is new
func _init(folder: String) -> void:
	_folder = folder
	DirAccess.make_dir_recursive_absolute(_folder)


# Returns the name a new game's save takes: the highest number here plus one
func next_name() -> String:
	var highest: int = 0
	for save_name: String in _save_names():
		highest = maxi(highest, _number(save_name))
	return NAME_PREFIX + str(highest + 1)


# Writes a save, replacing one of that name, and returns whether that worked. The text goes to a temporary
# file that is renamed over the old save, so a crash while writing leaves the old save whole
func write(save_name: String, data: Dictionary) -> Error:
	var temporary: String = _path(save_name) + TEMPORARY_EXTENSION
	var file: FileAccess = FileAccess.open(temporary, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(text(data))
	var error: Error = file.get_error()
	file.close()
	if error != OK:
		DirAccess.remove_absolute(temporary)
		return error
	return DirAccess.rename_absolute(temporary, _path(save_name))


# Returns what a save file holds, or null for a file that is not JSON; WorldSave.problems decides the rest
func read(save_name: String) -> Variant:
	var json: JSON = JSON.new()
	if json.parse(FileAccess.get_file_as_string(_path(save_name))) != OK:
		return null
	return json.data


# Returns a name and saved_at for each save, the most recently saved first; saved_at is empty for a file
# that cannot be read, which stays listed so the player can see it
func entries() -> Array[Dictionary]:
	var listed: Array[Dictionary] = []
	for save_name: String in _save_names():
		var data: Variant = read(save_name)
		listed.append({"name": save_name, "saved_at": _saved_at(data)})
	listed.sort_custom(_saved_later)
	return listed


# Returns when a file's data says it was saved, or nothing if it does not
func _saved_at(data: Variant) -> String:
	if not data is Dictionary:
		return ""
	var save: Dictionary = data
	return save["saved_at"] if save.get("saved_at") is String else ""


# Returns the name of every save here
func _save_names() -> Array[String]:
	var names: Array[String] = []
	for file_name: String in DirAccess.get_files_at(_folder):
		var save_name: String = file_name.trim_suffix(FILE_EXTENSION)
		if file_name.ends_with(FILE_EXTENSION) and save_name.begins_with(NAME_PREFIX) \
				and save_name.trim_prefix(NAME_PREFIX).is_valid_int():
			names.append(save_name)
	return names


# Returns whether one entry goes above another; dates in this form sort as text
func _saved_later(first: Dictionary, second: Dictionary) -> bool:
	var first_saved: String = first["saved_at"]
	var second_saved: String = second["saved_at"]
	if first_saved != second_saved:
		return first_saved > second_saved
	var first_name: String = first["name"]
	var second_name: String = second["name"]
	return _number(first_name) > _number(second_name)


# Returns the number in a save's name
func _number(save_name: String) -> int:
	return save_name.trim_prefix(NAME_PREFIX).to_int()


# Returns the path of a save's file
func _path(save_name: String) -> String:
	return _folder.path_join(save_name + FILE_EXTENSION)
