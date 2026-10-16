# Design and Naming Review Proposals

This document lists proposal-only notes based on the current project documentation and scripts.  
No existing files were modified.

## 1) Terminology Inconsistencies and Standardization Proposals

### A. Character resource terminology
- **Observed inconsistency:** `Documentation/Features/Characters, Player, NPC.md` uses `MP/Qi` and `Mana/Qi`.
- **Proposal:** Pick one canonical term for the stat and one display alias rule.
  - Suggested canonical internal stat: `qi`
  - Suggested UI fallback: `Qi` (or `Mana` only for non-cultivation contexts)

### B. NPC control terminology
- **Observed inconsistency:** Documentation uses both `NPC` and `computer` (e.g., `Documentation/Features/World.md` turn example).
- **Proposal:** Standardize to `NPC` for all non-player entities and reserve `AI` for behavior systems.

### C. Item category naming
- **Observed inconsistency:** `Documentation/Features/Objects.md` uses `Equipments` while other places use singular/plural forms differently.
- **Proposal:** Use category names as singular concepts: `Equipment`, `Tool`, `Currency`, `Utility`.

### D. Base/Settlement language
- **Observed inconsistency:** Docs switch between `Base`, `Home`, and `claimed map` terms.
- **Proposal:** Choose one top-level domain term (recommended: `Settlement`) and define:
  - `Settlement` = player-owned/claimed map
  - `Map` = any world map instance
  - `Base Building` = construction subsystem within Settlement

### E. Character Class wording
- **Observed inconsistency:** Uses `Class` in docs and `character_class` in code.
- **Proposal:** Keep external term `Class`, but standardize internal code names to `character_class`/`class_resource` to avoid ambiguity.

## 2) Under-defined / Contradictory Features and Proposals

### A. Title screen feature status mismatch
- **Observed contradiction:** `Documentation/Features/User Interface.md` says Load/Resume are not functional, but `godot-final-project/scripts/title_screen.gd` implements both.
- **Proposal:** Update documentation status labels to match current behavior and add a “Known Limitations” subsection (e.g., what data is currently loaded).

### B. Save/load scope mismatch
- **Observed contradiction:** UI docs mention player-position-only behavior; code currently stores position + energy + timestamps (`character.gd`, `save_manager.gd`).
- **Proposal:** Define a versioned save schema roadmap:
  1. Core actor state
  2. World state
  3. NPC and system state
  4. Compatibility/migration rules

### C. Turn-order tie-break logic unclear
- **Observed issue:** `Documentation/Features/World.md` specifies player-priority tie-breaks; `turn_manager.gd` sorts only by energy.
- **Proposal:** Define deterministic tie-break rules in one source of truth:
  - priority group (player-controlled > allied NPC > hostile NPC)
  - then speed
  - then stable registration order or seeded random

### D. NPC AI implementation path undecided
- **Observed issue:** `Documentation/Features/NPC AI.md` lists options 1/2/3 with no acceptance criteria.
- **Proposal:** Add explicit decision criteria (CPU cost, simulation fidelity, multiplayer consistency) and choose one baseline option for v1.

### E. Scope and tone boundary gaps
- **Observed issue:** `Documentation/Features/Base Building.md` includes mechanics that are not integrated with the current core loop and may conflict with desired project scope.
- **Proposal:** Add a “Scope Gate” section per feature:
  - `Core v1`, `Post-v1`, `Experimental`
  - Include content rating and dependency checks before implementation

### F. Multiplayer intent vs implementation gap
- **Observed issue:** Project overview highlights multiplayer concerns, while current gameplay scripts are single-session local flow.
- **Proposal:** Add a dedicated “Multiplayer Architecture Notes” document with:
  - simulation authority model
  - input synchronization model
  - save/load ownership rules (host/client behavior)

## 3) Ambiguous/Generic Code Naming and Clarity Proposals

### A. `game_scene.gd`
- `character` → `player_character`
- `npc` → `npc_character`
- `astar` → `pathfinder_grid`
- `_take_step()` → `_advance_player_path_step()`
- `ready_characters` → `actors_ready_to_act`

### B. `npc_controller.gd`
- `moving_left` → `patrol_left_next_turn`
- `step_dir` → `patrol_step_direction`
- `target_tile` → `next_patrol_tile`

### C. `save_manager.gd`
- `data` (in `save_game`) → `save_payload`
- `files` → `save_file_names`
- `parsed` → `parsed_save_data`
- `number_part` → `save_index_text`

### D. `save_load_menu.gd` / `pause_menu.gd`
- `save_load_menu: Control` → typed script/class reference for stronger intent
- `selected_file` → `selected_save_file_name`

### E. Comment clarity cleanup candidates
- Replace unclear comment in `game_scene.gd` (“Don't remember what this does”) with intent-focused wording.
- Ensure comments describe rationale, not uncertainty.

---

## Suggested Next Documentation Follow-ups

1. Add a short `Terminology Glossary` file under `Documentation/`.
2. Add a `Feature Status Matrix` (`Planned`, `Partial`, `Implemented`, `Deferred`).
3. Add a `Naming Conventions` section for GDScript variables/functions/resources.
