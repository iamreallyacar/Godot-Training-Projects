# Network Session

Component: Network Session in `ARCHITECTURE.md`

M1 carries the zero-remote-client host path in process: the local player hosts in slot 1, sends intents to Rules Engine, and drains queued outcomes. M2 adds the ENet session, joining players in slots 2 to 4, join validation and timeouts, authoritative outcome broadcast, leave and drop removal, and host session termination. M3 adds the attack, pick up, drop, and throw intents and carries each object's carrier slot in the snapshot wire format.

## MODULES

- NetworkSession: owns the local role, transport lifecycle, slot membership, intent forwarding, and update queues. Public.
- SessionTransport: a byte-oriented peer transport interface with one host endpoint and one client endpoint. Public.
- TransportEvent: one connection, disconnection, packet, or transport-error event. Public.
- SessionClock: a millisecond clock used for connect and drop deadlines. Public.
- SessionNotice: one membership or connection result for Game View. Public.
- SessionActionResult: reports the result of a session control. Public.
- EnetTransport: the production ENet implementation of SessionTransport on UDP 7777. Private.
- SessionCodec: encodes and decodes session messages, outcomes, and snapshots. Private.

NetworkSession is constructed as `NetworkSession.new(rules_engine, transport = null, clock = null)`. A null transport creates an EnetTransport, and a null clock creates the real-time SessionClock. Host paths call Rules Engine through CON-4; client paths never call Rules Engine.

## PUBLIC INTERFACE

### NetworkSession.host_session

Signature: `host_session() -> SessionActionResult`
Serves: SYS-1, SYS-26
Uses: CON-4 (admit the host player as slot 1)
Does: Opens UDP port 7777 for one host and up to four remote connections, sets the local role to HOST with slot 1, admits the host through Rules Engine, and queues and broadcasts the admission outcome.
Edge cases:

- Already in a session or connecting -> returns an ok result without opening a second session or admitting another character.
- A host start after a client connection attempt -> ignored by the same already-in-a-session rule.

Errors:

- The operating system cannot open UDP 7777 -> `ok` is false, `message` is "Could not start session.", and the role stays NONE.

### NetworkSession.join_session

Signature: `join_session(address: String) -> SessionActionResult`
Serves: SYS-1, SYS-26
Uses: CON-4 (the host Network Session admits the joiner when the join request arrives)
Does: Validates the address, opens a client connection to UDP 7777, sets the connection status to CONNECTING, and sends a join request when the transport connects; a blank address means localhost.
Edge cases:

- Blank address -> connects to `127.0.0.1`.
- A non-blank address must be four dot-separated decimal octets from 0 to 255.
- Already in a session or connecting -> returns an ok result without opening a second connection.
- The welcome assigns the slot and changes the role to CLIENT asynchronously; the join call itself does not assign a slot.

Errors:

- Malformed address -> `ok` is false, `message` is "Enter a valid address.", and no connection is attempted.
- The local transport cannot open -> `ok` is false, `message` is "Could not start session.", and the status stays IDLE.

### NetworkSession.leave_session

Signature: `leave_session() -> SessionActionResult`
Serves: SYS-13
Uses: CON-4 (the host removes a leaving client's character)
Does: As a client, sends a leave request, closes the transport, and resets the local role, slot, status, and queues. As the host, sends the host-ended notice to every client, closes the transport, and resets the local session without involving Rules Engine.
Edge cases:

- No session or connection attempt -> returns an ok result without changing anything.
- A client that is still connecting -> closes the connection attempt and returns to NONE.

Errors:

- None; closing the local session always succeeds.

### NetworkSession.send_move

Signature: `send_move(target: Vector2i) -> bool`
Serves: SYS-2, SYS-12, SYS-29
Uses: CON-4 (host path: resolve the move for the local slot)
Does: As the host, resolves the move through Rules Engine, queues the outcome locally, and broadcasts it to every client. As a connected client, sends a move intent with the target to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.
- A client with no assigned slot -> returns false and sends nothing.

Errors:

- None; gameplay refusals return as authoritative outcomes.

### NetworkSession.send_wait

Signature: `send_wait() -> bool`
Serves: SYS-4, SYS-12, SYS-29
Uses: CON-4 (host path: resolve the wait for the local slot)
Does: As the host, resolves the wait, queues the outcome locally, and broadcasts it. As a connected client, sends a wait intent to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.

Errors:

- None; refusals return as authoritative outcomes.

### NetworkSession.send_toggle_hold

Signature: `send_toggle_hold() -> bool`
Serves: SYS-12, SYS-29
Uses: CON-4 (host path: toggle the local slot's hold flag)
Does: As the host, toggles the local slot's hold flag through Rules Engine, queues the outcome locally, and broadcasts it. As a connected client, sends a hold intent to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.

Errors:

- None; refusals return as authoritative outcomes.

### NetworkSession.send_attack

Signature: `send_attack(target: Vector2i) -> bool`
Serves: SYS-3, SYS-27, SYS-29
Uses: CON-4 (host path: resolve the attack for the local slot)
Does: As the host, resolves the attack, queues the outcome locally, and broadcasts it. As a connected client, sends an attack intent with the target to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.
- A client with no assigned slot -> returns false and sends nothing.

Errors:

- None; gameplay refusals return as authoritative outcomes.

### NetworkSession.send_pick_up

Signature: `send_pick_up(object_id: StringName) -> bool`
Serves: SYS-5, SYS-27, SYS-29
Uses: CON-4 (host path: resolve the pick up for the local slot)
Does: As the host, resolves the pick up for the selected object, queues the outcome locally, and broadcasts it. As a connected client, sends a pick-up intent with the object id to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.
- An empty object id -> the host refuses the request with no message and no turn.
- A client with no assigned slot -> returns false and sends nothing.

Errors:

- None; gameplay refusals return as authoritative outcomes.

### NetworkSession.send_drop

Signature: `send_drop(object_id: StringName) -> bool`
Serves: SYS-5, SYS-27, SYS-29
Uses: CON-4 (host path: resolve the drop for the local slot)
Does: As the host, resolves the drop for the selected object, queues the outcome locally, and broadcasts it. As a connected client, sends a drop intent with the object id to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.
- An empty object id -> the host refuses the request with no message and no turn.
- A client with no assigned slot -> returns false and sends nothing.

Errors:

- None; gameplay refusals return as authoritative outcomes.

### NetworkSession.send_throw

Signature: `send_throw(object_id: StringName, target: Vector2i) -> bool`
Serves: SYS-6, SYS-27, SYS-29
Uses: CON-4 (host path: resolve the throw for the local slot)
Does: As the host, resolves the throw for the selected object and target, queues the outcome locally, and broadcasts it. As a connected client, sends a throw intent with the object id and target to the host.
Edge cases:

- No session or a client still connecting -> returns false and sends nothing.
- An empty object id -> the host refuses the request with no message and no turn.
- A client with no assigned slot -> returns false and sends nothing.

Errors:

- None; gameplay refusals return as authoritative outcomes.

### NetworkSession.poll_updates

Signature: `poll_updates() -> Array[ActionOutcome]`
Serves: SYS-1, SYS-13, SYS-29
Uses: CON-4 (host path: resolve queued client intents and membership removals)
Does: Services the transport and deadlines, handles join, leave, drop, and session-end events, and returns every authoritative outcome queued for the local peer since the previous call, with messages addressed to other slots blanked.
Edge cases:

- No session -> empty array.
- A client still connecting -> services the connection and returns no outcomes while notices are pending.
- An outcome whose `message_slot` is another slot -> the local copy has an empty message; the snapshot is unchanged.
- Nothing queued -> empty array.

Errors:

- Malformed packet -> logged and dropped without changing state or producing an outcome.
- A client silent for 2000 milliseconds -> removed once; no further requests from it are delivered.

### NetworkSession.poll_notices

Signature: `poll_notices() -> Array[SessionNotice]`
Serves: SYS-1, SYS-13, SYS-26
Uses: None
Does: Services the transport and deadlines and returns every session notice queued since the previous call.
Edge cases:

- Nothing queued -> empty array.
- A client judged unreachable after 5000 milliseconds -> one JOIN_REFUSED notice with "Could not reach host."
- A fifth player rejected by the host -> one JOIN_REFUSED notice with "Session is full (4/4 players)."
- The host ends the session -> one SESSION_ENDED notice with "Session ended by host."

Errors:

- None; a failed join is an ordinary notice.

### NetworkSession.get_role

Signature: `get_role() -> SessionRole`
Serves: SYS-1
Uses: None
Does: Returns the local role, NONE before a session or while connecting, HOST after hosting, and CLIENT after a welcome.
Edge cases:

- Before hosting or joining -> NONE.

Errors:

- None.

### NetworkSession.get_local_slot

Signature: `get_local_slot() -> int`
Serves: SYS-1
Uses: None
Does: Returns the local player slot: 0 before a session or while connecting, 1 for the host, and the assigned slot 2 to 4 for a joiner.
Edge cases:

- Before a session or while connecting -> 0.

Errors:

- None.

### NetworkSession.get_connection_status

Signature: `get_connection_status() -> ConnectionStatus`
Serves: SYS-1, SYS-26
Uses: None
Does: Returns IDLE with no session, CONNECTING during a client connection attempt, and CONNECTED after a host start or a welcome.
Edge cases:

- After a failed join, a host end, or leaving -> IDLE.

Errors:

- None.

### SessionRole

Values:

- `NONE`: no local session is running.
- `HOST`: the local player hosts slot 1.
- `CLIENT`: the local player joined through the host and holds slot 2, 3, or 4.

### ConnectionStatus

Values:

- `IDLE`: no session and no connection attempt.
- `CONNECTING`: a client connection attempt is in progress.
- `CONNECTED`: the host transport is open or the client has received its welcome.

### SessionNotice

Fields:

- `kind`: `SessionNotice.Kind` - JOINED, JOIN_REFUSED, or SESSION_ENDED.
- `message`: `String` - exact text for a refusal or a session end, empty for JOINED.
- `slot`: `int` - the assigned slot for JOINED, otherwise 0.

### SessionActionResult

Fields:

- `ok`: `bool` - true when the control succeeded.
- `message`: `String` - result text, empty on success.

### SessionTransport

Serves: SYS-1, SYS-13, SYS-26, SYS-29
Uses: None
Does: Carries reliable byte messages between one host endpoint and its client endpoints, and reports connection, disconnection, packet, and transport-error events.

Methods:

- `open_host(port: int, max_remote_connections: int) -> Error` - opens the host endpoint on the port; serves SYS-1 and SYS-26.
- `open_client(address: String, port: int) -> Error` - opens a client endpoint and starts a connection; serves SYS-1 and SYS-26.
- `close() -> void` - flushes pending messages and releases the endpoint; serves SYS-13.
- `poll() -> void` - drains the underlying transport into the event queue; serves SYS-1, SYS-13, SYS-26, and SYS-29.
- `take_events() -> Array[TransportEvent]` - returns and clears the queued events; serves SYS-1, SYS-13, SYS-26, and SYS-29.
- `send(peer_id: int, payload: PackedByteArray) -> void` - sends one reliable message to a peer; serves SYS-29.
- `broadcast(payload: PackedByteArray) -> void` - sends one reliable message to every connected peer; serves SYS-29.

Edge cases:

- A send to an unknown or disconnected peer -> dropped.
- A client not yet connected -> events appear only after `poll`.
- More than one transport event in one poll -> `poll` drains them all and `take_events` returns them in arrival order.

Errors:

- `open_host` and `open_client` return the transport error; the caller reports it as a failed control.
- A transport error during a session -> one TRANSPORT_ERROR event; Network Session closes the session and resets the local role.

### TransportEvent

Fields:

- `kind`: `TransportEvent.Kind` - PEER_CONNECTED, PEER_DISCONNECTED, PACKET_RECEIVED, or TRANSPORT_ERROR.
- `peer_id`: `int` - stable transport peer identifier, or 0 for TRANSPORT_ERROR.
- `payload`: `PackedByteArray` - received bytes for PACKET_RECEIVED, empty otherwise.

### SessionClock

Signature: `now_msec() -> int`
Serves: SYS-1, SYS-13, SYS-26
Uses: None
Does: Returns a nondecreasing millisecond value. The default implementation reads `Time.get_ticks_msec`; a test clock can advance it directly.
Edge cases:

- None.

Errors:

- None.

## OWNED DATA

### Local session state

```gdscript
enum SessionRole { NONE, HOST, CLIENT }
enum ConnectionStatus { IDLE, CONNECTING, CONNECTED }

const PORT := 7777
const MAX_PLAYERS := 4
const MAX_REMOTE_CONNECTIONS := 4
const CONNECT_TIMEOUT_MSEC := 5000
const DROP_TIMEOUT_MSEC := 2000
const HEARTBEAT_INTERVAL_MSEC := 500

var _role: SessionRole = SessionRole.NONE
var _local_slot: int = 0
var _connection_status: ConnectionStatus = ConnectionStatus.IDLE
var _pending_outcomes: Array[ActionOutcome] = []
var _pending_notices: Array[SessionNotice] = []
var _peer_slots: Dictionary[int, int] = {}
var _slot_peers: Dictionary[int, int] = {}
var _peer_last_seen_msec: Dictionary[int, int] = {}
var _host_peer_id: int = 0
var _connect_started_msec: int = 0
var _last_heartbeat_msec: int = 0
```

The host maps each transport peer to one admitted slot and back. Slots 2, 3, and 4 are assigned lowest free first. A fourth remote connection is accepted at the transport level only so the host can answer the fifth player with "Session is full (4/4 players)." before closing it.

The host judges an admitted client dropped when no packet or heartbeat arrives for 2000 milliseconds or a disconnect event arrives. A client sends a heartbeat every 500 milliseconds while connected. A client judges the host gone when the host ends the session or the connection drops.

### Wire messages

```gdscript
{"type": "join"}
{"type": "welcome", "slot": int}
{"type": "reject", "message": String}
{"type": "intent", "action": String, "target": [int, int]}
{"type": "intent", "action": String, "object": String}
{"type": "intent", "action": String, "object": String, "target": [int, int]}
{"type": "outcome", "outcome": Dictionary}
{"type": "leave"}
{"type": "heartbeat"}
{"type": "host_ended"}
```

Intent actions are `move`, `wait`, `hold`, `attack`, `pick_up`, `drop`, and `throw`. `move` and `attack` carry a target, `pick_up` and `drop` carry an object id, and `throw` carries both. The host validates the sender's slot from its peer map and ignores any slot in the payload. The host sends `welcome` to the joiner before broadcasting that joiner's admission outcome.

### Wire outcome and snapshot

```gdscript
{
    "accepted": bool,
    "message": String,
    "message_slot": int,
    "turn_ended": bool,
    "snapshot": {
        "floors": [
            {
                "number": int,
                "turn_count": int,
                "turn_slot": int,
                "held_slots": [int],
                "entities": [
                    {
                        "id": String,
                        "kind": String,
                        "category": int,
                        "floor_number": int,
                        "position": [int, int],
                        "health": int,
                        "max_health": int,
                        "tags": [String],
                        "owner_slot": int,
                        "carrier_slot": int,
                    },
                ],
            },
        ],
    },
}
```

Ids, kinds, and object ids travel as strings and are rebuilt as StringName values. Positions travel as two-integer arrays. `carrier_slot` tells every peer which objects a character carries so the carried-object bar matches the host. The snapshot is encoded once per outcome and broadcast unchanged so every peer decodes the same authoritative state.

## UNIT TESTS

- NetworkSession: a client attack intent reaches the host and resolves for the sender's slot
- NetworkSession: a client pick up intent reaches the host and resolves for the sender's slot
- NetworkSession: a client drop intent reaches the host and resolves for the sender's slot
- NetworkSession: a client throw intent reaches the host and resolves for the sender's slot
- NetworkSession: send_attack, send_pick_up, send_drop, and send_throw return false without a session
- SessionCodec: an outcome round trip preserves carrier_slot and a carried object

Existing M1 and M2 tests for unchanged host, join, intent, queue, and codec behavior remain in TASKS.md under T-9, T-10, and T-23 to T-27 and still run.
