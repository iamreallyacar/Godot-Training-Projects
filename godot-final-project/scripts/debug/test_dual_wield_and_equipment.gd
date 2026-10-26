extends BaseTestMap

# Test scenario for equipment slots, dual-wielding, two-handed weapons, and armor stat modifiers.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up equipment test conditions
func _setup_scenario() -> void:
	# Spawn a stationary target dummy right next to the player for immediate weapon testing
	spawn_npc(Vector2i(26, 25), Character.Team.NEUTRAL, "stand", 2000, "Sturdy Dummy")
