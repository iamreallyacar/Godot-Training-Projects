extends BaseTestMap

# Test scenario for melee combat, auto-attack chase, neutral hostility, and player defeat.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up combat test conditions
func _setup_scenario() -> void:
	# Spawn a stationary high-health training dummy directly adjacent east of player
	spawn_npc(Vector2i(26, 25), Character.Team.NEUTRAL, "stand", 1000, "Training Dummy")

	# Spawn a stationary low-health hostile goblin 3 tiles east for testing auto-attack chase
	spawn_npc(Vector2i(28, 25), Character.Team.HOSTILE, "stand", 30, "Goblin")

	# Spawn a stationary neutral villager directly adjacent west of player
	spawn_npc(Vector2i(24, 25), Character.Team.NEUTRAL, "stand", 100, "Neutral Villager")

	# Spawn an aggressive orc warrior south of player with lethal Atk to test player defeat and respawn (DTH-1, DTH-4)
	spawn_npc(Vector2i(25, 27), Character.Team.HOSTILE, "wander", 500, "Orc Berserker", {
		"progression": {
			"character_level": 1,
			"attributes": {
				"atk": {"level": 150, "exp": 0.0, "starting_level": 1}
			}
		}
	})
