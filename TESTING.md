# Testing

## COMMANDS

- Build / typecheck: `bash godot-final-project/check_scripts.sh`
- Lint: `bash godot-final-project/check_scripts.sh`
- Unit tests: `bash godot-final-project/run_test_level.sh unit`
- Integration tests: `bash godot-final-project/run_test_level.sh integration`
- System tests: `bash godot-final-project/run_test_level.sh system`
- Acceptance tests: `bash godot-final-project/run_test_level.sh acceptance`
- All test levels: `bash godot-final-project/run_tests.sh -c`

The build command imports the project and runs Godot's strict GDScript parser over every file in `src/` and `tests/`. The project raises untyped declarations and unsafe property, method, cast, and call-argument accesses to errors, so this command is also the lint check. No separate GDScript linter is installed.

The level commands pass `-c` to gdUnit4 so a failing test does not stop the remaining suites. `run_tests.sh` without `-c` stops at the first failure and remains the normal CI entry point.

## LAYOUT AND NAMING

- `godot-final-project/src/`: production modules and Phase 6 stubs.
- `godot-final-project/tests/acceptance/`: one test per completed `REQ-X.Y` acceptance criterion; test names include `REQ_<X>_<Y>`.
- `godot-final-project/tests/system/`: one test per delivered `SYS-X` item or milestone slice; test names include `SYS_<X>`.
- `godot-final-project/tests/integration/`: one test per used `CON-X` connection; test names include `CON_<X>`.
- `godot-final-project/tests/unit/`: one suite per component; test names include `<module>_<behavior>` in snake case.
- `godot-final-project/tests/fixtures/`: shared builders and harnesses, not test suites.

Every test function starts with `test_` and carries its exact trace ID immediately after the prefix. Test suites extend `GdUnitTestSuite`; fixture classes do not.

## FIXTURES AND NOTES

- `tests/fixtures/test_support.gd` builds spawns and floor definitions and reads snapshots by floor, entity id, kind, category, owner slot, tag, and turn count.
- `tests/fixtures/fixture_catalog.gd` supplies a fixed custom floor to Rules Engine and Game View so blocking, reachability, and tie-breaking cases use deterministic layouts.
- `tests/fixtures/engine_harness.gd` builds one `DungeonCatalog`, `WorldState`, `RulesEngine`, and `NetworkSession`.
- `tests/fixtures/session_harness.gd` adds one `GameView` to the engine harness and is used by integration, system, and acceptance tests.
- `res://main.tscn` is the boot scene. The main scene test expects a `GameView` node in the scene tree and a `Button` whose text contains `Host Session` while the screen is `TITLE`.
- Phase 6 stubs call `assert(false, "<module>.<method> is not implemented yet")` before returning a typed default. gdUnit4 reports each call as a clean test error and continues with the next test.
- The test suite runs headlessly through the vendored gdUnit4 addon. `SYS-28` checks the Godot version and GL Compatibility setting in addition to booting the main scene, so the headless run itself covers the no-missing-renderer check.
- The `REQ-1.1` acceptance test covers the M1 slice: one host starts and spawns at the Floor 1 entrance with full health. The remaining three join slots are delivered and verified in M2.
- All expected values come from `REQUIREMENTS.md`, `SYSTEM.md`, `ARCHITECTURE.md`, and the approved `MODULES/*.md` files. No test uses a random value or a value invented outside those documents.
