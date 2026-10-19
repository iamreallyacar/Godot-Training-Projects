> Player-facing requirements: [[Features/World]]

Files: `scripts/game/turn_manager.gd`, `scripts/game/game_scene.gd`, `scenes/game/game_scene.tscn`

# Game Scene

- Scene tree: `GameScene` (Node2D) with `TileMapLayer`, `GroundItems` (parent of every ground item), `Characters` (parent of every character), `PauseMenu` and `TurnManager`. Tree order is draw order, so items draw under characters
- `game_scene.gd` sections, in order: Lifecycle & Initialization, Entity Registry & Spawning, Action Pipeline, Turn System & Action Processing, Pathfinding & Collision Checks, Save & Load, Network Sync, Signal Callbacks
- `player` and `npc` nodes no longer exist in the scene. Every entity is spawned from data (see [[Implementation/Characters#Identity]])
- A new world is built from `STARTING_ENTITIES` (the NPC and two item piles); each new player gets `NEW_PLAYER_CHARACTER`
- [ ] Move the starting entities out of code and into data

# Turn System

## Energy and Ticks

- [x] Each tick, a character gains Speed / 100 energy (Speed 100 gives 1, Speed 200 gives 2)
- [x] A character can act once it has 100 energy (`ACTION_ENERGY_THRESHOLD`)
- [x] Acting uses up the 100 energy
- [x] New characters start with full energy and can act right away
- [x] Ticking stops with an error if nobody becomes ready after 5,000 ticks (`MAX_TICK_SEARCH`), e.g. when every character has 0 Speed
- Energy is capped at 100, so every ready character has the same energy. Sorting by energy isn't needed.

## Turn Cycle

- [x] `_start_turn_cycle` runs one cycle at a time, guarded by `is_processing_turn`
- [x] One loop keeps taking steps while any player has an action or a path left, or any NPC is ready. Ticks only advance because a player has something to do
- [x] NPCs that become ready as the player finishes still act before time stops
- [x] An action that arrives while NPCs are finishing their turns is picked up before the lock is released, instead of waiting for the next click
- [x] `_take_step` advances ticks until someone is ready, then lets the first ready character act
- [x] A player with no action uses up their energy without doing anything (they wait a turn)
- [x] `STEP_DELAY` (0.1 s) pauses after each step so movement can be followed by eye. The timer stops while the game is paused

## Turn Order

- [x] `TurnManager.get_ready_characters` sorts players before NPCs, then by registration order
- [x] Registration order is spawn order. Loading a save respawns entities in entity ID order so the order stays the same
- [x] Only characters are registered with the `TurnManager`; ground items never take turns
- [x] All player actions go through `submit_action` (see [[Implementation/Controls#Action pipeline]])
- [x] NPC turns run `NPCController.choose_action()` through the same `_perform_action` (see [[Implementation/NPC AI]])
- [x] `TurnManager.tick_advanced(current_tick)` is emitted every tick; nothing listens to it yet

## Example

Player 1 has Speed 100. Player 2 and NPC 1 have Speed 200.

- Tick 50: Player 2 and NPC 1 reach 100 energy. Player 2 acts first because players go before NPCs, then NPC 1. Both drop to 0.
- Tick 100: all three are ready. Player 1 acts, then Player 2, then NPC 1.

# World Clock

- [ ] A global clock gains energy as if it had Speed 100
- [ ] One hour passes every 100 clock turns (a day is 2,400 clock turns)
- [ ] A Speed 100 character gets 100 turns per hour; a Speed 200 character gets 200
- Known bug: stuck actions are only checked before ticks advance. A faster NPC can still block the player during those ticks, so the failed step lets time pass and the NPC gets an extra turn. Fix it as part of the world clock work.

# Maps

- [x] `TileMapLayer` with 48 x 48 tiles, using a green placeholder tile (`assets/tiles/Placeholder Tile.png`). The 10 x 10 field is stored in the scene
- [x] `_setup_astar` builds the pathfinding grid from the tile map's used rect (see [[Implementation/Controls#Pathfinding]])
- [ ] More than one map, and a way to switch between them
- [ ] Map size, danger and type
- [ ] A map as data instead of a hand-painted scene

# Dungeons

Not started.
