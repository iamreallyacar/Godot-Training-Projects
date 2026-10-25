extends BaseTestMap

# Test scenario for inventory management, ground items, auto-pickup, stack merging, and dropping.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up inventory and ground item test conditions
func _setup_scenario() -> void:
	# Lay out various stackable and unstackable items on surrounding tiles
	spawn_item(Vector2i(25, 24), "wood", 5)
	spawn_item(Vector2i(25, 23), "wood", 25)
	spawn_item(Vector2i(26, 25), "wood", 100)
	spawn_item(Vector2i(27, 25), "helmet", 1)
	spawn_item(Vector2i(24, 25), "sword", 1)
	spawn_item(Vector2i(23, 25), "shield", 1)
