> Player-facing requirements: [[Features/Multiplayer]]

Files: `scripts/autoload/network.gd` (autoload `Network`), `scripts/game/game_scene.gd` ("Network Sync" section, `_start_as_host`, `_start_as_client`), `scripts/ui/title_screen.gd`, `scripts/ui/pause_menu.gd` (`set_host_mode`)

Status: the code below is written but has not been tested with a real host and client yet.

# Model

- The host is the authority: it runs the turn cycle, NPCs, pathfinding and saves. Clients send what the player wants and animate what the host reports
- Godot's high-level multiplayer with `ENetMultiplayerPeer`. Default address `127.0.0.1`, port `7777`, at most 3 clients (4 players)
- Playing alone uses `OfflineMultiplayerPeer`, where `multiplayer.is_server()` is true and the peer ID is 1. So single player runs the host code path, with no separate offline path
- Clients never run the turn cycle or NPC controllers, so their copies of energy and tick count are only correct at the moment they join

# Network Autoload

- [x] `host_game(port)`, `join_game(address, port)`, `leave_game()`
- [x] Title screen: Host Game starts a new game after hosting; Join Game connects, then changes scene without save data (the client gets the world from the host)

## Player IDs

- [x] The host is always peer 1 and becomes player ID `"host"`; others become `"peer_<id>"` (`Network.get_player_id`)
- [x] `Network.local_player_id` is the player ID of the person at this computer
- [ ] Peer IDs change on every connection, so a player who reconnects is a new player. Needs stable IDs, such as a profile name, for saves to work (see [[Implementation/Save and Load]])

# Joining

1. Client: Join Game connects and loads the Game Scene, which waits for `connected_to_server`
2. Client: `_host_receive_join_request` goes to the host
3. Host: adds the player to `joined_player_ids`, sends the whole world with `_client_receive_world` (the same data as a save)
4. Host: `_match_characters_to_joined_players` spawns a character for the player and tells everyone with `_client_spawn_character`

- [x] When a client disconnects, the host removes the player and despawns their character (`_on_peer_disconnected`)
- [x] When the connection fails or the host leaves, the client returns to the title screen (`_return_to_title`)

# Sync

| RPC | Sent by | Does |
|---|---|---|
| `_host_receive_join_request` | client | Asks to join |
| `_host_receive_action` | client | Sends a player action. The host uses the sender's peer ID to decide whose action it is |
| `_client_receive_world` | host | Replaces the client's world with the host's |
| `_client_spawn_character` | host | Creates a character |
| `_client_despawn_character` | host | Removes a character |
| `_client_move_character` | host | Moves a character one tile; the client animates it |

- [x] Players can only act for their own character: the host never reads who is acting from the action itself
- [x] Save and Load buttons are hidden for clients, and the save and load handlers return early if not the host
- [ ] Sync anything other than movement, spawning and the initial world (energy, ticks, future actions)
- [ ] Decide what happens to a character whose player leaves (currently removed)
- [ ] Test with two running instances (Godot: Debug, Customize Run Instances)
- [ ] Test loading a save while clients are connected
