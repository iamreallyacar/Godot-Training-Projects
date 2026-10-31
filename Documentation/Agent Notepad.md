# Agent Notepad

- You may use this notepad to keep track of things that don't fit in any category but are important information dropped by the user. It's primary purpose is to avoid forgetting as the user prefers starting a new session every task.
- You are recommended to keep the notepad tidy. The user will not look at your notepad and you are solely responsible for it's effectiveness.

## Handoff

Start of next session: read `Documentation/Agent Task List.md` and `Documentation/Architecture.md`, then continue Agent Task 2 from its Next step.

- Verify after each step by looking at the real game, not only tests. A frame can be captured with a throwaway SceneTree script (run with `godot --path godot-final-project -s <script>`) that loads `res://scenes/main.tscn`, waits about 30 frames and saves `root.get_texture().get_image()`. Keep such scripts in the scratchpad.
- Run `godot --headless --editor --quit --path godot-final-project` after adding a new `class_name`, so tests can find it.
- The user's window manager tiles the game window (seen at 945 x 1025), so captures may not be 1280 x 720.
- The user was exhausted by long decision lists, so keep replies short.
