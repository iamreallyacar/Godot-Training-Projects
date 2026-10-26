extends ConfirmationDialog
class_name LeaveDialog

# The host chose to save first, then leave
signal save_and_leave_chosen
# The host chose to leave without saving
signal leave_chosen

const LEAVE_WITHOUT_SAVING_ACTION: StringName = &"leave_without_saving"

@onready var message_label: Label = %MessageLabel
@onready var dont_ask_check_box: CheckBox = %DontAskCheckBox

# The third button, shown only when there are unsaved changes
var _leave_without_saving_button: Button
# True while the dialog is asking about unsaved changes, not only warning about other players
var _is_asking_about_unsaved: bool = false

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	_leave_without_saving_button = add_button("", true, LEAVE_WITHOUT_SAVING_ACTION)
	confirmed.connect(_on_confirmed)
	custom_action.connect(_on_custom_action)


# ==============================================================================
# Dialog Control
# ==============================================================================

# Opens the dialog for leaving by action_name (e.g. "Load"), about unsaved changes, other players, or both
func ask(action_name: String, asks_about_unsaved: bool, other_player_count: int) -> void:
	_is_asking_about_unsaved = asks_about_unsaved

	# One line for each reason to stop and think
	var lines: PackedStringArray = []
	if asks_about_unsaved:
		lines.append("You have unsaved changes.")
	if other_player_count > 0:
		lines.append("%d other player%s will be disconnected." % [other_player_count, "" if other_player_count == 1 else "s"])
	message_label.text = "\n".join(lines)

	# Saving is only offered when there's something unsaved
	title = action_name + "?"
	ok_button_text = ("Save and %s" if asks_about_unsaved else "%s") % action_name
	_leave_without_saving_button.text = "%s Without Saving" % action_name
	_leave_without_saving_button.visible = asks_about_unsaved

	# "Don't ask again" only covers unsaved changes; the warning about other players always shows
	dont_ask_check_box.button_pressed = false
	dont_ask_check_box.visible = asks_about_unsaved

	# Shrink to fit, since the text changes every time
	reset_size()
	popup_centered()


# Turns off the unsaved changes prompt if "Don't ask again" is ticked
func _remember_dont_ask() -> void:
	if dont_ask_check_box.visible and dont_ask_check_box.button_pressed:
		Settings.confirm_unsaved_leave = false
		Settings.save_settings()


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# The OK button saves first when asking about unsaved changes, otherwise it just leaves
func _on_confirmed() -> void:
	# Hide the dialog window immediately to prevent window manager race conditions during scene unload (BUG-7)
	hide()
	_remember_dont_ask()
	if _is_asking_about_unsaved:
		save_and_leave_chosen.emit()
	else:
		leave_chosen.emit()


# Leave Without Saving. Custom buttons don't close the dialog on their own
func _on_custom_action(action: StringName) -> void:
	if action != LEAVE_WITHOUT_SAVING_ACTION:
		return
	hide()
	_remember_dont_ask()
	leave_chosen.emit()
