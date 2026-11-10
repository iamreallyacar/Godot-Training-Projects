# README

Verification, code quality, documentation audit and game capture tools. The Python commands run from `godot-final-project/`; the `capture.gd` commands run from the repository root.

## Documentation and Requirements Tools

### audit_requirements.py

Tracks implementation against requirements by heading, using the `# Covers:` citations in tests and Slice Status in `TASKS.md`. What it checks and the rules behind it are under Tracking in `ARCHITECTURE.md`. `run_tests.sh` runs it after the tests.

- `python3 tools/audit_requirements.py`: problems and overall numbers
- `python3 tools/audit_requirements.py --headings`: also every heading and its tests
- `python3 tools/audit_requirements.py --open`: also every `[?]`, `[Conflict]` and `[Provisional]` line
- `python3 tools/audit_requirements_test.py`: the audit's own tests
- Exit code: `0` when there are no problems, `1` otherwise

### attribute_usage.py

Lists every requirement line that mentions an attribute (STR, END, DEX, PER, LER, WIL, CHA, MAG), grouped by file, so all places and formulas using an attribute can be seen at a glance. Read-only; it keeps no copy of the facts.

- `python3 tools/attribute_usage.py`: all eight attributes
- `python3 tools/attribute_usage.py dex per`: only the named ones
- Exit code: `0` on success, non-zero for an unknown attribute name

## Code Quality Checks

### check_spacing.py

Lists GDScript functions not separated by two blank lines, as the Coding Style Guide in `CLAUDE.md` requires.

- `python3 tools/check_spacing.py`

### check_warnings.py

Connects to the Godot Language Server Protocol (port 6005) when the Godot editor is running, to inspect GDScript compiler warnings and static analysis errors.

- `python3 tools/check_warnings.py .`

## Art

### draw_ground_tiles.py

Draws the three grass variants (`assets/tiles/tile_grass_flat.png`, `_medium`, `_tall`) and `tile_dirt.png` as seamless pixel art from a seed, so the same seed gives the same tiles. Each palette is a base colour times a list of brightness factors, so the spread of the factors sets the contrast; that, the per-pixel grain, each grass variant's blades and overhang are constants at the top of the script. Needs Pillow.

- `python3 tools/draw_ground_tiles.py`: seed 7, the shipped tiles
- `python3 tools/draw_ground_tiles.py 12`: another seed

## Seeing the Real Game

### capture.gd

Plays the real game in a window from a list of steps and saves frames as PNGs no wider than 1280. It opens on the Title Screen, keeps its saves in `user://capture_saves`, and needs a display, so it fails under `--headless`.

- Usage: `godot --path godot-final-project --display-driver wayland -s res://tools/capture.gd -- <output folder> <step>...`
- Example: `godot --path godot-final-project --display-driver wayland -s res://tools/capture.gd -- /tmp/frames shot=title new-game press=move_right hover=28,23 shot=tooltip`

| Step | What it does |
| --- | --- |
| `new-game` | Starts a game alone |
| `host-game` | Starts a game others can join |
| `join=ADDRESS` | Joins a host |
| `tap=ACTION` | Sends one press of an action as an event, such as `pause_menu` to open the Pause Menu, whose Save is at `640,347` and Load at `640,381` |
| `click=X,Y` | Left-clicks a point in 1280 x 720 game coordinates, so a tiled window does not change them; New Game is `640,308` |
| `right-click=X,Y` | Right-clicks a point, in the same coordinates |
| `press=ACTION` | Holds an input action, such as `move_right`, for a moment |
| `hover=X,Y` | Shows the tooltip for a map tile. It stops following the mouse, as a capture cannot move the real one, and your own character shows nothing |
| `wait=FRAMES` | Lets frames pass |
| `shot=NAME` | Saves `NAME.png` |

- Two players: start a host with a long wait, such as `host-game wait=900 shot=host`, then a few seconds later start a second capture with `join=127.0.0.1 wait=300 shot=join`. Joining can take more than a second, so a short wait shows "Connecting..."
- Display driver: `--display-driver wayland` makes the Hyprland rule open the window on workspace 9 without taking focus; that rule leaves out the editor's Play button, which runs under XWayland. The rule also needs `render_unfocused`: without it, Hyprland stops drawing a hidden Wayland window and every frame repeats the first one, often the Title Screen. If `title.png` and a later shot are byte-identical, check that rule first
- Stale positions: the camera follows the player, and enemies move whenever time passes, so take a frame before aiming a click after a walk
- Missing steps: for something the steps cannot do, extend `capture.gd` rather than writing a throwaway script
- Tiled windows: frames take the window's shape, so they may not be 16:9 or exactly 1280 wide
- Exit code: `1` for a bad step or a frame that cannot be saved. A script error inside the game does not change the exit code, so also read the output for `SCRIPT ERROR`
