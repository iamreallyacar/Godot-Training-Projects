extends BaseTestMap

# Test scenario for equipment slots, dual-wielding, two-handed weapons, and armor stat modifiers.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up equipment test conditions
func _setup_scenario() -> void:
	# Spawn a stationary target dummy right next to the player for immediate weapon testing
	spawn_npc(Vector2i(26, 25), Character.Team.NEUTRAL, "stand", 2000, "Sturdy Dummy")

	# Spawn ground equipment items nearby for pickup and equipping testing
	spawn_item(Vector2i(24, 26), "shield", 1)
	spawn_item(Vector2i(25, 26), "helmet", 1)
	spawn_item(Vector2i(26, 26), "mace", 1)
