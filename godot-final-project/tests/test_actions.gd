class_name TestActions
extends RefCounted
# What several test suites need of actions: running a message outside the turn cycle, an action a test
# sets up, and computer control that tries it


# Returns whether a message's action would do anything
static func can_apply(world: GameWorld, actor: GameObject, message: Dictionary) -> bool:
	return ActionCatalog.make(message).can_apply(world, actor)


# Carries out a message's action outside the turn cycle and returns the results; one that would do
# nothing returns none, as the turn cycle would not run it
static func apply(world: GameWorld, actor: GameObject, message: Dictionary) -> Array[Dictionary]:
	var action: Action = ActionCatalog.make(message)
	if not action.can_apply(world, actor):
		return []
	var context: ActionContext = ActionContext.new(world)
	context.perform(action, actor)
	return context.results


# Returns whether a character is in a result's audience
static func hears(result: Dictionary, character: GameObject) -> bool:
	var audience: Audience = result["audience"]
	return audience.includes(character)


# An action a test sets up: what it costs, how many steps it takes and whether it can happen
class Scripted:
	extends Action

	var turns: int = 1
	var steps_left: int = 1
	var possible: bool = true

	# Called with the action's context on each step
	var on_step: Callable = func(_context: ActionContext) -> void: pass

	var steps_taken: int = 0

	# The Next Turn its actor had on each step, which shows what was paid before it ran
	var next_turns_seen: Array[float] = []


	# Makes the action
	func _init(new_turns: int = 1, new_steps: int = 1) -> void:
		turns = new_turns
		steps_left = new_steps


	# Returns whether the test lets it happen
	func can_apply(_world: GameWorld, _actor: GameObject) -> bool:
		return possible


	# Returns what the test made it cost
	func cost(_world: GameWorld, _actor: GameObject) -> int:
		return turns


	# Notes the step and says whether steps are left
	func step(context: ActionContext, actor: GameObject) -> bool:
		var tag: ActorTag = actor.tag(ActorTag.NAME)
		next_turns_seen.append(tag.next_turn)
		steps_taken += 1
		steps_left -= 1
		on_step.call(context)
		return steps_left > 0


# Computer control that tries a set action, and waits once that is done
class Trying:
	extends ComputerControl

	var chosen: Action


	# Makes the control
	func _init(new_chosen: Action) -> void:
		chosen = new_chosen


	# Returns the set action the first time and waits after that
	func choose(world: GameWorld, actor: GameObject) -> Action:
		var picked: Action = chosen
		chosen = null
		return super(world, actor) if picked == null else picked


# Takes every computer-controlled Actor off the maps, for a test that counts what its players' turns tell clients
static func remove_npcs(world: GameWorld) -> void:
	for object: GameObject in world.objects():
		if object.has_tag(ActorTag.NAME) and not world.is_player(object):
			world.remove(object)
