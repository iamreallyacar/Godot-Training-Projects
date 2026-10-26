extends BaseTestMap

# Test scenario for edge exits, world map navigation (25 turns/step), and biome map entry.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up world map travel test conditions
func _setup_scenario() -> void:
	# Spawn a marker item near the player to show current position before exit
	spawn_item(Vector2i(48, 26), "wood", 1)

	# Spawn a stationary friendly guide NPC near the edge
	spawn_npc(Vector2i(47, 25), Character.Team.FRIENDLY, "stand", 100, "Border Guard")
