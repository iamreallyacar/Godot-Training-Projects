# Agent Notepad

- You may use this notepad to keep track of things that don't fit in any category but are important information dropped by the user. It's primary purpose is to avoid forgetting as the user prefers starting a new session every task.
- You are recommended to keep the notepad tidy. The user will not look at your notepad and you are solely responsible for it's effectiveness.

## Handoff

Start of next session: read `Documentation/Agent Task List.md` and `Documentation/Architecture.md`, then continue from Next Session there.

- Verify after each step by looking at the real game, not only tests, with `tools/capture.gd`; `tools/README.md` has its steps. For something it cannot do, extend it rather than writing a throwaway script.
- Tests build worlds and content from `tests/fixtures/content/` through `TestContent`, so the real files' names and maps do not matter to them; tests take `world.start_map().objects[1]` as the enemy because `slime.json` sorts ahead of `trail.json` in that fixture. Tests count what is on map 1, so a placement there changes those counts.
- `NewGame.from_content` gives open ground and `generated` is what the game plays, so a test of the real scene runs on a random map. Enemies now chase, so a test that lets time pass near one uses `TestActions.remove_npcs` or a controller of its own.
- In a capture, screen positions go stale: the camera follows the player, and enemies move whenever time passes. Take a frame before aiming a click after a walk.
- `./run_tests.sh -c` keeps going after a failure; without it, gdUnit stops at the first failing test in a suite, so the summary hides the rest.
- Do not run two test runs at once: they overlap and fail the real-scene click tests.
- `tap=ACTION` in `tools/capture.gd` opens the Pause Menu (`tap=pause_menu`); its Save is at 640,347 and Load at 640,381.
- Run `godot --headless --editor --quit --path godot-final-project` after adding a new `class_name`, so tests can find it.
- Bad content opens a real dialog through zenity and the game waits on it, even with `--headless`. A script testing this has to close the dialog, or it hangs.
- Only the editor binary is installed, with no export templates, so a release build cannot be run here. `--export-pack` and `--main-pack` work.
- The user was exhausted by long decision lists, so keep replies short.

## Decisions Not Written Into the Requirements

- Every statement in a requirement file counts as Confirmed, except `[Provisional]` items.
- Requirements have no IDs or Priority; implementation is tracked by heading (Tracking in `Documentation/Architecture.md`). The user chose this on 2026-10-31 because tracking about 2,000 lines one by one is not worth it.
- The tag-based object model is decided; `Requirements/Objects.md` holds it and the other requirement files apply it.
	- Goal: the flexibility is for gameplay, not only for development. Ridiculous objects (such as an NPC when put down that is armor when worn) must be possible to implement from the start, even if gameplay does not use them yet.
	- What is requirements and what is content: anything a rule refers to by name (stats, skills, slot kinds, tiers, status effects and traits with their own rules) stays in requirements; anything no rule names (a specific species, item, class, flat-bonus trait) is content. Tuning numbers of mechanics stay in requirements for now.
	- Maps keep their own mechanics for now; they are not objects. This may change. Biome behaviour may later be broken into map tags the same way.
	- The first-version rule that only tags for the current location work may be relaxed later (for example, opening the Store of a merchant worn as armor by middle-clicking its equipment slot).
	- Eating a character applies only its food tags; death, respawn or Karma effects of eating are possible future content, not part of the current version.
	- A separate shield slot was rejected: it would make shields free and break the hand-based wielding styles.
	- "Pet" means companion and may be renamed later.
	- The term "role" is dropped: an NPC's class is what was called its role.
	- Later decisions may change earlier ones; when they do, update the requirement that holds the earlier decision.
	- No dialogue-based skill (such as Persuasion): grinding dialogue options is boring, and in Elin players install mods to skip it.
	- Right-click actions are not paired with left-click ones: right click depends on the player's state (holding a tool, grabbing) and on how the object is on its tile, so pairs would need exceptions.
	- The click rankings in `Objects.md` replace the old three click layers and the per-entry primary and secondary interaction. Interactions are added rarely, so the lists should stay manageable; watch for problems with this early. The user based the order on Elin.
	- The weapon type tags were made category tags because the user expects them to help later when deciding which weapon categories fit which slots.
