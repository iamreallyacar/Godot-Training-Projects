extends BaseTestMap

# Test scenario for tools (Axe, Pickaxe), Tool Belt HUD, and 3-turn natural resource harvesting (TLS-1 - TLS-9, MOV-16).


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up tools and natural resources
func _setup_scenario() -> void:
	var world: World = get_world()
	if not world:
		return

	# Pre-assign Axe to Tool Belt slot 0 and Pickaxe to slot 1 for immediate testing
	if _local_player:
		_local_player.set_tool_belt_slot(0, "axe")
		_local_player.set_tool_belt_slot(1, "pickaxe")

	# Spawn an adjacent Tree east of player at (26, 25)
	world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 26,
		"grid_y": 25,
	})

	# Spawn a distant Tree northeast of player at (28, 23) to test pathfinding to harvest
	world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_TREE,
		"grid_x": 28,
		"grid_y": 23,
	})

	# Spawn an adjacent Rock south of player at (25, 26)
	world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_ROCK,
		"grid_x": 25,
		"grid_y": 26,
	})

	# Spawn a distant Rock southwest of player at (22, 28)
	world.spawn_entity({
		"kind": NaturalResource.KIND,
		"resource_type": NaturalResource.TYPE_ROCK,
		"grid_x": 22,
		"grid_y": 28,
	})
