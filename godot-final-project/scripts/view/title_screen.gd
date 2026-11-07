class_name TitleScreen
extends ColorRect
# The Title Screen (see [[Requirements/User Interface]]). It only says what the player chose; scripts/main.gd
# carries that out

signal new_game_pressed(let_others_join: bool)
signal join_pressed(address: String)

const CONNECTING_TEXT: String = "Connecting..."

@onready var message: AcceptDialog = $Message
@onready var _new_game_button: Button = $Menu/Items/NewGame
@onready var _let_others_join: CheckBox = $Menu/Items/LetOthersJoin
@onready var _address: LineEdit = $Menu/Items/Address
@onready var _join_button: Button = $Menu/Items/Join
@onready var _status: Label = $Menu/Items/Status


# Connects the buttons
func _ready() -> void:
	_new_game_button.pressed.connect(func() -> void: new_game_pressed.emit(_let_others_join.button_pressed))
	_join_button.pressed.connect(func() -> void: join_pressed.emit(_address.text))


# Says a connection is under way; nothing else can start until it ends
func show_connecting() -> void:
	_status.text = CONNECTING_TEXT
	_new_game_button.disabled = true
	_join_button.disabled = true


# Lets the player choose again, as the title opens and when a connection ends
func show_choices() -> void:
	_status.text = ""
	_new_game_button.disabled = false
	_join_button.disabled = false
	show()


# Shows a message dialog, as when a game session ends
func show_message(text: String) -> void:
	message.dialog_text = text
	message.popup_centered()
