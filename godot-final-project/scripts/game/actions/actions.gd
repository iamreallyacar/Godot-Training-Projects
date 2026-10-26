extends RefCounted
class_name Actions

# Every action type that can arrive over the network, by the name it's sent under.
# A static var rather than a const: a const fails to compile whenever an action script ends up referring back to this one
static var types: Dictionary[String, GDScript] = {
	MoveAction.TYPE: MoveAction,
	PickUpAction.TYPE: PickUpAction,
	DropAction.TYPE: DropAction,
	WaitAction.TYPE: WaitAction,
	EnterAction.TYPE: EnterAction,
	AttackAction.TYPE: AttackAction,
	HarvestAction.TYPE: HarvestAction,
	PlaceStructureAction.TYPE: PlaceStructureAction,
	DismantleStructureAction.TYPE: DismantleStructureAction,
	CancelCarryAction.TYPE: CancelCarryAction,
}


# Builds an action from a Dictionary that came from the network. Returns null for unknown types or bad fields
static func from_dict(data: Dictionary) -> Action:
	# The type comes from the network, so check it's text before looking it up
	var type: Variant = data.get("type")
	if not (type is String and types.has(type)):
		return null

	# Build the action and let it read its own fields, refusing any of the wrong type
	var action: Action = types[type].new()
	if not action.load_data(data):
		return null
	return action
