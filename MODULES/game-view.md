# Game View

Component: Game View in `ARCHITECTURE.md`

M1 presents the title screen and the Floor 1 session, maps mouse clicks to move intents, offers Wait, and draws the last authoritative outcome. M2 adds the join and leave controls, an address keypad, session notices, the Hold Time control, local turn and hold status, and drawing every joined character. M3 adds the Attack, Pick Up, Drop, Throw, and Cancel controls, target modes, the carried-object bar, the inspector, per-kind silhouettes, and numeric health. Reset confirmation, tag cues, and optional keys arrive with the milestones that use them.

## MODULES

- GameView: owns the title and session screens, maps clicks and controls to move, attack, wait, pick up, drop, throw, cancel, inspect, hold, and leave intents, applies authoritative outcomes and session notices, and draws the session. Public.
- GameRenderState: the Floor 1 layout and latest snapshot that canvas drawing reads. Public.
- EntityVisual: the drawing shape and color for one entity kind. Public.
- TitleControls: the address field, mouse keypad, Host Session, Join Session, and title message. Private.
- SessionStatus: the turn, hold, health, and message labels plus the Wait, Attack, Pick Up, Drop, Throw, Cancel, Hold Time, and Leave Session controls. Private.
- CarriedBar: the carried-object rows and the selected object. Private.
- TargetModeSelection: the open target mode and the selected carried object. Private.
- InspectorPanel: the lines for one inspected tile or carried object. Private.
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
Does: Asks Network Session to leave, then returns to the title screen and clears the snapshot, health, status, message, target mode, selected object, and inspector lines.
Edge cases:

- Title screen with no session -> ignored.
- Host leave -> the host returns to the title screen while every client receives "Session ended by host."

Errors:

- None; a local leave always completes.

### GameView.poll_session

Signature: `poll_session() -> void`
Serves: SYS-1, SYS-13, SYS-29
Uses: CON-3 (drain queued outcomes and notices)
Does: Applies every queued authoritative outcome, then every queued session notice, and refreshes the screen, message, health, status, hold control, carried bar, and inspector.
Edge cases:

- No session -> no change.
- A JOINED notice and the admission outcome in the same poll -> the session screen shows the new snapshot.
- An outcome with an empty message -> the previous refusal message is cleared.
- An outcome that removes the selected carried object -> the selection becomes the first remaining carried object, or empty when nothing remains.
- A SESSION_ENDED notice -> returns to the title screen and clears the snapshot.

Errors:

- None.

### GameView.handle_map_click

Signature: `handle_map_click(screen_position: Vector2) -> void`
Serves: SYS-2, SYS-3, SYS-5, SYS-6, SYS-12, SYS-27, SYS-29
Uses: CON-3 (send the intent selected by the open target mode, then read queued outcomes)
Does: Drops clicks outside the map, then acts on the clicked tile according to the open target mode: a move when no mode is open, an attack in attack mode, a pick up in pick-up mode, and a throw in throw mode; it closes the mode and drains the resulting updates.
Edge cases:

- No target mode and a reachable tile -> move intent.
- Attack mode and any tile inside the map -> attack intent, then the mode closes.
- Pick-up mode and a tile holding a non-Fixed object -> pick-up intent for the first such object in entity order, then the mode closes.
- Pick-up mode and a tile holding only Fixed objects -> pick-up intent for the first object so Rules Engine returns "Object is fixed in place.".
- Pick-up mode and a tile with no objects -> the mode closes with no intent and no turn.
- Throw mode and a selected carried object -> throw intent, then the mode closes.
- Throw mode with no selected carried object -> the mode closes with no intent and no turn.
- Click outside the map -> ignored and an open mode stays open.
- Click on a wall or blocked tile inside the map without a mode -> move intent sent and Rules Engine refuses.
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

### GameView.handle_attack_pressed

Signature: `handle_attack_pressed() -> void`
Serves: SYS-3, SYS-27
Uses: None; the next map click sends the attack through CON-3
Does: Opens attack target mode on the session screen so the next map click chooses an adjacent target tile.
Edge cases:

- Title screen -> ignored.
- Another target mode is open -> attack mode replaces it.
- Pressing it again -> attack mode stays open.

Errors:

- None.

### GameView.handle_pick_up_pressed

Signature: `handle_pick_up_pressed() -> void`
Serves: SYS-5, SYS-27
Uses: None; the next map click sends the pick up through CON-3
Does: Opens pick-up target mode on the session screen so the next map click chooses the tile to pick up from.
Edge cases:

- Title screen -> ignored.
- Another target mode is open -> pick-up mode replaces it.
- The character already carries four objects -> the mode still opens and Rules Engine returns "Carry limit reached (4 objects)." on the click.

Errors:

- None.

### GameView.handle_drop_pressed

Signature: `handle_drop_pressed() -> void`
Serves: SYS-5, SYS-27
Uses: CON-3 (send the drop intent, then read queued outcomes)
Does: Sends a drop intent for the selected carried object and applies the authoritative outcome.
Edge cases:

- Title screen -> ignored.
- No carried object is selected -> no intent and no turn.
- The selected object is not carried in the latest snapshot -> no intent and no turn.

Errors:

- None.

### GameView.handle_throw_pressed

Signature: `handle_throw_pressed() -> void`
Serves: SYS-6, SYS-27
Uses: None; the next map click sends the throw through CON-3
Does: Opens throw target mode for the selected carried object so the next map click chooses the target tile.
Edge cases:

- Title screen -> ignored.
- No carried object is selected -> no mode opens and no intent is sent.
- Another target mode is open -> throw mode replaces it.

Errors:

- None.

### GameView.handle_cancel_pressed

Signature: `handle_cancel_pressed() -> void`
Serves: SYS-6, SYS-27
Uses: None
Does: Closes any open target mode with no intent and no turn.
Edge cases:

- No target mode is open -> no change.
- A throw target has been chosen but not clicked -> the object stays carried and no turn passes.

Errors:

- None.

### GameView.handle_right_click

Signature: `handle_right_click(screen_position: Vector2) -> void`
Serves: SYS-6, SYS-7, SYS-27
Uses: CON-5 (object display names and tag explanation lines), with health and tags from the latest snapshot
Does: Closes an open target mode with no intent and no turn; otherwise maps the position to a tile and builds the inspector lines for every object on that tile from the latest authoritative snapshot.
Edge cases:

- Any open target mode -> the mode closes, a throw object stays carried, and no turn passes.
- Position outside the map with no target mode -> the inspector is empty.
- Tile with no objects -> the inspector is empty.
- Two objects on one tile -> both are listed separately in entity order with an empty line between them.
- An object with health -> its line is the name, then `health/max_health`, then one line per active tag in tag order.
- An object with no health -> its line list has no health entry.
- An object with no tags -> no tag lines appear.
- Inspection sends no intent and passes no turn.

Errors:

- None.

### GameView.select_carried_object

Signature: `select_carried_object(object_id: StringName) -> void`
Serves: SYS-5, SYS-7, SYS-27
Uses: CON-5 (object display name and tag explanation lines), with the object from the latest snapshot
Does: Selects a carried object for Drop and Throw and builds its inspector lines from the latest authoritative snapshot.
Edge cases:

- Before a snapshot or an id the local player does not carry -> no change.
- The object leaves the carry -> the selection becomes the first carried object, or empty when nothing remains.
- The selected object has health and tags -> the inspector lists them the same way as a tile object.

Errors:

- None.

### GameView.get_selected_object_id

Signature: `get_selected_object_id() -> StringName`
Serves: SYS-5
Uses: None
Does: Returns the id of the carried object selected for Drop and Throw, or `&""` when nothing is selected.
Edge cases:

- No carried objects -> `&""`.
- Before the first authoritative outcome -> `&""`.

Errors:

- None.

### GameView.get_carried_objects

Signature: `get_carried_objects() -> Array[EntityState]`
Serves: SYS-5, SYS-7
Uses: CON-3 (local slot)
Does: Returns the snapshot objects whose carrier slot matches the local slot, in entity order.
Edge cases:

- No carried objects -> empty array.
- No snapshot or no local character -> empty array.

Errors:

- None.

### GameView.get_carried_labels

Signature: `get_carried_labels() -> Array[String]`
Serves: SYS-5
Uses: CON-5 (object display names)
Does: Returns one display name for each carried object, in the same order as `get_carried_objects`.
Edge cases:

- No carried objects -> empty array.

Errors:

- None.

### GameView.get_inspector_lines

Signature: `get_inspector_lines() -> Array[String]`
Serves: SYS-7
Uses: None
Does: Returns the current inspector content in display order: each object's name, its health when present, and one line per active tag, with an empty string between two objects on one tile.
Edge cases:

- Nothing inspected -> empty array.
- A new authoritative outcome -> the lines are rebuilt from the new snapshot so new or removed tags appear.
- Inspection of a carried object -> the same line structure as a tile object.

Errors:

- None.

### GameView.get_target_mode

Signature: `get_target_mode() -> TargetMode`
Serves: SYS-6, SYS-27
Uses: None
Does: Returns NONE when no target mode is open, otherwise ATTACK, PICK_UP, or THROW.
Edge cases:

- Title screen -> NONE.
- A map click that completes an intent -> NONE.
- Cancel or right-click -> NONE.

Errors:

- None.

### GameView.get_entity_visual

Signature: `get_entity_visual(kind: StringName) -> EntityVisual`
Serves: SYS-25
Uses: None
Does: Returns the silhouette shape and fill color drawn for an entity kind.
Edge cases:

- Every kind in the visual table, including the armored brute used by attack checks, -> its own shape and color.
- An unknown kind -> the documented neutral shape and color.

Errors:

- None.

### GameView.get_entity_health_text

Signature: `get_entity_health_text(entity: EntityState) -> String`
Serves: SYS-25
Uses: None
Does: Returns `health/max_health` for an entity that has health, empty otherwise, for the number drawn over the entity.
Edge cases:

- A kind with no health -> empty string.
- An entity at 5 of 8 -> "5/8".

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

### TargetMode

Values:

- `NONE`: a map click sends a move intent.
- `ATTACK`: the next map click sends an attack intent for the clicked tile.
- `PICK_UP`: the next map click sends a pick-up intent for the first non-Fixed object on the clicked tile.
- `THROW`: the next map click sends a throw intent for the selected carried object and the clicked tile.

### EntityVisual

Fields:

- `shape`: `EntityVisual.Shape` - ROUNDED_SQUARE, CIRCLE, SQUARE, OVAL, TRIANGLE, DIAMOND, TRAPEZOID, HEXAGON, VERTICAL_BAR, WIDE_RECTANGLE, CLUSTER, or NEUTRAL.
- `color`: `Color` - fill color for the shape.

Values:

- `NEUTRAL`: the documented fallback for a kind without a visual entry.

### Screen

Values:

- `TITLE`: the title, the address field and mouse keypad, the Host Session and Join Session controls, and the title message.
- `SESSION`: the Floor 1 map, every character, object, creature, and health number, the health and status labels, the message line, the Wait, Attack, Pick Up, Drop, Throw, Hold Time or Release Time, Cancel, and Leave Session controls, the carried-object bar, and the inspector.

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
var _target_mode: TargetMode
var _selected_object_id: StringName
var _inspected_tile: Vector2i
var _inspected_object_id: StringName
var _inspector_lines: Array[String]
```

The map origin and tile size place all 16 by 12 tiles inside the 1280 by 720 viewport. The status area's health text is `health/max_health` for the character returned by `get_local_character`, and it is empty when that function returns null. The address field starts empty, shows "Blank for localhost", and accepts only digits and dots from the mouse keypad. The Game View reads the local slot through CON-3 and never changes the snapshot or predicts a result.

The status text is derived from the local character's floor snapshot: `turn_slot` decides "Your turn" or "Waiting for turn", and a nonempty `held_slots` adds " - Time held". The hold control label is "Release Time" when `held_slots` contains the local slot, otherwise "Hold Time".

The Attack, Pick Up, and Throw controls open their matching target mode, Cancel closes it, and a right-click with no target mode inspects the clicked tile. The carried bar lists each carried object by catalog name; clicking a row selects that object for Drop and Throw and inspects it. The selection persists while the object remains carried and moves to the first remaining carried object when it no longer is. Cancel and right-click never send an intent and never pass a turn.

The inspector is rebuilt from the latest snapshot on every outcome. For the inspected tile it lists every object in entity order; for the inspected carried object it lists that object. Each object contributes its name, `health/max_health` when its maximum health is above zero, and one catalog explanation line per tag in tag order, with an empty line between two objects on one tile.

### Entity visuals

Each entity kind maps to one shape and one color. The tile grid draws walls as a filled grey block, floor tiles as a brown square, and stairs as a gold striped bar so floor kinds stay visually distinct without external art.

```text
player: ROUNDED_SQUARE, blue
slime: CIRCLE, green
armored_brute: WIDE_RECTANGLE, dark grey
campfire: TRIANGLE, orange
torch: VERTICAL_BAR, yellow
wooden_crate: SQUARE, brown
water_puddle: OVAL, blue
water_flask: ROUNDED_SQUARE, light blue
edible_ration: DIAMOND, green
clay_pot: TRAPEZOID, terracotta
heavy_stone: HEXAGON, grey
moss_tuft: CLUSTER, moss green
```

Every entity whose maximum health is above zero draws `get_entity_health_text` above its shape, so the current and maximum health are readable without inspection. A kind with no visual entry draws the NEUTRAL square in the neutral grey color; every kind the catalog defines has an entry, so the fallback only covers content that is not yet mapped.

## UNIT TESTS

- GameView: handle_attack_pressed opens attack mode and a map click sends an attack for the clicked tile
- GameView: an attack that removes a slime shows the updated snapshot with the slime gone
- GameView: an attack click returns the target mode to NONE
- GameView: a map click outside the map keeps the open attack mode
- GameView: handle_pick_up_pressed opens pick-up mode and a map click sends the first non-Fixed object on the tile
- GameView: a picked-up object appears in the carried bar under its display name
- GameView: selecting a carried object and pressing Drop sends the drop and clears the bar entry
- GameView: Drop with no selected object sends no intent and no turn
- GameView: pressing Pick Up while attack mode is open switches to pick-up mode and the next click sends a pick-up intent
- GameView: handle_throw_pressed opens throw mode and a map click sends the selected carried object and target tile
- GameView: handle_throw_pressed with no selected object opens no mode and sends no intent
- GameView: handle_cancel_pressed closes pick-up mode with no intent and no turn
- GameView: handle_cancel_pressed closes throw mode and leaves the object carried with no turn
- GameView: a throw lands and moves the object from the carried bar to the landing tile
- GameView: after a carried object leaves the carry, the selection moves to the first remaining carried object
- GameView: a right-click closes throw mode and leaves the object carried with no turn
- GameView: a throw beyond range shows "Target out of range." and keeps the object carried
- GameView: handle_right_click lists a wooden crate name, 3/3 health, and the exact Solid and Flammable lines
- GameView: handle_right_click lists a moss tuft with its name and no tag lines
- GameView: handle_right_click lists two objects on one tile separately
- GameView: handle_right_click sends no intent and passes no turn
- GameView: handle_right_click on a tile with no objects leaves the inspector empty
- GameView: selecting a carried object lists its name, health, and tag lines in the inspector
- GameView: after a throw adds a tag to the inspected object, the inspector lists the new tag line
- GameView: get_entity_visual gives a slime and a wooden crate different shapes and colors
- GameView: get_entity_visual covers every Floor 1 object and creature kind plus the armored brute
- GameView: get_entity_visual gives the documented neutral visual to an unknown kind
- GameView: get_entity_health_text returns "5/8" for a damaged brute and an empty string for a torch

Existing M1 and M2 tests for unchanged Game View behavior remain in TASKS.md under T-11 to T-13 and T-28 to T-33 and still run.
