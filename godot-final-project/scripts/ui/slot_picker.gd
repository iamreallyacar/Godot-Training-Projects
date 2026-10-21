extends Control
class_name SlotPicker

# The player picked a character that already exists
signal existing_character_picked(slot: int)
# The player picked an empty slot, so a new character needs creating
signal new_character_picked(slot: int)
signal back_requested

# Each slot button is this tall, in pixels
const SLOT_BUTTON_HEIGHT: float = 60.0

@onready var status_label: Label = %StatusLabel
@onready var slot_list: VBoxContainer = %SlotList

# One button per joining player's slot, by slot number. Built in _ready, so it follows Network.SLOT_COUNT
var slot_buttons: Dictionary[int, Button] = {}

# The state of each slot, from the host, by slot number
var _slot_states: Dictionary[int, Slots.SlotState] = {}

# ==============================================================================
# Lifecycle & Initialization
# ==============================================================================

# Called when the node enters the scene tree for the first time
func _ready() -> void:
	# One button for every slot a joining player can pick (the host's slot is never offered)
	for slot in range(Network.HOST_SLOT + 1, Network.SLOT_COUNT + 1):
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, SLOT_BUTTON_HEIGHT)
		button.disabled = true
		button.pressed.connect(_on_slot_button_pressed.bind(slot))
		slot_list.add_child(button)
		slot_buttons[slot] = button


# ==============================================================================
# Menu Control
# ==============================================================================

# Opens the picker with every slot disabled, while waiting for the host
func show_waiting(message: String = "Connecting...") -> void:
	visible = true
	for button: Button in slot_buttons.values():
		button.disabled = true
	show_status(message)


# Shows the slots the host sent. Each entry has "slot", "state" (a Slots.SlotState) and "label"
func show_slots(slots: Array, message: String = "") -> void:
	visible = true
	_slot_states.clear()
	for entry_value: Variant in slots:
		# Entries come from the network, so anything that isn't a Dictionary is skipped
		if not entry_value is Dictionary:
			continue
		var entry: Dictionary = entry_value
		var slot: int = SaveReader.read_int(entry, "slot", 0, "Slot list")
		var button: Button = slot_buttons.get(slot)
		if button == null:
			continue

		# An unknown state is shown as taken, so it can't be picked
		var state: Slots.SlotState = Slots.SlotState.TAKEN
		var state_value: Variant = entry.get("state")
		if state_value is int and Slots.SlotState.values().has(state_value):
			var state_number: int = state_value
			state = state_number as Slots.SlotState
		_slot_states[slot] = state
		button.disabled = state == Slots.SlotState.TAKEN
		match state:
			Slots.SlotState.EMPTY:
				button.text = "Empty slot: new character"
			Slots.SlotState.FREE:
				button.text = str(entry.get("label", ""))
			_:
				button.text = "%s (being played)" % entry.get("label", "")

	# The host's message, if any, goes under the slots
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
	if _slot_states.get(slot) == Slots.SlotState.EMPTY:
		new_character_picked.emit(slot)
	else:
		# Stop a second click while the host answers
		for button: Button in slot_buttons.values():
			button.disabled = true
		existing_character_picked.emit(slot)


# Clicking Back informs the parent to leave
func _on_back_button_pressed() -> void:
	back_requested.emit()
