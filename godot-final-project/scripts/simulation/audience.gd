class_name Audience
extends RefCounted
# Who hears a result. Clients hear a batch of results after all of it has run, so an audience is settled when
# its result is told: it names the players who were there. Any other group of players, such as those who can
# see an object or a party, is one more function here that makes that list


# Every player, wherever they are
var _is_everyone: bool = false

# The characters of the players who hear, by id, when it is not everyone
var _ids: Array[int] = []


# Returns an audience of every player
static func everyone() -> Audience:
	var audience: Audience = Audience.new()
	audience._is_everyone = true
	return audience


# Returns an audience of the players on a map now; an object on no map has none
static func on_map(world: GameWorld, map_id: int) -> Audience:
	return players(world.players_on(map_id))


# Returns an audience of one player
static func player(character: GameObject) -> Audience:
	return players([character])


# Returns an audience of some players
static func players(characters: Array[GameObject]) -> Audience:
	var audience: Audience = Audience.new()
	for character: GameObject in characters:
		audience._ids.append(character.id)
	return audience


# Returns whether the player of a character hears the result
func includes(character: GameObject) -> bool:
	return _is_everyone or _ids.has(character.id)
