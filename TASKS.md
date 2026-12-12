# Tasks

## STATUS

- Current phase: Milestone Execution (V4)
- Active milestone: M6
- Approvals:
  - Phase 0 (Brief): 2026-12-11
  - Phase 1 (Requirements): 2026-12-11
  - Phase 2 (System design): 2026-12-11
  - Phase 3 (Architecture): 2026-12-11
  - Phase 4 (Milestones): 2026-12-11
  - Phase 5 (Module design, M1): 2026-12-11
  - Phase 6 (Tests, M1): 2026-12-11
  - Phase 7 (Implementation, M1): 2026-12-11
  - Phase 5 (Module design, M2): 2026-12-11
  - Phase 6 (Tests, M2): 2026-12-11
  - Phase 7 (Implementation, M2): 2026-12-11
  - Phase 5 (Module design, M3): 2026-12-12
  - Phase 6 (Tests, M3): 2026-12-12
  - Phase 7 (Implementation, M3): 2026-12-12
  - M4 (Milestone Execution + Adversarial Verification): 2026-12-12
  - M5 (Milestone Execution + Adversarial Verification): 2026-12-12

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
- Delivers: SYS-18 (including Wet-granted Conductive cleanup when Wet ends on non-metal entities), SYS-19, SYS-20, SYS-25 (Corroded cue), SYS-30 (deterministic electricity, acid, and explosive chain slice)
- Components: Rules Engine, World State, Game View, Dungeon Catalog
- Done when: A spark damages every connected Conductive entity once and passes through a Wet crate (and losing Wet clears Wet-granted Conductive on non-metal entities); an acid source adds Corroded and Corroded strips Fixed and Solid for Fragile; an Explosive detonates once and chains to adjacent Explosives; the Corroded drip cue is visible; and repeating the same hazard action from the same starting state produces identical tags, health, and positions.

### M7: Sticky, sweet, petrified, and final interface

- Goal: Finish the remaining creature and trap tags, expose every action with the mouse alone, and prove the full deterministic reaction suite.
- Delivers: SYS-21, SYS-22, SYS-23 (adjacent-only statue push), SYS-25 (every kind's distinct shape and numeric health, stacked-entity readability, plus all seven state tag cues; completion), SYS-27 (hover-to-inspect all entities + special source notes, mouse-only Backspace/Clear keypad buttons, target-mode and selected-item visual cues, and optional key shortcuts; completion), SYS-30 (full deterministic reaction check; completion)
- Components: Game View, Rules Engine, World State, Dungeon Catalog, Network Session
- Done when: Sticky holds actors until washed with Wet; hungry creatures chase and bite Sweet targets before players; Petrified statues stop acting, block movement, and can be pushed; every object, creature, and tile kind has a distinct silhouette and color with numeric health; all seven state tag cues are visually distinct; every listed action completes with the mouse alone, including reset and leave; the same 2x2 Burning and Wet action produces identical tags, health, and positions on two runs; and the full headless suite passes.

## HANDOVER

- Stopped at: M5 complete + **Stage 1 (Upstream Spec & Sandbox Alignment)** complete on 2026-12-12 (`eb9013c0`, `390/390` tests passing across 20 suites, 0 orphans, `bash godot-final-project/verify.sh` green).
  - Completed Stage 1 decisions locked into `README.md`, `AGENTS.md`, `REQUIREMENTS.md`, `SYSTEM.md`, `ARCHITECTURE.md`, `TASKS.md`, `dungeon_catalog.gd`, `rules_engine.gd`, and tests:
    - Sandbox-first rule: the five-floor dungeon is a **sandbox test map, not a puzzle game** — design mechanics that make physical sense in a real sandbox rather than bending rules to satisfy a puzzle.
    - `1C` Throws: applicator containers (`water_flask`, `frost_flask`, `acid_vial`, `fixing_resin`, `honey_jar`, `petrify_flask`) deal 0 impact damage, apply only their payload tag(s), and break on impact; physical objects deal 3 impact damage (friendly fire allowed), land intact, and do not copy structural tags (only a `Burning` `torch` transfers `Burning`).
    - `2A` Terrain fixtures (`campfire`, `water_puddle`, `acid_pool`, `frost_vent`, `honey_spill`, `spark_crystal`) carry `Fixed`.
    - `3A` Floor fixes: Floor 2 dividing wall sealed at `x = 6` except `metal_door` at `(6,5)`, Floor 2 `spark_crystal` moved to `(10,2)` (1-tile gap from `metal_grate`s), Floor 4 `sweetcake` moved to `(2,5)`.
    - `4A` (`Wet` → `Conductive` cleanup on non-metal entities queued in M6), `5` (hover-to-inspect all entities + special source notes queued in M7), `6A` (`acid_slime` stays without `Acidic`; `Petrified` statue push requires orthogonal adjacency), `7B` (leaving/disconnected players keep removing carried items).
- Next step (**Stage 2 — Narrow Foundational Audit before M6**, then **Stage 3 — M6 & M7**, then **Stage 4 — Post-M7 Outcome Audit**):
  1. **Stage 2 (Immediate next task — before M6)**: Audit and fix only the M1–M3 foundations that M6–M7 will not naturally revisit:
     - **Real ENet lifecycle** (`enet_transport.gd`, `network_session.gd`, `session_codec.gd`): write a real localhost ENet integration suite (not `FakeTransport`) and fix known real-ENet defects:
       - `EnetTransport.poll()` currently calls `_connection.service(0)` only once per frame instead of looping until `EVENT_NONE`.
       - `NetworkSession.leave_session()` broadcasts `host_ended` / sends `leave` and immediately calls `EnetTransport.close()` -> `_connection.destroy()` without graceful `peer_disconnect()` or delivery flush.
       - Rejecting a 5th player in `_handle_join()` never disconnects that peer from ENet, leaking a connection slot in `_peers_by_id` / ENet until timeout.
       - `_check_deadlines()` checks silent clients on host, but clients have no host-drop timeout.
     - **M1–M3 core invariants** (`world_state.gd`, `rules_engine.gd` M1–M3 core paths): audit for authority leaks, state mutation bugs, turn/hold/respawn edge cases, and split readiness (`rules_engine.gd` ~800 lines, `game_view.gd` ~820 lines) before M6 adds more logic.
  2. **Stage 3 — Execute M6 & M7 under V4** (`bash godot-final-project/verify.sh`):
     - **M6** (`Electricity, acid, and explosives`): keep hazard rules in `tag_reaction_resolver.gd`; include `4A` (`Wet` adds `Conductive`, losing `Wet` clears `Wet`-granted `Conductive` on non-metal entities) and `1C`/`6A` (`acid_vial` breaks with 0 impact damage; `acid_slime` has no `Acidic`).
     - **M7** (`Sticky, sweet, petrified, and final interface`): fold all deferred M1–M3 UI/UX fixes into the single M7 UI pass alongside `SYS-25` & `SYS-27` completion:
       - **Hover-to-inspect** (`SYS-7`, `SYS-27`): hovering any floor tile or carried item inspects **all entities there** (objects, creatures, and characters) plus 1-line behavior notes for tagless special sources (`spark_crystal`, `fixing_resin`, `petrify_flask`); reserve left-click and right-click for interactions.
       - **Mouse-only keypad**: add visible `Backspace` and `Clear` buttons to `_build_keypad()` in `game_view.gd` (methods already exist and are unit-tested, but buttons were never built).
       - **Visual clarity**: add on-screen indicators for active target mode (`Attack` / `Pick Up` / `Throw`) and selected carried item, and fix stacked-entity & HP-label overlap in `game_view_renderer.gd`.
       - **Adjacent-only statue push** (`SYS-23`).
  3. **Stage 4 — Full Outcome Audit + Real Two-Window Playtest (once, right after M7)**:
     - Live two-window mouse-only playtest of `main.tscn` over real localhost UDP 7777 across Floors 1–5.
     - One fresh-context adversarial pass over the complete 7-milestone codebase.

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

- [x] T-14: Add World State turn position and hold flags
  - Milestone: M2
  - Component: World State
  - Unit tests: WorldState: seed_floor starts the turn slot at 0 and leaves every hold flag empty; WorldState: set_turn_slot records the approved slot and 0 clears it; WorldState: toggle_hold adds a slot and a second toggle removes it; WorldState: is_floor_held is false with no holds and true while at least one slot holds; WorldState: an unknown floor makes get_turn_slot return 0 and is_floor_held return false
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-15: Add World State slot queries and character removal
  - Milestone: M2
  - Component: World State
  - Unit tests: WorldState: add_character does not set the floor turn slot; WorldState: get_character_slots_on_floor returns the slots in ascending order; WorldState: get_character_slots_on_floor returns an empty array for a floor with no characters and for an unknown floor; WorldState: remove_character removes the character and leaves other characters and entities unchanged; WorldState: remove_character clears the removed slot's hold flag and leaves the turn slot unchanged
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-16: Add World State turn and hold data to snapshots
  - Milestone: M2
  - Component: World State
  - Unit tests: WorldState: get_snapshot includes the floor turn slot and held slots; WorldState: get_snapshot deep-copies held slots so a later toggle does not alter the returned snapshot; WorldState: complete_turn increments the floor turn count without changing the turn slot, positions, or health
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-17: Add Rules Engine multiplayer admission
  - Milestone: M2
  - Component: Rules Engine
  - Unit tests: RulesEngine: admit_player for slot 2 spawns a second character at the entrance with 20/20 health and no turn; RulesEngine: admit_player preserves the current turn slot when another player is active; RulesEngine: admit_player sets the turn slot to the first player slot when no turn is active; RulesEngine: admitting the same slot twice keeps one character; RulesEngine: the snapshot after a second admission includes both characters
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-18: Add Rules Engine turn gating for move and wait
  - Milestone: M2
  - Component: Rules Engine
  - Unit tests: RulesEngine: a move by the current actor moves one tile and passes the turn to the next slot; RulesEngine: turn order wraps from the highest active slot to the lowest; RulesEngine: a move by an out-of-turn slot returns "Not your turn." with no move and no turn; RulesEngine: a wait by an out-of-turn slot returns "Not your turn." with no turn; RulesEngine: a wait by the current actor keeps the tile and passes the turn; RulesEngine: a move or wait by the only player on the floor leaves the turn slot on that same slot
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-19: Add Rules Engine hold toggle
  - Milestone: M2
  - Component: Rules Engine
  - Unit tests: RulesEngine: toggle_hold holds time, returns an accepted outcome, and does not end a turn; RulesEngine: a second toggle releases the hold; RulesEngine: a player who is not the current actor can toggle hold; RulesEngine: two players can hold the same floor, and releasing one leaves the floor held; RulesEngine: toggle_hold for a slot with no character is refused without a turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-20: Add Rules Engine hold gating for actions
  - Milestone: M2
  - Component: Rules Engine
  - Unit tests: RulesEngine: a move on a held floor returns "Time is held." with no move and no turn; RulesEngine: a wait on a held floor returns "Time is held." with no turn; RulesEngine: hold gating is checked before turn order, so an out-of-turn move on a held floor returns "Time is held."
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-21: Add Rules Engine outcome message addressing
  - Milestone: M2
  - Component: Rules Engine
  - Unit tests: RulesEngine: a refusal outcome addresses its message to the acting slot; RulesEngine: an accepted outcome has no message and no addressee; RulesEngine: a request from a slot with no character has an empty message and no addressee
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-22: Add Rules Engine player removal and turn repair
  - Milestone: M2
  - Component: Rules Engine
  - Unit tests: RulesEngine: remove_player removes the character and does not end a turn; RulesEngine: remove_player of the current actor passes the turn to the next slot; RulesEngine: remove_player of a non-current actor leaves the turn slot unchanged; RulesEngine: remove_player clears only the removed player's hold flag; RulesEngine: remove_player of the last player leaves the turn slot at 0; RulesEngine: remove_player repairs a cleared turn slot to the lowest remaining slot
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-23: Add Network Session transport seam and wire codec
  - Milestone: M2
  - Component: Network Session
  - Unit tests: SessionCodec: an outcome round trip preserves the snapshot, tags, turn slot, held slots, and message addressee; SessionCodec: malformed bytes do not produce a message; EnetTransport: a host and a client exchange a packet on localhost UDP 7777; EnetTransport: close releases the port for a later host; SessionClock: now_msec returns a nondecreasing millisecond value
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-24: Add Network Session host and join controls
  - Milestone: M2
  - Component: Network Session
  - Unit tests: NetworkSession: host_session opens a session in slot 1 and admits the host; NetworkSession: host_session with a transport that cannot open returns "Could not start session." and keeps the role NONE; NetworkSession: hosting twice does not admit a second character; NetworkSession: join_session with a blank address uses localhost; NetworkSession: join_session with a malformed address returns "Enter a valid address." and opens no connection; NetworkSession: join_session with a valid IPv4 address starts a connection attempt
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-25: Add Network Session slot assignment and join outcomes
  - Milestone: M2
  - Component: Network Session
  - Unit tests: NetworkSession: a welcome assigns the client slot and changes the role to CLIENT; NetworkSession: a fifth player receives "Session is full (4/4 players)." and the four characters stay unchanged; NetworkSession: a join with no host answer produces "Could not reach host." after 5000 milliseconds; NetworkSession: the host admits a joiner at the entrance and broadcasts the admission outcome to every peer; NetworkSession: get_connection_status reports IDLE, CONNECTING, and CONNECTED over a join
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-26: Add Network Session intent forwarding and outcome broadcast
  - Milestone: M2
  - Component: Network Session
  - Unit tests: NetworkSession: a client move intent reaches the host and resolves for the sender's assigned slot; NetworkSession: the host toggles hold, queues the outcome, and broadcasts it; NetworkSession: a client hold intent reaches the host and resolves for the sender's assigned slot; NetworkSession: the host broadcasts one authoritative outcome to every peer; NetworkSession: a client receives outcomes queued for its local slot; NetworkSession: a refusal message is blanked for peers other than the addressed slot; NetworkSession: an intent from a peer with no assigned slot is ignored; NetworkSession: poll_updates returns an empty array when nothing is queued
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-27: Add Network Session leave, drop, and host end
  - Milestone: M2
  - Component: Network Session
  - Unit tests: NetworkSession: a client silent for 2000 milliseconds is dropped and its character is removed; NetworkSession: a client heartbeat keeps it connected past 2000 milliseconds; NetworkSession: leave_session as a client sends the leave and resets the local role; NetworkSession: leave_session as the host sends "Session ended by host." to every client and resets the role; NetworkSession: leave_session with no session returns ok without changing the role; NetworkSession: leave_session while connecting closes the attempt and returns the role to NONE; NetworkSession: send_move, send_wait, and send_toggle_hold return false without a session
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-28: Add Game View title and join controls
  - Milestone: M2
  - Component: Game View
  - Unit tests: GameView: construction reads the Floor 1 layout and starts on the title screen with no snapshot; GameView: the title screen offers Host Session, Join Session, and the address keypad; GameView: join_session with a blank address starts a localhost join and stays on the title screen; GameView: join_session with a malformed address shows "Enter a valid address."
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-29: Add Game View address keypad
  - Milestone: M2
  - Component: Game View
  - Unit tests: GameView: get_address_text returns the current join address text; GameView: append_address_text accepts digits and dots and ignores other characters; GameView: append_address_text stops at 15 characters; GameView: backspace_address and clear_address edit the address field
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-30: Add Game View host and join notices
  - Milestone: M2
  - Component: Game View
  - Unit tests: GameView: host_session switches to the session screen and applies the spawn outcome; GameView: host_session failure shows "Could not start session." and stays on the title screen; GameView: a JOINED notice switches to the session screen and applies the queued snapshot; GameView: a JOIN_REFUSED notice keeps the title screen and shows "Session is full (4/4 players)."; GameView: a SESSION_ENDED notice returns to the title screen with "Session ended by host." and clears the snapshot
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-31: Add Game View leave and multiplayer display
  - Milestone: M2
  - Component: Game View
  - Unit tests: GameView: leave_session returns to the title screen and clears the snapshot and health text; GameView: get_render_state exposes every joined character in the latest snapshot; GameView: poll_session applies queued outcomes and notices in one call; GameView: map clicks and Wait before joining send no intent and keep the title screen; GameView: the main scene boots on the title screen with Host Session and Join Session available
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-32: Add Game View hold control and hold status
  - Milestone: M2
  - Component: Game View
  - Unit tests: GameView: handle_hold_pressed sends a hold toggle and applies the outcome; GameView: get_hold_button_text changes from "Hold Time" to "Release Time" while the local player holds; GameView: get_status_text appends " - Time held" while any player on the floor holds; GameView: a move on a held floor shows "Time is held." and leaves the character in place
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-33: Add Game View turn status and refusal display
  - Milestone: M2
  - Component: Game View
  - Unit tests: GameView: get_status_text reports "Your turn" for the current actor; GameView: get_status_text reports "Waiting for turn" for a player outside the turn; GameView: a move out of turn shows "Not your turn." and leaves the character in place
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-34: Add Dungeon Catalog object names and tag explanation lines
  - Milestone: M3
  - Component: Dungeon Catalog
  - Unit tests: DungeonCatalog: get_kind_name returns the display name for every Floor 1 object kind; DungeonCatalog: get_kind_name returns "Wooden crate" and "Water puddle"; DungeonCatalog: get_tag_explanation returns the exact line for Solid; DungeonCatalog: get_tag_explanation returns the exact line for Wet; DungeonCatalog: every starter tag has one exact explanation line
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-35: Add World State carried objects and entity lookup
  - Milestone: M3
  - Component: World State
  - Unit tests: WorldState: seed_floor starts every object with carrier_slot -1; WorldState: attach_object marks the object carried, moves it to the character's tile, and get_carried_objects returns it; WorldState: get_carried_objects returns carried objects in entity order and an empty array when nothing is carried; WorldState: get_entities_at omits a carried object; WorldState: move_entity moves the character and every object it carries; WorldState: get_snapshot copies carrier_slot and a later attach does not alter the snapshot
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-36: Add World State damage, removal, and tag changes
  - Milestone: M3
  - Component: World State
  - Unit tests: WorldState: get_entity returns the entity for an id and null for an unknown id; WorldState: detach_object clears the carrier and places the object on the target tile; WorldState: damage_entity lowers health and clamps at zero; WorldState: remove_entity removes an object or creature and leaves other entities unchanged; WorldState: add_tag appends a missing tag once and keeps tag order; WorldState: remove_character removes the character's carried objects with it
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-37: Add Rules Engine attack resolution
  - Milestone: M3
  - Component: Rules Engine
  - Unit tests: RulesEngine: an adjacent slime at 3/3 takes 3 damage and is removed in one attack; RulesEngine: an adjacent armored brute at 8/8 drops to 5/8 and stays on its tile; RulesEngine: an attack keeps the attacker on its tile and ends the turn; RulesEngine: an attack on an empty tile or a tile more than one tile away returns "No target in range." with no turn; RulesEngine: an attack on an adjacent tile holding only an object returns "No target in range." with no damage and no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-38: Add Rules Engine creature phases
  - Milestone: M3
  - Component: Rules Engine
  - Unit tests: RulesEngine: after the highest player slot acts, an adjacent slime deals 1 damage to the player; RulesEngine: the creature phase chooses the lowest adjacent player slot when two players are adjacent; RulesEngine: a creature with no adjacent player attacks nothing; RulesEngine: a mid-round player action passes to the next player without a creature turn; RulesEngine: creatures act in fixed entity order and the turn returns to the lowest player slot; RulesEngine: a held floor performs no creature turns
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-39: Add Rules Engine pick up
  - Milestone: M3
  - Component: Rules Engine
  - Unit tests: RulesEngine: picking up a non-Fixed torch on the character's tile carries it and ends the turn; RulesEngine: picking up a non-Fixed crate on an orthogonally adjacent tile carries it and ends the turn; RulesEngine: picking up a Fixed object returns "Object is fixed in place." with no turn; RulesEngine: picking up a fifth object returns "Carry limit reached (4 objects)." with no turn; RulesEngine: picking up an object that is neither on the character's tile nor adjacent is refused with no message and no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-40: Add Rules Engine drop and object lookup refusals
  - Milestone: M3
  - Component: Rules Engine
  - Unit tests: RulesEngine: dropping a carried object places it on the character's tile, clears the carry, and ends the turn; RulesEngine: dropping an object onto a tile holding another object leaves both on that tile; RulesEngine: dropping an object the slot does not carry is refused with no message and no turn; RulesEngine: an unknown object id is refused with no message and no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-41: Add Rules Engine throw flight and landing effects
  - Milestone: M3
  - Component: Rules Engine
  - Unit tests: RulesEngine: a throw at an empty target four tiles away lands the object on the target tile and ends the turn; RulesEngine: a throw lands on the first tile that holds a Solid object or creature before the target; RulesEngine: a throw landing deals 3 damage to a creature and removes it at zero health; RulesEngine: a throw landing gives every entity on the tile each tag the thrown object carries and the object keeps its tags; RulesEngine: a Heavy object lands no farther than two tiles and closer than a normal object thrown at the same target
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-42: Add Rules Engine throw refusals
  - Milestone: M3
  - Component: Rules Engine
  - Unit tests: RulesEngine: a target seven tiles away returns "Target out of range." with the object still carried and no turn; RulesEngine: a throw at a wall tile is refused with no message, the object still carried, and no turn; RulesEngine: a throw at the character's own tile is refused with no message, the object still carried, and no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-43: Add Network Session M3 action intents
  - Milestone: M3
  - Component: Network Session
  - Unit tests: NetworkSession: a client attack intent reaches the host and resolves for the sender's slot; NetworkSession: a client pick up intent reaches the host and resolves for the sender's slot; NetworkSession: a client drop intent reaches the host and resolves for the sender's slot; NetworkSession: a client throw intent reaches the host and resolves for the sender's slot; NetworkSession: send_attack, send_pick_up, send_drop, and send_throw return false without a session; SessionCodec: an outcome round trip preserves carrier_slot and a carried object
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-44: Add Game View attack and pick-up controls
  - Milestone: M3
  - Component: Game View
  - Unit tests: GameView: handle_attack_pressed opens attack mode and a map click sends an attack for the clicked tile; GameView: an attack that removes a slime shows the updated snapshot with the slime gone; GameView: an attack click returns the target mode to NONE; GameView: a map click outside the map keeps the open attack mode; GameView: handle_pick_up_pressed opens pick-up mode and a map click sends the first non-Fixed object on the tile; GameView: a picked-up object appears in the carried bar under its display name
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-45: Add Game View drop, throw, and cancel controls
  - Milestone: M3
  - Component: Game View
  - Unit tests: GameView: selecting a carried object and pressing Drop sends the drop and clears the bar entry; GameView: Drop with no selected object sends no intent and no turn; GameView: pressing Pick Up while attack mode is open switches to pick-up mode and the next click sends a pick-up intent; GameView: handle_throw_pressed opens throw mode and a map click sends the selected carried object and target tile; GameView: handle_throw_pressed with no selected object opens no mode and sends no intent; GameView: handle_cancel_pressed closes pick-up mode with no intent and no turn; GameView: handle_cancel_pressed closes throw mode and leaves the object carried with no turn
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-46: Add Game View throw landing and right-click cancel
  - Milestone: M3
  - Component: Game View
  - Unit tests: GameView: a throw lands and moves the object from the carried bar to the landing tile; GameView: after a carried object leaves the carry, the selection moves to the first remaining carried object; GameView: a right-click closes throw mode and leaves the object carried with no turn; GameView: a throw beyond range shows "Target out of range." and keeps the object carried
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-47: Add Game View inspector
  - Milestone: M3
  - Component: Game View
  - Unit tests: GameView: handle_right_click lists a wooden crate name, 3/3 health, and the exact Solid and Flammable lines; GameView: handle_right_click lists a moss tuft with its name and no tag lines; GameView: handle_right_click lists two objects on one tile separately; GameView: handle_right_click sends no intent and passes no turn; GameView: handle_right_click on a tile with no objects leaves the inspector empty; GameView: selecting a carried object lists its name, health, and tag lines in the inspector; GameView: after a throw adds a tag to the inspected object, the inspector lists the new tag line
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-48: Add Game View entity visuals and numeric health
  - Milestone: M3
  - Component: Game View
  - Unit tests: GameView: get_entity_visual gives a slime and a wooden crate different shapes and colors; GameView: get_entity_visual covers every Floor 1 object and creature kind plus the armored brute; GameView: get_entity_visual gives the documented neutral visual to an unknown kind; GameView: get_entity_health_text returns "5/8" for a damaged brute and an empty string for a torch
  - Done when: listed unit tests pass and all previously passing tests still pass

- [x] T-49: Complete the five-floor Dungeon Catalog (Floors 1–5 layouts, starting contents, stair pairings, goal, display names, and visuals)
  - Milestone: M4
  - Component: Dungeon Catalog, Game View
  - Done when: Floors 1–5 match their SYS-24 sizes, starting objects/creatures/tags/health, bidirectional stair pairings, and Floor 5 goal; display names and visuals cover every new kind; and `verify.sh` exits 0

- [x] T-50: Extend World State, SessionCodec, and Rules Engine for five-floor seeding and multi-floor operations
  - Milestone: M4
  - Component: World State, Network Session, Rules Engine
  - Done when: session admission seeds all five floors with globally unique entity IDs, multi-floor queries/actions/codec preserve floor state and `victory_reached`, outdated M1 single-floor assertion is scoped to Floor 1, and `verify.sh` exits 0

- [x] T-51: Implement stairs traversal between paired floors and Game View floor switching + status display
  - Milestone: M4
  - Component: World State, Rules Engine, Game View
  - Done when: stepping onto stairs moves the character and carried objects to the paired stairs tile on the next/previous floor in the same move with no bounce-back, repairs source/destination turn slots cleanly, switches Game View's rendered floor and shows `"Floor X/5"`, and `verify.sh` exits 0

- [x] T-52: Implement Floor 5 goal activation and persistent victory banner across all peers
  - Milestone: M4
  - Component: World State, Rules Engine, Network Session, Game View
  - Done when: stepping onto the Floor 5 goal sets `victory_reached` and shows `"Victory! The goal was reached, and the dungeon stays open."` to every peer while play continues and repeat goal visits leave other players unchanged, and `verify.sh` exits 0

- [x] T-53: Implement immediate respawn at the Floor 1 entrance on 0 HP
  - Milestone: M4
  - Component: World State, Rules Engine, Game View
  - Done when: a player reduced to 0 health by creature attack or throw immediately reappears on the Floor 1 entrance at 20/20 health in that same action, can take their next turn on Floor 1, and other players keep their floor, position, health, carried objects, and turns, and `verify.sh` exits 0

- [x] T-54: Implement host-only Reset Dungeon and non-host refusal across Rules Engine, Network Session, and Game View
  - Milestone: M4
  - Component: Rules Engine, Network Session, Game View
  - Done when: only the host sees Reset Dungeon with local confirmation, confirming restores all five floors/creatures/objects/tags and places all players at Floor 1 entrance at 20/20 with no carried objects and victory cleared (re-triggerable), non-host requests are refused with `"Only the host can reset the dungeon."`, and `verify.sh` exits 0

- [x] T-55: Extend World State and SessionCodec for tag removal, healing, timed-effect counters, and Heavy movement cadence
  - Milestone: M5
  - Component: World State, Network Session
  - Done when: `WorldState` supports `remove_tag`, `clear_tags`, `heal_entity`, `set_tag_timer`/`get_tag_timer`/`clear_tag_timer`, and `advance_heavy_step`/`reset_heavy_step`; snapshots and `SessionCodec` round-trip `tag_timers` cleanly; unit tests cover each primitive; and `verify.sh` exits 0

- [x] T-56: Implement structural tags (Fragile, Heavy crush/slow, fixing resin, Edible Eat action) and creature movement
  - Milestone: M5
  - Component: Rules Engine, Network Session, Game View
  - Done when: Fragile entities break in one attack or throw; Heavy objects crush Fragile objects and slow carriers (2 tiles in 3 moves vs 3 tiles in 3 moves); fixing resin applies Fixed on throw or drop; Eat restores 5 HP, consumes the Edible object, refuses at full health with `"Already at full health."`, and is accessible via mouse; non-adjacent creatures step toward the nearest player; outdated M3 creature-position tests are updated; and `verify.sh` exits 0

- [x] T-57: Implement declarative reaction engine, fire/water reactions, and per-action loop guard (SYS-14, SYS-16)
  - Milestone: M5
  - Component: Rules Engine
  - Done when: post-turn environmental ticks resolve in fixed order with a per-action guard; Burning chains across Flammable rows in one action, deals 1 damage to Burning actors per tick, ignites actors sharing a tile with a Burning object, and cancels mutually with Wet on same/adjacent tiles (including the 2x2 Burning/Wet block); water flasks apply Wet on throw/drop and water puddles wet actors on their tile; outdated M2/M3 Burning tests are updated; and `verify.sh` exits 0

- [x] T-58: Implement cold, freezing, melting, thawing, and per-floor tick/hold independence (SYS-12 completion, SYS-17)
  - Milestone: M5
  - Component: Rules Engine
  - Done when: Cold freezes Wet targets (removing Wet, adding Frozen with 3-turn timer) and chills dry targets without freezing; Frozen actors skip turns and break in one hit; Burning melts adjacent/same-tile Frozen into Wet and extinguishes the fire; unmelted Frozen thaws after 3 floor turns; held and empty floors never advance turns or ticks while other floors continue; and `verify.sh` exits 0

- [x] T-59: Extract Game View renderer and implement Burning, Wet, and Frozen cues (SYS-25)
  - Milestone: M5
  - Component: Game View
  - Done when: canvas drawing and visual/cue mapping are extracted from `game_view.gd` into a cohesive renderer module; Burning (orange flame flicker), Wet (blue droplets), and Frozen (cyan ice border) cues are distinct, queryable, and drawn; all HUD controls including Eat fit inside 1280x720 with zero overlap; and `verify.sh` exits 0

- [x] T-60: Complete M5 black-box system, acceptance, and integration test suites
  - Milestone: M5
  - Component: Rules Engine, World State, Network Session, Game View
  - Done when: `test_system_m5.gd`, `test_requirements_m5.gd`, and `test_connections_m5.gd` verify SYS-12, SYS-14, SYS-15, SYS-16, SYS-17, and SYS-25 end-to-end across single-player and multi-peer flows, and `verify.sh` exits 0
