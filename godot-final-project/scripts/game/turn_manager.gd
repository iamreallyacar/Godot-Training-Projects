extends Node
class_name TurnManager

# Keeps the turn order: every acting character, how much energy each gains per tick and who is ready to act

# Emitted every time a tick passes
signal tick_advanced

# In case no character is in scene for too long. High enough for a slow character to finish a 25-turn world-map step
const MAX_TICK_SEARCH: int = 100000

# List of acting characters
var characters: Array[Character] = []
# The map each acting character is on, so NPCs on different maps keep a fixed order (entity ids repeat across maps)
var _map_ids: Dictionary[Character, String] = {}

# Ticks passed since the game started on this computer. Used to tell whether time passed, and in the turn log
var ticks_passed: int = 0


# ==============================================================================
# Character Registration
# ==============================================================================

# Adds a Character on a map to the acting list
func register_character(character: Character, map_id: String) -> void:
	if not characters.has(character):
		characters.append(character)
	_map_ids[character] = map_id


# Removes a Character from the acting list
func unregister_character(character: Character) -> void:
	characters.erase(character)
	_map_ids.erase(character)


# ==============================================================================
# Tick Processing
# ==============================================================================

# Returns a list of characters ready to act, sorted deterministically
func get_ready_characters() -> Array[Character]:
	var ready_list: Array[Character] = []
	for character in characters:
		if character.can_act():
			ready_list.append(character)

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

	var a_map: String = _map_ids.get(a, "")
	var b_map: String = _map_ids.get(b, "")
	if a_map != b_map:
		return a_map < b_map
	return a.entity_id < b.entity_id


# Advances time by 1 tick
func advance_single_tick() -> void:
	# Gives every character 1 tick worth of energy
	for character in characters:
		character.gain_tick_energy()
	ticks_passed += 1

	# Announce that a tick has passed
	tick_advanced.emit()


# Advances time until at least one character is ready, or until can_stop returns true
func advance_ticks_until_ready(can_stop: Callable = Callable()) -> Array[Character]:
	var ready_characters = get_ready_characters()
	var iterations = 0

	# As long as no one is ready and the acting list is not empty, keep on ticking
	while ready_characters.is_empty() and not characters.is_empty():
		# Time is no longer needed, so stop before anyone becomes ready
		if can_stop.is_valid() and can_stop.call():
			break

		advance_single_tick()
		ready_characters = get_ready_characters()

		# If too many iterations happen but no ready characters, push an error
		iterations += 1
		if iterations >= MAX_TICK_SEARCH:
			push_error("[TurnManager] Exceeded maximum tick safety limit without any character becoming ready. Check character speeds!")
			break

	# Returns a list of ready characters
	return ready_characters
