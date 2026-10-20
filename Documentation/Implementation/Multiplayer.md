> Player-facing requirements: [[Features/Multiplayer]]

Files: `scripts/autoload/network.gd` (autoload `Network`), `scripts/game/game_scene.gd` (`_start_as_host`, `_start_as_client`, `_return_to_title`), `scripts/game/slots.gd` (joining, slot picking and their RPCs), `scripts/game/world/world.gd` ("Network Sync" section: entity RPCs), `scripts/game/action_system.gd` (`_host_receive_action`), `scripts/ui/title_screen.gd`, `scripts/ui/slot_picker.gd`, `scripts/ui/character_creation.gd`, `scripts/ui/pause_menu.gd` (`set_host_mode`, `return_to_title_requested`)

Status: tested with a host and clients in separate running instances (Godot: Debug, Customize Run Instances), including character slots.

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
- `_return_to_title` handles every way of leaving (pause menu, failed connection, host leaving). It calls `Slots.stop_tracking_peers` first, so a closing host doesn't react to its own clients dropping

## Character Slots

- [x] `JON-6` Player characters are tracked by `Character.slot` (1 to `Network.SLOT_COUNT`; 0 is an NPC). Slot 1 is `Network.HOST_SLOT`
- [x] `JON-7` New Game opens Character Creation on the title screen and hands the choices over in `SaveManager.pending_host_character`; Load Game and Resume put the host in slot 1. If slot 1 has no character (a refused save), it gets the default one
- [x] `JON-8` A client shows the Slot Picker while connecting; the host sends the slot list on the join request, and the world only after a slot is picked. An empty slot opens Character Creation in the Game Scene
- [x] `JON-9` The host accepts any free slot from any peer; no ownership is stored
- [x] `JON-10` The host checks every pick when it arrives (`_check_slot_pick`); a refusal sends that client a fresh list with the reason. Everyone still picking gets a fresh list whenever a slot changes
- [x] `JON-11` Characters of slots nobody is playing are kept as saved data in `away_characters` and despawned; picking the slot respawns them from there. A new character is put there too, so it spawns the same way
- [x] `JON-12` Character progress (today the inventory) lives in the character's data. Constraint: new progress (relationships, quests) must go there too, never on the peer or slot
- Notes:
  - The host maps peer to slot in `Network`, and forgets it on disconnect. A peer that hasn't picked has slot 0, so its actions are refused
  - Character Creation's choices come from the network on a join, so the host checks the species and class are in `data/species/` and `data/classes/` before loading them
  - A connected peer that hasn't picked yet still receives spawn and move broadcasts. They're harmless because the world it gets on joining replaces everything

# Shared World

- [x] `SHW-1` Every character move is sent to all clients, who animate it
- [ ] `SHW-2` Players on different maps at once (needs more than one map, see [[Implementation/World#Maps]])
- [x] `SHW-3` Players can only act for their own character: the host takes the actor from the sender, never from the action
- [ ] `SHW-4` Each player brings and controls their own party
- [ ] `SHW-5` Players spawn on the Player team and attacks between them are refused (see [[Implementation/Characters#Hostility]])

### Sync

| RPC | Sent by | Does |
|---|---|---|
| `_host_receive_join_request` | client | Asks for the slot list |
| `_host_receive_slot_pick` | client | Picks a slot: an existing character, or an empty slot with Character Creation's choices |
| `_client_receive_slots` | host | Sends the slot list, with the reason if the last pick was refused |
| `_host_receive_action` | client | Sends a player action. The host uses the sender's peer ID to decide whose action it is |
| `_client_receive_world` | host | Replaces the client's world with the host's, and tells it which slot it plays |
| `_client_spawn_entity` | host | Creates an entity (character or ground item) |
| `_client_despawn_entity` | host | Removes an entity |
| `_client_move_character` | host | Moves a character one tile; the client animates it |
| `_client_set_ground_item_count` | host | Changes a ground item's count after part of the pile was picked up |
| `_client_receive_inventory` | host | Replaces one character's inventory. Sent only to the player who owns it |

- Only the `_host_` RPCs accept calls from any peer; the rest are host-only
- Inventory changes go only to their owner, as the whole inventory each time, so the client can never fall out of step
- [ ] Sync anything else the host changes (energy, ticks, future actions)
- Known shortcut: spawn messages and the join snapshot use `save()`, so they include everyone's inventory. Strip it if hidden information starts to matter. The join snapshot is only `World.save()` and `WorldClock.save()`, so it never includes `away_characters`

# Host Controls

- [x] `HST-1` Save and Load are hidden for clients, and refused by the handlers too
- [ ] `HST-2` Only the host can change the Game tab of settings (see [[Implementation/User Interface#Settings]])
- [x] `HST-3` When the host leaves, every client returns to the title screen
- [x] `HST-4` Show the message on the title screen after `server_disconnected`. A client can't tell why the host went away, which is why one message covers every case. `connection_failed` needs its own message, since the client never got in
- [x] `HST-5` Warn when `multiplayer.get_peers()` isn't empty, including players still picking a slot, since they are disconnected too
