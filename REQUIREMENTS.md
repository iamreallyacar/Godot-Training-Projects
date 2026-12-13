# V2 Requirements

This document defines the observable behavior and invariants for V2 of **Applied Insanity**. Everything outside this specification is governed by the V2 Non-Goals in [README.md](README.md).

## 1. Map

- The game presents a single discrete `30 × 30` square tile grid.
- Valid tile coordinates are integer pairs `(x, y)` with `0 <= x <= 29` and `0 <= y <= 29`.
- Each tile occupies `64 × 64` pixels in world space, giving total map bounds of `[0, 1920] × [0, 1920]` pixels.
- Every tile in the `30 × 30` grid is uniformly walkable plain terrain (no static obstacles or terrain types).
- Tiles are rendered in a two-shade green checkerboard pattern determined by `(x + y) % 2` (alternating lighter green and darker green) so tile boundaries and step-by-step movement are clearly visible.

## 2. Actors (Players and NPC)

- Three actors share the grid: **Player 1**, **Player 2**, and **NPC**.
- Every actor occupies exactly one valid tile at any time, and **no two actors may ever share a tile**.
- On launch:
  - **Player 1** spawns at tile `(15, 15)`.
  - **Player 2** spawns at tile `(13, 15)`.
  - **NPC** spawns at tile `(15, 12)`.
- Each actor is rendered as a simple, distinct placeholder visual centered on its occupied tile and clearly distinguishable from both green tile shades and from the other actors (Player 1 yellow, Player 2 blue, NPC red).
- The currently selected local player (`Player 1` or `Player 2`) displays a simple highlight ring around its placeholder visual so the controlled character is clear without any HUD/UI.

## 3. Camera and Local Player Selection

- The viewport is `1280 × 720` (`canvas_items` stretch, nearest-neighbor filtering) at `1×` camera zoom so each tile renders at `64 × 64` viewport pixels.
- On launch, **Player 1** is selected as the locally controlled player.
- Pressing key **`1`** selects **Player 1**; pressing key **`2`** selects **Player 2**.
- The camera follows the currently selected player as it moves and immediately shifts to follow the newly selected player when switching between `1` and `2`.
- The camera never jumps to follow the NPC.
- The camera is strictly clamped to the map's outer bounds `[0, 1920] × [0, 1920]` so no area outside the `30 × 30` map is ever visible.

## 4. Input, Pathfinding, and Queueing

- **Click-to-Move:** Left-clicking an in-bounds, unoccupied tile computes a shortest **4-directional** path (orthogonal steps only: up, down, left, right; no diagonals) from the currently selected player's current tile to the clicked tile, routing around tiles currently occupied by other actors, and sets that path as the selected player's move queue.
- **Mid-Walk Redirection:** Left-clicking a new valid, unoccupied, reachable tile while the selected player already has queued moves replaces the player's remaining queue with the newly computed path.
- **Click Own Tile:** Left-clicking the selected player's own current tile clears its remaining move queue if moving, or does nothing if already idle.
- **No-Op Clicks:** Left-clicking an occupied tile, an unreachable tile, outside `[0, 29] × [0, 29]`, or right-clicking produces no state change and leaves any existing queue unchanged.
- **No Extra Visual Feedback:** Hovering over or clicking tiles displays no hover highlight, tile selection outline, path preview, or click indicator.

## 5. Turn Mechanics and Deterministic Loop

- All actors act at the same rate (one step or one wait per round) in a strict, deterministic round-robin order: **`Player 1 → Player 2 → NPC`**, repeating.
- **Idle Pause:** When neither Player 1 nor Player 2 has any queued moves, the turn loop pauses and no actor moves (including the NPC).
- **Active Rounds:** A round begins whenever at least one player has a queued move and resolves the full sequence **`Player 1 → Player 2 → NPC`**:
  - **Player Turn (`Player 1`, `Player 2`):**
    - If the player has no queued moves, the player performs **`wait`** (stands still, `0 s` / instant).
    - If the player has queued moves and the next tile in the queue is unoccupied, the player snaps directly to that tile (`0.10 s` step duration, with no smooth interpolation or tweening).
    - If the player has queued moves and the next tile in the queue is currently occupied by another actor, the player **stops immediately and clears the rest of its queue**, standing still for that turn (`wait`, `0 s` / instant).
  - **NPC Turn (`NPC`):**
    - The NPC patrols horizontally back and forth between `x = 12` and `x = 18` along `y = 12` (starting at `(15, 12)` heading left first toward `x = 12`, reversing at `x = 12` to head right toward `x = 18`, reversing at `x = 18` to head left, repeating).
    - If the NPC's next patrol tile is unoccupied, the NPC snaps directly to it (**instant, `0 s`**).
    - If the NPC's next patrol tile is occupied by a player, the NPC performs **`wait`** in place (**instant, `0 s`**) without reversing direction and retries the same direction on the next round.
- **Same-Round Contention:** Because turns resolve strictly in order `Player 1 → Player 2 → NPC`:
  - If Player 1 and Player 2 both target the same empty tile on the same round, Player 1 enters it and Player 2 is blocked (stops and clears its queue).
  - If two adjacent actors attempt to swap tiles on the same round, both are blocked because the target tile is still occupied when each actor's turn resolves.
- **Pause on Completion:** After a round finishes, if neither player has any remaining queued moves, the loop pauses again until a player submits a new move.
- **Multiplayer-Compatible Structure:** Turn resolution, occupancy checks, and player command handling live in a deterministic, frame-rate-independent simulation layer driven by explicit actor commands, decoupled from local input, visuals, timers, and camera.

## 6. Observable Invariants

1. **Grid Bounds:** Every actor's tile coordinates `(x, y)` are always integers satisfying `0 <= x <= 29` and `0 <= y <= 29`.
2. **Exclusive Occupancy:** At all times, all actors occupy distinct tiles (`tile(P1) != tile(P2)`, `tile(P1) != tile(NPC)`, `tile(P2) != tile(NPC)`).
3. **Orthogonal Steps:** Every movement step `(x_i, y_i) -> (x_{i+1}, y_{i+1})` by any actor has Manhattan distance `|x_{i+1} - x_i| + |y_{i+1} - y_i| == 1`.
4. **Shortest Path Length (Uncontested):** When moving along an unobstructed shortest path from `(x_0, y_0)` to `(x_t, y_t)`, a player traverses the shortest orthogonal path and ends on `(x_t, y_t)`.
5. **Grid Alignment:** Whenever any actor occupies tile `(x, y)`, its world position equals the tile center `(x * 64 + 32, y * 64 + 32)`.
6. **Deterministic Turn Order:** Every active round resolves strictly in the order `Player 1 → Player 2 → NPC`, with each actor taking at most one step per round.
7. **Idle Pause:** Whenever both Player 1 and Player 2 have empty queues, no actor (including the NPC) changes tile.
8. **Blocked-Path Handling:** If a player's next queued tile is occupied on its turn, the player remains on its current tile and its remaining queue is cleared. If the NPC's next patrol tile is occupied on its turn, the NPC remains on its current tile, preserves its direction, and advances once the tile becomes free.
9. **Mid-Walk Redirection:** Submitting a new valid move for a player with queued moves replaces its remaining queue so its next turn follows the new path.
10. **Step Timing:** Each player movement step takes `0.10 s`; player waits and NPC turns (move or wait) resolve immediately (`0 s`).
11. **Camera Containment:** For every valid position of the currently selected player (including all four corners `(0, 0)`, `(29, 0)`, `(0, 29)`, `(29, 29)` and across switching between `1` and `2`), the visible camera rectangle remains strictly within `[0, 1920] × [0, 1920]`.
12. **Camera Tracking:** On each axis where the currently selected player's world position is within the unclamped center range (`x in [640, 1280]`, `y in [360, 1560]`), the camera center matches the selected player's world position on that axis and never tracks the NPC.
