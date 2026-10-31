class_name Relations
extends RefCounted
# How groups stand towards each other (see Requirements/Teams.md). Only the default relations exist
# so far; each player's group is named with PLAYER_GROUP_PREFIX

enum Relation { FRIENDLY, NEUTRAL, ENEMY }

const DEFAULT_FRIENDLY: StringName = &"Default Friendly"
const DEFAULT_NEUTRAL: StringName = &"Default Neutral"
const DEFAULT_HOSTILE: StringName = &"Default Hostile"
const PLAYER_GROUP_PREFIX: String = "Player "


# Returns the default relation between two groups
static func between(first: StringName, second: StringName) -> Relation:
	assert(_exists(first), "There is no group %s" % first)
	assert(_exists(second), "There is no group %s" % second)
	if first == second:
		return Relation.FRIENDLY
	if first == DEFAULT_NEUTRAL or second == DEFAULT_NEUTRAL:
		return Relation.NEUTRAL
	if first == DEFAULT_HOSTILE or second == DEFAULT_HOSTILE:
		return Relation.ENEMY
	return Relation.FRIENDLY


# Returns whether two objects are enemies; an object with no Actor tag has no group
static func is_enemy(first: GameObject, second: GameObject) -> bool:
	if not first.has_tag(ActorTag.NAME) or not second.has_tag(ActorTag.NAME):
		return false
	var first_actor: ActorTag = first.tag(ActorTag.NAME)
	var second_actor: ActorTag = second.tag(ActorTag.NAME)
	return between(first_actor.group, second_actor.group) == Relation.ENEMY


# Returns whether a group exists
static func _exists(group: StringName) -> bool:
	return group in [DEFAULT_FRIENDLY, DEFAULT_NEUTRAL, DEFAULT_HOSTILE] or group.begins_with(PLAYER_GROUP_PREFIX)
