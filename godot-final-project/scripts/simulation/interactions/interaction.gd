class_name Interaction
extends RefCounted
# Something a click can do (see Requirements/Objects.md, Click Resolution). Each one is a class in this
# folder, added to InteractionCatalog. Interactions hold no state, so one copy serves every object

const LEFT: String = "left"
const RIGHT: String = "right"

var button: String

# The row in the button's ranking table; a lower number is a higher rank
var rank: int


# Makes an interaction for a row of a ranking table
func _init(new_button: String, new_rank: int) -> void:
	button = new_button
	rank = new_rank


# Returns whether the conditions in this interaction's ranking row are met
func is_active(_click: Click) -> bool:
	assert(false, "This interaction does not say when it is active")
	return false


# Returns whether the middle-click menu offers this when no button performs it
func in_menu(click: Click) -> bool:
	return is_active(click)


# Returns whether an active interaction can happen now; if not, the click does nothing and costs nothing
func can_perform(_click: Click) -> bool:
	return true


# Carries out the interaction, telling clients through the action's context
func perform(_click: Click, _context: ActionContext) -> void:
	assert(false, "This interaction does not say what it does")
