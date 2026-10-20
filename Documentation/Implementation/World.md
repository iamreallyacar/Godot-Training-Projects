> Player-facing requirements: [[Features/World]]

Files: `scripts/game/turn_manager.gd`, `scripts/game/action_system.gd`, `scripts/game/world_clock.gd`, `scripts/game/world/world.gd`, `scripts/game/slots.gd`, `scripts/game/session.gd`, `scripts/game/game_scene.gd`, `scenes/game/game_scene.tscn`

# Turn System

- [x] `TRN-1` Ticks only advance because a player has something to do
- [x] `TRN-2` Each tick, a character gains Speed / 100 energy (Speed 100 gives 1, Speed 200 gives 2) and can act once it has 100 energy (`ACTION_ENERGY_THRESHOLD`). Acting uses up the 100 energy
- [x] `TRN-3` Ready characters act players first, then NPCs, then by registration order
- [x] `TRN-4` A player with no action uses up their energy without doing anything
	- Notes: idle players only use up their energy when they are the only ones ready, which only happens when time has to pass for another player's action. A ready NPC goes first instead, so it can never make an idle player lose their turn, and a single player who is away never lets time pass
- [x] `TRN-5` `ActionSystem/StepTimer` (0.1 s, set in the Inspector) pauses after each step so movement can be followed by eye
- [x] `TRN-6` Speed sets energy gain, so each character's turns per clock hour follow from it (see [[Implementation/World#World Clock]])
- [x] `TRN-7` New characters start with full energy and can act right away
- [x] `TRN-8` NPCs that become ready as the player finishes still act before time stops
- [x] NPC actions go through `Action.is_valid` like players'. An NPC whose chosen action can't happen waits (`WaitAction`) instead, as a deliberate choice a smarter controller can later replace by checking validity itself

### Notes

- Energy is capped at 100, so every ready character has the same energy and no sorting by energy is needed
- Ticking stops with an error if nobody becomes ready after 5,000 ticks, e.g. when every character has 0 Speed
- One turn cycle runs at a time. An action that arrives while NPCs are finishing their turns is picked up before the lock is released, instead of waiting for the next click
- The step pause uses a `Timer` child of `ActionSystem`, not a SceneTree timer, so returning to title frees the timer and a paused cycle never resumes on a freed scene. Loading a save emits `World.cleared`, which raises `_world_generation`; a cycle that wakes up in a newer generation stops, so it never runs on the rebuilt world
- Registration order is spawn order; loading a save respawns entities in entity ID order so it stays the same. Only characters are registered, never ground items
- Player and NPC actions are checked and performed the same way (see [[Implementation/Controls#Action pipeline]]). An NPC's turn still always ends, even if its action finished without using energy, so a stuck NPC can't stay ready forever

### Example

Player 1 has Speed 100. Player 2 and NPC 1 have Speed 200.

- Tick 50: Player 2 and NPC 1 reach 100 energy. Player 2 acts first because players go before NPCs, then NPC 1. Both drop to 0.
- Tick 100: all three are ready. Player 1 acts, then Player 2, then NPC 1.

### Game Scene

- `World` is a Node2D holding one map and everything on it (`TileMapLayer`, `GroundItems`, `Characters`), so a second map later can be a second `World`. The tree order of its containers is draw order: `GroundItems` before `Characters`
- `GameScene` only wires its child nodes together, gives this computer's player controls and a camera, then calls `Session.start()` last, so the first characters spawned already get their controls. Each part only uses the parts below it and reports upward with signals: `World` emits `character_spawned` / `character_removed` / `cleared`; `ActionSystem` keeps the turn order and queued actions in step, and `GameScene` gives new characters their controls. `ActionSystem.world_changed` and `Slots.new_character_added` mark unsaved changes
- Every entity is spawned from data; a new world is built from `STARTING_ENTITIES` and each new player gets `Slots.NEW_PLAYER_CHARACTER` (see [[Implementation/Characters#Identity]])
- [ ] Move the starting entities out of code and into data

# World Clock

- [x] `CLK-1` `WorldClock` (a node in `GameScene`) counts every tick the `TurnManager` advances. It gains energy as if it had Speed 100, so a clock turn is every 100 ticks. One hour passes every 100 clock turns (a day is 2,400 clock turns)
- [x] `CLK-2` A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- [ ] `CLK-3` The clock runs as long as any player is acting (there is one map for now, so one clock)
- [x] `CLK-5` Only maps with a player on them tick
	- Notes: a map is unloaded into saved data when its last player leaves, so frozen maps are simply not in the turn order. No per-map clock is needed
- [ ] `CLK-6` Catch-up ticks for maps that were frozen
- [x] `CLK-7` Weekday, day of the month and month, worked out from the clock; days are numbered 0 (Sunday) to 6 (Saturday) in code
- [x] `CLK-4` Stuck player actions are dropped before ticks advance, and a blocked step never lets time pass
- Notes:
  - `WorldClock` owns `total_ticks`, which is what a save stores. Everything else (clock turns, hour, day) is worked out from it. It emits `clock_turn_passed`, `hour_passed` and `day_passed`. Loading a save sets the time without emitting anything
  - A faster character can still step into a player's next tile while the player recharges. `_end_stuck_player_actions` runs after every step, so the move is dropped (or repathed around) on the tick the tile is taken, before the player's turn and before more time passes. The player keeps the energy they had. Holding the player's next tile was tried and dropped, since it would stop enemies closing in once combat exists

# Weekly Cycle

- [ ] `WKC-1` Dead NPCs with a role in non-player settlements are replaced at the start of each week
- [ ] `WKC-2` Exploration teams return to base at the end of each week
- [ ] `WKC-3` Humiliation drops by 1 every week
- [x] `WKC-4` Generated maps reset completely at the start of each week
	- Notes: a reset map is simply forgotten, so it is generated again on the next entry. The home settlement and the world map have no type, so they never reset
- [ ] `WKC-5` Temporary hostility from attacking a Friendly NPC may reset
- [x] `WKC-7` Delay a due reset until the last player leaves the map
	- Notes: `reset_due` is saved with the map, so a reset still waits after a save and load
- [ ] `WKC-6` Companion respawn timers run for 7 days from death, independent of the week reset

# Maps

- [x] `MAP-1, MAP-2` A square 50 x 50 `TileMapLayer` of 48 x 48 placeholder tiles, in its own map scene
- [ ] `MAP-3` Map danger
- [ ] `MAP-4` Map type
- [x] More than one map loaded at once: `Maps` holds one `World` per loaded map
	- Notes: a `World` is named after its map ID, so its network calls reach the same node on every computer. Each `World` sends updates only to players on its map, and a client only ever has its own player's map
	- Notes: player characters are saved by `Slots` with the map they are on, never inside map data, so loading a save can put them back without loading every map
- [x] A way to switch between maps
- [ ] A map as data instead of a hand-painted scene
- [ ] `MAP-5` Random maps are 50 x 50
- [ ] `MAP-6` NPC settlement sizes from 50 x 50 to 100 x 100
- [ ] `MAP-7` Player settlement grows from 50 x 50 up to 100 x 100
- [ ] `MAP-8` Shared fog of war on generated maps
	- Notes: low priority, the user wants it pushed far back

# World Map

- [x] `WLM-1` A hand-made world map of tiles, each tied to a map type
- [x] `WLM-2` Walking off any map edge places the player on that map's world-map tile
- [x] `WLM-3` A world-map step costs 25 of the mover's own turns
	- Notes: energy can go below zero, so a step worth 25 turns is paid back by waiting. `TurnManager.MAX_TICK_SEARCH` must stay high enough for the slowest character to pay it back
- [x] `WLM-4` Entering a tile generates its random map on first entry and keeps it until the weekly reset
- [ ] `WLM-5` Party members move onto, around and off the world map with their leader
- [ ] `WLM-6` Each player leads a separate party
- [x] `WLM-8` Entry edge matches the direction of approach
- [x] `WLM-9` All world-map tiles are walkable
- [x] `WLM-10` 200 x 200 world map
- [x] `WLM-11` Leaving a map is never blocked, including mid-fight
	- Notes: clicking outside the map walks to the edge first (`MOV-7`); clicking outside again from the edge steps off, so a player never leaves by accident
- [ ] `WLM-12` Tile info: type, owner or settlement name, danger
- [x] `WLM-13` No fog of war on the world map
- [x] `WLM-14` Re-entering without moving uses the edge the player left by
- [x] `WLM-15` Hostiles stay behind when the player leaves
- [ ] `WLM-16` Party members are always moved with their leader
- [x] `WLM-17` The world map ticks while a player is on it
- [x] `WLM-18` One shared map per world-map tile
- [x] `WLM-19` Drop and pick up are refused on the world map
- [ ] `WLM-7` Auto-travel

# Dungeons

Not started.

- [ ] `DNG-1` Fixed dungeons
- [ ] `DNG-2` Randomly generated dungeons
