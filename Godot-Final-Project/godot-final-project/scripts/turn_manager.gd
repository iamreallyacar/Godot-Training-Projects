extends Node
class_name TurnManager

signal tick_advanced(current_tick: int)

var characters: Array[Character] = []
var total_ticks: int = 0

# Adds a Character to the acting list
func register_character(character: Character) -> void:
	if not characters.has(character):
		characters.append(character)

# Removes a Character from the acting list
func unregister_character(character: Character) -> void:
	characters.erase(character)

func get_ready_characters() -> Array[Character]:
	var ready_list: Array[Character] = []
	for character in characters:
		if character.can_act():
			ready_list.append(character)
	
	# Sorts the list by current energy, highest first
	ready_list.sort_custom(func(a: Character, b: Character) -> bool:
		if a.current_energy != b.current_energy:
			return a.current_energy > b.current_energy
		return false
	)
	return ready_list

# Advances time by 1 tick
func advance_single_tick() -> void:
	total_ticks += 1
	for character in characters:
		character.gain_tick_energy()
	tick_advanced.emit(total_ticks)

# Advances time until at least one character is ready
func advance_ticks_until_ready() -> Array[Character]:
	var ready_characters = get_ready_characters()
	while ready_characters.is_empty() and not characters.is_empty():
		advance_single_tick()
		ready_characters = get_ready_characters()
	return ready_characters
