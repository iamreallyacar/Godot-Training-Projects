class_name GameHost
extends RefCounted
# Owns the simulation and tells clients what happens (see Documentation/Architecture.md)

var world: GameWorld = GameWorld.new()

var _turns: TurnCycle = TurnCycle.new(world)
var _clients: Array[GameClient] = []


# Connects a client and tells it the current state
func join(client: GameClient) -> void:
	_clients.append(client)
	client.action_sent.connect(_on_action_sent)
	client.receive_player(world.player.id)
	client.receive_map(world.map.snapshot())


# Lets real time pass in the turn cycle and sends every client the results
func advance(seconds: float) -> void:
	for result: Dictionary in _turns.advance(seconds):
		for client: GameClient in _clients:
			client.receive_result(result)


# Gives the player the action; if they are ready it runs at once, with no time passing
func _on_action_sent(action: Dictionary) -> void:
	_turns.set_action(world.player, action)
	advance(0.0)
