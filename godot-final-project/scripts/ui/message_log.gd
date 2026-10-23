extends CanvasLayer
class_name MessageLog

# Displays in-game combat and world messages on the HUD (GSC-7)

# The most messages kept in memory and shown in the log
const MAX_MESSAGES: int = 100

@onready var panel: PanelContainer = %Panel
@onready var text_label: RichTextLabel = %TextLabel

# The world whose messages are currently shown
var world: World
# All messages logged so far
var messages: Array[String] = []


# Starts with an empty log display
func _ready() -> void:
	_update_display()


# Connects to a world to receive its logged messages
func set_world(new_world: World) -> void:
	# Disconnect from previous world
	if is_instance_valid(world) and world.message_logged.is_connected(add_message):
		world.message_logged.disconnect(add_message)

	# Connect to the new world
	world = new_world
	if is_instance_valid(world):
		world.message_logged.connect(add_message)


# Adds a message line to the log
func add_message(text: String) -> void:
	messages.append(text)
	if messages.size() > MAX_MESSAGES:
		messages.pop_front()
	_update_display()


# Returns a copy of all current messages in the log
func get_messages() -> Array[String]:
	return messages.duplicate()


# Escapes BBCode opening brackets in text so it renders literally in RichTextLabel
static func escape_bbcode(raw_text: String) -> String:
	# Replace opening brackets with [lb] tag so markup is not parsed
	return raw_text.replace("[", "[lb]")



# Clears all messages from the log
func clear() -> void:
	messages.clear()
	_update_display()


# Redraws the log text in the RichTextLabel
func _update_display() -> void:
	if not is_instance_valid(text_label):
		return
	text_label.text = "\n".join(messages)
