extends RefCounted
class_name TestHelpers

# Shared helpers for tests: builds characters without a map or a scene


# Returns a character outside the scene tree with the given Speed. slot 0 makes an NPC, 1 to 4 a player
static func make_character(speed: int, slot: int = 0, entity_id: int = 1) -> Character:
	var character: Character = Character.new()
	character.current_stats = {Stats.SPEED: speed}
	character.slot = slot
	character.entity_id = entity_id
	return character
