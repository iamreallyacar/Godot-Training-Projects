extends BaseTestMap

# Test scenario for 4-directional movement, A* pathfinding around obstacles, and waiting a turn.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up pathfinding test conditions
func _setup_scenario() -> void:
	# Create a wall of neutral obstacle dummies north of the player with a single doorway opening at x=28
	for x in range(22, 28):
		spawn_npc(Vector2i(x, 23), Character.Team.NEUTRAL, "wander", 500, "Obstacle Dummy %d" % x)

	# Place a wandering NPC near the doorway at (28, 23) to test dynamic re-pathing when blocked
	spawn_npc(Vector2i(28, 23), Character.Team.NEUTRAL, "wander", 500, "Doorway Guard")

	# Spawn an item on the far side of the obstacle wall at (25, 21) as a navigation goal
	spawn_item(Vector2i(25, 21), "wood", 10)
