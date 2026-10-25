extends BaseTestMap

# Test scenario for melee combat, auto-attack chase, neutral hostility, and player defeat.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up combat test conditions
func _setup_scenario() -> void:
	# Spawn a high-health training dummy for damage and hit/miss testing
	spawn_npc(Vector2i(25, 23), Character.Team.NEUTRAL, "wander", 1000, "Training Dummy")

	# Spawn a low-health hostile goblin for testing auto-attack chasing and defeat
	spawn_npc(Vector2i(28, 25), Character.Team.HOSTILE, "wander", 30, "Goblin")

	# Spawn a neutral villager to test that attacking a neutral triggers hostility
	spawn_npc(Vector2i(22, 25), Character.Team.NEUTRAL, "wander", 100, "Neutral Villager")

	# Spawn an aggressive orc warrior with high HP to test player defeat and respawn
	spawn_npc(Vector2i(25, 29), Character.Team.HOSTILE, "wander", 500, "Orc Berserker")
