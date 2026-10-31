extends Node
# Starts a single-player game: a host with one client of its own

var host: GameHost
var client: GameClient

@onready var map_view: MapView = $MapView
@onready var combat_text: CombatText = $MapView/CombatText
@onready var player_input: PlayerInput = $PlayerInput
@onready var click_input: ClickInput = $ClickInput
@onready var tag_hover: TagHover = $Interface/TagHover


# Connects the layers and joins the game
func _ready() -> void:
	host = GameHost.new()
	client = GameClient.new()
	map_view.show_client(client)
	combat_text.show_client(client, map_view)
	player_input.client = client
	click_input.client = client
	click_input.map_view = map_view
	tag_hover.client = client
	tag_hover.map_view = map_view
	host.join(client)


# Lets real time pass in the game
func _process(delta: float) -> void:
	host.advance(delta)
