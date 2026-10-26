extends BaseTestMap

# Test scenario for settlement claiming, home designation, fertility, population, and livestock.


# ==============================================================================
# Scenario Setup
# ==============================================================================

# Called during initialization to set up settlement test conditions
func _setup_scenario() -> void:
	# Spawn a stationary cow with livestock status (ROL-20)
	spawn_npc(Vector2i(5, 5), Character.Team.NEUTRAL, "stand", 100, "Dairy Cow", {
		"resident_status": Character.RESIDENT_STATUS_LIVESTOCK
	})

	# Spawn a stationary chicken with livestock status (ROL-20)
	spawn_npc(Vector2i(6, 5), Character.Team.NEUTRAL, "stand", 20, "Chicken", {
		"resident_status": Character.RESIDENT_STATUS_LIVESTOCK
	})

	# Spawn a stationary village resident NPC (AFL-2)
	spawn_npc(Vector2i(9, 7), Character.Team.FRIENDLY, "stand", 100, "Settlement Farmer", {
		"resident_status": Character.RESIDENT_STATUS_RESIDENT
	})

	# Claim for player faction first so it can be designated as home settlement (CLM-8)
	maps.claim_settlement("test_map", World.FACTION_PLAYER)
	maps.set_home_settlement("test_map")


# Catches key presses to test claiming and home settlement toggling
func _unhandled_input(event: InputEvent) -> void:
	# Call base class input handling for Esc and Ctrl+R
	super._unhandled_input(event)

	# Handle key press events
	var key_event: InputEventKey = event as InputEventKey
	if key_event and key_event.pressed and not key_event.echo:
		if key_event.keycode == KEY_C:
			# Toggle claiming between player and unaligned
			var world: World = get_world()
			if world:
				var current_faction: String = world.owning_faction
				var new_faction: String = "unaligned" if current_faction == World.FACTION_PLAYER else World.FACTION_PLAYER
				maps.claim_settlement("test_map", new_faction)
				message_log.add_message("[Settlement] Claimed for: %s" % new_faction)
		elif key_event.keycode == KEY_H:
			# Designate as home settlement
			maps.set_home_settlement("test_map")
			message_log.add_message("[Settlement] Designated as Home Settlement (CLM-8)")
