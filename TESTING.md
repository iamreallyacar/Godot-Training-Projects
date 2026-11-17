# TESTING

How the project is tested. When to run the tests is under Verification Tools in `CLAUDE.md`.

## Levels

Not written yet.

## Tools

- Framework: gdUnit4; `godot-final-project/run_tests.sh` runs the tests and then the requirement audit
- Headless: the run is headless so no window takes focus; `--windowed` opens one on the native Wayland driver, which the user's Hyprland rule sends to workspace 9
- Keep going: `-c` keeps going after a failure; without it, gdUnit stops at the first failing test in a suite
- One run at a time: never run two test runs at once, as they overlap and fail the real-scene click tests
- New class: after adding a new `class_name`, run `godot --headless --editor --quit --path godot-final-project` so tests can find it
- Layout: a test is in `tests/` as `<name>_test.gd`, mirroring the script's name
- Requirement changes: a test for a requirement changes only when that requirement changes

## Fixtures and helpers

- Content: tests build worlds and content from `tests/fixtures/content/` through `TestContent`, never from `data/content/`, except the tests that check the shipped files. A change to the content format must be copied to the fixture
- Enemy and counts: tests take `world.start_map().objects[1]` as the enemy because `slime.json` sorts ahead of `trail.json` there, and they count what is on map 1, so a placement there changes those counts
- Events: `tests/test_events.gd` has `Hearing` and `Subscriber`, which write down what they hear and can stop events
- Actions: `tests/test_actions.gd` has `hears`, `Scripted` and `Trying`, for what no game action does yet

## Pitfalls

- Real scene: `NewGame.from_content` gives open ground, but the real scene plays `NewGame.generated`, so a test of the real scene stays within `OPEN_RADIUS` of the center or sets up its own tiles. It calls `start_game(false)` first, as the scene opens on the Title Screen
- Chasing enemies: enemies chase, so a test that lets time pass near one uses `TestActions.remove_npcs` or a controller of its own
- Clicks: a test that clicks pushes its own `InputEventMouseButton` into the viewport, as the gdUnit runner's mouse scales positions by the headless window. A key read as an event is pushed as an `InputEventKey` too, as the runner's key press reaches the scene twice
- Tooltip: a test of the tooltip calls `TagHover.show_tile`, as only the real mouse moves `hovered_tile`
- Connections: a test of a real connection opens a port of its own and closes it in `after_test`; both ends run in the test's process
- Printing objects: gdUnit reads every property of an object it prints, and `tile` fails on an object on no map, so such a test checks with `assert_bool(list.has(object))`, not `not_contains`
- Bad content: it opens a real dialog through zenity and the game waits on it, even with `--headless`, so a script testing bad content has to close the dialog or it hangs
- Random seeds: a new `RandomNumberGenerator` starts on an unpredictable seed, so a test that compares two must set both
- Failed assert: a failed `assert` ends only its own function when no debugger is attached, and the caller carries on with `null`, which then fails too. So a test with `assert_error` calls the function that holds the `assert`, or the second error fails the test

## Tracking

Implementation is tracked by requirement heading, not by line, so requirements need no IDs: tracking about 2,000 lines one by one is not worth it.

- A test file cites each heading it checks, under its top comment: `# Covers: Requirements/Arithmetic#curve`. A test file that checks no requirement has no citation
- Slice Status in `TASKS.md` gives each heading the current slice needs a status: Done, Partial or Not started
- Done means the whole heading can be played in the real game, not only that a test passes; code that passes its tests but is not used in play yet is Partial
- Code comments and Markdown files link to a requirement as `[[Requirements/File#Heading]]`, or `[[Requirements/File]]` for a whole file
- Renaming a requirement heading means updating its citations, links and status row
- `tools/audit_requirements.py` fails on a citation or status row that names a missing heading, a Done without a test, a Partial that does not say what is missing, and a Not started that a test cites, and on a `[[Requirements/...]]` link to a missing file or heading
- Audit limit: it cannot see whether something is playable or whether a test checks every rule under a heading; the Missing column records that
- Index files: `Requirements/README.md` and `Requirements/BACKLOG.md` are not requirement files, so the audit reads no headings from them, but it checks their links

## Known gaps

Not written yet.
