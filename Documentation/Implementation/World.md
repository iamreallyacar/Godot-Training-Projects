> Player-facing requirements: [[Features/World]]

Files: `scripts/game/turn_manager.gd`, `scripts/game/game_scene.gd`, `scenes/game/game_scene.tscn`

# Turn System

- [x] `TRN-1` Ticks only advance because a player has something to do (see Turn Cycle below)
- [x] `TRN-2` Each tick, a character gains Speed / 100 energy (Speed 100 gives 1, Speed 200 gives 2) and can act once it has 100 energy (`ACTION_ENERGY_THRESHOLD`). Acting uses up the 100 energy
- [x] `TRN-3` `TurnManager.get_ready_characters` sorts players before NPCs, then by registration order
- [x] `TRN-4` A player with no action uses up their energy without doing anything
- [x] `TRN-5` `STEP_DELAY` (0.1 s) pauses after each step so movement can be followed by eye. The timer stops while the game is paused
- [ ] `TRN-6` Speed sets energy gain, so each character's turns per clock hour follow from it (see [[Implementation/World#World Clock]])
- [x] `TRN-7` New characters start with full energy and can act right away
- [x] `TRN-8` NPCs that become ready as the player finishes still act before time stops

### Energy and ticks

- Ticking stops with an error if nobody becomes ready after 5,000 ticks (`MAX_TICK_SEARCH`), e.g. when every character has 0 Speed
- Energy is capped at 100, so every ready character has the same energy. Sorting by energy isn't needed

### Turn cycle

- `_start_turn_cycle` runs one cycle at a time, guarded by `is_processing_turn`
- One loop keeps taking steps while any player has an action or a path left, or any NPC is ready
- An action that arrives while NPCs are finishing their turns is picked up before the lock is released, instead of waiting for the next click
- `_take_step` advances ticks until someone is ready, then lets the first ready character act

### Turn order

- Registration order is spawn order. Loading a save respawns entities in entity ID order so the order stays the same
- Only characters are registered with the `TurnManager`; ground items never take turns
- All player actions go through `submit_action` (see [[Implementation/Controls#Action pipeline]])
- NPC turns run `NPCController.choose_action()` through the same `_perform_action` (see [[Implementation/NPC AI]])
- `TurnManager.tick_advanced(current_tick)` is emitted every tick; nothing listens to it yet

### Example

Player 1 has Speed 100. Player 2 and NPC 1 have Speed 200.

- Tick 50: Player 2 and NPC 1 reach 100 energy. Player 2 acts first because players go before NPCs, then NPC 1. Both drop to 0.
- Tick 100: all three are ready. Player 1 acts, then Player 2, then NPC 1.

### Game Scene

- Scene tree: `GameScene` (Node2D) with `TileMapLayer`, `GroundItems` (parent of every ground item), `Characters` (parent of every character), `InventoryWindow`, `PauseMenu` and `TurnManager`. Tree order is draw order, so items draw under characters
- `game_scene.gd` sections, in order: Lifecycle & Initialization, Entity Registry & Spawning, Action Pipeline, Turn System & Action Processing, Pathfinding & Collision Checks, Ground Items, Save & Load, Network Sync, Signal Callbacks
- `player` and `npc` nodes no longer exist in the scene. Every entity is spawned from data (see [[Implementation/Characters#Identity]])
- A new world is built from `STARTING_ENTITIES` (the NPC and two item piles); each new player gets `NEW_PLAYER_CHARACTER`
- [ ] Move the starting entities out of code and into data

# World Clock

- [ ] `CLK-1` A global clock gains energy as if it had Speed 100; one hour passes every 100 clock turns (a day is 2,400 clock turns)
- [ ] `CLK-2` A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- [ ] `CLK-3` The clock runs across all maps as long as any player is acting
- [ ] `CLK-4` Stuck player actions are dropped before ticks advance, and a blocked step never lets time pass
- Known bug: stuck actions are only checked before ticks advance. A faster NPC can still block the player during those ticks, so the failed step lets time pass and the NPC gets an extra turn. Fix it as part of the world clock work (`CLK-4`).

# Weekly Cycle

- [ ] `WKC-1` Dead NPCs with a role in non-player settlements are replaced at the start of each week
- [ ] `WKC-2` Exploration teams return to base at the end of each week
- [ ] `WKC-3` Humiliation drops by 1 every week
- [ ] `WKC-4` Wild and random maps not owned by players or established towns reset completely
- [ ] `WKC-5` Temporary hostility from attacking a Friendly NPC may reset
- [ ] `WKC-6` Companion respawn timers run for 7 days from death, independent of the week reset

# Maps

- [x] `MAP-1` `TileMapLayer` with 48 x 48 tiles, using a green placeholder tile (`assets/tiles/Placeholder Tile.png`). The 10 x 10 field is stored in the scene
- [x] `_setup_astar` builds the pathfinding grid from the tile map's used rect (see [[Implementation/Controls#Pathfinding]])
- [x] `MAP-2` The placeholder field is square
- [ ] `MAP-3` Map danger
- [ ] `MAP-4` Map type
- [ ] More than one map, and a way to switch between them
- [ ] A map as data instead of a hand-painted scene

# Dungeons

Not started.

- [ ] `DNG-1` Fixed dungeons
- [ ] `DNG-2` Randomly generated dungeons
