# Network Session

Component: Network Session in `ARCHITECTURE.md`

M1 covers the zero-remote-client host path: the local player hosts in slot 1, the local Game View sends intents, and authoritative outcomes are queued for it. Join, ENet transport, connection status, and remote slots arrive with SYS-26 in M2.

## MODULES

- NetworkSession: owns the local host role, delivers local intents to Rules Engine, and queues authoritative outcomes. Public.
- SessionActionResult: reports the result of a session control. Public.

NetworkSession is constructed as `NetworkSession.new(rules_engine)`.

## PUBLIC INTERFACE

### NetworkSession.host_session

Signature: `host_session() -> SessionActionResult`
Serves: SYS-1
Uses: CON-4 (admit the host player as slot 1)
Does: Starts the local host session with the local player in slot 1, queues the admission outcome, and returns an ok result.
Edge cases:

- Already hosting -> returns ok without admitting a second character.

Errors:

- None; M1 has zero remote clients and no transport failures.

### NetworkSession.send_move

Signature: `send_move(target: Vector2i) -> bool`
Serves: SYS-2, SYS-29
Uses: CON-4 (deliver a move request for the local slot)
Does: Delivers a move request to the host Rules Engine, queues its outcome, and returns true.
Edge cases:

- No host session -> returns false and delivers nothing.

Errors:

- None.

### NetworkSession.send_wait

Signature: `send_wait() -> bool`
Serves: SYS-4, SYS-29
Uses: CON-4 (deliver a wait request for the local slot)
Does: Delivers a wait request to the host Rules Engine, queues its outcome, and returns true.
Edge cases:

- No host session -> returns false and delivers nothing.

Errors:

- None.

### NetworkSession.poll_updates

Signature: `poll_updates() -> Array[ActionOutcome]`
Serves: SYS-29
Uses: None
Does: Returns every queued authoritative outcome in delivery order and clears the queue.
Edge cases:

- Empty queue -> empty array.
- A second call -> returns only outcomes queued after the previous call.

Errors:

- None.

### NetworkSession.get_role

Signature: `get_role() -> SessionRole`
Serves: SYS-1
Uses: None
Does: Returns the local role, NONE before hosting and HOST after hosting.
Edge cases:

- Before hosting -> NONE.

Errors:

- None.

### NetworkSession.get_local_slot

Signature: `get_local_slot() -> int`
Serves: SYS-1, SYS-29
Uses: None
Does: Returns the local player slot, 0 before hosting and 1 after hosting.
Edge cases:

- Before hosting -> 0.

Errors:

- None.

### SessionRole

Values:

- `NONE`: no local session is running.
- `HOST`: the local player hosts slot 1.

### SessionActionResult

Fields:

- `ok`: `bool` - true when the control succeeded.
- `message`: `String` - result text, empty on success.

## OWNED DATA

### Local session state

```gdscript
var _role: SessionRole
var _local_slot: int
var _pending_outcomes: Array[ActionOutcome]
```

The local slot is 0 before hosting and 1 after hosting. Outcomes are appended by the local host path and drained by `poll_updates`.

M1 owns no join address, port, peer status, or remote slot assignment.

## UNIT TESTS

- NetworkSession: host_session starts a host session in slot 1
- NetworkSession: host_session queues the host spawn outcome
- NetworkSession: host_session returns an ok result
- NetworkSession: hosting twice does not spawn a second character
- NetworkSession: get_role is NONE before hosting and HOST after hosting
- NetworkSession: send_move delivers the move to Rules Engine and queues its outcome
- NetworkSession: send_move returns false and delivers nothing without a host session
- NetworkSession: send_wait delivers the wait and queues its outcome
- NetworkSession: poll_updates returns queued outcomes in order and clears the queue
- NetworkSession: poll_updates returns an empty array when nothing is queued
- NetworkSession: get_local_slot is 0 before hosting and 1 after hosting
