# Task List

## Current Tasks

1. Missing automated test coverage:
	- Unit tests for `PlayerController._find_attackable_at` (prefer hostile over neutral, skip self and defeated)
	- Unit tests for `World._client_set_team` and `World._client_log_message` (including desync / unknown entity paths)
	- Unit test for `Maps.unload_map` deferred unload guard (cancels if player returns before deferred call)
2. Multiplayer inventory & equipment zero-turn synchronization:
	- Client-to-host RPC requests for moving items between inventory slots (`INV-3`, `GSC-21`)
	- Client-to-host RPC requests for equipping and unequipping items (`GSC-22`)
3. Info Hub tile stacking & team colors:
	- Prioritize hovered characters: Hostile > Neutral > Player/Friendly (`GSC-17`)
	- Display count of additional characters on tile `(+N more)` (`GSC-18`)
	- Display name colors based on team: allies green, enemies red, neutrals white (`TEM-5`)
4. Save list timestamp display:
	- Show formatted saved date and time for each save entry in Save List (`SLS-6`)
5. On-screen pause menu buttons:
	- Add on-screen pause menu button to game HUD (`GSC-8`) and World Map screen (`WMS-3`)
6. Item tooltips in inventory and equipment:
	- Show item tooltip on hover in inventory and equipment slots (`GSC-6`)
7. Documentation tag updates:
	- Update `Objects.md` (`EQP-6`, `EQP-7`, `EQP-10`, `EQP-12` to `[Implemented]`)
	- Update `Characters.md` (`TEM-9` to `[Implemented]`)
	- Update `Code Review.md` to reflect resolved review items

## Long Term Plan

1. Phase 1 – Finish equipment
2. Phase 2 – Progression
3. Phase 3 – Map variety and danger
4. Phase 4 – Home settlement
5. Phase 5 – Building and tools


## Graphics

- This section is managed by the user, ignore this section

1. Figure out art development pipeline
2. Texture for map tiles 48 x 48:
	1. Grass Tile
	2. Dirt Tile
3. Texture for world map tiles 48 x 48:
	1. Field
	2. Forest
	3. Home
4. Draw icons 32 x 32 for:
	1. Sword
5. Draw tree and wood
6. Adjust UI
7. Figure out how cultivation fits into the game

## Development

- This section is managed by the user, ignore this section

1. Shorten AGENTS.md
2. Modify AGENTS.md to reduce verbosity
3. Modify Gemini to reduce verbosity
4. Features folder has too many files, considering dividing into subfolders