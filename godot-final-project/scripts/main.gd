extends Node
# Starts a single-player game: a host with one client of its own

var host: GameHost
var client: GameClient

@onready var map_view: MapView = $MapView


# Connects the layers and joins the game
func _ready() -> void:
	host = GameHost.new()
	client = GameClient.new()
	map_view.show_client(client)
	host.join(client)
