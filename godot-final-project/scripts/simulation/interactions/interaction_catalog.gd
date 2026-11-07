class_name InteractionCatalog
extends RefCounted
# Knows every interaction by the name tags list them under, and which one a click performs

# What the ranking tables say "The player" contributes
const PLAYER_INTERACTIONS: Array[StringName] = [WaitInteraction.NAME, WalkInteraction.NAME]

static var _interactions: Dictionary[StringName, Interaction] = {
	AttackInteraction.NAME: AttackInteraction.new(),
	AutoCombatInteraction.NAME: AutoCombatInteraction.new(),
	WaitInteraction.NAME: WaitInteraction.new(),
	WalkInteraction.NAME: WalkInteraction.new(),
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
	return _best(click, click.button)


# Returns what each button has for a click, by name: what left and right click perform, and on the
# middle-click list whatever neither performs (see Requirements/Controls.md, Mouse Buttons). An interaction is
# on that list while it is active, unless it says otherwise, as Attack does for an object with Health that is
# no Enemy
static func listed(click: Click) -> Dictionary:
	var left: Interaction = _best(click, Interaction.LEFT)
	var right: Interaction = _best(click, Interaction.RIGHT)
	var middle: Array[String] = []
	for interaction_name: StringName in _offered(click):
		var interaction: Interaction = find(interaction_name)
		if interaction != left and interaction != right and interaction.in_menu(click):
			middle.append(String(interaction_name))
	return {"left": _names(left), "right": _names(right), "middle": middle}


# Returns the highest-ranked active interaction for a button, or null for none
static func _best(click: Click, button: String) -> Interaction:
	var best: Interaction = null
	for interaction_name: StringName in _offered(click):
		var interaction: Interaction = find(interaction_name)
		if interaction.button != button or not interaction.is_active(click):
			continue
		if best == null or interaction.rank < best.rank:
			best = interaction
	return best


# Returns the name of an interaction in a list, which is empty for none
static func _names(interaction: Interaction) -> Array[String]:
	for interaction_name: StringName in _interactions:
		if _interactions[interaction_name] == interaction:
			return [String(interaction_name)]
	return []


# Returns the names of what the player and the object in focus offer; Properties reads only working tags
static func _offered(click: Click) -> Array[StringName]:
	var offered: Array[StringName] = PLAYER_INTERACTIONS.duplicate()
	if click.target != null:
		offered.append_array(Properties.list_value(click.target, PropertyCatalog.INTERACTIONS))
	return offered
