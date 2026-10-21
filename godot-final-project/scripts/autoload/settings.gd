extends Node

const SETTINGS_FILE: String = "user://settings.cfg"

# Ask the host before leaving the game with unsaved changes. "Don't ask again" turns it off
var confirm_unsaved_leave: bool = true


# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_load_settings()


# ==============================================================================
# Settings File
# ==============================================================================

# Reads the settings file. Missing settings keep their defaults
func _load_settings() -> void:
	# No file yet is normal on a first run; any other failure (e.g. a corrupt file) is reported
	var config := ConfigFile.new()
	var result: Error = config.load(SETTINGS_FILE)
	if result == ERR_FILE_NOT_FOUND:
		return
	if result != OK:
		push_warning("[Settings] Couldn't read %s (%s), using defaults" % [SETTINGS_FILE, error_string(result)])
		return

	# A setting of the wrong type keeps its default
	var confirm: Variant = config.get_value("interface", "confirm_unsaved_leave", true)
	if confirm is bool:
		confirm_unsaved_leave = confirm
	else:
		push_warning("[Settings] confirm_unsaved_leave has a bad value (%s), using the default" % [confirm])


# Writes every setting to the settings file
func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("interface", "confirm_unsaved_leave", confirm_unsaved_leave)
	if config.save(SETTINGS_FILE) != OK:
		push_error("Failed to write settings file: " + SETTINGS_FILE)
