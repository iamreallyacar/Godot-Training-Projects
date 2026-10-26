extends BaseTestMap

# Test scenario for ranged bow attacks, weapon range limits, and distance targeting.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up ranged combat test conditions
func _setup_scenario() -> void:
	# Ensure the player has the bow equipped in the ranged slot
	var player: Character = get_player()
	if player and player.equipment:
		player.equipment.equip("ranged", "bow")

	# Spawn stationary close-range target dummy at 2 tiles north (25, 23)
	spawn_npc(Vector2i(25, 23), Character.Team.NEUTRAL, "stand", 500, "Close Dummy (2 tiles)")

	# Spawn stationary maximum-range target dummy at exactly 4 tiles north (25, 21) (EQP-11)
	spawn_npc(Vector2i(25, 21), Character.Team.NEUTRAL, "stand", 500, "Max-Range Dummy (4 tiles)")

	# Spawn stationary out-of-range target dummy at 7 tiles north (25, 18)
	spawn_npc(Vector2i(25, 18), Character.Team.NEUTRAL, "stand", 500, "Out-Of-Range Dummy (7 tiles)")

	# Spawn hostile archer target to test retaliatory combat
	spawn_npc(Vector2i(28, 25), Character.Team.HOSTILE, "stand", 50, "Goblin Scout")
