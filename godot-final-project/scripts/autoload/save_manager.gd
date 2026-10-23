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

# Writes the save data to a file. Returns true on success. The data passed in is left unchanged.
# The file is written under a temporary name first and then renamed, so a crash mid-write never ruins the old save
func save_game(file_name: String, data: Dictionary) -> bool:
	_ensure_save_directory_exists()
	var full_path: String = SAVE_DIR + file_name
	var temp_path: String = full_path + ".tmp"

	# Add when it was saved, on a copy so the caller's data stays as it was
	var file_data: Dictionary = data.duplicate()
	file_data["last_saved_time"] = int(Time.get_unix_time_from_system())
	file_data["last_saved_display"] = Time.get_datetime_string_from_system(false, true)

	# Write the temporary file. A full disk or similar can fail the write after the file opened
	var file: FileAccess = FileAccess.open(temp_path, FileAccess.WRITE)
	if not file:
		push_error("Failed to write save file %s: %s" % [temp_path, error_string(FileAccess.get_open_error())])
		return false
	var written: bool = file.store_string(JSON.stringify(file_data, "\t"))
	file.close()
	if not written:
		push_error("Failed to write save file: " + temp_path)
		DirAccess.remove_absolute(temp_path)
		return false

	# Swap the finished file in for the old one
	var result: Error = DirAccess.rename_absolute(temp_path, full_path)
	if result != OK:
		push_error("Failed to replace save file %s: %s" % [full_path, error_string(result)])
		return false

	# Later saves of this playthrough go to the same file
	current_save_file = file_name
	print("Saved game to: ", full_path)
	return true


# Reads the save data from a file. Returns an empty Dictionary on failure
func load_game(file_name: String) -> Dictionary:
	var full_path: String = SAVE_DIR + file_name
	if not FileAccess.file_exists(full_path):
		push_error("Save file not found: " + full_path)
		return {}

	# Read the whole file as text
	var file: FileAccess = FileAccess.open(full_path, FileAccess.READ)
	if not file:
		push_error("Failed to open save file %s: %s" % [full_path, error_string(FileAccess.get_open_error())])
		return {}
	var json_string: String = file.get_as_text()
	file.close()

	# Anything but a JSON object is a broken save
	var parsed: Variant = JSON.parse_string(json_string)
	if not parsed is Dictionary:
		push_error("Failed to parse JSON save file: " + full_path)
		return {}

	# Later saves of this playthrough go to the same file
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
	var max_index: int = 0
	for file_name in get_save_files():
		if file_name.begins_with("save_"):
			var number_part: String = file_name.trim_prefix("save_").trim_suffix(".json")
			if number_part.is_valid_int():
				max_index = maxi(max_index, int(number_part))
	return "save_%d.json" % (max_index + 1)


# Returns when a save was last written, as a Unix time, or -1 if it doesn't exist. Uses the file's own date
# rather than reading the whole save, since the game writes each save in one go
func get_save_time(file_name: String) -> float:
	var full_path: String = SAVE_DIR + file_name
	if not FileAccess.file_exists(full_path):
		return -1.0
	return float(FileAccess.get_modified_time(full_path))


# Returns when a save was last written formatted as a string (YYYY-MM-DD HH:MM:SS), or "" if not found
func get_save_datetime_string(file_name: String) -> String:
	# Fetch unix timestamp of file modification
	var save_time: float = get_save_time(file_name)
	if save_time <= 0.0:
		return ""

	# Format unix time as date and time string
	return Time.get_datetime_string_from_unix_time(int(save_time), true)


# Returns save files sorted by last modified time, newest first
func get_save_files_sorted_by_date() -> Array[String]:
	# Get all save files and sort them chronologically
	var files: Array[String] = get_save_files()
	files.sort_custom(func(a: String, b: String) -> bool:
		var time_a: int = int(get_save_time(a))
		var time_b: int = int(get_save_time(b))
		if time_a == time_b:
			return a < b
		return time_a > time_b
	)
	return files


# Returns the file name of the most recently saved game, or "" if no saves exist
func get_latest_save_file() -> String:
	var latest_file: String = ""
	var latest_time: float = -1.0
	for file_name in get_save_files():
		var save_time: float = get_save_time(file_name)
		if save_time > latest_time:
			latest_time = save_time
			latest_file = file_name
	return latest_file
