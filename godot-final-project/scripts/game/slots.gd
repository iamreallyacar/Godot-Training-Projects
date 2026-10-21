extends Node
class_name Slots

# Character slots: which player plays which character, the characters waiting in slots nobody is playing,
# and the slot picker flow for joining players

# What a joining player sees for a slot: nobody's character, a character nobody is playing, or one being played
enum SlotState {
	EMPTY,
	FREE,
	TAKEN,
}

# Emitted on the host when a joining player makes a new character, so the game knows something changed
signal new_character_added

# A new player character, before Character Creation's choices are added
const NEW_PLAYER_CHARACTER: Dictionary = {
	"kind": Character.KIND,
	"name": "Player",
	"species": "placeholder",
	"class": "placeholder",
	"team": Character.Team.PLAYER,
	"grid_x": 0,
	"grid_y": 0,
	"inventory": [
		{"slot": 0, "item": "wood", "count": 10},
		{"slot": 1, "item": "sword", "count": 1},
	],
}

@export var maps: Maps
@export var world_clock: WorldClock
@export var slot_picker: SlotPicker
@export var character_creation: CharacterCreation

# Saved characters of slots nobody is playing right now, by slot, until someone picks them (host only)
var away_characters: Dictionary[int, Dictionary] = {}

# Client: the empty slot whose new character is being made in Character Creation
var _creating_slot: int = 0


# Called when the node enters the scene tree for the first time
func _ready() -> void:
	if multiplayer.is_server():
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	else:
		# Ask to join once connected, and show the picker while waiting
		multiplayer.connected_to_server.connect(_on_connected_to_server)
		slot_picker.show_waiting()


# Host: stops reacting to players disconnecting, e.g. because this computer is the one leaving
func stop_tracking_peers() -> void:
	if multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.disconnect(_on_peer_disconnected)


# ==============================================================================
# Characters in Slots
# ==============================================================================

# Host: puts a new character, made from Character Creation's choices, in a slot. Anything not chosen uses the defaults
func add_new_character(slot: int, choices: Dictionary) -> void:
	var data: Dictionary = NEW_PLAYER_CHARACTER.duplicate(true)
	data.merge(choices, true)
	data["slot"] = slot
	away_characters[slot] = data


# Host: puts the characters of joined slots in the world, and the rest away in their slots
func match_characters_to_joined_slots() -> void:
	var joined_slots: Array[int] = Network.get_joined_slots()

	# Characters whose players haven't joined go away into their slots
	for slot in maps.get_players():
		if slot not in joined_slots:
			away_characters[slot] = maps.despawn_player(slot)

	# Joined players without a character in the world get theirs back
	for slot in joined_slots:
		if maps.get_player(slot) == null:
			_spawn_player_character(slot)

	# Players still picking see which slots just changed
	_send_slot_lists()


# Spawns a slot's character from where it waited, or a default one if the slot is empty
func _spawn_player_character(slot: int) -> void:
	if not away_characters.has(slot):
		add_new_character(slot, {})
	maps.spawn_player(away_characters[slot])
	away_characters.erase(slot)


# ==============================================================================
# Save & Load
# ==============================================================================

# Returns the slots' part of a save: every player character, in the world or away
func save() -> Dictionary:
	var characters: Dictionary = away_characters.duplicate()
	for slot in maps.get_players():
		characters[slot] = maps.save_player(maps.get_players()[slot])
	return {"away_characters": characters}


# Restores every player character from a save, waiting in its slot until its player joins (host only)
func load_data(data: Dictionary) -> void:
	away_characters.clear()
	if not multiplayer.is_server():
		return

	# JSON turns the slot keys into text
	var away_data: Dictionary = SaveReader.read_dict(data, "away_characters", "Save")
	for slot_text: Variant in away_data:
		# Each key must be a slot number and each character a Dictionary
		if not (str(slot_text).is_valid_int() and away_data[slot_text] is Dictionary):
			push_warning("[Save] Skipped a bad away character: %s" % [slot_text])
			continue
		away_characters[int(str(slot_text))] = away_data[slot_text]


# ==============================================================================
# Joining (Host)
# ==============================================================================

# Host: a client's Game Scene is ready, so send it the slots to pick from
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_join_request() -> void:
	if not multiplayer.is_server():
		return

	# Show the client which slots it can pick
	_send_slot_list(multiplayer.get_remote_sender_id())


# Host: a client picked a slot. choices is empty for an existing character, or Character Creation's choices for an empty slot
@rpc("any_peer", "call_remote", "reliable")
func _host_receive_slot_pick(slot_value: Variant, choices_value: Variant) -> void:
	if not multiplayer.is_server():
		return

	# Only a peer that hasn't joined yet can pick a slot
	var peer_id: int = multiplayer.get_remote_sender_id()
	if Network.has_joined(peer_id):
		push_warning("[Slots] Peer %d picked a slot after already joining" % peer_id)
		return

	# Both values come from the network, so check their types before using them
	if not (slot_value is int and choices_value is Dictionary):
		_send_slot_list(peer_id, "That slot doesn't exist.")
		return
	var slot: int = slot_value
	var choices: Dictionary = choices_value

	# Someone else may have got there first, so send a fresh list with the reason
	var refusal: String = _check_slot_pick(slot, choices)
	if not refusal.is_empty():
		_send_slot_list(peer_id, refusal)
		return

	# A new character waits in its slot like any other, so it spawns the same way
	if not choices.is_empty():
		add_new_character(slot, {
			"name": GameData.clean_name(str(choices["name"])),
			"species": choices["species"],
			"class": choices["class"],
		})
		new_character_added.emit()
	Network.register_player(peer_id, slot)

	# Accept first; spawning the character then sends the player its map.
	# Characters waiting in their slots stay on the host
	_client_receive_pick_accepted.rpc_id(peer_id, slot, world_clock.save())
	match_characters_to_joined_slots()


# Host: returns why a slot pick is refused, or "" if it's allowed
func _check_slot_pick(slot: int, choices: Dictionary) -> String:
	if slot <= Network.HOST_SLOT or slot > Network.SLOT_COUNT:
		return "That slot doesn't exist."
	if maps.get_player(slot) != null:
		return "Someone else just picked that character."

	# Existing characters are picked as they are; only empty slots take new choices
	var has_character: bool = away_characters.has(slot)
	if choices.is_empty() and not has_character:
		return "That slot is empty."
	if not choices.is_empty() and has_character:
		return "Someone else just made a character in that slot."
	if not choices.is_empty() and not GameData.is_valid_choice(choices):
		return "That character can't be made."
	return ""


# Host: sends one peer the joining players' slots, with an optional message shown under them
func _send_slot_list(peer_id: int, message: String = "") -> void:
	var slots: Array[Dictionary] = []
	for slot in range(Network.HOST_SLOT + 1, Network.SLOT_COUNT + 1):
		slots.append(_describe_slot(slot))
	_client_receive_slots.rpc_id(peer_id, slots, message)


# Host: sends a fresh slot list to everyone who is connected but hasn't picked yet
func _send_slot_lists() -> void:
	for peer_id in multiplayer.get_peers():
		# Peers being disconnected (e.g. after loading a save) are skipped, since sending to them fails (BUG-1)
		if not Network.has_joined(peer_id) and not Network.is_leaving(peer_id):
			_send_slot_list(peer_id)


# Host: describes a slot for the slot picker
func _describe_slot(slot: int) -> Dictionary:
	var character: Character = maps.get_player(slot)
	if character:
		return {"slot": slot, "state": SlotState.TAKEN, "label": _describe_character(character.save())}
	if away_characters.has(slot):
		return {"slot": slot, "state": SlotState.FREE, "label": _describe_character(away_characters[slot])}
	return {"slot": slot, "state": SlotState.EMPTY, "label": ""}


# Returns a character's name, species and class as one line, e.g. "Mei, Human Warrior"
func _describe_character(data: Dictionary) -> String:
	var species: SpeciesResource = GameData.get_species(SaveReader.read_string(data, "species", "", "Character"))
	var character_class: ClassResource = GameData.get_class_resource(SaveReader.read_string(data, "class", "", "Character"))
	return "%s, %s %s" % [
		SaveReader.read_string(data, "name", "", "Character"),
		species.display_name if species else "",
		character_class.display_name if character_class else "",
	]


# Host: a joined player left, so their character goes back to waiting in its slot
func _on_peer_disconnected(peer_id: int) -> void:
	Network.unregister_player(peer_id)
	match_characters_to_joined_slots()


# ==============================================================================
# Joining (Client)
# ==============================================================================

# Client: shows the slots to pick from, or why the last pick was refused
@rpc("authority", "call_remote", "reliable")
func _client_receive_slots(slots: Array, message: String) -> void:
	# Already in the world, so there's nothing to pick
	if Network.local_slot != 0:
		return

	# Show the slots, with the reason if a pick was refused
	slot_picker.show_slots(slots, message)
	# A plain update while making a character keeps Character Creation open; a refusal goes back to the slots
	if character_creation.visible:
		if message.is_empty():
			slot_picker.close()
		else:
			character_creation.close()


# Client: the host accepted the pick. The map and the character arrive next
@rpc("authority", "call_remote", "reliable")
func _client_receive_pick_accepted(slot: int, clock_data: Dictionary) -> void:
	# Set before the character arrives, so it gets this computer's controls
	Network.local_slot = slot
	slot_picker.close()
	character_creation.close()
	world_clock.load_data(clock_data)


# Client: connected to the host, so ask for the slots
func _on_connected_to_server() -> void:
	_host_receive_join_request.rpc_id(1)


# Client: asks the host for an existing character
func _on_slot_picker_existing_character_picked(slot: int) -> void:
	_host_receive_slot_pick.rpc_id(1, slot, {})


# Client: an empty slot was picked, so make its character first
func _on_slot_picker_new_character_picked(slot: int) -> void:
	_creating_slot = slot
	slot_picker.close()
	character_creation.open()


# Client: asks the host for the empty slot with the new character's choices
func _on_character_creation_character_created(choices: Dictionary) -> void:
	character_creation.close()
	slot_picker.show_waiting("Joining...")
	_host_receive_slot_pick.rpc_id(1, _creating_slot, choices)


# Client: back from Character Creation to the slots
func _on_character_creation_back_requested() -> void:
	slot_picker.visible = true
