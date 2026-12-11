# Tasks

## STATUS

- Current phase: Phase 7 (Implementation)
- Active milestone: M1
- Approvals:
  - Phase 0 (Brief): 2026-12-11
  - Phase 1 (Requirements): 2026-12-11
  - Phase 2 (System design): 2026-12-11
  - Phase 3 (Architecture): 2026-12-11
  - Phase 4 (Milestones): 2026-12-11
  - Phase 5 (Module design, M1): 2026-12-11
  - Phase 6 (Tests, M1): 2026-12-11

## MILESTONES

### M1: Walking skeleton (host, move, and wait)

- Goal: Wire Dungeon Catalog, World State, Rules Engine, Network Session, and Game View into one end-to-end path with the headless test runner green. A host starts a single-player session, spawns at the Floor 1 entrance, moves or waits, and sees each authoritative outcome.
- Delivers: SYS-1 (host session and single-player spawn), SYS-2, SYS-4, SYS-24 (Floor 1 layout and entrance contents), SYS-28, SYS-29 (host-only resolution for one peer)
- Components: Dungeon Catalog, World State, Rules Engine, Network Session, Game View
- Done when: With no session running, the host starts a session and the character appears on the Floor 1 entrance tile at 20/20; a click on a reachable tile moves exactly 1 tile and ends the turn; a blocked click shows "No reachable path." with no turn; Wait passes one turn; and `godot-final-project/run_tests.sh` exits 0 with the new unit, integration, and system tests.

### M2: Multiplayer sessions and floor turns

- Goal: One host and up to three joiners share the same dungeon, players on one floor take turns in order, and leaving or dropping removes only that player.
- Delivers: SYS-1 (join, full session, and unreachable host), SYS-12 (single-floor turn order, hold toggle, and refusal slice), SYS-13, SYS-26, SYS-29 (same authoritative outcome on every peer), SYS-27 (mouse session, hold, and leave controls)
- Components: Network Session, Rules Engine, World State, Game View
- Done when: A host and three joiners on localhost share one dungeon and all see every character; a fifth join shows "Session is full (4/4 players)."; joining with no host shows "Could not reach host." within 5 seconds; a completed action on the shared floor passes the turn in slot order, Hold Time does not end a turn, an action while held shows "Time is held.", and an action out of turn shows "Not your turn."; a leaving or dropped player is removed within 2 seconds while the rest continue; the host leaving ends the session for everyone; and every peer shows the same unchanged tile after a refused move through a Solid crate.

### M3: Actions and carried objects

- Goal: Players attack adjacent creatures, carry and drop up to four objects, throw objects with landing effects, and inspect anything, while the view draws distinct shapes and health numbers.
- Delivers: SYS-3, SYS-5, SYS-6, SYS-7, SYS-25 (distinct shapes for basic kinds and numeric health), SYS-27 (mouse attack, pick up, drop, throw, cancel, and inspect controls)
- Components: Game View, Network Session, Rules Engine, World State, Dungeon Catalog
- Done when: A slime dies in one 3-damage hit and an armored brute drops to 5/8; a creature turn damages an adjacent player; pick up and drop respect Fixed and the 4-object limit; a throw lands on the first blocking tile, transfers its tags, and enforces range and cancel; inspection shows names, health, and the exact tag lines; and the view shows distinct shapes and numeric health.

### M4: The five-floor dungeon (stairs, goal, respawn, and reset)

- Goal: Complete the fixed five-floor dungeon, move between floors in one action, show the current floor, respawn dead players, and let the host reset everything.
- Delivers: SYS-8, SYS-9, SYS-10, SYS-11, SYS-24 (Floors 2-5 layouts, starting contents, stair pairings, and goal; completion of the five-floor dungeon)
- Components: Dungeon Catalog, Rules Engine, World State, Game View
- Done when: Floors 1-5 match their fixed sizes and starting contents; moving onto the stairs sends the character to the paired tile on the next or previous floor in the same move; the status area shows "Floor 3/5"; stepping onto the Floor 5 goal shows the victory message to every player while play continues; a player at 0 health respawns on the Floor 1 entrance at 20/20 while other players keep their floor, health, and carried objects; and a host reset restores all five floors, clears the victory message, and refuses joining players with "Only the host can reset the dungeon."

### M5: Structural tags, fire, water, and cold

- Goal: Resolve the first tag families end to end, finish per-floor turns and holding time across the full dungeon, and keep the reaction chain finite.
- Delivers: SYS-12 (per-floor independence across Floors 1-5, hold freezes turns and ticks, and floors without players never advance; completion), SYS-14, SYS-15, SYS-16, SYS-17, SYS-25 (Burning, Wet, and Frozen cues)
- Components: Rules Engine, World State, Game View, Dungeon Catalog
- Done when: A held floor performs no turns or ticks while another floor continues, a floor without players never advances, and releasing the hold resumes the tick; Solid, Fixed, Fragile, Heavy, and Edible behave as specified and fixing resin adds Fixed; Burning spreads to Flammable objects, damages actors each tick, and is stopped by Wet; Cold freezes Wet targets; Frozen actors skip turns and break in one hit, melt next to fire, or thaw after 3 turns; and the 2x2 Burning and Wet crate chain removes each tag at most once, completes, and accepts the next action.

### M6: Electricity, acid, and explosives

- Goal: Complete the remaining environmental hazards and prove their reaction chains are finite and repeatable.
- Delivers: SYS-18, SYS-19, SYS-20, SYS-25 (Corroded cue), SYS-30 (deterministic electricity, acid, and explosive chain slice)
- Components: Rules Engine, World State, Game View, Dungeon Catalog
- Done when: A spark damages every connected Conductive entity once and passes through a Wet crate; an acid source adds Corroded and Corroded strips Fixed and Solid for Fragile; an Explosive detonates once and chains to adjacent Explosives; the Corroded drip cue is visible; and repeating the same hazard action from the same starting state produces identical tags, health, and positions.

### M7: Sticky, sweet, petrified, and final interface

- Goal: Finish the remaining creature and trap tags, expose every action with the mouse alone, and prove the full deterministic reaction suite.
- Delivers: SYS-21, SYS-22, SYS-23, SYS-25 (every kind's distinct shape and numeric health plus all seven state tag cues; completion), SYS-27 (mouse-only access to every action and optional key shortcuts; completion), SYS-30 (full deterministic reaction check; completion)
- Components: Game View, Rules Engine, World State, Dungeon Catalog, Network Session
- Done when: Sticky holds actors until washed with Wet; hungry creatures chase and bite Sweet targets before players; Petrified statues stop acting, block movement, and can be pushed; every object, creature, and tile kind has a distinct silhouette and color with numeric health; all seven state tag cues are visually distinct; every listed action completes with the mouse alone, including reset and leave; the same 2x2 Burning and Wet action produces identical tags, health, and positions on two runs; and the full headless suite passes.

## HANDOVER

- Stopped at: Phase 7 (Implementation) for M1 complete on 2026-12-11. All 13 tasks are committed, full verification passes with 83 tests and zero errors or failures, and a fresh implementation reviewer returned PASS with no findings.
- Next step: User reviews the M1 implementation and approves it at the Phase 7 gate. Do not record M1 approval or start M2 until the user signs off.

## TASK LIST

- [x] T-1: Add Dungeon Catalog types and the fixed Floor 1 definition
  - Milestone: M1
  - Component: Dungeon Catalog
  - Unit tests: DungeonCatalog: get_floor_one returns a 16 by 12 floor with the entrance at (2, 9) and stairs down at (14, 10); DungeonCatalog: get_floor_one includes every Floor 1 object, creature, health value, and starting tag; DungeonCatalog: get_floor_one places every spawn on a walkable tile inside the grid; DungeonCatalog: get_floor_one returns independent definitions on repeated calls; FloorDefinition: is_inside rejects negative and size-edge coordinates; FloorDefinition: is_floor_tile accepts floor and stairs tiles and rejects walls and outside positions
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-2: Add World State seeding and tile queries
  - Milestone: M1
  - Component: World State
  - Unit tests: WorldState: seed_floor creates one object entity per object spawn with its health and tags; WorldState: seed_floor creates one creature entity per creature spawn; WorldState: seed_floor starts the floor turn count at zero; WorldState: seed_floor replaces an existing floor with a fresh entity set and turn count; WorldState: get_entities_at returns every entity on one tile and an empty array for an empty tile
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-3: Add World State character spawn and character lookup
  - Milestone: M1
  - Component: World State
  - Unit tests: WorldState: add_character places the slot character at the entrance with full health; WorldState: add_character assigns player_<slot> ids and the owner slot; WorldState: get_character returns the character for a slot and null for an unknown slot; WorldState: get_snapshot includes characters with category CHARACTER
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-4: Add World State snapshot copying, position updates, and the turn counter
  - Milestone: M1
  - Component: World State
  - Unit tests: WorldState: get_snapshot deep-copies entities so a later move does not alter the returned snapshot; WorldState: get_snapshot returns an empty floor list before any floor is seeded; WorldState: move_entity updates the entity position and leaves other entities unchanged; WorldState: complete_turn increments the floor turn count without changing positions or health
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-5: Add Rules Engine session admission
  - Milestone: M1
  - Component: Rules Engine
  - Unit tests: RulesEngine: admit_player seeds Floor 1 and spawns the host at the entrance with 20/20 health; RulesEngine: admit_player returns an accepted outcome with the authoritative snapshot; RulesEngine: admit_player does not end a turn; RulesEngine: the first admission uses the Floor 1 entrance from the catalog
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-6: Add Rules Engine one-tile movement for reachable targets
  - Milestone: M1
  - Component: Rules Engine
  - Unit tests: RulesEngine: a reachable target three tiles away moves the character exactly one tile and ends the turn; RulesEngine: a target due east moves the character east; RulesEngine: a click on an adjacent empty tile moves one tile; RulesEngine: a target that holds only a non-Solid object accepts the move; RulesEngine: equal-length routes choose the northern first step
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-7: Add Rules Engine movement refusals for blocked and unreachable targets
  - Milestone: M1
  - Component: Rules Engine
  - Unit tests: RulesEngine: a target on a wall returns "No reachable path." and no turn; RulesEngine: a target outside the floor returns "No reachable path." and no turn; RulesEngine: a target holding a Solid crate returns "No reachable path." and no turn; RulesEngine: a target holding a creature returns "No reachable path." and no turn; RulesEngine: the character's own tile returns "No reachable path." and no turn; RulesEngine: a target enclosed by blocking entities returns "No reachable path." and no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-8: Add Rules Engine wait resolution
  - Milestone: M1
  - Component: Rules Engine
  - Unit tests: RulesEngine: request_wait keeps the character on its tile and ends the turn; RulesEngine: request_wait increments the floor turn count; RulesEngine: request_wait returns an accepted outcome with the authoritative snapshot; RulesEngine: a wait request for a slot with no character returns a refused outcome and no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-9: Add Network Session host role and host admission
  - Milestone: M1
  - Component: Network Session
  - Unit tests: NetworkSession: host_session starts a host session in slot 1; NetworkSession: host_session queues the host spawn outcome; NetworkSession: host_session returns an ok result; NetworkSession: hosting twice does not spawn a second character; NetworkSession: get_role is NONE before hosting and HOST after hosting
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-10: Add Network Session intent delivery and update polling
  - Milestone: M1
  - Component: Network Session
  - Unit tests: NetworkSession: send_move delivers the move to Rules Engine and queues its outcome; NetworkSession: send_move returns false and delivers nothing without a host session; NetworkSession: send_wait delivers the wait and queues its outcome; NetworkSession: poll_updates returns queued outcomes in order and clears the queue; NetworkSession: poll_updates returns an empty array when nothing is queued; NetworkSession: get_local_slot is 0 before hosting and 1 after hosting
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-11: Add Game View title flow and spawn display
  - Milestone: M1
  - Component: Game View
  - Unit tests: GameView: construction reads the Floor 1 layout and starts on the title screen with no snapshot; GameView: host_session switches to the session screen and applies the spawn outcome; GameView: host_session exposes the local character at the entrance with 20/20 health; GameView: get_local_character returns the host character after hosting and null before
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-12: Add Game View click mapping and move display
  - Milestone: M1
  - Component: Game View
  - Unit tests: GameView: get_tile_at maps the map origin to the wall tile (0, 0); GameView: get_tile_at returns INVALID_TILE for positions outside the map; GameView: handle_map_click on a reachable tile sends a move, applies the outcome, clears the message, and leaves other entities unchanged; GameView: handle_map_click outside the map sends no intent and leaves the character in place; GameView: a map click before hosting sends no intent and keeps the title screen
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-13: Add Game View refusal display, Wait control, and Floor 1 drawing
  - Milestone: M1
  - Component: Game View
  - Unit tests: GameView: a blocked click shows "No reachable path." and does not end the turn; GameView: handle_wait_pressed sends a wait and applies the outcome; GameView: Wait before hosting sends no intent and keeps the title screen; GameView: get_render_state exposes the Floor 1 layout and every entity in the latest snapshot; GameView: get_render_state has no snapshot before hosting; GameView: the main scene boots on the title screen with the Host Session control available
  - Done when: listed unit tests pass, the M1 integration and system tests pass, godot-final-project/run_tests.sh exits 0, and all previously passing tests still pass
