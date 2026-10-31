class_name GameWorld
extends RefCounted
# The game's state and the rules that change it (see Documentation/Architecture.md). NewGame fills it

const WILD_MAP_SIZE: int = 50

var map: GameMap = GameMap.new(WILD_MAP_SIZE)
var catalog: TagCatalog = TagCatalog.new()
var player: GameObject

# The world's one source of random numbers; rules are handed it (see Documentation/Architecture.md)
var rng: RandomNumberGenerator = RandomNumberGenerator.new()


# Returns the player-controlled characters
func players() -> Array[GameObject]:
	return [player]


# Returns whether an action would do anything
func can_apply(actor: GameObject, action: Dictionary) -> bool:
	var action_type: String = action["type"]
	match action_type:
		"move":
			return MoveAction.can_apply(self, actor, action)
		"click":
			return ClickAction.can_apply(self, actor, action)
	assert(false, "Unknown action type %s" % action_type)
	return false


# Carries out an action and returns what clients are told about it
func apply_action(actor: GameObject, action: Dictionary) -> Array[Dictionary]:
	if not can_apply(actor, action):
		return []

	# The action does something, so clients need to hear about it and about all it sets off
	var context: ActionContext = ActionContext.new(self)
	var action_type: String = action["type"]
	match action_type:
		"move":
			MoveAction.apply(context, actor, action)
		"click":
			ClickAction.apply(context, actor, action)
		_:
			assert(false, "Unknown action type %s" % action_type)
	context.run()
	return context.results


# Takes an object out of the world
func remove(object: GameObject) -> void:
	map.remove(object)
