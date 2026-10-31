extends Node
# Starts a single-player game: a host with one client of its own

var host: GameHost
var client: GameClient

@onready var map_view: MapView = $MapView
@onready var player_input: PlayerInput = $PlayerInput


# Connects the layers and joins the game
func _ready() -> void:
	host = GameHost.new()
	client = GameClient.new()
	map_view.show_client(client)
	player_input.client = client
	host.join(client)


# Lets real time pass in the game
func _process(delta: float) -> void:
	host.advance(delta)
