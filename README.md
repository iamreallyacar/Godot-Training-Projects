# Applied Insanity

A 2D sandbox turn-based RPG built with Godot 4.7 and strictly typed GDScript.

## Current Milestone (V2.1)

V2.1 adds player movement pacing and linear slide polish on top of the V2.0 multiplayer-compatible deterministic turn loop:

- A single `30 × 30` plain map rendered as a two-shade green checkerboard (`64 × 64` px per tile)
- Three actors sharing the grid with exclusive tile occupancy: **Player 1** `(15, 15)`, **Player 2** `(13, 15)`, and a patrolling **NPC** `(15, 12)`
- Local player switching (`1` for Player 1, `2` for Player 2) with a camera that smoothly tracks the selected player's visual position and clamps to the map bounds
- Left-click 4-directional shortest-path queueing around occupied tiles, with mid-walk redirection and immediate stop/queue-clear if blocked mid-path
- Deterministic round-robin turn loop (`Player 1 → Player 2 → NPC`) that pauses when both players are idle, commits player steps immediately with a `0.20 s` linear slide between tiles, and resolves player waits and NPC snap turns instantly

See [REQUIREMENTS.md](REQUIREMENTS.md) for the complete V2.1 specification and invariants.

## Repository Layout

- `godot-final-project/` — Godot 4.7 project (`gdUnit4` installed in `addons/gdUnit4/`)
- `verify` — Automated verification gate (no-comments/suppressions check, Godot import, strict GDScript check, headless main scene smoke test, and `gdUnit4` tests)
- `generate_diagrams.py` — Generates Mermaid scene tree, class, and dependency diagrams into `DIAGRAMS/architecture.md`
- `REQUIREMENTS.md` — Observable requirements and invariants for V2.1
- `AGENTS.md` — Engineering, testing, and verification rules

## Running and Verifying

- **Play:** Open `godot-final-project/project.godot` in Godot 4.7 and press Play (`F5`), or run `godot --path godot-final-project`.
- **Verify:** Run `./verify` from the repository root (uses `godot` on `PATH`, or override with `GODOT_BIN=/path/to/godot`).
- **Diagrams:** Run `./generate_diagrams.py` from the repository root to regenerate `DIAGRAMS/architecture.md`.

## Non-Goals (V2.1)

The following are explicitly out of scope for V2.1 and must not be added until future milestones:

- Live online networking / transport (`ENet`, RPCs, lobbies, or multi-instance sync) — V2.x proves multiplayer compatibility locally through a command-driven simulation and `1`/`2` player switching
- Variable turn speeds, action points, initiative stats, or explicit Wait/End-Turn buttons
- Static map obstacles, impassable terrain, terrain variety, or procedural map generation (only actor-to-actor tile occupancy blocking is in scope)
- Diagonal (8-directional) movement
- Movement easing, character/sprite animations, or NPC movement interpolation (only constant-speed linear sliding for players is in scope; the NPC snaps instantly between tiles)
- Hover highlights, tile selection outlines, path previews, click markers, or any HUD/UI (beyond the simple highlight ring on the selected player)
- Combat, complex NPC AI/behavior trees, items/inventory, audio, save/load, menus, or final art assets
