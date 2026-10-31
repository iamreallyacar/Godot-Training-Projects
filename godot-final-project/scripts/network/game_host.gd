class_name GameHost
extends RefCounted
# Owns the simulation and tells clients what happens (see Documentation/Architecture.md)

# Says a client is no longer in the game because the host loaded a save
signal client_dropped(client: GameClient)

# The slot the host's own player always has (see Requirements/Multiplayer.md, Character Slots)
const HOST_SLOT: int = 1

var world: GameWorld

var _turns: TurnCycle

# The character each connected client plays, in the order they joined
var _characters: Dictionary[GameClient, GameObject] = {}

# The map each client was last told about. Results are told in order, so a client can have heard
# of a map change a moment before the world's state, which has run the whole batch
var _shown_maps: Dictionary[GameClient, int] = {}


# Makes the host of a world, new or loaded
func _init(new_world: GameWorld) -> void:
	world = new_world
	_turns = TurnCycle.new(world)
	_take_unplayed_off_maps()


# Connects a client, gives it a character and tells it the current state. A character whose player left
# comes back where it stood
func join(client: GameClient) -> void:
	var slot: int = free_slot()
	var character: GameObject = _character_in(slot)
	if character.map_id == GameObject.NO_MAP:
		world.put_back(character)
	for other: GameClient in _characters:
		if _shown_maps[other] == character.map_id:
			_tell_added(other, character)
	_characters[client] = character
	_shown_maps[client] = character.map_id
	client.action_sent.connect(_on_action_sent.bind(client))
	_tell_character(client)
	_tell_if_ready(client)


# Disconnects a client. Its character leaves the map and stays in its slot, and what it had queued is gone
func leave(client: GameClient) -> void:
	var character: GameObject = _characters[client]
	var map_id: int = character.map_id
	_forget(client)
	_turns.drop_action(character)
	world.take_off_map(character)
	_tell_result({"type": "removed", "id": character.id, "map": map_id})


# Swaps in a loaded world. The new turn cycle has no actions, so loading stops the old cycle and clears
# what was queued. Only the host's own player stays; the others can join again (see Requirements/Save and Load.md, Loading)
func load_world(loaded: GameWorld) -> void:
	var dropped: Array[GameClient] = []
	for client: GameClient in _characters.keys():
		if world.slot_of(_characters[client]) != HOST_SLOT:
			_forget(client)
			dropped.append(client)
	world = loaded
	_turns = TurnCycle.new(world)
	_take_unplayed_off_maps()

	# Only the host's own client is left here
	for client: GameClient in _characters:
		_characters[client] = _character_in(HOST_SLOT)
		_shown_maps[client] = _characters[client].map_id
		_tell_character(client)
		_tell_if_ready(client)
	for client: GameClient in dropped:
		client_dropped.emit(client)


# Returns whether a game session has room for another player
func has_free_slot() -> bool:
	return _characters.size() < GameWorld.MAX_PLAYERS


# Returns the slot the next client takes. [Provisional] The lowest one no client plays, until joining
# clients can pick a slot (see Requirements/Multiplayer.md, Character Slots). A remote client is asked
# about has_free_slot first, so only a mistake in this code reaches the assert
func free_slot() -> int:
	for slot: int in range(1, GameWorld.MAX_PLAYERS + 1):
		if not world.has_player(slot) or not _characters.values().has(world.player_in_slot(slot)):
			return slot
	assert(false, "A game session has up to %d players" % GameWorld.MAX_PLAYERS)
	return 0


# Lets real time pass in the turn cycle and sends clients the results
func advance(seconds: float) -> void:
	for result: Dictionary in _turns.advance(seconds):
		if result["type"] == "changed_map":
			_tell_map_change(result)
		else:
			_tell_result(result)


# Sends a result to the clients on its map; one with no map, such as ready, goes to every client
func _tell_result(result: Dictionary) -> void:
	for client: GameClient in _characters:
		if not result.has("map") or result["map"] == _shown_maps[client]:
			client.receive_result(result)


# Tells each client what a character changing maps means to it
func _tell_map_change(result: Dictionary) -> void:
	var id: int = result["id"]
	var snapshot: Dictionary = result["snapshot"]
	var character: GameObject = world.player_with_id(id)
	for client: GameClient in _characters:
		if _characters[client] == character:
			_shown_maps[client] = result["to"]
			client.receive_map(snapshot)
		elif _shown_maps[client] == result["map"]:
			client.receive_result({"type": "removed", "id": character.id})
		elif _shown_maps[client] == result["to"]:
			_tell_added(client, character)


# Tells a client which character it plays and the map that character is on
func _tell_character(client: GameClient) -> void:
	var character: GameObject = _characters[client]
	client.receive_player(character.id)
	client.receive_map(world.snapshot_for(character))


# Tells a client about a character new on its map, as that client's player sees it
func _tell_added(client: GameClient, character: GameObject) -> void:
	var told: Dictionary = world.object_snapshot(_characters[client], character)
	client.receive_result({"type": "added", "id": character.id, "object": told})


# Returns the character in a slot; [Provisional] an empty slot gets a new one until character creation exists
func _character_in(slot: int) -> GameObject:
	return world.player_in_slot(slot) if world.has_player(slot) else NewGame.add_player(world, slot)


# Tells a client its player can act, if they can; one still paying hears it when they finish
func _tell_if_ready(client: GameClient) -> void:
	var character: GameObject = _characters[client]
	if _turns.is_ready(character):
		client.receive_result({"type": "ready", "id": character.id})


# Stops listening to a client
func _forget(client: GameClient) -> void:
	client.action_sent.disconnect(_on_action_sent.bind(client))
	_characters.erase(client)
	_shown_maps.erase(client)


# Takes off the maps every slot's character but the host's: a character no online player has picked does
# not appear on a map (see Requirements/Multiplayer.md, Character Slots)
func _take_unplayed_off_maps() -> void:
	for character: GameObject in world.players():
		if world.slot_of(character) != HOST_SLOT:
			world.take_off_map(character)


# Gives a client's player the action; if they are ready it runs at once, with no time passing. Clients
# are not trusted, so an action of the wrong shape is logged and goes no further
func _on_action_sent(action: Dictionary, client: GameClient) -> void:
	var problems: Array[String] = ActionChecks.problems(action)
	if not problems.is_empty():
		push_error("A client sent a bad action: %s" % "; ".join(problems))
		return
	_turns.set_action(_characters[client], action)
	advance(0.0)
