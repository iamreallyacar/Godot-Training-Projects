# Rules Engine

Component: Rules Engine in `ARCHITECTURE.md`

M1 decides session admission for one host player, one-tile movement with blocking, and wait. M2 decides multiplayer admission for slots 2 to 4, player turn order and hold gating on one floor, and removal of a leaving or dropped player. Creature turns, environmental ticks, attacks, reactions, and multi-floor order arrive with the milestones that use them.

## MODULES

- RulesEngine: decides admission, movement, wait, hold, and departure outcomes. Public.
- ActionOutcome: carries the authoritative result through CON-4. Public.
- MovementPathfinder: computes the first step of a shortest clear route with a fixed neighbor order. Private.
- TurnOrder: computes the next and repaired player turn slot for a floor. Private.
- TurnCompletion: records a completed turn and its approved next actor in World State. Private.

RulesEngine is constructed as `RulesEngine.new(catalog, world)` and runs only on the host.

## PUBLIC INTERFACE

### RulesEngine.admit_player

Signature: `admit_player(slot: int) -> ActionOutcome`
Serves: SYS-1, SYS-24
Uses: CON-1 (Floor 1 definition), CON-2 (seed floor, add character, read character slots, set turn slot, read snapshot)
Does: Seeds Floor 1 on the first admission, creates the slot's character at the entrance with 20 health, sets the floor turn slot to the first player slot when no turn is active, and returns the resulting outcome without ending a turn.
Edge cases:

- First admission -> seeds Floor 1 from the catalog, then spawns and sets the turn slot to the host slot.
- A later join while a turn is active -> preserves the current turn slot.
- A slot that already has a character -> returns an accepted outcome without spawning a second character.
- Network Session admits only slots 1 to 4.

Errors:

- None; the catalog and the approved spawn are always available on the host.

### RulesEngine.request_move

Signature: `request_move(slot: int, target: Vector2i) -> ActionOutcome`
Serves: SYS-2, SYS-12, SYS-29
Uses: CON-1 (stored Floor 1 layout), CON-2 (read character, read floor hold state, read turn slot, read tile entities, move character, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, finds a shortest clear orthogonal route to the target, moves the character exactly one tile along it, and passes the turn to the next player slot in slot order; otherwise returns a refusal with no state change and no turn.
Edge cases:

- The character's floor has at least one hold flag -> "Time is held." and no turn, checked before turn order.
- The slot is not the floor turn slot -> "Not your turn." and no turn.
- Target outside the floor, on a wall, or equal to the character's tile -> "No reachable path." and no turn.
- Target holds a Solid object or a creature -> "No reachable path." and no turn.
- Target is unreachable around blocking tiles -> "No reachable path." and no turn.
- Target holds only non-Solid objects -> the move is allowed and the objects stay in place.
- Equal-length routes -> the first step follows north, east, south, west order.
- The acting slot is the only player on the floor -> the turn passes back to the same slot.
- Slot with no character -> refused outcome with an empty message and no turn; Network Session forwards only admitted slots.

Errors:

- None; a refusal is an ordinary outcome.

### RulesEngine.request_wait

Signature: `request_wait(slot: int) -> ActionOutcome`
Serves: SYS-4, SYS-12, SYS-29
Uses: CON-2 (read character, read floor hold state, read turn slot, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, keeps the character on its tile, and passes the turn to the next player slot in slot order.
Edge cases:

- The character's floor has at least one hold flag -> "Time is held." and no turn, checked before turn order.
- The slot is not the floor turn slot -> "Not your turn." and no turn.
- The acting slot is the only player on the floor -> the turn passes back to the same slot.
- Slot with no character -> refused outcome with an empty message and no turn.

Errors:

- None; waiting is always valid on the character's turn.

### RulesEngine.request_toggle_hold

Signature: `request_toggle_hold(slot: int) -> ActionOutcome`
Serves: SYS-12
Uses: CON-2 (read character, toggle hold flag, read snapshot)
Does: Toggles the slot's hold flag on its floor without ending a turn, so holding or releasing time never moves the turn.
Edge cases:

- The slot already holds time -> releases its hold.
- The slot is not the current actor -> the toggle is still accepted because any player may hold time.
- Another slot still holds time -> the floor stays held after this slot releases.
- Slot with no character -> refused outcome with an empty message and no turn.

Errors:

- None; holding and releasing time are always valid for an admitted player.

### RulesEngine.remove_player

Signature: `remove_player(slot: int) -> ActionOutcome`
Serves: SYS-13
Uses: CON-2 (read character, read turn slot, read character slots, remove character, set turn slot, read snapshot)
Does: Removes the slot's character and its hold flag, repairs the floor turn slot, and returns the resulting outcome without ending a turn.
Edge cases:

- The removed slot was the current actor -> the turn moves to the next remaining slot after it, wrapping to the lowest slot.
- The removed slot was not the current actor -> the turn slot is unchanged.
- The turn slot was 0 and other players remain -> the turn slot becomes the lowest remaining slot.
- No players remain -> the turn slot becomes 0.
- The removed slot held time -> only that hold flag is cleared; other holds stay.
- Slot with no character -> refused outcome with an empty message and no turn.

Errors:

- None; Network Session removes only admitted slots.

### ActionOutcome

Fields:

- `accepted`: `bool` - true when the action completed.
- `message`: `String` - exact refusal text, empty when accepted.
- `message_slot`: `int` - the only slot that should display `message`, or -1 when the message is for every slot; ignored when `message` is empty.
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

### Turn order

M2 active actors are the player characters on a floor in ascending slot order. The next actor after a completed turn is the next active slot above the acting slot, wrapping to the lowest active slot. A floor with no characters has turn slot 0 and never advances.

The action gate is checked in this fixed order: admitted character, floor hold state, turn slot, then the action-specific rule. A refusal never changes positions, health, tags, hold flags, or the turn slot.

M2 owns no reaction rule set, effect order, per-action guard, creature order, environmental ticks, or multi-floor order. Creature turns arrive with SYS-3 in M3, and environmental ticks arrive with SYS-16 in M5.

## UNIT TESTS

- RulesEngine: admit_player for slot 2 spawns a second character at the entrance with 20/20 health and no turn
- RulesEngine: admit_player preserves the current turn slot when another player is active
- RulesEngine: admit_player sets the turn slot to the first player slot when no turn is active
- RulesEngine: admitting the same slot twice keeps one character
- RulesEngine: a move by the current actor moves one tile and passes the turn to the next slot
- RulesEngine: turn order wraps from the highest active slot to the lowest
- RulesEngine: a move by an out-of-turn slot returns "Not your turn." with no move and no turn
- RulesEngine: a wait by an out-of-turn slot returns "Not your turn." with no turn
- RulesEngine: a wait by the current actor keeps the tile and passes the turn
- RulesEngine: a move or wait by the only player on the floor leaves the turn slot on that same slot
- RulesEngine: a move on a held floor returns "Time is held." with no move and no turn
- RulesEngine: a wait on a held floor returns "Time is held." with no turn
- RulesEngine: hold gating is checked before turn order, so an out-of-turn move on a held floor returns "Time is held."
- RulesEngine: toggle_hold holds time, returns an accepted outcome, and does not end a turn
- RulesEngine: a second toggle releases the hold
- RulesEngine: a player who is not the current actor can toggle hold
- RulesEngine: two players can hold the same floor, and releasing one leaves the floor held
- RulesEngine: toggle_hold for a slot with no character is refused without a turn
- RulesEngine: remove_player removes the character and does not end a turn
- RulesEngine: remove_player of the current actor passes the turn to the next slot
- RulesEngine: remove_player of a non-current actor leaves the turn slot unchanged
- RulesEngine: remove_player clears only the removed player's hold flag
- RulesEngine: remove_player of the last player leaves the turn slot at 0
- RulesEngine: remove_player repairs a cleared turn slot to the lowest remaining slot
- RulesEngine: a refusal outcome addresses its message to the acting slot
- RulesEngine: an accepted outcome has no message and no addressee
- RulesEngine: a request from a slot with no character has an empty message and no addressee
- RulesEngine: the snapshot after a second admission includes both characters

Existing M1 tests for unchanged admission, movement, and wait behavior remain in TASKS.md under T-5 to T-8 and still run.
