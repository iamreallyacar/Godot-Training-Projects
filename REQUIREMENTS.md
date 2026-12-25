# Requirements

## Goal
Build **Applied Insanity** V3.0: a deterministic, turn-based 2-player localhost `ENet` multiplayer grid prototype in Godot where a Host (Player 1) and Client (Player 2) move on a shared `30 × 30` tile grid alongside a patrolling NPC, with dedicated-server-ready authority/view separation.

## Non-Goals
- Dedicated server runtime mode, online matchmaking, lobbies, IP/port entry forms, NAT traversal, host migration, or more than 2 players (v3.0 ships localhost `ENet` 2-player Host/Client while keeping a dedicated-server-ready authority/view separation).
- Local `1`/`2` player switching or offline hotseat fallback.
- Startup menus or HUD/UI beyond the minimal top-left role/status label, matching OS window title, and highlight ring on the local player.
- Variable turn speeds, action points, initiative stats, or explicit Wait/End-Turn buttons.
- Static map obstacles, impassable terrain, terrain variety, or procedural map generation (only actor-to-actor tile occupancy blocking is in scope).
- Diagonal (8-directional) movement.
- Movement easing, character/sprite animations, or NPC movement interpolation (only constant-speed linear sliding for players is in scope; the NPC snaps instantly between tiles).
- Hover highlights, tile selection outlines, path previews, or click markers.
- Combat, complex NPC AI/behavior trees, items/inventory, audio, save/load, or final art assets.

## Domain Rules
- **Grid Bounds:** Every actor's logical tile coordinates `(x, y)` are always integers satisfying `0 <= x <= 29` and `0 <= y <= 29` (`64 × 64` px per tile, `[0, 1920] × [0, 1920]` px total).
- **Exclusive Occupancy:** At all times, all actors occupy distinct logical tiles (`tile(P1) != tile(P2)`, `tile(P1) != tile(NPC)`, `tile(P2) != tile(NPC)`).
- **Orthogonal Steps:** Every movement step by any actor has Manhattan distance `1`.
- **Grid Alignment & Linear Slide:** At rest, every actor's visual world position equals its tile center `(x * 64 + 32, y * 64 + 32)`. During a player's `0.20 s` movement step, its visual world position glides monotonically and linearly along the axis-aligned segment to `center(to_tile)` without overshooting or snapping backward.
- **Deterministic Turn Order:** Every active round resolves strictly in the order `Player 1 → Player 2 → NPC`, with each actor taking at most one step per round (at most one player sliding at any time).
- **Idle Pause:** Whenever both Player 1 and Player 2 have empty queues and no player slide is in progress, no actor (including the NPC) changes tile.
- **Blocked-Path Handling:** If a player's next queued tile is occupied on its turn, the player remains on its current tile and its remaining queue is cleared. If the NPC's next patrol tile is occupied on its turn, the NPC waits in place without reversing direction and retries on the next round.
- **Step Timing:** Each player movement step commits immediately at turn start and slides over `0.20 s`; player waits and NPC turns (move or wait) resolve immediately (`0 s`).
- **Camera Containment & Tracking:** The `1280 × 720` (`1×` zoom) camera is strictly clamped to `[0, 1920] × [0, 1920]` and continuously tracks only its window's assigned local player's visual world position (never the other player or NPC).
- **Ownership Isolation:** Local clicks on the Host only submit commands for Player 1, and remote clicks from the Client only submit commands for Player 2; disconnected or unassigned windows cannot mutate game state.

## v3.0

### Slice 1 — Map, Actors, Camera & Window Identity
- [x] Present a single discrete `30 × 30` uniformly walkable square tile grid (`64 × 64` px/tile) rendered in a two-shade green checkerboard pattern determined by `(x + y) % 2`.
- [x] Spawn three distinct placeholder actors on launch: **Player 1** (yellow) at `(15, 15)`, **Player 2** (blue) at `(13, 15)`, and **NPC** (red) at `(15, 12)`.
- [x] Display the simple highlight ring **only** around each window's locally controlled player (Player 1 on Host, Player 2 on connected Client, none while disconnected/unassigned).
- [x] Configure `1280 × 720` viewport (`canvas_items` stretch, nearest-neighbor filtering, `1×` zoom) with camera continuously tracking the assigned local player's visual position and strictly clamped to `[0, 1920] × [0, 1920]`.
- [x] Remove local player switching via keys `1` and `2` (pressing `1` or `2` produces no state change).
- [x] Display a minimal top-left status label and matching OS window title for Host (`Player 1 (Host)`), Client connecting (`Player 2 (Connecting...)`), Client connected (`Player 2 (Client)`), and Client disconnected/rejected (`Player 2 (Disconnected)` / `Server Full`).

### Slice 2 — Input, Pathfinding & Deterministic Turn Loop
- [x] Left-clicking an in-bounds, unoccupied tile computes a shortest 4-directional path around currently occupied tiles and sets it as the assigned player's move queue; clicks on disconnected/unassigned windows are ignored.
- [x] Mid-walk redirection: left-clicking a new valid, unoccupied, reachable tile while sliding or queued replaces the remaining queue starting from the committed logical tile while finishing any in-progress `0.20 s` slide cleanly.
- [x] Clicking own committed tile clears the remaining move queue (finishing any in-progress slide cleanly); clicking the tile being vacated during a slide queues a return step on the next turn.
- [x] No-op clicks (occupied, unreachable, out-of-bounds, or right-click) leave state and queues unchanged; hovering or clicking shows no tile highlight, outline, path preview, or click marker.
- [x] Resolve active rounds deterministically in `Player 1 → Player 2 → NPC` order (player wait `0 s`, player move commit-then-`0.20 s` linear slide, player blocked stops and clears queue, NPC patrols `x = 12..18` along `y = 12` starting left with instant `0 s` snaps) and pause when both player queues are empty.
- [x] Handle same-round contention (Player 1 wins contested empty tile, Player 2 is blocked; adjacent swap attempts block both) inside a frame-rate-independent simulation layer decoupled from input, visuals, timers, and camera.

### Slice 3 — Multiplayer Session, Networking & Sync
- [x] Zero-UI Auto-Host / Auto-Join over localhost `ENetMultiplayerPeer` (`127.0.0.1`, default port `7777`, configurable for tests): first instance binds as Host (Player 1); second connects as Client (Player 2); 3rd instance is rejected cleanly as `Server Full` without affecting active players.
- [x] Dedicated-server-ready authority boundary: only the authority owns/advances `TurnSimulation`, drives `0.20 s` step pacing, and maps `peer_id -> player_id`; both Host and Client submit move requests through the same command entrypoint and render from committed snapshots/events.
- [x] Server-side ownership enforcement: remote move RPCs send only `target_tile` and resolve the acting player strictly from authenticated sender peer ID, ignoring unassigned peers.
- [x] Independent Host play & late-join sync: Host can play before Client connects; when Client connects, authority sends a full state snapshot so Client initializes in sync and centers its camera on Player 2.
- [x] Authoritative step replication: committed turn batches replicate reliably to Client, completing any prior client-side slide cleanly before starting a new one so positions never desync under jitter.
- [x] Client & Host disconnect safety: Client disconnect clears Player 2's queue without interrupting Player 1 and frees the slot for reconnect; Host disconnect stops Client input, finishes active slide cleanly, removes highlight ring, and shows `Player 2 (Disconnected)` with no runtime errors.
