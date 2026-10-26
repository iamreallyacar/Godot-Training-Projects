extends Node
class_name TurnManager

# Keeps the turn order: every acting character, who is ready to act, and how long until the next one is

# Emitted every time a tick passes
signal tick_advanced

# List of acting characters
var characters: Array[Character] = []
# The map each acting character is on, so NPCs on different maps keep a fixed order (entity ids repeat across maps)
var _map_ids: Dictionary[Character, String] = {}

# Ticks passed since the game started on this computer. Used in the turn log
var ticks_passed: int = 0


# ==============================================================================
# Character Registration
# ==============================================================================

# Adds a Character on a map to the acting list
func register_character(character: Character, map_id: String) -> void:
	if not characters.has(character):
		characters.append(character)
	_map_ids[character] = map_id


# Updates the map an acting character is on, preserving its position in turn order
func update_character_map(character: Character, map_id: String) -> void:
	if not characters.has(character):
		characters.append(character)
	_map_ids[character] = map_id


# Removes a Character from the acting list
func unregister_character(character: Character) -> void:
	characters.erase(character)
	_map_ids.erase(character)


# ==============================================================================
# Readiness
# ==============================================================================

# Returns true if at least one non-idle character has enough energy to act
func has_ready_characters(is_idle: Callable) -> bool:
	# Check whether any character can act without waiting for more energy
	for character in characters:
		if character.can_act() and not is_idle.call(character):
			return true
	return false


# Returns the characters ready to act, in the order they act (TR-11). Characters for which is_idle returns true
# (players with no action) are left out, so their full energy never blocks anyone else (TR-12)
func get_ready_characters(is_idle: Callable) -> Array[Character]:
	var ready_list: Array[Character] = []
	for character in characters:
		if character.can_act() and not is_idle.call(character):
			ready_list.append(character)

	# Put them in turn order
	ready_list.sort_custom(_acts_before)
	return ready_list


# Returns true if a acts before b when both are ready on the same tick (TR-11). The order never depends on
# when characters entered the world, so it stays the same after changing maps and after loading:
# players before NPCs, players in slot order, NPCs by map and then entity id
func _acts_before(a: Character, b: Character) -> bool:
	if a.is_player != b.is_player:
		return a.is_player
	if a.is_player:
		return a.slot < b.slot

	# NPCs act in order of map, then entity id, so the order is the same every run
	if not (_map_ids.has(a) and _map_ids.has(b)):
		push_error("[Turns] A character was registered without its map, so its turn order isn't fixed")
	var a_map: String = _map_ids.get(a, "")
	var b_map: String = _map_ids.get(b, "")
	if a_map != b_map:
		return a_map < b_map
	return a.entity_id < b.entity_id


# Returns how many ticks until the next character that isn't idle can act, or -1 if none ever will
# (everyone left has Speed 0)
func ticks_until_next_ready(is_idle: Callable) -> int:
	var fewest_ticks: int = -1
	for character in characters:
		if is_idle.call(character):
			continue
		var ticks: int = ticks_until_energy(character, 0)
		if ticks >= 0 and (fewest_ticks < 0 or ticks < fewest_ticks):
			fewest_ticks = ticks
	return fewest_ticks


# Returns how many ticks until a character has at least the given energy (default 0), or -1 if it never will (Speed 0)
func ticks_until_energy(character: Character, energy: int = 0) -> int:
	var missing: int = energy - character.current_energy
	if missing <= 0:
		return 0

	# A character that gains no energy will never get there
	var gain: int = character.get_energy_per_tick()
	if gain <= 0:
		return -1
	return ceili(float(missing) / gain)


# ==============================================================================
# Time
# ==============================================================================

# Advances time by a number of ticks at once. Every character gains that much energy, and the clock still hears
# about every single tick, so hours and days are counted as usual
func advance_ticks(count: int) -> void:
	for character in characters:
		character.gain_energy(count)
	ticks_passed += count

	# Announce each tick separately, so per-tick listeners run once per tick
	for _tick in count:
		tick_advanced.emit()
