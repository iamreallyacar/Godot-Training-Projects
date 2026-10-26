extends BaseTestMap

# Test scenario for 4-directional movement, A* pathfinding around obstacles, and waiting a turn.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up pathfinding test conditions
func _setup_scenario() -> void:
	# Create a stationary wall of obstacle dummies north of the player from x=22 to x=27 at y=23
	for x: int in range(22, 28):
		spawn_npc(Vector2i(x, 23), Character.Team.NEUTRAL, "stand", 500, "Obstacle Dummy %d" % x)

	# Place a stationary obstacle guard at (28, 22) north of the doorway gap to create an L-bend
	spawn_npc(Vector2i(28, 22), Character.Team.NEUTRAL, "stand", 500, "Corridor Dummy")

	# Spawn an item on the far side of the obstacle wall at (25, 21) as a navigation goal
	spawn_item(Vector2i(25, 21), "wood", 10)
