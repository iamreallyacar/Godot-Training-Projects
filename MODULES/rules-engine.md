# Rules Engine

Component: Rules Engine in `ARCHITECTURE.md`

M1 decides session admission for one host player, one-tile movement with blocking, and wait. Per-floor turn order, holding time, attacks, creature turns, reactions, and environmental ticks arrive with the milestones that use them.

## MODULES

- RulesEngine: decides admission, movement, and wait outcomes for the host. Public.
- ActionOutcome: carries the authoritative result through CON-4. Public.
- MovementPathfinder: computes the first step of a shortest clear route with a fixed neighbor order. Private.
- TurnCompletion: records a completed turn in World State. Private.

RulesEngine is constructed as `RulesEngine.new(catalog, world)` and runs only on the host.

## PUBLIC INTERFACE

### RulesEngine.admit_player

Signature: `admit_player(slot: int) -> ActionOutcome`
Serves: SYS-1, SYS-24
Uses: CON-1 (Floor 1 definition), CON-2 (seed floor, add character, read snapshot)
Does: Seeds Floor 1 on the first admission, creates the slot's character at the entrance with 20 health, and returns the resulting outcome without ending a turn.
Edge cases:

- First admission -> seeds Floor 1 from the catalog before spawning.

Errors:

- None.

### RulesEngine.request_move

Signature: `request_move(slot: int, target: Vector2i) -> ActionOutcome`
Serves: SYS-2, SYS-29
Uses: CON-1 (stored Floor 1 layout), CON-2 (read character, read tile entities, move character, complete turn, read snapshot)
Does: Finds a shortest clear orthogonal route to the target, moves the character exactly one tile along it, and ends the turn; otherwise returns a refusal with no state change and no turn.
Edge cases:

- Target outside the floor, on a wall, or equal to the character's tile -> "No reachable path." and no turn.
- Target holds a Solid object or a creature -> "No reachable path." and no turn.
- Target is unreachable around blocking tiles -> "No reachable path." and no turn.
- Target holds only non-Solid objects -> the move is allowed and the objects stay in place.
- Equal-length routes -> the first step follows north, east, south, west order.
- Slot with no character -> refused outcome with an empty message and no turn; Network Session forwards only admitted slots.

Errors:

- None; a refusal is an ordinary outcome.

### RulesEngine.request_wait

Signature: `request_wait(slot: int) -> ActionOutcome`
Serves: SYS-4
Uses: CON-2 (read character, complete turn, read snapshot)
Does: Completes the character's turn without moving it and returns the outcome.
Edge cases:

- Slot with no character -> refused outcome with an empty message and no turn.

Errors:

- None; waiting is always valid on the character's turn.

### ActionOutcome

Fields:

- `accepted`: `bool` - true when the action completed.
- `message`: `String` - exact refusal text, empty when accepted.
- `turn_ended`: `bool` - true only when the action completed a turn.
- `snapshot`: `WorldSnapshot` - authoritative state after the decision.

## OWNED DATA

### Movement order

```gdscript
const NEIGHBOR_OFFSETS: Array[Vector2i] = [
    Vector2i(0, -1),
    Vector2i(1, 0),
    Vector2i(0, 1),
    Vector2i(-1, 0),
]
```

The order is north, east, south, west, and it breaks ties between equal-length routes so the same intent always produces the same first step.

M1 owns no reaction rule set, effect order, per-action guard, turn order, hold flags, or environmental ticks. It holds no random choice.

## UNIT TESTS

- RulesEngine: admit_player seeds Floor 1 and spawns the host at the entrance with 20/20 health
- RulesEngine: admit_player returns an accepted outcome with the authoritative snapshot
- RulesEngine: admit_player does not end a turn
- RulesEngine: the first admission uses the Floor 1 entrance from the catalog
- RulesEngine: a reachable target three tiles away moves the character exactly one tile and ends the turn
- RulesEngine: a target due east moves the character east
- RulesEngine: a click on an adjacent empty tile moves one tile
- RulesEngine: a target on a wall returns "No reachable path." and no turn
- RulesEngine: a target outside the floor returns "No reachable path." and no turn
- RulesEngine: a target holding a Solid crate returns "No reachable path." and no turn
- RulesEngine: a target holding a creature returns "No reachable path." and no turn
- RulesEngine: a target that holds only a non-Solid object accepts the move
- RulesEngine: equal-length routes choose the northern first step
- RulesEngine: the character's own tile returns "No reachable path." and no turn
- RulesEngine: a target enclosed by blocking entities returns "No reachable path." and no turn
- RulesEngine: request_wait keeps the character on its tile and ends the turn
- RulesEngine: request_wait increments the floor turn count
- RulesEngine: request_wait returns an accepted outcome with the authoritative snapshot
- RulesEngine: a wait request for a slot with no character returns a refused outcome and no turn
