# Rules Engine

Component: Rules Engine in `ARCHITECTURE.md`

M1 decides session admission for one host player, one-tile movement with blocking, and wait. M2 decides multiplayer admission for slots 2 to 4, player turn order and hold gating on one floor, and removal of a leaving or dropped player. M3 decides attacks, creature turns, pick up, drop, and throw with its landing effects. Environmental ticks and tag reactions arrive with the milestones that use them.

## MODULES

- RulesEngine: decides admission, movement, wait, hold, departure, attack, creature turn, carry, drop, and throw outcomes. Public.
- ActionOutcome: carries the authoritative result through CON-4. Public.
- MovementPathfinder: computes the first step of a shortest clear route with a fixed neighbor order. Private.
- TurnOrder: computes the next player slot and the creature phase boundary for a floor. Private.
- TurnCompletion: records a completed action, resolves the creature phase, and sets the approved next player turn. Private.
- CreatureTurns: resolves each creature's attack in fixed order. Private.
- ThrowFlight: computes the straight-line flight and the landing tile. Private.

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
Serves: SYS-2, SYS-3, SYS-12, SYS-29
Uses: CON-1 (stored Floor 1 layout), CON-2 (read character, read floor hold state, read turn slot, read tile entities, move character, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, finds a shortest clear orthogonal route to the target, moves the character exactly one tile along it, and completes the turn under the SYS-12 order, resolving the creature phase when the acting slot is the highest active player slot.
Edge cases:

- The character's floor has at least one hold flag -> "Time is held." and no turn, checked before turn order.
- The slot is not the floor turn slot -> "Not your turn." and no turn.
- Target outside the floor, on a wall, or equal to the character's tile -> "No reachable path." and no turn.
- Target holds a Solid object or a creature -> "No reachable path." and no turn.
- Target is unreachable around blocking tiles -> "No reachable path." and no turn.
- Target holds only non-Solid objects -> the move is allowed and the objects stay in place.
- Equal-length routes -> the first step follows north, east, south, west order.
- The acting slot is the only player on the floor -> the turn passes back to the same slot after the creature phase.
- The acting slot is the highest active player slot -> the floor's creatures take their turns in fixed order before the turn returns to the lowest player slot.
- Slot with no character -> refused outcome with an empty message and no turn; Network Session forwards only admitted slots.

Errors:

- None; a refusal is an ordinary outcome.

### RulesEngine.request_wait

Signature: `request_wait(slot: int) -> ActionOutcome`
Serves: SYS-3, SYS-4, SYS-12, SYS-29
Uses: CON-2 (read character, read floor hold state, read turn slot, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, keeps the character on its tile, and completes the turn under the SYS-12 order, resolving the creature phase when the acting slot is the highest active player slot.
Edge cases:

- The character's floor has at least one hold flag -> "Time is held." and no turn, checked before turn order.
- The slot is not the floor turn slot -> "Not your turn." and no turn.
- The acting slot is the only player on the floor -> the turn passes back to the same slot after the creature phase.
- The acting slot is the highest active player slot -> the floor's creatures take their turns in fixed order before the turn returns to the lowest player slot.
- Slot with no character -> refused outcome with an empty message and no turn.

Errors:

- None; waiting is always valid on the character's turn.

### RulesEngine.request_attack

Signature: `request_attack(slot: int, target: Vector2i) -> ActionOutcome`
Serves: SYS-3, SYS-12, SYS-29
Uses: CON-1 (stored Floor 1 layout), CON-2 (read character, read floor hold state, read turn slot, read tile entities, damage creature, remove creature at zero health, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, requires a creature on an orthogonally adjacent target tile, deals 3 damage to the first creature on that tile, removes the creature when its health reaches zero, keeps the attacker in place, and completes the turn under the SYS-12 order.
Edge cases:

- Target tile lies outside the floor, is not orthogonally adjacent, or holds no creature -> "No target in range." and no turn.
- Target tile holds objects but no creature -> "No target in range." and no damage.
- The creature survives -> its health drops by 3 and it stays on its tile.
- The creature reaches 0 health -> it is removed from the floor.
- The acting slot is the highest active player slot -> the creature phase runs after the attack.

Errors:

- None; a refusal is an ordinary outcome.

### RulesEngine.request_pick_up

Signature: `request_pick_up(slot: int, object_id: StringName) -> ActionOutcome`
Serves: SYS-5, SYS-12, SYS-29
Uses: CON-2 (read character, read floor hold state, read turn slot, read entity, read carried objects, attach object, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, requires the object on the character's tile or an orthogonally adjacent tile, refuses a Fixed object and a full carry, attaches the object to the character, and completes the turn under the SYS-12 order.
Edge cases:

- Object carries Fixed -> "Object is fixed in place." and no turn, checked before the carry limit.
- Character already carries four objects -> "Carry limit reached (4 objects)." and no turn.
- Object is not on the character's tile or an orthogonally adjacent tile -> refused outcome with an empty message and no turn.
- Unknown object id or an entity that is not an object -> refused outcome with an empty message and no turn.
- Object is non-Fixed and the carry count is below four -> the object leaves its tile, appears in the carried contents, and the turn completes.

Errors:

- None; a refusal is an ordinary outcome.

### RulesEngine.request_drop

Signature: `request_drop(slot: int, object_id: StringName) -> ActionOutcome`
Serves: SYS-5, SYS-12, SYS-29
Uses: CON-2 (read character, read floor hold state, read turn slot, read carried objects, detach object, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, requires the object in the slot's carried contents, places it on the character's tile, clears the carry, and completes the turn under the SYS-12 order.
Edge cases:

- Object is not carried by the slot or the id is unknown -> refused outcome with an empty message and no turn.
- Character stands on a tile with other entities -> the dropped object joins that tile and the others stay unchanged.

Errors:

- None; a refusal is an ordinary outcome.

### RulesEngine.request_throw

Signature: `request_throw(slot: int, object_id: StringName, target: Vector2i) -> ActionOutcome`
Serves: SYS-6, SYS-12, SYS-29
Uses: CON-1 (stored Floor 1 layout), CON-2 (read character, read floor hold state, read turn slot, read carried objects, read tile entities, detach object, damage entities, remove creatures at zero health, add tags, complete turn, set next turn slot, read snapshot)
Does: Checks hold and turn state, requires the object in the slot's carried contents, requires a floor target within throw range, lands the object on the first tile along the straight flight that holds a Solid object or a creature, deals 3 damage to every character and creature on the landing tile, gives every entity on that tile each tag the thrown object carries, and completes the turn under the SYS-12 order.
Edge cases:

- Target more than six tiles away -> "Target out of range." with the object still carried and no turn.
- Target outside the floor, on a wall tile, or equal to the character's own tile -> refused outcome with an empty message, the object still carried, and no turn.
- A blocker before the target -> the object lands on the first blocking tile.
- No blocker -> the object lands on the target tile.
- Heavy object -> the flight stops after two tiles even when the target lies farther away.
- Landing tile holds a character or creature -> each takes 3 damage and each creature at zero health is removed.
- Landing tile holds objects -> every entity on the tile gains the thrown object's tags in tag order, and the thrown object keeps its own tags.
- Object is not carried by the slot or the id is unknown -> refused outcome with an empty message and no turn.

Errors:

- None; a refusal is an ordinary outcome.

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
Does: Removes the slot's character and the objects it carries, clears its hold flag, repairs the floor turn slot, and returns the resulting outcome without ending a turn.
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

### Action constants

```gdscript
const ATTACK_DAMAGE := 3
const CREATURE_ATTACK_DAMAGE := 1
const MAX_CARRIED_OBJECTS := 4
const THROW_RANGE := 6
const HEAVY_THROW_RANGE := 2
const THROW_DAMAGE := 3
```

Throw range uses the larger axis difference; orthogonally adjacent means one tile of difference on one axis and none on the other. Every hostile creature attacks for 1 damage in M3; `SYS-3` documents 1 damage for a slime, and per-kind bite damage arrives with `SYS-22`. A Heavy throw aims up to `THROW_RANGE` and flies at most `HEAVY_THROW_RANGE` tiles.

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

### Turn order and the creature phase

Active actors are that floor's player characters in ascending slot order, then that floor's creatures in entity insertion order. A player action passes the turn to the next higher player slot, wrapping to the lowest. When the acting slot is the highest active player slot, the creature phase runs before the turn returns to the lowest player slot.

Each creature in the phase attacks the lowest-slot character on an orthogonally adjacent tile for 1 damage. A creature with no adjacent character does nothing. Creatures do not move in M3. A floor with no player characters never advances because no player action can complete there.

The floor turn counter in World State advances once per completed player action and does not change across the creature phase, so phase effects are read from health and positions rather than from the counter.

### Action gate

The gate is checked in this fixed order: admitted character, floor hold state, turn slot, then the action-specific rule. A refusal never changes positions, health, tags, held contents, hold flags, or the turn slot. A request with no admitted character or no carried object returns a refusal with an empty message.

### Throw flight

The flight is the straight integer line from the character's tile to the target, without the character's starting tile, computed with one fixed line walk so equal-looking targets always produce the same path. The line is truncated to six tiles, or two for a Heavy object. The landing tile is the first tile in that truncated line that holds a Solid object or a creature; when no tile holds one, the landing tile is the last tile of the truncated line. The target must be a walkable floor tile other than the character's own tile; a wall or self-tile target is an invalid request. Walls do not interrupt the line.

Effects on the landing tile resolve in this order: deal 3 damage to each character and creature, remove each creature at zero health, add the thrown object's tags to every object, character, and creature still on the tile, then place the thrown object there. A character at zero health stays in place in M3; respawn arrives with `SYS-10` in M4.

M3 owns no reaction rule set, effect order, per-action guard, environmental ticks, or multi-floor order. Fragile and Frozen one-hit destruction arrive with `SYS-15` and `SYS-17`, Frozen and Petrified turn skipping with `SYS-17` and `SYS-23`, creature movement with `SYS-22`, and per-kind damage with `SYS-22`.

## UNIT TESTS

- RulesEngine: an adjacent slime at 3/3 takes 3 damage and is removed in one attack
- RulesEngine: an adjacent armored brute at 8/8 drops to 5/8 and stays on its tile
- RulesEngine: an attack keeps the attacker on its tile and ends the turn
- RulesEngine: an attack on an empty tile or a tile more than one tile away returns "No target in range." with no turn
- RulesEngine: an attack on an adjacent tile holding only an object returns "No target in range." with no damage and no turn
- RulesEngine: after the highest player slot acts, an adjacent slime deals 1 damage to the player
- RulesEngine: the creature phase chooses the lowest adjacent player slot when two players are adjacent
- RulesEngine: a creature with no adjacent player attacks nothing
- RulesEngine: a mid-round player action passes to the next player without a creature turn
- RulesEngine: creatures act in fixed entity order and the turn returns to the lowest player slot
- RulesEngine: a held floor performs no creature turns
- RulesEngine: picking up a non-Fixed torch on the character's tile carries it and ends the turn
- RulesEngine: picking up a non-Fixed crate on an orthogonally adjacent tile carries it and ends the turn
- RulesEngine: picking up a Fixed object returns "Object is fixed in place." with no turn
- RulesEngine: picking up a fifth object returns "Carry limit reached (4 objects)." with no turn
- RulesEngine: dropping a carried object places it on the character's tile, clears the carry, and ends the turn
- RulesEngine: dropping an object onto a tile holding another object leaves both on that tile
- RulesEngine: dropping an object the slot does not carry is refused with no message and no turn
- RulesEngine: an unknown object id is refused with no message and no turn
- RulesEngine: picking up an object that is neither on the character's tile nor adjacent is refused with no message and no turn
- RulesEngine: a throw at an empty target four tiles away lands the object on the target tile and ends the turn
- RulesEngine: a throw lands on the first tile that holds a Solid object or creature before the target
- RulesEngine: a throw landing deals 3 damage to a creature and removes it at zero health
- RulesEngine: a throw landing gives every entity on the tile each tag the thrown object carries and the object keeps its tags
- RulesEngine: a Heavy object lands no farther than two tiles and closer than a normal object thrown at the same target
- RulesEngine: a target seven tiles away returns "Target out of range." with the object still carried and no turn
- RulesEngine: a throw at a wall tile is refused with no message, the object still carried, and no turn
- RulesEngine: a throw at the character's own tile is refused with no message, the object still carried, and no turn

Existing M1 and M2 tests for unchanged admission, movement, wait, hold, and departure behavior remain in TASKS.md under T-5 to T-8 and T-17 to T-22 and still run.
