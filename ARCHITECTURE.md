# Architecture

Applied Insanity is split into five components. Dungeon Catalog, Network Session, and Game View run on every peer. Rules Engine and World State run only on the host, and the host is the only writer of gameplay results. In single-player the host runs alone with zero remote clients, and the Game View still reaches the Rules Engine through the Network Session.

## STRUCTURE

```mermaid
flowchart LR
  CAT[Dungeon Catalog]
  RULES[Rules Engine<br/>host only]
  STATE[World State<br/>host only]
  NET[Network Session]
  VIEW[Game View]
  RULES -->|CON-1| CAT
  RULES -->|CON-2| STATE
  VIEW -->|CON-3| NET
  NET -->|CON-4| RULES
  VIEW -->|CON-5| CAT
```

### CON-1: Rules Engine to Dungeon Catalog

Used by: SYS-1, SYS-8, SYS-9, SYS-10, SYS-11, SYS-24

Sends: a request for the fixed dungeon definition when a session starts or resets.

Returns: the five floor definitions with sizes, tile layouts, entrance, stair pairings, goal, starting objects and creatures, base health, and starting tags.

Error: none; the catalog is fixed content that is always available in a valid build.

### CON-2: Rules Engine to World State

Used by: SYS-1 through SYS-6, SYS-8 through SYS-24, SYS-29, SYS-30

Sends: reads of the current authoritative state and approved changes for one floor or one character.

Returns: the current authoritative state after a change, including entity positions, health, tags, carried contents, timed-effect counters, per-floor turn position, hold flags, and the victory flag.

Error: none; the Rules Engine validates every change before sending it, so the state store never rejects one.

### CON-3: Game View to Network Session

Used by: SYS-1 through SYS-27, SYS-29

Sends: session controls (host, join with an address, leave, return to title), gameplay intents with their chosen tile or object, and a request for newly received updates.

Returns: immediate local validation results such as "Enter a valid address.", and on later requests the queued authoritative outcomes, messages, local role and slot, and connection status changes.

Error: a control that cannot be used returns a refusal message; an unreachable host, full session, start failure, dropped connection, and host-ended session arrive as status notices.

### CON-4: Network Session to Rules Engine

Used by: SYS-1 through SYS-6, SYS-8 through SYS-27, SYS-29, SYS-30

Sends: each admitted gameplay request stamped with its sender slot and host status, plus membership changes for an admitted player, a leaving player, and a dropped connection.

Returns: the authoritative outcome produced only by the Rules Engine: changed entities, tags, health, turn and hold state, victory state, and the messages addressed to each slot. The host's own requests follow the same path without a network hop.

Error: none; an invalid gameplay request returns a refusal message as an outcome, and a request from a connection already judged dropped is never delivered.

### CON-5: Game View to Dungeon Catalog

Used by: SYS-2, SYS-5, SYS-7, SYS-8, SYS-24

Sends: a request for display reference data.

Returns: floor layouts and total floor count, object and creature kind names, tag names, and the exact explanation lines for the inspector.

Error: none; the catalog is fixed content that is always available in a valid build.

## DESIGN

### Engine and renderer

Choice: Godot 4.7.2 with the GL Compatibility renderer.

Reason: V1 draws only two-dimensional runtime shapes, and Compatibility suits modest hardware while keeping the standard engine interface.

Risk: none; the installed engine reports 4.7.2.stable and the project configuration selects gl_compatibility.

### Strict GDScript

Choice: typed GDScript with untyped declarations and unsafe property, method, cast, and call-argument accesses raised to errors.

Reason: mistakes in the five connection contracts stop the build instead of becoming silent gameplay bugs.

Risk: none at runtime.

### Headless test runner

Choice: vendored gdUnit4 driven by the repository test entry point in headless mode.

Reason: it runs the unit, integration, and system test levels without a display and matches the test plan built in Phase 6.

Risk: none; the addon is present and enabled in the project configuration, and the suite is written in Phase 6.

### Network transport

Choice: Godot ENet over UDP port 7777, with one host and up to three joining peers; the host player uses slot 1 and needs no remote peer, and a blank join address means localhost.

Reason: built-in reliable ordered delivery fits turn action requests and small state updates, and the fixed port matches SYS-26.

Risk: verified by a throwaway spike; a headless Godot 4.7.2 process created a host on UDP 7777 and a second peer connected over localhost, with both sides reporting connected. The spike files were deleted.

### Authority and replication

Choice: clients send intents only; the host resolves every result and clients render authoritative outcomes with no prediction and no local simulation.

Reason: it satisfies SYS-29 by construction and removes any path for divergent copies.

Risk: one round trip before a local action appears; turn-based local-network play makes this imperceptible, and no prediction avoids rollback code.

### Static content separation

Choice: the fixed dungeon definition and reference text live in Dungeon Catalog, and only mutable results live in World State.

Reason: session start and reset always reseed from one immutable source, and every peer can render the same layout without layout data crossing the network.

Risk: inspector text could drift from rule behavior; the tag list and explanation lines stay in one catalog, and Phase 6 tests pin the exact lines.

### Declarative reaction rules

Choice: every tag effect is declared once with one fixed evaluation order and one target selection rule, and a per-action guard stops an effect from applying twice to the same entity.

Reason: it gives SYS-14 and SYS-30 a finite, ordered chain without ad hoc branching.

Risk: two effects that could apply in either order need a stated priority; the order is fixed in module design before coding and never changes between runs.

### Programmatic visuals

Choice: Game View draws every object, creature, tile, tag cue, and health number from Godot canvas primitives at runtime, with shape and color differing by kind and a separate cue per state tag.

Reason: it satisfies SYS-25 and the scope ban on external art.

Risk: small tiles may make cues hard to read; shape, color, and overlay are combined so a cue never depends on color alone.

### Per-floor progression

Choice: no real-time clock; a completed action advances only the floor where it happened, and a floor with no player characters never advances.

Reason: it matches SYS-12 exactly and keeps floors independent.

Risk: none; holding time freezes one floor while other floors continue, which is the required behavior.

## DATA FLOW

### SYS-1: Start, host, and join a session

1. Game View receives the title choice and sends Host Session or Join with the typed address to Network Session through CON-3.
2. Network Session validates the address, opens the ENet session on UDP 7777, assigns the next free slot, and reports a malformed address, a full session, or an unreachable host through CON-3.
3. Network Session sends the membership change with the assigned slot to Rules Engine through CON-4.
4. Rules Engine reads the Floor 1 entrance from Dungeon Catalog through CON-1 on the first start, creates the character at 20/20 there, and records it through CON-2 in World State.
5. Rules Engine returns the outcome to Network Session through CON-4, and Network Session queues it for every peer.
6. Game View receives the update through CON-3 and shows the character. In single-player the host holds slot 1 with zero remote clients and the same path runs without a network hop.

### SYS-2: Move and block

1. Game View maps the click to a floor tile with the layout from Dungeon Catalog through CON-5, and a click outside the map is dropped locally with no intent.
2. Game View sends the move intent with its target tile to Network Session through CON-3.
3. Network Session delivers the request with its sender slot to Rules Engine through CON-4.
4. Rules Engine checks turn and hold state, reads current positions and tile contents from World State through CON-2, and applies blocking by Solid objects, creatures, and floor edges.
5. A blocked or unreachable target returns "No reachable path." with no state change and no turn; otherwise Rules Engine moves the character one tile, completes the turn under the SYS-12 order and tick rule, and records the changes through CON-2.
6. Rules Engine returns the outcome through CON-4, Network Session queues it, and Game View receives it through CON-3 and redraws.

### SYS-3: Attack and creature turns

1. Game View sends an attack intent with its target tile to Network Session through CON-3.
2. Network Session delivers it to Rules Engine through CON-4.
3. Rules Engine refuses an empty or non-adjacent target with "No target in range." and no turn.
4. Rules Engine applies 3 damage, destroys a Fragile or Frozen target in one hit, and removes a target at 0 health, while the attacker stays in place; it then completes the turn under the SYS-12 order and tick rule and records every change through CON-2.
5. Rules Engine returns the outcome through CON-4, and Game View receives it through CON-3 and updates health numbers and shapes.

### SYS-4: Wait

1. Game View sends the wait intent to Network Session through CON-3.
2. Network Session delivers it to Rules Engine through CON-4.
3. Rules Engine leaves the character in place, completes the turn under the SYS-12 order and tick rule, and records the result through CON-2.
4. Rules Engine returns the outcome through CON-4, and Game View receives it through CON-3.

### SYS-5: Carry and drop

1. Game View sends a pick up or drop intent with its target object to Network Session through CON-3.
2. Network Session delivers it to Rules Engine through CON-4.
3. Rules Engine checks that the object is on the character's tile or an orthogonally adjacent tile, that it lacks Fixed, and that the character carries fewer than four objects; it returns "Object is fixed in place." or "Carry limit reached (4 objects)." with no turn when a check fails.
4. On success Rules Engine moves the object between the tile and the character's carried contents through CON-2, completes the turn under the SYS-12 order and tick rule, and returns the outcome through CON-4.
5. Game View receives the outcome through CON-3, reads object kind names from Dungeon Catalog through CON-5, and updates the tile and the carried-object list by name.

### SYS-6: Throw and cancel

1. Game View opens target mode from a Throw control and closes it locally on a right-click or Cancel, leaving the object carried with no intent and no turn.
2. A chosen target sends the throw intent to Network Session through CON-3, which delivers it to Rules Engine through CON-4.
3. Rules Engine checks that the target lies within a throw range of six tiles and returns "Target out of range." while the object stays carried when the target is farther; a Heavy object's flight is capped at two tiles, so it lands no farther than two tiles from the thrower.
4. On success Rules Engine reads the path from World State through CON-2 and lands the object on the first tile holding a blocking object or creature (or the target tile when clear). Physical objects deal 3 impact damage (friendly fire allowed), land intact, and do not copy their structural tags (only a Burning torch transfers Burning). Applicator containers (water flask, frost flask, acid vial, fixing resin, honey jar, petrify flask) deal 0 impact damage, apply their payload tag(s) to every entity on the landing tile, and break on impact.
5. Rules Engine completes the turn under the SYS-12 order and tick rule through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3.

### SYS-7: Inspect names, health, and tags

1. Game View tracks mouse hover over a floor tile and lists every entity on it (objects, creatures, and characters) from the latest authoritative outcome received through CON-3, or lists a carried object when hovering over its carried display; left-click and right-click remain reserved for interactions.
2. Game View asks Dungeon Catalog through CON-5 for the kind name, the explanation line of each active tag, and any behavior note for tagless special sources, and reads current and maximum health from the same authoritative outcome.
3. Game View shows the panel with the name, health when present, and one line per tag (or special source note), and lists multiple entities on one tile separately.
4. A tag gained during a reaction appears in the next authoritative outcome, so the next inspection lists it; inspection sends no intent and passes no turn.

### SYS-8: Stairs and floor status

1. Game View sends the move intent to Network Session through CON-3, which delivers it to Rules Engine through CON-4.
2. Rules Engine checks the target against the stair pairings from Dungeon Catalog through CON-1.
3. On a stairs tile Rules Engine moves the character to the paired tile on the next or previous floor within the same action, records the move through CON-2, and completes the turn under the SYS-12 order and tick rule on the destination floor.
4. Arrival on the paired stairs tile is not itself a stairs trigger; only a later move onto a stairs tile changes floor again.
5. Rules Engine returns the outcome through CON-4, and Game View receives it through CON-3, reads the total floor count from Dungeon Catalog through CON-5, and shows the current floor out of five.

### SYS-9: Reach the goal

1. Game View sends the move intent to Network Session through CON-3, which delivers it to Rules Engine through CON-4.
2. Rules Engine recognizes the goal tile from Dungeon Catalog through CON-1, sets the victory flag in World State through CON-2 once, and addresses a victory message to every slot.
3. Rules Engine returns the outcome through CON-4, Network Session queues it for every peer, and Game View receives it through CON-3 and shows the victory message.
4. Later actions still pass through the same path and complete; the goal stays walkable, and another arrival changes no character, position, health, or carried object.

### SYS-10: Respawn after death

1. Rules Engine applies damage that reaches 0 health during any action, reaction, or creature turn.
2. In that same resolution it moves the character to the Floor 1 entrance from Dungeon Catalog through CON-1 and restores full health through CON-2.
3. Other characters keep their floors, positions, health, and carried contents in World State, and the floor order continues.
4. Rules Engine returns the outcome through CON-4, Game View receives it through CON-3, and no game-over state exists.

### SYS-11: Host resets the dungeon

1. Game View shows the Reset control only when Network Session reports the local role as host through CON-3, keeps the confirmation local, and sends the reset intent through CON-3.
2. Network Session stamps the request with host status and delivers it to Rules Engine through CON-4.
3. Rules Engine refuses a request from a non-host slot with "Only the host can reset the dungeon." and changes nothing.
4. For the host, Rules Engine re-reads the definitions from Dungeon Catalog through CON-1 and rebuilds every floor, starting object, creature, tag, and character through CON-2, including the Floor 1 entrance at 20/20 with no carried objects, and clears the victory flag.
5. Rules Engine returns the outcome through CON-4, and Game View receives it through CON-3, hides the victory message, and redraws every floor.

### SYS-12: Per-floor turns and holding time

1. Rules Engine keeps one turn order per floor: that floor's player characters in slot order, then that floor's creatures in fixed order.
2. A completed action is one turn; Rules Engine passes the turn to the next able actor and applies one environmental tick to that floor only, recording the order and tick through CON-2.
3. When the next able actor is a creature, Rules Engine resolves that creature's turn and applies one tick after it, continuing through consecutive creature turns until the next player character; a player character's turn waits for that player's intent.
4. A floor with no player characters performs no turns and no ticks because Rules Engine never advances it.
5. Game View sends a Hold Time toggle through CON-3, Network Session delivers it through CON-4, and Rules Engine flips the floor's hold flag through CON-2 without ending a turn.
6. While any player on a floor holds, Rules Engine performs no turns or ticks there and refuses every action on it with "Time is held."; an actor outside its turn receives "Not your turn.".
7. Rules Engine returns each refusal and result through CON-4, and Game View receives them through CON-3 and shows the hold state.

Other walkthroughs that end a turn use this same order and tick rule.

### SYS-13: Leave and disconnect

1. Game View sends Leave Session to Network Session through CON-3, and Network Session closes that peer and sends the membership removal to Rules Engine through CON-4.
2. Rules Engine removes the character and its carried objects from World State through CON-2, updates the floor order, returns the outcome through CON-4, and the remaining players keep their state and turns.
3. When a joining peer stops responding, Network Session judges the connection dropped within two seconds and sends the same membership removal through CON-4.
4. When the host leaves, Network Session ends the session and reports "Session ended by host." to every remaining peer through CON-3, and Rules Engine is no longer involved.

### SYS-14: Chain reactions and loop guard

1. An action or the tick after a turn starts reaction resolution inside Rules Engine.
2. Rules Engine walks its declared effect order, reads current tags, health, and positions from World State through CON-2, and applies each effect at most once per entity for that action.
3. A tag gained earlier in the chain becomes eligible for its own effect once, and an effect already applied to an entity cannot repeat there.
4. When no declared effect applies, Rules Engine ends the chain, completes the turn under the SYS-12 order and tick rule through CON-2, and returns the outcome through CON-4; Game View receives it through CON-3 and the next action is accepted.

### SYS-15: Structural tags

1. Game View sends move, pick up, throw, attack, or eat intents to Network Session through CON-3, and Network Session delivers them to Rules Engine through CON-4.
2. Rules Engine reads current tags from World State through CON-2 and applies them: Solid blocks movement, Fixed refuses carrying and throwing with "Object is fixed in place.", Fragile breaks in one hit, Heavy caps a throw at two tiles and slows its carrier, and Edible restores 5 health.
3. Rules Engine applies thrown or dropped fixing resin as Fixed on the landing target, destroys a Fragile object under a Heavy object, and transfers a thrown object's tags to the landing tile contents.
4. Rules Engine refuses Eat at full health with "Already at full health." and no turn, records every successful change through CON-2, completes the turn under the SYS-12 order and tick rule, and returns the outcome through CON-4.
5. Game View receives the outcome through CON-3 and updates tags, health, and shapes.

### SYS-16: Fire and water

1. Game View sends throw or drop intents to Network Session through CON-3, and Network Session delivers them to Rules Engine through CON-4.
2. Rules Engine gives Wet to the contents of a landing tile when a water flask arrives, gives Burning when a torch arrives, and gives Wet to a character or creature that shares a water puddle tile, recording each through CON-2.
3. On each tick Rules Engine gives Burning to adjacent Flammable objects, deals 1 damage to each character or creature carrying Burning, stops ignition where Wet is present, and removes Burning and Wet once from an adjacent pair.
4. A crate that gains Burning during a chain spreads fire in that same chain at most once through the per-action guard.
5. Rules Engine records the results through CON-2 and returns them through CON-4; Game View receives them through CON-3 and updates cues and health.

### SYS-17: Cold and freezing

1. Game View sends the frost flask throw or drop intent to Network Session through CON-3, and Network Session delivers it to Rules Engine through CON-4.
2. Rules Engine gives Cold to the landing target through CON-2.
3. On the next tick Rules Engine turns Wet plus Cold on the same or an adjacent tile into Frozen with a three-turn counter, and gives Cold to a dry target; an actor carrying Frozen skips its turns.
4. One hit destroys a Frozen actor; a burning source on the same or an adjacent tile removes Frozen, adds Wet, and removes Burning from that source; otherwise the counter drops by one on each turn of that floor and Frozen ends at zero.
5. Rules Engine records each change through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3 and shows the ice cue.

### SYS-18: Electricity through conductors

1. Game View sends the water flask throw or drop intent to Network Session through CON-3, and Network Session delivers it to Rules Engine through CON-4.
2. Rules Engine gives Wet (and Wet-granted Conductive) to the landing target through CON-2, and removes Wet-granted Conductive when Wet is removed from an entity that is not inherently conductive.
3. On a tick Rules Engine finds the orthogonal network of Conductive objects, characters, and creatures connected to a spark source from World State through CON-2.
4. It deals 1 damage to every member of that network once for the discharge, passes through a Wet crate that carries Conductive, and uses the per-action guard so no member is damaged twice.
5. Rules Engine records the damage through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3 and updates each health number.

### SYS-19: Acid corrosion

1. Game View sends a throw or drop intent to Network Session through CON-3, and Network Session delivers it to Rules Engine through CON-4.
2. Rules Engine gives Corroded to an acid vial's landing target and, on each tick, to every other object on the same or an orthogonally adjacent tile of an acid source, once only.
3. Corroded strips Fixed and Solid, adds Fragile, and deals 1 damage to a character or creature on each of its turns; the tag does not stack.
4. Rules Engine records the changes through CON-2, returns the outcome through CON-4, and Game View receives it through CON-3 and updates tags, health, and the drip cue.

### SYS-20: Explosives

1. On a tick, or when a hit destroys an Explosive object, Rules Engine detects the detonation trigger from tags and health in World State through CON-2.
2. Rules Engine removes the Explosive once, deals 2 damage to each character and creature on an orthogonally adjacent tile, ignites adjacent Flammable objects, and queues adjacent Explosives in the same chain.
3. Each Explosive detonates at most once through the per-action guard, so the chain ends.
4. Rules Engine records every change through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3 and shows the removals and health changes.

### SYS-21: Sticky traps

1. Game View sends the move intent to Network Session through CON-3, and Network Session delivers it to Rules Engine through CON-4.
2. Rules Engine sees the sticky surface on the destination tile in World State through CON-2, gives Sticky to the arriving character or creature, and leaves a stuck actor on its tile for later moves.
3. A water flask thrown at or dropped on a stuck actor gives Wet, and Rules Engine removes Sticky.
4. A honey jar impact gives both Sticky and Sweet to the landing tile contents; the tag lasts until a wash.
5. Rules Engine records the tags through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3 and shows the amber cue.

### SYS-22: Sweet food and hungry creatures

1. Game View sends the honey jar throw intent to Network Session through CON-3, and Network Session delivers it to Rules Engine through CON-4.
2. Rules Engine gives Sticky and Sweet to the landing target through CON-2.
3. On a hungry creature's turn, Rules Engine compares reachable Sweet targets with players from World State through CON-2, chooses a Sweet target before any player with the fixed order required by SYS-30, and moves toward it.
4. An adjacent hungry creature bites, dealing 2 damage to a character or creature and destroying an Edible or Sweet object in one bite; when no Sweet target remains it resumes chasing players.
5. Rules Engine records the changes through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3 and updates positions, health, and shapes.

### SYS-23: Petrified statues

1. Game View sends the petrify flask throw intent to Network Session through CON-3, and Network Session delivers it to Rules Engine through CON-4.
2. Rules Engine gives Petrified with a three-turn counter to an impact target, or to a creature that enters the petrify flask's tile or an orthogonally adjacent tile, and does not reapply it while the creature stays, recording the tag through CON-2.
3. A Petrified actor skips its turns and blocks movement. When orthogonally adjacent, clicking the statue sends a push intent through CON-3 and Network Session delivers it through CON-4; Rules Engine refuses a Fixed statue or a blocked tile beyond with "Cannot push." and no turn.
4. Otherwise Rules Engine moves the statue one tile, moves the player into the vacated tile, and completes the turn under the SYS-12 order and tick rule; the counter drops on each turn of that floor until Petrified ends.
5. Rules Engine records the changes through CON-2 and returns the outcome through CON-4; Game View receives it through CON-3 and shows the stone overlay.

### SYS-24: The five-floor dungeon

1. At session start and after reset, Rules Engine requests the dungeon definition from Dungeon Catalog through CON-1.
2. Dungeon Catalog returns the five floors with their fixed sizes, layouts, entrance, stairs, goal, starting objects, starting creatures, base health, and starting tags.
3. Rules Engine seeds World State through CON-2 from that definition only.
4. Game View renders the same layouts and floor total from Dungeon Catalog through CON-5.
5. Every peer carries the same catalog content, so two sessions have identical floors and no layout data crosses the network.

### SYS-25: Visual shapes and tag cues

1. Any authoritative change is decided by Rules Engine, recorded through CON-2, and returned through CON-4; Network Session queues it for each peer.
2. Game View receives the outcome through CON-3 and maps each entity kind to a distinct programmatic shape and each of the seven state tags to its own cue.
3. Game View draws every shape, cue, and health number from canvas primitives at runtime, with no external image files.
4. The cues are an orange flame flicker for Burning, blue droplets for Wet, a cyan ice border for Frozen, green drips for Corroded, amber globs for Sticky, pink sparkles for Sweet, and a grey stone overlay for Petrified.

### SYS-26: Network session interface

1. Game View sends Host Session or Join with an address to Network Session through CON-3; a blank address means localhost and the join screen has no port field.
2. Network Session validates the address and returns "Enter a valid address." for a malformed one without attempting a connection.
3. Network Session opens ENet on UDP 7777 with one host and up to three joining peers, assigns the next free slot, returns "Could not start session." and keeps the title screen when the port cannot be opened, returns "Could not reach host." within five seconds when no host answers, and returns "Session is full (4/4 players)." for a fifth player.
4. Network Session delivers admitted actions and membership changes to Rules Engine through CON-4 and receives the authoritative outcome back.
5. A peer silent for two seconds is judged dropped and its character is removed through CON-4; when the host closes, Network Session returns "Session ended by host." to every remaining peer through CON-3.

### SYS-27: Mouse and optional keyboard interface

1. Game View captures mouse clicks and the optional W, A, S, D, arrow, Space, H, and Esc keys and maps both sources to the same intents: start, join, move, attack, wait, pick up, drop, throw, cancel, eat, inspect, hold or release time, reset, and leave.
2. Game View sends each intent to Network Session through CON-3 and receives results, messages, and status through the same connection.
3. An on-screen keypad accepts an address without a keyboard, and every action stays available when no key is pressed.
4. A click outside the map and a canceled throw are resolved inside Game View with no intent and no turn; every other result comes from Rules Engine through CON-4 and CON-3.

### SYS-28: Engine and renderer

1. Godot 4.7.2 starts the project with the GL Compatibility renderer selected in the project configuration.
2. Game View builds every visible element from canvas primitives, while Dungeon Catalog, Rules Engine, World State, and Network Session have no renderer dependency.
3. Launch completes with no missing-renderer error, and the headless test runner starts the same project without a display.

### SYS-29: Host authority

1. Every intent enters through Game View and Network Session through CON-3 and CON-4, stamped with its sender slot and host status.
2. Only the host runs Rules Engine and World State, and Rules Engine is the only component that decides and records a result through CON-2.
3. Rules Engine returns the single authoritative outcome through CON-4, and Network Session sends that same outcome to every peer.
4. Game View renders only the last authoritative outcome and never applies a gameplay change on its own, so a refused move through a Solid crate leaves every machine showing the same unchanged tile.

### SYS-30: Finite deterministic reactions

1. The same starting state in World State and the same intent produce the same resolution because Rules Engine alone decides.
2. Rules Engine walks one declared effect order and uses the per-action guard, with no random choice and with ties broken by fixed order.
3. The resulting tags, health, and positions are written through CON-2 and returned through CON-4; Game View presentation never feeds back into resolution.
4. Repeating the action from the same starting state produces identical tags, health, and positions, completes both times, and accepts the next action both times.

## COMPONENTS

### Dungeon Catalog

Responsibility: Holds the fixed five-floor dungeon definition and the display reference text.

Implements: SYS-24

Owns:

- Data: floor sizes and tile layouts, entrance, stair pairings, goal, starting objects and creatures with base health and starting tags, object and creature kind names, tag names, the exact inspector explanation lines, and the total floor count.
- Decisions: none at runtime; the content is fixed and identical on every peer.

Connections: CON-1, CON-5

### World State

Responsibility: Holds the single authoritative mutable state of all floors and applies approved changes.

Implements: SYS-29

Owns:

- Data: per-floor entities (objects, creatures, characters), tile positions and tile contents, carried contents, health, active tags, timed-effect counters, per-floor turn position and hold flags, and the victory flag.
- Decisions: none; it never decides an outcome and never rejects an approved change.

Connections: CON-2

### Rules Engine

Responsibility: Decides every gameplay outcome and resolves per-floor turns, tag reactions, and environmental ticks.

Implements: SYS-1 through SYS-6, SYS-8 through SYS-23, SYS-29, SYS-30

Owns:

- Data: the declarative reaction rule set, with one fixed effect order and one target selection rule per tag, plus the per-action guard.
- Decisions: action validity and outcome for movement, blocking, attacks, carrying, throwing, dropping, eating, pushing, floor transitions, respawn, victory, reset authority; turn order and hold gating per floor; damage and destruction; tag addition and removal; timed effects; creature targeting and turns; environmental ticks; join spawn and departure removal.

Connections: CON-1, CON-2, CON-4

### Network Session

Responsibility: Carries intents and authoritative outcomes between peers and owns session membership and transport.

Implements: SYS-1, SYS-13, SYS-26

Owns:

- Data: host or client role, slot assignments for one host and up to three joiners, join address and fixed port, per-peer connection status, and the local player's slot.
- Decisions: who is admitted and in which slot, malformed address refusal, start failure reporting, connection timeout and drop, and host session termination. It never decides a gameplay result.

Connections: CON-3, CON-4

### Game View

Responsibility: Presents every floor, character, object, tag cue, and interface control, and turns player input into intents.

Implements: SYS-7, SYS-25, SYS-27, SYS-28

Owns:

- Data: a local display copy of the last authoritative outcome, the viewed floor and camera, target-mode selection, inspector selection, pending reset confirmation, input bindings, shape and cue mapping, and message display.
- Decisions: what and how to draw, which control is available, when target mode opens or closes, which tile a click addresses, the mouse-only keypad, and the optional key mapping. It never decides a gameplay result and never changes authoritative state.

Connections: CON-3, CON-5

## VERIFICATION

- Single deterministic gate: `bash godot-final-project/verify.sh` (runs `check_scripts.sh` strict GDScript parser/type check over `src/` and `tests/` followed by headless `run_tests.sh` gdUnit4 full test suite).
- Targeted suite runner: `bash godot-final-project/run_test_level.sh <unit|integration|system|acceptance>` (passes `-c` to continue past failures).
- Test layout: `godot-final-project/tests/{acceptance,system,integration,unit,fixtures}/`. Test suites extend `GdUnitTestSuite`; shared builders and harnesses (`test_support.gd`, `fixture_catalog.gd`, `engine_harness.gd`, `session_harness.gd`, `fake_transport.gd`, `fake_clock.gd`, `multi_peer_harness.gd`, `wire_codec.gd`) live in `tests/fixtures/`.
- Networking note: use `FakeTransport` and `FakeClock` for multiplayer tests so suites never bind UDP 7777 or sleep; only the dedicated `EnetTransport` unit test opens a real local ENet socket and closes both endpoints in `after_test`.
