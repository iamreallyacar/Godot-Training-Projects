# Game View

Component: Game View in `ARCHITECTURE.md`

M1 presents the title screen and the Floor 1 session, maps mouse clicks to move intents, offers Wait, and draws the last authoritative outcome. Target mode, inspection, reset confirmation, tag cues, per-kind silhouettes, and optional keys arrive with the milestones that use them.

## MODULES

- GameView: owns the title and session screens, maps clicks to tiles, sends intents, applies authoritative outcomes, and draws the session. Public.
- GameRenderState: the Floor 1 layout and latest snapshot that canvas drawing reads. Public.
- Canvas drawing: private drawing helpers on GameView.

GameView is constructed as `GameView.new(catalog, network)` and reads the Floor 1 definition through CON-5 at construction.

## PUBLIC INTERFACE

### GameView._init

Signature: `_init(catalog: DungeonCatalog, network: NetworkSession) -> void`
Serves: SYS-1, SYS-24
Uses: CON-5 (Floor 1 definition)
Does: Stores the catalog and Network Session dependencies and reads the fixed Floor 1 definition.
Edge cases:

- None.

Errors:

- None.

### GameView.host_session

Signature: `host_session() -> void`
Serves: SYS-1
Uses: CON-3 (host session, then read queued outcomes)
Does: Asks Network Session to host, switches to the session screen on success, and applies the queued spawn outcome.
Edge cases:

- None in M1; host start failure arrives with SYS-26 in M2.

Errors:

- None.

### GameView.handle_map_click

Signature: `handle_map_click(screen_position: Vector2) -> void`
Serves: SYS-2, SYS-29
Uses: CON-3 (send move intent, read queued outcome)
Does: Drops clicks outside Floor 1, otherwise sends the clicked tile as a move intent and applies the authoritative outcome.
Edge cases:

- Click outside the map -> ignored with no intent and no turn.
- Click on a wall or blocked tile inside the map -> intent sent and Rules Engine refuses.
- Click before hosting -> ignored.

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
Serves: SYS-4
Uses: CON-3 (send wait intent, read queued outcome)
Does: Sends a wait intent when a session is active and applies the authoritative outcome.
Edge cases:

- Title screen -> ignored.

Errors:

- None.

### GameView.get_screen

Signature: `get_screen() -> Screen`
Serves: SYS-1
Uses: None
Does: Returns TITLE before hosting and SESSION after a successful host.
Edge cases:

- Before hosting -> TITLE.

Errors:

- None.

### GameView.get_latest_snapshot

Signature: `get_latest_snapshot() -> WorldSnapshot`
Serves: SYS-2, SYS-29
Uses: None
Does: Returns the snapshot from the last authoritative outcome, or null before the first outcome.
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

- Before hosting -> null.
- Snapshot without a matching character -> null.

Errors:

- None.

### GameView.get_message

Signature: `get_message() -> String`
Serves: SYS-2, SYS-4
Uses: None
Does: Returns the message from the last outcome, empty when the last outcome was accepted.
Edge cases:

- No outcome yet -> empty string.

Errors:

- None.

### GameView.get_render_state

Signature: `get_render_state() -> GameRenderState`
Serves: SYS-24, SYS-28
Uses: None
Does: Returns the Floor 1 layout and latest snapshot that canvas drawing reads.
Edge cases:

- Before hosting -> the layout with a null snapshot.

Errors:

- None.

### Screen

Values:

- `TITLE`: the title screen with the Host Session control.
- `SESSION`: the Floor 1 map, the Wait control, the status area, and the message line.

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
var _screen: Screen
var _floor: FloorDefinition
var _latest_snapshot: WorldSnapshot
var _message: String
var _health_text: String
```

The map origin and tile size place all 16 by 12 tiles inside the 1280 by 720 viewport. The status area's health text is `health/max_health` for the character returned by `get_local_character`, and it is empty when that function returns null. The Game View reads the local slot through CON-3 and never changes the snapshot or predicts a result.

## UNIT TESTS

- GameView: construction reads the Floor 1 layout and starts on the title screen with no snapshot
- GameView: host_session switches to the session screen and applies the spawn outcome
- GameView: host_session exposes the local character at the entrance with 20/20 health
- GameView: a map click before hosting sends no intent and keeps the title screen
- GameView: Wait before hosting sends no intent and keeps the title screen
- GameView: get_tile_at maps the map origin to the wall tile (0, 0)
- GameView: get_tile_at returns INVALID_TILE for positions outside the map
- GameView: handle_map_click on a reachable tile sends a move, applies the outcome, clears the message, and leaves other entities unchanged
- GameView: handle_map_click outside the map sends no intent and leaves the character in place
- GameView: a blocked click shows "No reachable path." and does not end the turn
- GameView: handle_wait_pressed sends a wait and applies the outcome
- GameView: get_local_character returns the host character after hosting and null before
- GameView: get_render_state exposes the Floor 1 layout and every entity in the latest snapshot
- GameView: get_render_state has no snapshot before hosting
- GameView: the main scene boots on the title screen with the Host Session control available
