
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

Scope/tone boundary gaps

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/Documentation/Features/Base Building.md:41-46
Multiplayer intent vs implementation gap

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/Documentation/Project Overview.md:23-25
/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/game_scene.gd:4-6,87-112
game_scene.gd naming clarity

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/game_scene.gd:4,5,8,53,61
npc_controller.gd naming clarity

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/npc_controller.gd:6,13,14
save_manager.gd naming clarity

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/save_manager.gd:21,29,60,74
save_load_menu.gd / pause_menu.gd naming clarity

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/pause_menu.gd:7
/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/save_load_menu.gd:50,58
Comment clarity cleanup

/home/runner/work/Godot-Training-Projects/Godot-Training-Projects/godot-final-project/scripts/game_scene.gd:17