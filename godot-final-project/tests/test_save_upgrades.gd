extends GdUnitTestSuite

# Older saves are upgraded; saves too old or too new are refused


# A current save passes through unchanged
func test_current_version_passes() -> void:
	var data: Dictionary = {"version": SaveManager.SAVE_VERSION, "maps": {}}
	assert_dict(SaveUpgrades.upgrade(data)).is_equal(data)


# Saves from before upgrades existed are refused
func test_too_old_is_refused() -> void:
	assert_dict(SaveUpgrades.upgrade({"version": SaveUpgrades.OLDEST_SUPPORTED - 1})).is_empty()


# Saves from a newer game are refused
func test_newer_is_refused() -> void:
	assert_dict(SaveUpgrades.upgrade({"version": SaveManager.SAVE_VERSION + 1})).is_empty()


# Every version from the oldest supported upgrades all the way to the current one
func test_every_supported_version_upgrades() -> void:
	for version in range(SaveUpgrades.OLDEST_SUPPORTED, SaveManager.SAVE_VERSION + 1):
		var upgraded: Dictionary = SaveUpgrades.upgrade({"version": version})
		assert_int(SaveReader.read_int(upgraded, "version", 0, "Test")).is_equal(SaveManager.SAVE_VERSION)


# Version 9 saves stored file paths; upgrading turns them into ids everywhere
func test_paths_become_ids() -> void:
	var character: Dictionary = {
		"kind": "character",
		"species": "res://data/species/placeholder_species.tres",
		"class": "res://data/classes/placeholder_class.tres",
		"inventory": [{"slot": 0, "item": "res://data/items/wood.tres", "count": 3}],
	}
	var data: Dictionary = {
		"version": 9,
		"maps": {"home_settlement": {"entities": {"1": character.duplicate(true), "2": {"kind": "ground_item", "item": "res://data/items/sword.tres"}}}},
		"away_characters": {"2": character.duplicate(true)},
	}

	# Paths are swapped for ids in maps and away characters
	var upgraded: Dictionary = SaveUpgrades.upgrade(data)
	var entities: Dictionary = upgraded["maps"]["home_settlement"]["entities"]
	assert_str(entities["1"]["species"]).is_equal("placeholder")
	assert_str(entities["1"]["inventory"][0]["item"]).is_equal("wood")
	assert_str(entities["2"]["item"]).is_equal("sword")
	assert_str(upgraded["away_characters"]["2"]["class"]).is_equal("placeholder")
	# The original is left as it was
	assert_str(data["maps"]["home_settlement"]["entities"]["2"]["item"]).is_equal("res://data/items/sword.tres")
