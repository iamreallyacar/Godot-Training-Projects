class_name GameHost
extends RefCounted
# Owns the simulation and tells clients what happens (see Documentation/Architecture.md)

var world: GameWorld = GameWorld.new()

var _clients: Array[GameClient] = []


# Connects a client and tells it the current state
func join(client: GameClient) -> void:
	_clients.append(client)
	client.action_sent.connect(_on_action_sent)
	client.receive_player(world.player.id)
	client.receive_map(world.map.snapshot())


# Passes an action to the rules and sends every client the results
func _on_action_sent(action: Dictionary) -> void:
	for result: Dictionary in world.apply_action(world.player, action):
		for client: GameClient in _clients:
			client.receive_result(result)
