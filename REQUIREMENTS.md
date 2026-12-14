# V3.0 Requirements

This document defines the observable behavior, invariants, and Non-Goals for V3.0 of **Applied Insanity**.

## Non-Goals (V3.0)

The following are explicitly out of scope for V3.0 and must not be added until future milestones:

- Dedicated server runtime mode, online matchmaking, lobbies, IP/port entry forms, NAT traversal, host migration, or more than 2 players (V3.0 ships localhost `ENet` 2-player Host/Client while keeping a dedicated-server-ready authority/view separation)
- Local `1`/`2` player switching or offline hotseat fallback
- Startup menus or HUD/UI beyond the minimal top-left role/status label, matching OS window title, and highlight ring on the local player
- Variable turn speeds, action points, initiative stats, or explicit Wait/End-Turn buttons
- Static map obstacles, impassable terrain, terrain variety, or procedural map generation (only actor-to-actor tile occupancy blocking is in scope)
- Diagonal (8-directional) movement
- Movement easing, character/sprite animations, or NPC movement interpolation (only constant-speed linear sliding for players is in scope; the NPC snaps instantly between tiles)
- Hover highlights, tile selection outlines, path previews, or click markers
- Combat, complex NPC AI/behavior trees, items/inventory, audio, save/load, or final art assets

## 1. Map

- [x] The game presents a single discrete `30 × 30` square tile grid.
- [x] Valid tile coordinates are integer pairs `(x, y)` with `0 <= x <= 29` and `0 <= y <= 29`.
- [x] Each tile occupies `64 × 64` pixels in world space, giving total map bounds of `[0, 1920] × [0, 1920]` pixels.
- [x] Every tile in the `30 × 30` grid is uniformly walkable plain terrain (no static obstacles or terrain types).
- [x] Tiles are rendered in a two-shade green checkerboard pattern determined by `(x + y) % 2` (alternating lighter green and darker green) so tile boundaries and step-by-step movement are clearly visible.

## 2. Actors (Players and NPC)

- [x] Three actors share the grid: **Player 1**, **Player 2**, and **NPC**.
- [x] Every actor occupies exactly one valid logical tile at any time, and **no two actors may ever share a logical tile**.
- [x] On launch, **Player 1** spawns at tile `(15, 15)`, **Player 2** spawns at tile `(13, 15)`, and **NPC** spawns at tile `(15, 12)`.
- [x] Each actor is rendered as a simple, distinct placeholder visual centered on its occupied tile (when at rest) and clearly distinguishable from both green tile shades and from the other actors (Player 1 yellow, Player 2 blue, NPC red).
- [x] Each window displays the simple highlight ring **only** around its own locally controlled player (**Player 1** on the Host window, **Player 2** on a connected Client window, and none while disconnected/unassigned).

## 3. Camera, Window Identity, and Player Assignment

- [x] The viewport is `1280 × 720` (`canvas_items` stretch, nearest-neighbor filtering) at `1×` camera zoom so each tile renders at `64 × 64` viewport pixels.
- [x] Local player switching via keys `1` and `2` is removed: each window controls only its assigned player (**Player 1** on Host, **Player 2** on Client), and pressing `1` or `2` produces no state change.
- [x] On each window, the camera tracks that window's assigned local player's **visual world position** continuously as it slides between tiles.
- [x] The camera never jumps to follow the NPC.
- [x] The camera is strictly clamped to the map's outer bounds `[0, 1920] × [0, 1920]` so no area outside the `30 × 30` map is ever visible.
- [x] Each window displays a minimal top-left corner status label and sets a matching OS window title so the two windows are visually distinguishable at a glance:
  - Host: `Player 1 (Host)` (title: `Applied Insanity - Player 1 (Host)`)
  - Client connecting: `Player 2 (Connecting...)` (title: `Applied Insanity - Player 2 (Connecting...)`)
  - Client connected: `Player 2 (Client)` (title: `Applied Insanity - Player 2 (Client)`)
  - Client disconnected or rejected when full: `Player 2 (Disconnected)` / `Server Full` (matching window title)

## 4. Multiplayer Session, Networking, and Sync

- [x] **Zero-UI Auto-Host / Auto-Join (`ENet`):** Two separate Godot instances connect over localhost `ENetMultiplayerPeer` (`127.0.0.1`, default port `7777`, configurable for automated tests) with no startup menu. On launch, an instance attempts to bind and host on the target address/port (enforcing `1` active remote client slot in the authority layer and explicitly rejecting excess peers as `Server Full`); if binding succeeds it immediately enters gameplay as **Host (Player 1)**; if the port is already in use it automatically connects to the host as **Client (Player 2)**.
- [x] **Dedicated-Server-Ready Authority Boundary:** Only the authority layer owns and advances `TurnSimulation`, drives the authoritative `0.20 s` step pacing, and maintains `peer_id -> player_id` slot assignments. Both Host local input and Client remote RPCs submit move requests through the same authority command entrypoint, and both Host and Client views update from the same committed snapshot/event protocol without views mutating `TurnSimulation` directly.
- [x] **Server-Side Ownership Enforcement:** Remote move RPCs send only `target_tile` (never trusting a client-supplied actor ID). The authority resolves the acting player strictly from the authenticated sender peer ID and ignores requests from unassigned peers.
- [x] **Independent Host Play & Late-Join Sync:** The Host (Player 1) can move and advance turns immediately before any Client connects (Player 2 stands idle on its tile). When a Client connects and is assigned Player 2, the authority immediately sends a full state snapshot of all three actors' current committed tiles so the Client initializes all views in sync and centers its camera on Player 2.
- [x] **Authoritative Step Replication:** Whenever the authority commits a turn batch (instant NPC snap or a player movement step), it replicates the committed events reliably to the connected Client. Both windows render NPC moves as instant snaps and player moves as `0.20 s` constant-speed linear slides; if a new replicated player move arrives before an earlier client-side slide finishes due to network jitter, the client completes the prior slide cleanly onto its destination before starting the new slide so positions never desync.
- [x] **Client Disconnect & Reconnect:** If the connected Client (Player 2) disconnects, the authority clears Player 2's remaining move queue (any in-progress `0.20 s` slide finishes cleanly to its committed tile), leaves Player 2 standing on its current tile, allows Player 1 to continue playing uninterrupted, and frees the Player 2 slot so a new Client window can connect later, receive a fresh state snapshot, and resume controlling Player 2.
- [x] **Host Disconnect:** If the Host disconnects, the Client stops accepting move input, finishes/clears any active local slide cleanly onto its committed tile, removes the local-player highlight ring, and updates its corner label and window title to `Player 2 (Disconnected)` with no runtime errors.
- [x] **2-Player Capacity Cap:** At most one remote Client (2 players total) may be connected at once. A 3rd window attempting to connect while Player 2 is already connected is rejected cleanly without affecting either active player, remains non-interactive, and displays a disconnected/full status.

## 5. Input, Pathfinding, and Queueing

- [x] **Click-to-Move (Assigned Player Only):** Left-clicking an in-bounds, unoccupied tile submits a move request for the window's assigned local player to the authority; the authority computes a shortest **4-directional** path (orthogonal steps only: up, down, left, right; no diagonals) from that player's current logical tile to the clicked tile, routing around tiles currently occupied by other actors, and sets that path as that player's move queue. Clicks on a window that is disconnected or not yet assigned a player are ignored.
- [x] **Mid-Walk Redirection:** Left-clicking a new valid, unoccupied, reachable tile while the controlled player is sliding or has queued moves replaces that player's remaining queue with the newly computed path starting from its **committed logical tile**; any in-progress `0.20 s` slide finishes landing cleanly without snapping backward, and the new path starts on that player's next turn.
- [x] **Click Own Tile:** Left-clicking the controlled player's current committed logical tile clears its remaining move queue if moving (finishing any in-progress `0.20 s` slide cleanly without snapping backward and stopping on arrival), or does nothing if already idle. Left-clicking the tile the player is leaving during a slide treats it as a valid unoccupied tile and queues a return step on that player's next turn.
- [x] **No-Op Clicks:** Left-clicking an occupied tile, an unreachable tile, outside `[0, 29] × [0, 29]`, or right-clicking produces no state change and leaves any existing queue unchanged.
- [x] **No Extra Tile Feedback:** Hovering over or clicking tiles displays no hover highlight, tile selection outline, path preview, or click indicator.

## 6. Turn Mechanics and Deterministic Loop

- [x] All actors act at the same rate (one step or one wait per round) in a strict, deterministic round-robin order: **`Player 1 → Player 2 → NPC`**, repeating.
- [x] **Idle Pause:** When neither Player 1 nor Player 2 has any queued moves and no player slide is in progress, the turn loop pauses and no actor moves (including the NPC).
- **Active Rounds:** A round begins whenever at least one player has a queued move and resolves the full sequence **`Player 1 → Player 2 → NPC`**:
  - [x] **Player Wait (`Player 1`, `Player 2`):** If the player has no queued moves on its turn, the player performs **`wait`** (stands still, `0 s` / instant).
  - [x] **Player Move (`Player 1`, `Player 2`, Commit-Then-Animate):** If the player has queued moves and the next tile in the queue is unoccupied on its turn, the simulation immediately commits the player's logical tile to that destination tile, and the player's visual glides along a constant-speed **linear slide** from `center(from_tile)` to `center(to_tile)` over **`0.20 s`** (no easing) before the next actor in the round resolves.
  - [x] **Player Blocked (`Player 1`, `Player 2`):** If the player has queued moves and the next tile in the queue is currently occupied by another actor on its turn, the player **stops immediately and clears the rest of its queue**, standing still for that turn (`wait`, `0 s` / instant).
  - [x] **NPC Turn (`NPC`):** The NPC patrols horizontally back and forth between `x = 12` and `x = 18` along `y = 12` (starting at `(15, 12)` heading left first toward `x = 12`, reversing at `x = 12` to head right toward `x = 18`, reversing at `x = 18` to head left, repeating). If the NPC's next patrol tile is unoccupied, the NPC snaps directly to it (**instant, `0 s`**, with no movement interpolation). If the NPC's next patrol tile is occupied by a player, the NPC performs **`wait`** in place (**instant, `0 s`**) without reversing direction and retries the same direction on the next round.
- [x] **Same-Round Contention:** Because turns resolve strictly in order `Player 1 → Player 2 → NPC`, if Player 1 and Player 2 both target the same empty tile on the same round, Player 1 enters it and Player 2 is blocked (stops and clears its queue); if two adjacent actors attempt to swap tiles on the same round, both are blocked because the target tile is still occupied when each actor's turn resolves.
- [x] **Pause on Completion:** After a round finishes, if neither player has any remaining queued moves, the loop pauses again until a player submits a new move.
- [x] **Multiplayer-Compatible Structure:** Turn resolution, occupancy checks, and player command handling live in a deterministic, frame-rate-independent simulation layer driven by explicit actor commands, decoupled from local input, visuals, timers, and camera.

## 7. Observable Invariants

- [x] **1. Grid Bounds:** Every actor's logical tile coordinates `(x, y)` are always integers satisfying `0 <= x <= 29` and `0 <= y <= 29`.
- [x] **2. Exclusive Occupancy:** At all times, all actors occupy distinct logical tiles (`tile(P1) != tile(P2)`, `tile(P1) != tile(NPC)`, `tile(P2) != tile(NPC)`).
- [x] **3. Orthogonal Steps:** Every movement step `(x_i, y_i) -> (x_{i+1}, y_{i+1})` by any actor has Manhattan distance `|x_{i+1} - x_i| + |y_{i+1} - y_i| == 1`.
- [x] **4. Shortest Path Length (Uncontested):** When moving along an unobstructed shortest path from `(x_0, y_0)` to `(x_t, y_t)`, a player traverses the shortest orthogonal path and ends on `(x_t, y_t)`.
- [x] **5. Grid Alignment & Linear Slide:** Whenever the NPC occupies tile `(x, y)`, its visual world position always equals the tile center `(x * 64 + 32, y * 64 + 32)`. Whenever a player is at rest (idle or between steps) on tile `(x, y)`, its visual world position equals `(x * 64 + 32, y * 64 + 32)`. During a player's `0.20 s` movement step from `from_tile` to `to_tile`, its visual world position moves monotonically and linearly along the straight axis-aligned segment from `center(from_tile)` to `center(to_tile)` and lands on `center(to_tile)` upon completion (never overshooting or snapping backward).
- [x] **6. Deterministic Turn Order:** Every active round resolves strictly in the order `Player 1 → Player 2 → NPC`, with each actor taking at most one step per round (so at most one player slides at any time).
- [x] **7. Idle Pause:** Whenever both Player 1 and Player 2 have empty queues and no player slide is in progress, no actor (including the NPC) changes tile.
- [x] **8. Blocked-Path Handling:** If a player's next queued tile is occupied on its turn, the player remains on its current tile and its remaining queue is cleared. If the NPC's next patrol tile is occupied on its turn, the NPC remains on its current tile, preserves its direction, and advances once the tile becomes free.
- [x] **9. Mid-Walk Redirection & Stop:** Submitting a new valid move or clicking the player's committed tile during a slide finishes the in-progress `0.20 s` step cleanly without visual snap-back, and the updated or cleared queue takes effect on that player's next turn.
- [x] **10. Step Timing:** Each player movement step commits immediately at turn start and slides over `0.20 s`; player waits and NPC turns (move or wait) resolve immediately (`0 s`).
- [x] **11. Camera Containment:** For every valid position of each window's assigned local player (including all four corners `(0, 0)`, `(29, 0)`, `(0, 29)`, `(29, 29)` and mid-slide positions), the visible camera rectangle remains strictly within `[0, 1920] × [0, 1920]`.
- [x] **12. Camera Tracking:** On each axis where a window's assigned local player's visual world position is within the unclamped center range (`x in [640, 1280]`, `y in [360, 1560]`), that window's camera center continuously matches its assigned player's visual world position (both at rest and mid-slide) on that axis and never tracks the other player or the NPC.
- [x] **13. No Local Switching:** Pressing `1` or `2` never changes the controlled player, highlight ring, or camera target on either Host or Client.
- [x] **14. Ownership Isolation:** Local clicks on the Host only submit commands for Player 1, and remote clicks from the Client only submit commands for Player 2 (never Player 1 or NPC); disconnected or unassigned windows cannot mutate game state.
- [x] **15. State Convergence & Late-Join Sync:** Whenever Host and Client are connected and at rest (no slide in progress), both windows display the exact same tile and world center for Player 1, Player 2, and NPC—including after late join, interleaved moves, same-round contention/blocks, and Client reconnect.
- [x] **16. Disconnect Safety & Capacity Cap:** Disconnecting the Client clears Player 2's remaining queue without interrupting Player 1 and allows a subsequent Client to reconnect and resume Player 2; disconnecting the Host leaves the Client safely non-interactive in a disconnected state without errors; a 3rd instance attempting to connect is rejected without altering either active player's state.
