extends Action
class_name ScriptedAction

# An action for tests whose cost, length and progress are set by the test, so no real map is needed

# Turns each step costs
var cost: int = 1
# Steps until the action is finished
var steps_left: int = 1
# False to make the action unable to make progress
var can_go: bool = true
# How many steps were performed
var steps_done: int = 0


# Makes an action costing cost turns per step, finishing after new_steps steps
func _init(new_cost: int = 1, new_steps: int = 1) -> void:
	cost = new_cost
	steps_left = new_steps


# Scripted actions are never sent, but every action needs a type
func get_type() -> String:
	return "scripted"


# Allowed while the test says it can go
func is_valid(_world: World, _actor: Character) -> bool:
	return can_go


# Every step costs the turns the test set
func get_step_cost(_world: World, _actor: Character) -> int:
	return cost


# Performs one step, finishing once no steps are left
func perform(_world: World, _actor: Character) -> bool:
	steps_done += 1
	steps_left -= 1
	return steps_left <= 0
