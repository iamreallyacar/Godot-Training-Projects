extends BaseTestMap

# Test scenario for character progression, weapon skill exp gains, level ups, and shield exp.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up progression test conditions
func _setup_scenario() -> void:
	# Configure player with near-level-up skill experience (990 / 1000 exp)
	var player: Character = get_player()
	if player and player.progression:
		player.progression.load_data({
			"character_level": 1,
			"character_exp": 95.0,
			"skills": {
				"sword": {"level": 1, "exp": 990.0, "starting_level": 1},
				"shield": {"level": 1, "exp": 990.0, "starting_level": 1},
			}
		})

	# Ensure player has shield and sword equipped
	if player and player.equipment:
		player.equipment.equip("main_hand", "sword")
		player.equipment.equip("off_hand", "shield")

	# Spawn a punchbag dummy (high HP) for landing attacks to trigger sword skill level up
	spawn_npc(Vector2i(26, 25), Character.Team.NEUTRAL, "wander", 5000, "Punchbag Dummy")

	# Spawn a weak hostile goblin nearby that attacks the player to trigger shield skill exp
	spawn_npc(Vector2i(25, 27), Character.Team.HOSTILE, "wander", 100, "Sparring Goblin")
