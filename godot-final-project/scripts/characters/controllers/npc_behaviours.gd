extends RefCounted
class_name NPCBehaviours

# Every NPC behaviour, by the name a character's data gives it. A new behaviour is a new CharacterController
# subclass plus one line here

# The behaviour NPCs have when their data names none
const DEFAULT: String = "wander"
# The stationary behaviour: waits in place every turn
const STAND: String = "stand"

# The controller script for each behaviour. A static var, like Actions.types, so scripts can refer back to this one
static var controllers: Dictionary[String, GDScript] = {
	"wander": NPCController,
	"stand": StandController,
}


# Returns true if a behaviour name is known
static func has(behaviour: String) -> bool:
	return controllers.has(behaviour)


# Returns a new controller for a behaviour, or one for the default behaviour if the name is unknown
static func create(behaviour: String) -> CharacterController:
	if not controllers.has(behaviour):
		push_error("[NPC] Unknown behaviour \"%s\", using %s" % [behaviour, DEFAULT])
		behaviour = DEFAULT
	return controllers[behaviour].new()
