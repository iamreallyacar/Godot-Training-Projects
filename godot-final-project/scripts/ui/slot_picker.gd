extends Control
class_name SlotPicker

# The player picked a character that already exists
signal existing_character_picked(slot: int)
# The player picked an empty slot, so a new character needs creating
signal new_character_picked(slot: int)
signal back_requested

@onready var status_label: Label = %StatusLabel

# One button per joining player's slot, by slot number
@onready var slot_buttons: Dictionary[int, Button] = {
	2: %Slot2Button,
	3: %Slot3Button,
	4: %Slot4Button,
}

# The state of each slot, from the host, by slot number
var _slot_states: Dictionary[int, String] = {}

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	for slot in slot_buttons:
		slot_buttons[slot].pressed.connect(_on_slot_button_pressed.bind(slot))


# ==============================================================================
# Menu Control
# ==============================================================================

# Opens the picker with every slot disabled, while waiting for the host
func show_waiting(message: String = "Connecting...") -> void:
	visible = true
	for button in slot_buttons.values():
		button.disabled = true
	show_status(message)


# Shows the slots the host sent. Each entry has "slot", "state" ("empty", "free" or "taken") and "label"
func show_slots(slots: Array, message: String = "") -> void:
	visible = true
	_slot_states.clear()
	for entry in slots:
		var slot: int = int(entry.get("slot", 0))
		var button: Button = slot_buttons.get(slot)
		if button == null:
			continue

		var state: String = str(entry.get("state", "taken"))
		_slot_states[slot] = state
		button.disabled = state == "taken"
		match state:
			"empty":
				button.text = "Empty slot: new character"
			"free":
				button.text = str(entry.get("label", ""))
			_:
				button.text = "%s (being played)" % entry.get("label", "")

	show_status(message)


# Shows a line under the slots, or hides it when the message is empty
func show_status(message: String) -> void:
	status_label.text = message
	status_label.visible = not message.is_empty()


# Closes the picker
func close() -> void:
	visible = false


# ==============================================================================
# Signal Callbacks
# ==============================================================================

# Empty slots go to Character Creation; existing characters are asked for straight away
func _on_slot_button_pressed(slot: int) -> void:
	if _slot_states.get(slot) == "empty":
		new_character_picked.emit(slot)
	else:
		# Stop a second click while the host answers
		for button in slot_buttons.values():
			button.disabled = true
		existing_character_picked.emit(slot)


# Clicking Back informs the parent to leave
func _on_back_button_pressed() -> void:
	back_requested.emit()
