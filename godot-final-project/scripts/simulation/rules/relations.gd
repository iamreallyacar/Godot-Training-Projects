class_name Relations
extends RefCounted
# How groups stand towards each other (see Requirements/Teams.md). Only the default relations exist
# so far; each player's group is named with PLAYER_GROUP_PREFIX

enum Relation { FRIENDLY, NEUTRAL, ENEMY }

# How a player sees an object, in the order Focus puts the objects on a tile (see Requirements/Controls.md)
enum Seen { ENEMY, NEUTRAL, FRIENDLY, OWN_GROUP, NO_GROUP }

const DEFAULT_FRIENDLY: StringName = &"Default Friendly"
const DEFAULT_NEUTRAL: StringName = &"Default Neutral"
const DEFAULT_HOSTILE: StringName = &"Default Hostile"
const PLAYER_GROUP_PREFIX: String = "Player "


# Returns the default relation between two groups
static func between(first: StringName, second: StringName) -> Relation:
	assert(exists(first), "There is no group %s" % first)
	assert(exists(second), "There is no group %s" % second)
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


# Returns how a player sees an object
static func seen_by(viewer: GameObject, object: GameObject) -> Seen:
	if not object.has_tag(ActorTag.NAME):
		return Seen.NO_GROUP
	var viewer_actor: ActorTag = viewer.tag(ActorTag.NAME)
	var object_actor: ActorTag = object.tag(ActorTag.NAME)
	if viewer_actor.group == object_actor.group:
		return Seen.OWN_GROUP
	match between(viewer_actor.group, object_actor.group):
		Relation.ENEMY:
			return Seen.ENEMY
		Relation.NEUTRAL:
			return Seen.NEUTRAL
	return Seen.FRIENDLY


# Returns the group of the player in a slot
static func player_group(slot: int) -> StringName:
	return PLAYER_GROUP_PREFIX + str(slot)


# Returns whether a group exists
static func exists(group: StringName) -> bool:
	return group in [DEFAULT_FRIENDLY, DEFAULT_NEUTRAL, DEFAULT_HOSTILE] or group.begins_with(PLAYER_GROUP_PREFIX)
