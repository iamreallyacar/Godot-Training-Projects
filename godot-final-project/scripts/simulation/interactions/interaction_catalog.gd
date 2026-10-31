class_name InteractionCatalog
extends RefCounted
# Knows every interaction by the name tags list them under, and which one a click performs

# What the ranking tables say "The player" contributes
const PLAYER_INTERACTIONS: Array[StringName] = [WaitInteraction.NAME]

static var _interactions: Dictionary[StringName, Interaction] = {
	AttackInteraction.NAME: AttackInteraction.new(),
	WaitInteraction.NAME: WaitInteraction.new(),
}


# Returns whether an interaction exists
static func exists(interaction_name: StringName) -> bool:
	return _interactions.has(interaction_name)


# Returns the interaction with a name
static func find(interaction_name: StringName) -> Interaction:
	assert(_interactions.has(interaction_name), "There is no interaction %s" % interaction_name)
	return _interactions[interaction_name]


# Returns what a click performs: the highest-ranked active interaction for its button, or null for none
static func chosen(click: Click) -> Interaction:
	var best: Interaction = null
	for interaction_name: StringName in _offered(click):
		var interaction: Interaction = find(interaction_name)
		if interaction.button != click.button or not interaction.is_active(click):
			continue
		if best == null or interaction.rank < best.rank:
			best = interaction
	return best


# Returns the names of what the player and the object in focus offer; Properties reads only working tags
static func _offered(click: Click) -> Array[StringName]:
	var offered: Array[StringName] = PLAYER_INTERACTIONS.duplicate()
	if click.target != null:
		offered.append_array(Properties.list_value(click.target, PropertyCatalog.INTERACTIONS))
	return offered
