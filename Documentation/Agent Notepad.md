# Agent Notepad

- You may use this notepad to keep track of things that don't fit in any category but are important information dropped by the user. It's primary purpose is to avoid forgetting as the user prefers starting a new session every task.
- You are recommended to keep the notepad tidy. The user will not look at your notepad and you are solely responsible for it's effectiveness.

## Handoff

Start of next session: read `Documentation/Agent Task List.md` and `Documentation/Architecture.md`, then continue from Next Session there.

- Verify after each step by looking at the real game, not only tests. A frame can be captured with a throwaway SceneTree script (run with `godot --path godot-final-project -s <script>`) that loads `res://scenes/main.tscn`, waits about 30 frames and saves `root.get_texture().get_image()`. The scene opens on the Title Screen, so call `start_game(false)` or click New Game. Keep such scripts in the scratchpad.
- A capture script should set `saves` on the main scene to its own folder, as the game's real saves are in `user://saves`. It can click real buttons with `root.push_input(event)` on an `InputEventMouseButton` at `root.get_final_transform() * center`, as the window is tiled. Not `push_input(event, true)`, which skips that mapping. Keys go through `Input.parse_input_event`, as `PlayerInput` polls.
- Two real processes: run one such script as host and one as joiner, each started with `-- <role> <folder>`, and sync them with flag files. Start the second a few seconds after the first: one run lost a click on New Game with the second window opening beside it, probably a focus change in the tiling window manager.
- Tests take `world.start_map().objects[1]` as the enemy: content files load in name order, so `slime.json` must stay ahead of `trail.json`.
- `./run_tests.sh -c` keeps going after a failure; without it, gdUnit stops at the first failing test in a suite, so the summary hides the rest.
- Run `godot --headless --editor --quit --path godot-final-project` after adding a new `class_name`, so tests can find it.
- Bad content opens a real dialog through zenity and the game waits on it, even with `--headless`. A script testing this has to close the dialog, or it hangs.
- Only the editor binary is installed, with no export templates, so a release build cannot be run here. `--export-pack` and `--main-pack` work.
- The user's window manager tiles the game window (seen at 945 x 1025), so captures may not be 1280 x 720.
- The user was exhausted by long decision lists, so keep replies short.
