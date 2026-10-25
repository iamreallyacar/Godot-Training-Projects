extends BaseTestMap

# Playground test scenario providing a sandbox with a hostile wandering NPC,
# a friendly NPC, and ground items (wood, sword) to verify movement, combat, and inventory.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up scenario specific test conditions
func _setup_scenario() -> void:
	# Spawn a hostile wandering NPC near the player
	spawn_npc(Vector2i(27, 25), Character.Team.HOSTILE, "wander", 50, "Goblin")

	# Spawn a friendly wandering NPC
	spawn_npc(Vector2i(23, 25), Character.Team.FRIENDLY, "wander", 100, "Villager")

	# Spawn ground items nearby for pickup testing
	spawn_item(Vector2i(26, 26), "wood", 5)
	spawn_item(Vector2i(25, 27), "sword", 1)
