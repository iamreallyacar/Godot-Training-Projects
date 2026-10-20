> Player-facing requirements: [[Features/Multiplayer]]

Files: `scripts/autoload/network.gd` (autoload `Network`), `scripts/game/game_scene.gd` ("Network Sync" section, `_start_as_host`, `_start_as_client`, `_return_to_title`), `scripts/ui/title_screen.gd`, `scripts/ui/pause_menu.gd` (`set_host_mode`, `return_to_title_requested`)

Status: tested with a host and a client in two running instances (Godot: Debug, Customize Run Instances).

# Joining

- [x] `JON-1` Host with `Network.host_game`; the "Let others join" checkbox makes New Game, Load Game and Resume host first
- [x] `JON-2` Join Game connects to the typed address (default `127.0.0.1`); the client gets the world from the host
- [x] `JON-3` Port `7777`, at most 3 clients (4 players)
- [x] `JON-4` Playing alone uses `OfflineMultiplayerPeer`, where the player is the server. Single player runs the host code path, with no separate offline path and no open port
- [x] `JON-5` On joining, the client receives the whole world (the same data as a save)

### Model

- The host is the authority: it runs the turn cycle, NPCs, pathfinding and saves. Clients send what the player wants and animate what the host reports, using Godot's high-level multiplayer on `ENetMultiplayerPeer`
- Clients never run the turn cycle or NPC controllers, so their copies of energy and tick count are only correct at the moment they join
- The client changes to the Game Scene before it is connected, so `/root/GameScene` exists when the host's first RPCs arrive. Messages about entities it doesn't have yet are ignored until the world arrives
- `_return_to_title` handles every way of leaving (pause menu, failed connection, host leaving). It disconnects `_on_peer_disconnected` first, so a closing host doesn't react to its own clients dropping

### Player IDs

- Today a player's ID is the name from the title screen name box (`Network.player_name`, kept in `user://profile.cfg`). The host maps peer to player ID in `Network` when a join request arrives, and forgets it on disconnect. This is replaced by slots (see [[Implementation/Multiplayer#Character Slots]])
- A peer that hasn't joined yet has no player ID, so its actions are refused as an unknown player

## Character Slots

- [ ] `JON-6` The save stores 4 slots; slot 1 is the host's. Characters are tracked by slot instead of by player name
- [ ] `JON-6` Remove the title screen name box and the profile file; the name comes from Character Creation
- [ ] `JON-7` New Game goes through Character Creation for slot 1; Load Game and Resume put the host in slot 1. Until Character Creation exists, a new slot gets the default character
- [ ] `JON-8` After connecting, the host sends the slot list and the client shows a slot picker before entering the world. Occupied slots are disabled; an empty slot opens Character Creation
- [ ] `JON-9` The host accepts any free slot from any peer; no ownership is stored
- [ ] `JON-10` The host checks the slot is still free when the pick arrives; if not, it refuses and sends the client a fresh list
- [x] `JON-11` A leaving player's character is saved out of the world (today `away_players`) and despawned; picking it respawns it from there. Saves keep it
- [ ] `JON-12` Keep character progress on the character's data, never on the peer or player profile

# Shared World

- [x] `SHW-1` Every character move is sent to all clients, who animate it
- [ ] `SHW-2` Players on different maps at once (needs more than one map, see [[Implementation/World#Maps]])
- [x] `SHW-3` Players can only act for their own character: the host takes the actor from the sender, never from the action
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

- Only the `_host_` RPCs accept calls from any peer; the rest are host-only
- Inventory changes go only to their owner, as the whole inventory each time, so the client can never fall out of step
- [ ] Sync anything else the host changes (energy, ticks, future actions)
- Known shortcut: spawn messages and the join snapshot use `save()`, so they include everyone's inventory. Strip it if hidden information starts to matter. The join snapshot already leaves out `away_players`

# Host Controls

- [x] `HST-1` Save and Load are hidden for clients, and refused by the handlers too
- [ ] `HST-2` Only the host can change the Game tab of settings (see [[Implementation/User Interface#Settings]])
- [x] `HST-3` When the host leaves, every client returns to the title screen
- [ ] Test loading a save from the pause menu while clients are connected
