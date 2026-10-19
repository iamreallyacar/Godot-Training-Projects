> Player-facing requirements: [[Features/Multiplayer]]

Files: `scripts/autoload/network.gd` (autoload `Network`), `scripts/game/game_scene.gd` ("Network Sync" section, `_start_as_host`, `_start_as_client`, `_return_to_title`), `scripts/ui/title_screen.gd`, `scripts/ui/pause_menu.gd` (`set_host_mode`, `return_to_title_requested`)

Status: tested with a host and a client in two running instances (Godot: Debug, Customize Run Instances).

# Joining

- [x] `JON-1` `Network.host_game(port)`, `join_game(address, port)` and `leave_game()`. Title screen: the "Let others join" checkbox makes New Game, Load Game and Resume host first (`_enter_game`)
- [x] `JON-2` Title screen: Join Game connects to the address typed in, default `127.0.0.1`, then changes scene without save data (the client gets the world from the host)
- [x] `JON-3` Port `7777`, at most 3 clients (4 players)
- [x] `JON-4` Playing alone uses `OfflineMultiplayerPeer`, where `multiplayer.is_server()` is true and the peer ID is 1. Single player runs the host code path, with no separate offline path, and opens no port
- [x] `JON-5` The join sequence below gives the client the whole world and a new character
- [ ] Stable player IDs (see [[Implementation/Multiplayer#Player IDs]])
- [ ] Decide what happens to a character whose player leaves (currently removed)

### Model

- The host is the authority: it runs the turn cycle, NPCs, pathfinding and saves. Clients send what the player wants and animate what the host reports
- Godot's high-level multiplayer with `ENetMultiplayerPeer`
- Clients never run the turn cycle or NPC controllers, so their copies of energy and tick count are only correct at the moment they join

### Player IDs

- [x] The host is always peer 1 and becomes player ID `"host"`; others become `"peer_<id>"` (`Network.get_player_id`)
- [x] `Network.local_player_id` is the player ID of the person at this computer
- [x] `Network.get_peer_id` turns a player ID back into a peer ID (0 if it isn't a connected player), so the host can message one player
- [ ] Peer IDs change on every connection, so a player who reconnects is a new player. Needs stable IDs, such as a profile name, for saves to work (see [[Implementation/Save and Load]])

### Join sequence

1. Client: Join Game connects and loads the Game Scene, which waits for `connected_to_server`
2. Client: `_host_receive_join_request` goes to the host
3. Host: adds the player to `joined_player_ids`, sends the whole world with `_client_receive_world` (the same data as a save)
4. Host: `_match_characters_to_joined_players` spawns a character for the player and tells everyone with `_client_spawn_entity`

- [x] The client changes to the Game Scene before it is connected, so `/root/GameScene` exists when the host's first RPCs arrive. Messages about entities it doesn't have yet are ignored until the world arrives
- [x] When a client disconnects, the host removes the player and despawns their character (`_on_peer_disconnected`)

### Leaving

- [x] `_return_to_title` handles every way of leaving: the pause menu's Return to Title, a failed connection, and the host leaving
- [x] It disconnects `_on_peer_disconnected` first, so a closing host doesn't react to its own clients dropping
- [x] A client leaving: the host despawns its character and the client can join again without restarting
- [x] `leave_game()` closes the connection and goes back to `OfflineMultiplayerPeer`

# Shared World

- [x] `SHW-1` Every character move is sent to all clients with `_client_move_character`, and the client animates it
- [ ] `SHW-2` Players on different maps at once (needs more than one map, see [[Implementation/World#Maps]])
- [x] `SHW-3` Players can only act for their own character: the host never reads who is acting from the action itself
- [ ] `SHW-4` Each player brings and controls their own party
- [ ] `SHW-5` Players spawn on the Player team and attacks between them are refused (see [[Implementation/Characters#Hostility]])

### Sync

| RPC | Sent by | Does |
|---|---|---|
| `_host_receive_join_request` | client | Asks to join |
| `_host_receive_action` | client | Sends a player action. The host uses the sender's peer ID to decide whose action it is |
| `_client_receive_world` | host | Replaces the client's world with the host's |
| `_client_spawn_entity` | host | Creates an entity (character or ground item) |
| `_client_despawn_entity` | host | Removes an entity |
| `_client_move_character` | host | Moves a character one tile; the client animates it |
| `_client_set_ground_item_count` | host | Changes a ground item's count after part of the pile was picked up |
| `_client_receive_inventory` | host | Replaces one character's inventory. Sent only to the player who owns it |

- [x] `"authority"` RPCs can only be called by the host; only the `_host_` ones accept calls from any peer
- [x] Inventory changes go only to their owner, as the whole inventory each time, so the client can never fall out of step
- [x] Tested with two running instances: joining, moving, leaving, and resuming a multiplayer save while hosting
- [ ] Sync anything else the host changes (energy, ticks, future actions)
- Known shortcut: spawn messages and the join snapshot use `save()`, so they include everyone's inventory. Strip it if hidden information starts to matter

# Host Controls

- [x] `HST-1` Save and Load buttons are hidden for clients, and the save and load handlers return early if not the host
- [ ] `HST-2` Only the host can change the Game tab of settings (see [[Implementation/User Interface#Settings]])
- [x] `HST-3` The host leaving: every client gets `server_disconnected` and returns to the title screen
- [ ] Test loading a save from the pause menu while clients are connected
