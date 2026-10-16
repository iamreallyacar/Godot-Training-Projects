extends Node
class_name TurnManager

signal tick_advanced(current_tick: int)

# List of acting characters
var characters: Array[Character] = []
var total_ticks: int = 0

# In case no character is in scene for too long
const MAX_TICK_SEARCH: int = 5000

# Adds a Character to the acting list
func register_character(character: Character) -> void:
	if not characters.has(character):
		characters.append(character)

# Removes a Character from the acting list
func unregister_character(character: Character) -> void:
	characters.erase(character)

# Returns a list of characters ready to act
func get_ready_characters() -> Array[Character]:
	var ready_list: Array[Character] = []
	# Adds character from the acting list if they are ready
	for character in characters:
		if character.can_act():
			ready_list.append(character)
	
	# Sorts the list by highest to lowest energy
	ready_list.sort_custom(func(a: Character, b: Character) -> bool:
		if a.current_energy != b.current_energy:
			return a.current_energy > b.current_energy
		return false
	)
	return ready_list

# Advances time by 1 tick
func advance_single_tick() -> void:
	total_ticks += 1
	# Gives every character 1 tick worth of energy
	for character in characters:
		character.gain_tick_energy()
	# Announce that a tick has passed
	tick_advanced.emit(total_ticks)

# Advances time until at least one character is ready
func advance_ticks_until_ready() -> Array[Character]:
	var ready_characters = get_ready_characters()
	var iterations = 0
	
	# As long as the no one is ready and the acting list is not empty, keeps on ticking
	while ready_characters.is_empty() and not characters.is_empty():
		advance_single_tick()
		ready_characters = get_ready_characters()
		
		# If too many iterations happen but no ready characters, throw error
		iterations += 1
		if iterations >= MAX_TICK_SEARCH:
			push_error("[TurnManager] Exceeded maximum tick safety limit without any character becoming ready. Check character speeds!")
			break
	
	# Returns a list of ready characters
	return ready_characters
