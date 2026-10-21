extends Maps
class_name FakeMaps

# A stand-in for Maps in tests: holds players in a plain list and puts every character on one empty World

# The players in the world, by slot
var players: Dictionary[int, Character] = {}
# The one world every character is on
var world: World = World.new()


# Returns every player
func get_players() -> Dictionary[int, Character]:
	return players


# Returns the player in a slot, or null
func get_player(slot: int) -> Character:
	return players.get(slot)


# Every character is on the one world
func world_of(_entity: Entity) -> World:
	return world
