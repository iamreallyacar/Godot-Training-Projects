extends Action
class_name AttackAction

# Attacks a target. A single attack hits a target beside the actor once (left click).
# An auto attack chases the target and hits it once per turn until it is defeated, then the fight stops (right click, see ACB-1)

const TYPE: String = "attack"

# The entity id of the character being attacked
var target_id: int
# True to chase and keep attacking until the target is defeated, false to hit once
var auto: bool


# Makes an attack on a target, chasing it if auto is true
func _init(new_target_id: int = -1, new_auto: bool = false) -> void:
	target_id = new_target_id
	auto = new_auto


# Attacks are sent as "attack"
func get_type() -> String:
	return TYPE


# The actor must still be standing and the target must be an enemy on the same map with HP left.
# A single attack also needs the target beside the actor
func is_valid(world: World, actor: Character) -> bool:
	var target: Character = _get_target(world)
	if actor.is_defeated() or not _is_valid_target(world, actor, target):
		return false
	return auto or _is_adjacent(actor, target)


# An auto attack can go on while it can hit the target or take a step closer to it. Once it can't get any closer,
# it ends without spending a turn (ACB-8)
func can_progress(world: World, actor: Character) -> bool:
	if not is_valid(world, actor):
		return false
	var target: Character = _get_target(world)
	return _is_adjacent(actor, target) or world.find_path(actor, target.grid_pos).size() >= 2


# A hit takes one turn, and a chasing step takes a step's worth of turns (several on the world map)
func get_step_cost(world: World, actor: Character) -> int:
	var target: Character = _get_target(world)
	if target == null or _is_adjacent(actor, target):
		return 1
	return world.turns_per_step


# Hits the target if it is beside the actor, or steps towards it. Returns true once the attack is over
func perform(world: World, actor: Character) -> bool:
	var target: Character = _get_target(world)

	# Next to the target: attack it, which takes a turn. A single attack is finished after one swing,
	# an auto attack once the target is defeated
	if _is_adjacent(actor, target):
		# Attacking a Neutral turns it Hostile immediately, even on a miss (TEM-10)
		if target.team == Character.Team.NEUTRAL:
			world.set_character_team(target, Character.Team.HOSTILE)
			world.log_message("%s became hostile!" % MessageLog.escape_bbcode(target.get_display_name()))

		# Roll to hit and apply damage on success, or log a miss
		var attacker_name: String = MessageLog.escape_bbcode(actor.get_display_name())
		var target_name: String = MessageLog.escape_bbcode(target.get_display_name())
		var attack_result: Dictionary = Combat.resolve_attack(actor, target)
		if attack_result["hit"]:
			var damage: int = attack_result["damage"]
			target.take_damage(damage)
			world.log_message("%s hits %s for %d damage" % [attacker_name, target_name, damage])
			if target.is_defeated():
				world.log_message("%s was defeated" % target_name)
				world.defeat_character(target)
				return true
		else:
			world.log_message("%s misses %s" % [attacker_name, target_name])
		return not auto

	# Too far away (auto attack only): take one step towards it. The target may have moved, so the path is found again every turn
	# The path starts with the tile the actor already stands on. A path with nowhere to go ends the chase,
	# though can_progress normally ends it before the turn starts
	var path: Array[Vector2i] = world.find_path(actor, target.grid_pos)
	if path.size() < 2:
		return true
	world.step_to(actor, path[1])
	return false


# Returns the character being attacked, or null if it's not on this map
func _get_target(world: World) -> Character:
	var target: Entity = world.entities.get(target_id)
	return target as Character


# Returns true if the character can be attacked by the actor: an enemy, or a neutral if the actor is on the player or friendly team
func _is_valid_target(world: World, actor: Character, target: Character) -> bool:
	# Dead characters, invalid entities, and the actor itself cannot be attacked
	if target == null or not is_instance_valid(target) or not world.entities.has(target.entity_id):
		return false
	if target.is_defeated() or target == actor:
		return false

	# Enemies can always be attacked
	if actor.is_hostile_to(target):
		return true

	# Neutrals can be attacked by players or allies (TEM-10)
	return target.team == Character.Team.NEUTRAL and actor.is_player_side()


# Returns true if the two characters stand on neighbouring tiles (no diagonals, like movement)
func _is_adjacent(a: Character, b: Character) -> bool:
	return World.are_adjacent(a.grid_pos, b.grid_pos)


# Adds the target and auto to the network Dictionary
func to_dict() -> Dictionary:
	var data: Dictionary = super()
	data["target_id"] = target_id
	data["auto"] = auto
	return data


# Reads the target and auto from the network. Returns false if either is the wrong type
func load_data(data: Dictionary) -> bool:
	# The target must be an entity id, and auto a true / false
	if not (data.get("target_id") is int and data.get("auto") is bool):
		return false
	target_id = data["target_id"]
	auto = data["auto"]
	return true
