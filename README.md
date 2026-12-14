# Applied Insanity

A 2D sandbox turn-based RPG built with Godot 4.7 and strictly typed GDScript.

## Current Milestone (V3.0)

V3.0 replaces local `1`/`2` player switching with live two-window multiplayer over localhost `ENet` on top of the V2.1 deterministic turn loop:

- A single `30 × 30` plain map rendered as a two-shade green checkerboard (`64 × 64` px per tile)
- Three actors sharing the grid with exclusive tile occupancy: **Player 1** `(15, 15)`, **Player 2** `(13, 15)`, and a patrolling **NPC** `(15, 12)`
- Two separate Godot windows communicating over localhost `ENet` (`127.0.0.1:7777`) with zero-UI auto-host / auto-join: the first window hosts as **Player 1**, and the second window automatically joins as **Player 2**
- Host-authoritative simulation cleanly separated from client presentation (ready for future dedicated-server mode), with per-window camera tracking, local-player highlight ring, and a minimal corner role/status label + matching OS window title
- Independent Host play before Player 2 connects, full state snapshot on late join, clean Client disconnect/reconnect handling, and a strict 2-player capacity limit
- Left-click 4-directional shortest-path queueing around occupied tiles, mid-walk redirection, immediate stop/queue-clear if blocked mid-path, and the deterministic `Player 1 → Player 2 → NPC` turn loop with `0.20 s` linear player slides and instant NPC snaps

See [REQUIREMENTS.md](REQUIREMENTS.md) for the complete V3.0 specification and invariants.

## Repository Layout

- `godot-final-project/` — Godot 4.7 project (`gdUnit4` installed in `addons/gdUnit4/`)
- `verify` — Automated verification gate (no-comments/suppressions check, Godot import, strict GDScript check, headless main scene smoke test, and `gdUnit4` tests)
- `generate_diagrams.py` — Generates Mermaid scene tree, class, and dependency diagrams into `DIAGRAMS/architecture.md`
- `REQUIREMENTS.md` — Observable requirements and invariants for V3.0
- `AGENTS.md` — Engineering, testing, and verification rules

## Running and Verifying

- **Play (Single Window / Host Only):** Open `godot-final-project/project.godot` in Godot 4.7 and press Play (`F5`), or run `godot --path godot-final-project`.
- **Play (Two Windows / Multiplayer):** In Godot 4.7, set **Debug → Customize Run Instances** to `2` instances and press Play (`F5`), or launch `godot --path godot-final-project` twice. Window 1 auto-hosts as **Player 1** and Window 2 auto-joins as **Player 2**.
- **Verify:** Run `./verify` from the repository root (uses `godot` on `PATH`, or override with `GODOT_BIN=/path/to/godot`).
- **Diagrams:** Run `./generate_diagrams.py` from the repository root to regenerate `DIAGRAMS/architecture.md`.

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
