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
		world.move(character, character.place.returns_to)
	var context: ActionContext = ActionContext.new(world)
	context.tell_added(character)
	_tell_results(context.results)
	_characters[client] = character
	client.action_sent.connect(_on_action_sent.bind(client))
	client.request_sent.connect(_on_request_sent.bind(client))
	_tell_character(client)
	_tell_if_ready(client)


# Disconnects a client. Its character leaves the map and stays in its slot, and what it had queued is gone
func leave(client: GameClient) -> void:
	var character: GameObject = _characters[client]
	var context: ActionContext = ActionContext.new(world)
	var audience: Audience = Audience.on_map(world, character.map_id)
	_forget(client)
	_turns.drop_action(character)
	world.move(character, Place.nowhere(character.place))
	context.tell({"type": "removed", "id": character.id}, audience)
	_tell_results(context.results)


# Swaps in a loaded world, which stops the old cycle; what was queued goes with the old world's Actors. Only
# the host's own player stays; the others can join again (see Requirements/Save and Load.md, Loading)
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
	_tell_results(_turns.advance(seconds))


# Sends clients a list of results in order
func _tell_results(results: Array[Dictionary]) -> void:
	for result: Dictionary in results:
		_tell_result(result)


# Sends a result to the clients in its audience; the audience stays here, as clients have no use for it
func _tell_result(result: Dictionary) -> void:
	var audience: Audience = result["audience"]
	var told: Dictionary = result.duplicate()
	told.erase("audience")
	for client: GameClient in _characters:
		if audience.includes(_characters[client]):
			client.receive_result(told)


# Tells a client which character it plays and the map that character is on
func _tell_character(client: GameClient) -> void:
	var character: GameObject = _characters[client]
	client.receive_player(character.id)
	client.receive_map(world.snapshot_for(character))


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
	client.request_sent.disconnect(_on_request_sent.bind(client))
	_characters.erase(client)


# Takes off the maps every slot's character but the host's, whose place stays or comes back: a character no
# online player has picked does not appear on a map (see Requirements/Multiplayer.md, Character Slots)
func _take_unplayed_off_maps() -> void:
	for character: GameObject in world.players():
		var on_map: bool = character.map_id != GameObject.NO_MAP
		if world.slot_of(character) == HOST_SLOT and not on_map:
			world.move(character, character.place.returns_to)
		elif world.slot_of(character) != HOST_SLOT and on_map:
			world.move(character, Place.nowhere(character.place))


# Gives a client's player the action; if they are ready it runs at once, with no time passing, and one
# that costs no turn has run already. Clients are not trusted, so an action of the wrong shape is logged
# and goes no further
func _on_action_sent(action: Dictionary, client: GameClient) -> void:
	var problems: Array[String] = ActionChecks.problems(action)
	if not problems.is_empty():
		push_error("A client sent a bad action: %s" % "; ".join(problems))
		return
	_tell_results(_turns.set_action(_characters[client], ActionCatalog.make(action)))
	advance(0.0)


# Answers a client's question. It goes past the turn cycle, as it spends no time and changes nothing. Clients
# are not trusted, so a request of the wrong shape is logged and goes no further
func _on_request_sent(request: Dictionary, client: GameClient) -> void:
	var problems: Array[String] = RequestCatalog.problems(request)
	if not problems.is_empty():
		push_error("A client sent a bad request: %s" % "; ".join(problems))
		return
	client.receive_reply(RequestCatalog.answer(world, _characters[client], request))
