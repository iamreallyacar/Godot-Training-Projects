class_name EnemyBehavior
extends RefCounted
# What a computer-controlled character does about its Enemies (see [[Requirements/NPC AI#Sight]] and
# [[Requirements/NPC AI#Enemy Behavior]])

# How near a chase gets to an Enemy it sees: beside it, as no one can stand on an Enemy's tile
const CHASE_STOPS_WITHIN: int = 1


# Returns what a character does about the Enemy nearest it, or about where it last saw one, or null if it has
# nothing to do. An Enemy it sees comes first, so a chase turns to whichever Enemy is nearest
static func action_for(world: GameWorld, character: GameObject, control: ComputerControl) -> Action:
	if not character.works(CharacterTag.NAME):
		return null
	var enemy: GameObject = _nearest_seen_enemy(world, character)
	if enemy != null:
		control.last_seen = enemy.place
		if AttackRules.in_reach(character, enemy):
			return AttackAction.new(enemy)
		return _step_towards(world, character, enemy.tile, CHASE_STOPS_WITHIN)
	return _walk_to_last_seen(world, character, control)


# Returns the Enemy a character sees that is fewest steps away, the lowest id of those equally near. Distance
# comes first in the check, as it is the cheapest and rules out most Actors
static func _nearest_seen_enemy(world: GameWorld, character: GameObject) -> GameObject:
	var sight: int = Stats.sight_range(character)
	var nearest: GameObject = null
	var nearest_steps: int = world.map_of(character).size
	for other: GameObject in world.map_of(character).actors():
		if not Sight.covers(sight, character.tile, other.tile):
			continue
		var steps: int = Pathfinding.tiles_apart(other.tile, character.tile)
		if steps < nearest_steps and other.works(HealthTag.NAME) and AttackRules.is_opponent(world, character, other):
			nearest = other
			nearest_steps = steps
	return nearest


# Returns the next step to where a character last saw an Enemy. The chase ends when it is there, when it
# cannot get nearer, or when it has left the map it saw the Enemy on
static func _walk_to_last_seen(world: GameWorld, character: GameObject, control: ComputerControl) -> Action:
	var last_seen: Place = control.last_seen
	if last_seen == null:
		return null
	if last_seen.map_id != character.map_id or last_seen.tile == character.tile:
		control.last_seen = null
		return null
	var step: Action = _step_towards(world, character, last_seen.tile, 0)
	if step == null:
		control.last_seen = null
	return step


# Returns one step towards a tile, or null if the character cannot get nearer
static func _step_towards(world: GameWorld, character: GameObject, tile: Vector2i, stop_within: int) -> Action:
	var next_tile: Vector2i = Pathfinding.step_towards(world, character, tile, stop_within)
	if next_tile == character.tile:
		return null
	return MoveAction.new(next_tile - character.tile)
