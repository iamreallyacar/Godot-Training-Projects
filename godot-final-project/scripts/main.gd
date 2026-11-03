extends Node
# Opens the Title Screen, then starts or joins a game and connects the layers to it

# The host this window owns; a window that joined someone else's game has none
var host: GameHost

# The client this window shows and controls; the Title Screen has none
var client: GameClient

# Where the game's saves are
var saves: SaveFolder = SaveFolder.new(SaveFolder.FOLDER)

# The port this window hosts on and joins through
var port: int = LinkMessage.PORT

# The open connection, if any: the host's when others can join, or the one this window joined through
var _host_link: HostLink
var _client_link: ClientLink

# The content data, which every world is built against, new or loaded; tests replace it with their own
var content: Dictionary

# The save this game writes to; a game not saved yet takes its number on its first save
var _save_name: String = ""

@onready var map_view: MapView = $MapView
@onready var combat_text: CombatText = $MapView/CombatText
@onready var player_input: PlayerInput = $PlayerInput
@onready var click_input: ClickInput = $ClickInput
@onready var tag_hover: TagHover = $Interface/TagHover
@onready var hud: Hud = $Interface/Hud
@onready var pause_menu: PauseMenu = $Interface/PauseMenu
@onready var title_screen: TitleScreen = $Interface/TitleScreen


# Reads the content and opens the Title Screen. Bad content stops the game here, as an assert stops
# nothing in a release build
func _ready() -> void:
	var problems: Array[String] = ContentFile.problems(ContentFile.FOLDER)
	if not problems.is_empty():
		_stop_on_bad_content(problems)
		return
	content = ContentFile.load_folder(ContentFile.FOLDER)
	pause_menu.save_pressed.connect(_save_game)
	pause_menu.load_pressed.connect(_show_saves)
	pause_menu.save_picked.connect(_load_game)
	title_screen.new_game_pressed.connect(start_game)
	title_screen.join_pressed.connect(join_game)
	_show_title()


# Lets real time pass in the game. The local variable keeps the link alive if it ends this game
func _process(delta: float) -> void:
	var joined_link: ClientLink = _client_link
	if joined_link != null:
		joined_link.poll()
	if _host_link != null:
		_host_link.poll()
	if host != null:
		host.advance(delta)


# Closes the connection with the window, so the other end hears at once
func _exit_tree() -> void:
	if _host_link != null:
		_host_link.close()
	if _client_link != null:
		_client_link.close()


# Starts a new game. With others allowed to join, a port that cannot be opened keeps the Title Screen
func start_game(let_others_join: bool) -> void:
	var new_host: GameHost = GameHost.new(NewGame.generated(content))
	if let_others_join:
		var link: HostLink = HostLink.new(new_host, JoinCheck.identity(content))
		var error: Error = link.open(port)
		if error != OK:
			title_screen.show_message("Could not open port %d: %s" % [port, error_string(error)])
			return
		_host_link = link
	host = new_host
	_save_name = ""
	var own_client: GameClient = GameClient.new()
	host.join(own_client)
	pause_menu.offer_saving(true)
	_show_client(own_client)


# Connects to a host at an address; the game shows once the first map arrives
func join_game(address: String) -> void:
	var link: ClientLink = ClientLink.new()
	var error: Error = link.open(address, port, JoinCheck.identity(content))
	if error != OK:
		title_screen.show_message("Could not connect to %s: %s" % [address, error_string(error)])
		return
	_client_link = link
	link.joined.connect(_on_joined)
	link.closed.connect(_on_connection_closed)
	title_screen.show_connecting()


# Shows the game this window joined. Saving is the host's, so the menu does not offer it
func _on_joined() -> void:
	pause_menu.offer_saving(false)
	_show_client(_client_link.client)


# Returns to the Title Screen and says why
func _on_connection_closed(message: String) -> void:
	_client_link = null
	_show_title()
	title_screen.show_message(message)


# Stops the game on bad content: the error lists every problem, and an exported game has no console
func _stop_on_bad_content(problems: Array[String]) -> void:
	var text: String = "Content data has problems:\n%s" % "\n".join(problems)
	push_error(text)
	OS.alert(text, "Applied Insanity")
	get_tree().quit(1)


# Writes the game to its save file. Only the window that owns the host has this menu
func _save_game() -> void:
	if _save_name.is_empty():
		_save_name = saves.next_name()
	var saved_at: String = Time.get_datetime_string_from_system(false, true)
	var error: Error = saves.write(_save_name, WorldSave.to_data(host.world, saved_at))
	if error != OK:
		push_error("Could not write %s: %s" % [_save_name, error_string(error)])
		pause_menu.show_status("Could not save: %s" % error_string(error))
		return
	pause_menu.show_status("Saved to %s" % _save_name)


# Lists the saves in the menu
func _show_saves() -> void:
	pause_menu.show_saves(saves.entries())


# Loads a save, which this game then writes to. One that cannot be loaded changes nothing and says why
func _load_game(save_name: String) -> void:
	var data: Variant = saves.read(save_name)
	var problems: Array[String] = WorldSave.problems(data, content)
	if not problems.is_empty():
		push_error("%s cannot be loaded:\n%s" % [save_name, "\n".join(problems)])
		pause_menu.show_load_problems(save_name, problems)
		return
	host.load_world(WorldSave.from_data(data, content))
	_save_name = save_name
	pause_menu.close()


# Shows the Title Screen in place of the game
func _show_title() -> void:
	client = null
	_run_game_nodes(false)
	title_screen.show_choices()


# Connects the view and input to a client and shows the game
func _show_client(shown: GameClient) -> void:
	client = shown
	map_view.show_client(client)
	combat_text.show_client(client, map_view)
	player_input.client = client
	click_input.client = client
	click_input.map_view = map_view
	tag_hover.show_client(client, map_view)
	hud.show_client(client)
	title_screen.hide()
	_run_game_nodes(true)


# Starts or stops everything that reads the client, as the Title Screen has none
func _run_game_nodes(running: bool) -> void:
	for node: Node in [map_view, player_input, click_input, tag_hover, pause_menu]:
		node.process_mode = Node.PROCESS_MODE_INHERIT if running else Node.PROCESS_MODE_DISABLED
	map_view.visible = running
	hud.visible = running
	if not running:
		tag_hover.hide()
		pause_menu.close()
