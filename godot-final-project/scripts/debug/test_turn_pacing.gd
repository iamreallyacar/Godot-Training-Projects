extends BaseTestMap

# Test scenario with 20 wandering NPCs to verify responsive turn pacing and simultaneous NPC movement.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up scenario specific test conditions
func _setup_scenario() -> void:
	# Spawn 20 wandering NPCs around the player area to test turn pacing
	var spawn_positions: Array[Vector2i] = [
		Vector2i(23, 23), Vector2i(24, 23), Vector2i(26, 23), Vector2i(27, 23),
		Vector2i(22, 24), Vector2i(24, 24), Vector2i(26, 24), Vector2i(28, 24),
		Vector2i(22, 25), Vector2i(23, 25), Vector2i(27, 25), Vector2i(28, 25),
		Vector2i(22, 26), Vector2i(24, 26), Vector2i(26, 26), Vector2i(28, 26),
		Vector2i(23, 27), Vector2i(24, 27), Vector2i(26, 27), Vector2i(27, 27),
	]

	# Instantiate each wandering NPC
	for i in spawn_positions.size():
		var pos: Vector2i = spawn_positions[i]
		spawn_npc(pos, Character.Team.NEUTRAL, "wander", 100, "Wanderer %d" % (i + 1))
