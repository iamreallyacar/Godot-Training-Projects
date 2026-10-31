# Agent Notepad

- You may use this notepad to keep track of things that don't fit in any category but are important information dropped by the user. It's primary purpose is to avoid forgetting as the user prefers starting a new session every task.
- You are recommended to keep the notepad tidy. The user will not look at your notepad and you are solely responsible for it's effectiveness.

## Handoff

Start of next session: read `Documentation/Agent Task List.md` and `Documentation/Architecture.md`, then continue Agent Task 2 from its Next step.

- Verify after each step by looking at the real game, not only tests. A frame can be captured with a throwaway SceneTree script (run with `godot --path godot-final-project -s <script>`) that loads `res://scenes/main.tscn`, waits about 30 frames and saves `root.get_texture().get_image()`. Keep such scripts in the scratchpad.
- Run `godot --headless --editor --quit --path godot-final-project` after adding a new `class_name`, so tests can find it.
- The user's window manager tiles the game window (seen at 945 x 1025), so captures may not be 1280 x 720.
- The user wants to go slowly: one visible step at a time, then stop so they can look at it. They were exhausted by long decision lists, so keep replies short.
- The Coding Standards section of `CLAUDE.md` is the user's unfinished draft (it ends at "- Each "); leave it for them to finish. Files stay at 300 lines or fewer.

## Parked Ideas

Ideas raised in earlier sessions that explore new content. They are not tasks and not questions: do not raise them unless the user brings them up.

- Dropping Quality later and letting the production skill add its bonus directly (materials and qualities option c).
- Placed objects could contribute to their map's properties (for example a spirit stone raising map max SP). This could become the base for feng shui, which `Game Design.md` says affects more than cultivation.
- Settlement Management Board tabs beyond the production queue (the user mentioned the board has several tabs; none other is listed).
