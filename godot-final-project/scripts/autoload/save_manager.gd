extends Node

const SAVE_DIR: String = "user://saves/"
# Save version. Increase when save format changes
const SAVE_VERSION: int = 10

# Save data waiting to be applied once the Game Scene loads
var pending_save_data: Dictionary = {}
# Character Creation's choices for a new game's host character, waiting for the Game Scene
var pending_host_character: Dictionary = {}
# The save file the current playthrough writes to
var current_save_file: String = ""


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_ensure_save_directory_exists()


# If the save directory doesn't exist, create the save directory
func _ensure_save_directory_exists() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		var result: Error = DirAccess.make_dir_recursive_absolute(SAVE_DIR)
		if result != OK:
			push_error("Failed to create save folder %s: %s" % [SAVE_DIR, error_string(result)])


# ==============================================================================
# Save & Load
# ==============================================================================

# Writes the save data to a file. Returns true on success
func save_game(file_name: String, data: Dictionary) -> bool:
	_ensure_save_directory_exists()
	var full_path = SAVE_DIR + file_name

	# Save timestamp
	data["last_saved_time"] = int(Time.get_unix_time_from_system())
	data["last_saved_display"] = Time.get_datetime_string_from_system(false, true)

	var file = FileAccess.open(full_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to write save file: " + full_path)
		return false
	# A full disk or similar can fail the write after the file opened
	var written: bool = file.store_string(JSON.stringify(data, "\t"))
	file.close()
	if not written:
		push_error("Failed to write save file: " + full_path)
		return false
	current_save_file = file_name
	print("Saved game to: ", full_path)
	return true


# Reads the save data from a file. Returns an empty Dictionary on failure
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


# ==============================================================================
# Save File Queries
# ==============================================================================

# Returns a sorted list of save files
func get_save_files() -> Array[String]:
	_ensure_save_directory_exists()
	var files: Array[String] = []
	for file_name in DirAccess.get_files_at(SAVE_DIR):
		if file_name.ends_with(".json"):
			files.append(file_name)
	files.sort()
	return files


# Returns the next unused save file name, e.g. "save_3.json"
func get_next_save_file_name() -> String:
	var files = get_save_files()
	var max_index = 0
	for file in files:
		if file.begins_with("save_") and file.ends_with(".json"):
			var number_part = file.trim_prefix("save_").trim_suffix(".json")
			if number_part.is_valid_int():
				max_index = max(max_index, int(number_part))
	return "save_%d.json" % (max_index + 1)


# Reads the saved timestamp for a file without altering current_save_file
func get_save_time(file_name: String) -> float:
	var full_path = SAVE_DIR + file_name
	if not FileAccess.file_exists(full_path):
		return -1.0

	var file = FileAccess.open(full_path, FileAccess.READ)
	if not file:
		return -1.0

	var json_string = file.get_as_text()
	file.close()

	var parsed = JSON.parse_string(json_string)
	if parsed == null:
		push_warning("Save file is corrupt, using its file date: " + full_path)
	elif parsed is Dictionary and parsed.has("last_saved_time"):
		return SaveReader.read_float(parsed, "last_saved_time", -1.0, full_path)

	# Fallback for older saves created before last_saved_time existed
	return float(FileAccess.get_modified_time(full_path))


# Returns the file name of the most recently saved game, or "" if no saves exist
func get_latest_save_file() -> String:
	var files: Array[String] = get_save_files()
	if files.is_empty():
		return ""

	var latest_file: String = ""
	var latest_time: float = -1.0

	for file_name in files:
		var save_time = get_save_time(file_name)
		if save_time > latest_time:
			latest_time = save_time
			latest_file = file_name

	return latest_file
