# Game View

Component: Game View in `ARCHITECTURE.md`

M1 presents the title screen and the Floor 1 session, maps mouse clicks to move intents, offers Wait, and draws the last authoritative outcome. M2 adds the join and leave controls, an address keypad, session notices, the Hold Time control, local turn and hold status, and drawing every joined character. Target mode, inspection, reset confirmation, tag cues, per-kind silhouettes, and optional keys arrive with the milestones that use them.

## MODULES

- GameView: owns the title and session screens, maps clicks and controls to intents, applies authoritative outcomes and session notices, and draws the session. Public.
- GameRenderState: the Floor 1 layout and latest snapshot that canvas drawing reads. Public.
- TitleControls: the address field, mouse keypad, Host Session, Join Session, and title message. Private.
- SessionStatus: the turn, hold, health, and message labels plus the Wait, Hold Time, and Leave Session controls. Private.
- CanvasDrawing: private drawing helpers on GameView.

GameView is constructed as `GameView.new(catalog, network)` and reads the Floor 1 definition through CON-5 at construction.

## PUBLIC INTERFACE

### GameView._init

Signature: `_init(catalog: DungeonCatalog, network: NetworkSession) -> void`
Serves: SYS-1, SYS-24
Uses: CON-5 (Floor 1 definition)
Does: Stores the catalog and Network Session dependencies, reads the fixed Floor 1 definition, and builds the title and session controls.
Edge cases:

- None.

Errors:

- None.

### GameView.host_session

Signature: `host_session() -> void`
Serves: SYS-1, SYS-26
Uses: CON-3 (host session, then read queued updates and notices)
Does: Asks Network Session to host, shows the returned message and stays on the title screen when hosting fails, and switches to the session screen and applies the queued admission outcome when hosting succeeds.
Edge cases:

- Already in a session or connecting -> ignored.
- Hosting while the title screen is showing -> the only valid starting state.

Errors:

- None; start failure arrives as a session result message.

### GameView.join_session

Signature: `join_session(address: String) -> void`
Serves: SYS-1, SYS-26
Uses: CON-3 (join with an address, then read queued updates and notices)
Does: Sends the address to Network Session and shows an immediate validation or start failure; on a started connection it stays on the title screen until the JOINED notice arrives.
Edge cases:

- Blank address -> Network Session treats it as localhost.
- Already in a session or connecting -> ignored.
- A refused or unreachable join -> the title screen stays visible with the notice message.

Errors:

- None; validation and connection failures arrive as a result message or a notice.

### GameView.leave_session

Signature: `leave_session() -> void`
Serves: SYS-13, SYS-27
Uses: CON-3 (leave the session)
Does: Asks Network Session to leave, then returns to the title screen and clears the snapshot, health, status, and message.
Edge cases:

- Title screen with no session -> ignored.
- Host leave -> the host returns to the title screen while every client receives "Session ended by host."

Errors:

- None; a local leave always completes.

### GameView.poll_session

Signature: `poll_session() -> void`
Serves: SYS-1, SYS-13, SYS-29
Uses: CON-3 (drain queued outcomes and notices)
Does: Applies every queued authoritative outcome, then every queued session notice, and refreshes the screen, message, health, status, and hold control.
Edge cases:

- No session -> no change.
- A JOINED notice and the admission outcome in the same poll -> the session screen shows the new snapshot.
- An outcome with an empty message -> the previous refusal message is cleared.
- A SESSION_ENDED notice -> returns to the title screen and clears the snapshot.

Errors:

- None.

### GameView.handle_map_click

Signature: `handle_map_click(screen_position: Vector2) -> void`
Serves: SYS-2, SYS-12, SYS-27, SYS-29
Uses: CON-3 (send move intent, then read queued outcomes)
Does: Drops clicks outside the map, otherwise sends the clicked tile as a move intent, drains the result, and draws the authoritative snapshot.
Edge cases:

- Click outside the map -> ignored with no intent and no turn.
- Click on a wall or blocked tile inside the map -> intent sent and Rules Engine refuses.
- Click before joining -> ignored.
- Click while another player holds time -> intent sent and Rules Engine refuses with "Time is held."
- Click while it is not the local player's turn -> intent sent and Rules Engine refuses with "Not your turn."

Errors:

- None.

### GameView.get_tile_at

Signature: `get_tile_at(screen_position: Vector2) -> Vector2i`
Serves: SYS-2
Uses: CON-5 (the Floor 1 definition read at construction)
Does: Converts a screen position to a Floor 1 tile, or returns `INVALID_TILE` when the position is outside the map.
Edge cases:

- Position left of or above the map origin -> `INVALID_TILE`.
- Position past the map's right or bottom edge -> `INVALID_TILE`.
- Position on a wall inside the map -> that tile.

Errors:

- None.

### GameView.handle_wait_pressed

Signature: `handle_wait_pressed() -> void`
Serves: SYS-4, SYS-12, SYS-27
Uses: CON-3 (send wait intent, then read queued outcomes)
Does: Sends a wait intent when a session is active and applies the authoritative outcome.
Edge cases:

- Title screen -> ignored.
- Wait while another player holds time -> Rules Engine refuses with "Time is held."
- Wait out of turn -> Rules Engine refuses with "Not your turn."

Errors:

- None.

### GameView.handle_hold_pressed

Signature: `handle_hold_pressed() -> void`
Serves: SYS-12, SYS-27
Uses: CON-3 (send hold toggle intent, then read queued outcomes)
Does: Sends a hold toggle for the local player and applies the authoritative outcome, which flips the local hold flag without ending a turn.
Edge cases:

- Title screen -> ignored.
- The local player already holds -> the next press releases the hold.
- Another player holds the floor -> the local player's own flag still toggles.

Errors:

- None.

### GameView.get_screen

Signature: `get_screen() -> Screen`
Serves: SYS-1
Uses: None
Does: Returns TITLE before a successful host or join and SESSION after one.
Edge cases:

- While a client is connecting -> TITLE.
- After a refusal or a host end -> TITLE.

Errors:

- None.

### GameView.get_latest_snapshot

Signature: `get_latest_snapshot() -> WorldSnapshot`
Serves: SYS-2, SYS-12, SYS-29
Uses: None
Does: Returns the snapshot from the last authoritative outcome, or null before the first outcome or after leaving.
Edge cases:

- No outcome yet -> null.
- Refused action -> the unchanged authoritative snapshot.

Errors:

- None.

### GameView.get_local_character

Signature: `get_local_character() -> EntityState`
Serves: SYS-1
Uses: CON-3 (local slot)
Does: Returns the snapshot character whose owner slot matches Network Session's local slot.
Edge cases:

- Before joining -> null.
- Snapshot without a matching character -> null.

Errors:

- None.

### GameView.get_message

Signature: `get_message() -> String`
Serves: SYS-1, SYS-2, SYS-4, SYS-12, SYS-13, SYS-26
Uses: None
Does: Returns the message from the last outcome, notice, or failed control, empty when there is none.
Edge cases:

- No message yet -> empty string.
- A notice replaces a previous outcome message.

Errors:

- None.

### GameView.get_status_text

Signature: `get_status_text() -> String`
Serves: SYS-12
Uses: None
Does: Returns the local turn and hold status: "Your turn" or "Waiting for turn", followed by " - Time held" when the local floor has at least one hold.
Edge cases:

- No snapshot or no local character -> empty string.
- The local floor has no holds -> no hold suffix.

Errors:

- None.

### GameView.get_hold_button_text

Signature: `get_hold_button_text() -> String`
Serves: SYS-12, SYS-27
Uses: None
Does: Returns "Release Time" when the local player holds time on its floor, otherwise "Hold Time".
Edge cases:

- Before joining -> "Hold Time".

Errors:

- None.

### GameView.get_address_text

Signature: `get_address_text() -> String`
Serves: SYS-27
Uses: None
Does: Returns the current join address text, empty when the field is blank.
Edge cases:

- Blank field -> empty string, which means localhost.

Errors:

- None.

### GameView.append_address_text

Signature: `append_address_text(text: String) -> void`
Serves: SYS-27
Uses: None
Does: Appends the digits and dots in `text` to the join address, one character at a time, up to 15 characters.
Edge cases:

- A character that is not a digit or a dot -> ignored.
- A full field -> extra characters are ignored.

Errors:

- None.

### GameView.backspace_address

Signature: `backspace_address() -> void`
Serves: SYS-27
Uses: None
Does: Removes the last character of the join address.
Edge cases:

- Empty field -> no change.

Errors:

- None.

### GameView.clear_address

Signature: `clear_address() -> void`
Serves: SYS-27
Uses: None
Does: Empties the join address field.
Edge cases:

- Already empty -> no change.

Errors:

- None.

### GameView.get_render_state

Signature: `get_render_state() -> GameRenderState`
Serves: SYS-24, SYS-28
Uses: None
Does: Returns the Floor 1 layout and latest snapshot that canvas drawing reads.
Edge cases:

- Before joining -> the layout with a null snapshot.
- After leaving -> the layout with a null snapshot.

Errors:

- None.

### Screen

Values:

- `TITLE`: the title, the address field and mouse keypad, the Host Session and Join Session controls, and the title message.
- `SESSION`: the Floor 1 map, every character, the health and status labels, the message line, the Wait, Hold Time or Release Time, and Leave Session controls.

### GameRenderState

Fields:

- `floor`: `FloorDefinition` - the fixed Floor 1 layout.
- `snapshot`: `WorldSnapshot` - the latest authoritative state, or null before the first outcome.

## OWNED DATA

### Local display state

```gdscript
const TILE_SIZE := 48
const MAP_ORIGIN := Vector2(256, 72)
const INVALID_TILE := Vector2i(-1, -1)
const MAX_ADDRESS_LENGTH := 15
var _screen: Screen
var _floor: FloorDefinition
var _latest_snapshot: WorldSnapshot
var _message: String
var _health_text: String
var _address: String
var _status_text: String
```

The map origin and tile size place all 16 by 12 tiles inside the 1280 by 720 viewport. The status area's health text is `health/max_health` for the character returned by `get_local_character`, and it is empty when that function returns null. The address field starts empty, shows "Blank for localhost", and accepts only digits and dots from the mouse keypad. The Game View reads the local slot through CON-3 and never changes the snapshot or predicts a result.

The status text is derived from the local character's floor snapshot: `turn_slot` decides "Your turn" or "Waiting for turn", and a nonempty `held_slots` adds " - Time held". The hold control label is "Release Time" when `held_slots` contains the local slot, otherwise "Hold Time".

## UNIT TESTS

- GameView: construction reads the Floor 1 layout and starts on the title screen with no snapshot
- GameView: the title screen offers Host Session, Join Session, and the address keypad
- GameView: host_session switches to the session screen and applies the spawn outcome
- GameView: host_session failure shows "Could not start session." and stays on the title screen
- GameView: join_session with a blank address starts a localhost join and stays on the title screen
- GameView: join_session with a malformed address shows "Enter a valid address."
- GameView: a JOINED notice switches to the session screen and applies the queued snapshot
- GameView: a JOIN_REFUSED notice keeps the title screen and shows "Session is full (4/4 players)."
- GameView: a SESSION_ENDED notice returns to the title screen with "Session ended by host." and clears the snapshot
- GameView: leave_session returns to the title screen and clears the snapshot and health text
- GameView: handle_hold_pressed sends a hold toggle and applies the outcome
- GameView: get_hold_button_text changes from "Hold Time" to "Release Time" while the local player holds
- GameView: get_status_text reports "Your turn" for the current actor
- GameView: get_status_text reports "Waiting for turn" for a player outside the turn
- GameView: get_status_text appends " - Time held" while any player on the floor holds
- GameView: a move out of turn shows "Not your turn." and leaves the character in place
- GameView: a move on a held floor shows "Time is held." and leaves the character in place
- GameView: get_address_text returns the current join address text
- GameView: append_address_text accepts digits and dots and ignores other characters
- GameView: append_address_text stops at 15 characters
- GameView: backspace_address and clear_address edit the address field
- GameView: get_render_state exposes every joined character in the latest snapshot
- GameView: poll_session applies queued outcomes and notices in one call
- GameView: map clicks and Wait before joining send no intent and keep the title screen
- GameView: the main scene boots on the title screen with Host Session and Join Session available

Existing M1 tests for unchanged Game View behavior remain in TASKS.md under T-11 to T-13 and still run.
