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
	var config := ConfigFile.new()
	if config.load(SETTINGS_FILE) != OK:
		return
	confirm_unsaved_leave = config.get_value("interface", "confirm_unsaved_leave", true)


# Writes every setting to the settings file
func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("interface", "confirm_unsaved_leave", confirm_unsaved_leave)
	if config.save(SETTINGS_FILE) != OK:
		push_error("Failed to write settings file: " + SETTINGS_FILE)
