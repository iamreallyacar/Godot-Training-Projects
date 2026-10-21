extends RefCounted
class_name SaveUpgrades

# Brings saves written by older versions of the game up to the current format, one version at a time.
# When the save format changes: increase SaveManager.SAVE_VERSION, and add a step here that turns the old format
# into the new one. Each step only knows about one version bump, so old saves keep loading forever

# The oldest version that can still be upgraded. Saves older than this came before upgrades existed
const OLDEST_SUPPORTED: int = 9


# Returns the steps, each upgrading a save from the version it's listed under to the next one
static func _get_steps() -> Dictionary[int, Callable]:
	return {
		9: _paths_to_ids,
	}


# Version 9 -> 10: species, classes and items are stored by id instead of file path
static func _paths_to_ids(data: Dictionary) -> Dictionary:
	# Characters and ground items on every map
	for map_value: Variant in SaveReader.read_dict(data, "maps", "Save").values():
		if not map_value is Dictionary:
			continue
		var map_data: Dictionary = map_value
		for entity_value: Variant in SaveReader.read_dict(map_data, "entities", "Save").values():
			if entity_value is Dictionary:
				var entity_data: Dictionary = entity_value
				_entity_paths_to_ids(entity_data)

	# Player characters waiting in their slots
	for character_value: Variant in SaveReader.read_dict(data, "away_characters", "Save").values():
		if character_value is Dictionary:
			var character_data: Dictionary = character_value
			_entity_paths_to_ids(character_data)
	return data


# Changes one entity's species, class, item and inventory items from paths to ids, in place
static func _entity_paths_to_ids(entity_data: Dictionary) -> void:
	for key: String in ["species", "class", "item"]:
		if entity_data.get(key) is String:
			entity_data[key] = _path_to_id(SaveReader.read_string(entity_data, key, "", "Save"))
	for slot_value: Variant in SaveReader.read_array(entity_data, "inventory", "Save"):
		if slot_value is Dictionary:
			var slot_data: Dictionary = slot_value
			if slot_data.get("item") is String:
				slot_data["item"] = _path_to_id(SaveReader.read_string(slot_data, "item", "", "Save"))


# Returns the id of the resource at a path, reporting a path that no longer leads to one
static func _path_to_id(path: String) -> String:
	var id: String = GameData.id_from_path(path)
	if id.is_empty() and not path.is_empty():
		push_warning("[Save] Upgrade: %s no longer exists, so it is dropped" % path)
	return id


# Returns the save upgraded to SaveManager.SAVE_VERSION, or an empty Dictionary if it can't be loaded
static func upgrade(save_data: Dictionary) -> Dictionary:
	var version: int = SaveReader.read_int(save_data, "version", 1, "Save")

	# Saves from before upgrades existed, or from a newer game, can't be read safely
	if version < OLDEST_SUPPORTED:
		push_warning("[Save] Save version %d is older than the oldest that can be loaded (%d)" % [version, OLDEST_SUPPORTED])
		return {}
	if version > SaveManager.SAVE_VERSION:
		push_warning("[Save] Save version %d is from a newer version of the game (this one writes %d)" % [version, SaveManager.SAVE_VERSION])
		return {}

	# Apply each step in turn, on a copy so the caller's data is left as it was
	var steps: Dictionary[int, Callable] = _get_steps()
	var data: Dictionary = save_data.duplicate(true)
	while version < SaveManager.SAVE_VERSION:
		if not steps.has(version):
			push_error("[Save] No upgrade step from save version %d" % version)
			return {}
		data = steps[version].call(data)
		version += 1
		data["version"] = version
	return data
