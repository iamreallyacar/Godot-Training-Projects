extends Node

const SAVE_DIR: String = "user://saves/"

var pending_save_data: Dictionary = {}
var current_save_file: String = ""

func _ready() -> void:
	_ensure_save_directory_exists()


# If the save directory doesn't exist, create the save directory
func _ensure_save_directory_exists() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)


# Gets list of save files
func get_save_files() -> Array[String]:
	_ensure_save_directory_exists()
	var files: Array[String] = []
	var dir = DirAccess.open(SAVE_DIR)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		# Appends all the file names to files
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".json"):
				files.append(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	files.sort()
	return files


# Saves Game
func save_game(file_name: String, data: Dictionary) -> bool:
	_ensure_save_directory_exists()
	var full_path = SAVE_DIR + file_name
	var file = FileAccess.open(full_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to write save file: " + full_path)
		return false
	file.store_string(JSON.stringify(data, "\t"))
	file.close()
	current_save_file = file_name
	print("Saved game to: ", full_path)
	return true


# Loads Game
func load_game(file_name: String) -> Dictionary:
	var full_path = SAVE_DIR + file_name
	if not FileAccess.file_exists(full_path):
		push_error("Save file not found: " + full_path)
		return {}
	var file = FileAccess.open(full_path, FileAccess.READ)
	if not file:
		push_error("Failed to open save file: " + full_path)
		return {}
	var json_string = file.get_as_text()
	file.close()
	var parsed = JSON.parse_string(json_string)
	if parsed == null or not (parsed is Dictionary):
		push_error("Failed to parse JSON save file: " + full_path)
		return {}
	current_save_file = file_name
	print("Loaded game from: ", full_path)
	return parsed


func get_next_save_file_name() -> String:
	var files = get_save_files()
	var max_index = 0
	for file in files:
		if file.begins_with("save_") and file.ends_with(".json"):
			var number_part = file.trim_prefix("save_").trim_suffix(".json")
			if number_part.is_valid_int():
				max_index = max(max_index, int(number_part))
	return "save_%d.json" % (max_index + 1)
