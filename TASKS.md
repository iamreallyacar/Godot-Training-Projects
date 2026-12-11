# Tasks

## STATUS

- Current phase: Phase 5 (Module design)
- Active milestone: M1
- Approvals:
  - Phase 0 (Brief): 2026-12-11
  - Phase 1 (Requirements): 2026-12-11
  - Phase 2 (System design): 2026-12-11
  - Phase 3 (Architecture): 2026-12-11
  - Phase 4 (Milestones): 2026-12-11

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

- Stopped at: Phase 4 (Milestones) approved on 2026-12-11; Phase 5 (Module design) for M1 has not started.
- Next step: Start Phase 5 (Module design) for M1.

## TASK LIST

None yet. Populated during Phase 5 for the active milestone.
