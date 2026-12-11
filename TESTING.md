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
- `godot-final-project/tests/acceptance/`: one test per completed `REQ-X.Y` acceptance criterion; test names include `REQ_<X>_<Y>`. M1 lives in `test_requirements_m1.gd` and M2 in `test_requirements_m2.gd`.
- `godot-final-project/tests/system/`: one test per delivered `SYS-X` item or milestone slice; test names include `SYS_<X>`. M1 lives in `test_system_m1.gd` and M2 in `test_system_m2.gd`.
- `godot-final-project/tests/integration/`: one test per used `CON-X` connection; test names include `CON_<X>`. M1 lives in `test_connections.gd` and M2 in `test_connections_m2.gd`.
- `godot-final-project/tests/unit/`: one suite per component; test names include `<module>_<behavior>` in snake case. M2 tests are appended to the existing World State, Rules Engine, Network Session, and Game View suites so each component keeps one unit suite.
- `godot-final-project/tests/fixtures/`: shared builders and harnesses, not test suites.

Every test function starts with `test_`. Acceptance, system, and integration test functions carry their exact trace ID immediately after the prefix, and unit test functions carry `<module>_<behavior>` in snake case. Test suites extend `GdUnitTestSuite`; fixture classes do not.

## FIXTURES AND NOTES

- `tests/fixtures/test_support.gd` builds spawns and floor definitions and reads snapshots by floor, entity id, kind, category, owner slot, tag, turn count, turn slot, held slots, and buttons by text.
- `tests/fixtures/fixture_catalog.gd` supplies a fixed custom floor to Rules Engine and Game View so blocking, reachability, and tie-breaking cases use deterministic layouts.
- `tests/fixtures/engine_harness.gd` builds one `DungeonCatalog`, `WorldState`, `RulesEngine`, and `NetworkSession` with a fake transport and fake clock.
- `tests/fixtures/session_harness.gd` adds one `GameView` to the engine harness and is used by M1 integration, system, and acceptance tests.
- `tests/fixtures/fake_transport.gd` is an in-memory `SessionTransport` that connects fake host and client endpoints, routes packets, queues transport events, records sent packets, and can fail to open a host or client.
- `tests/fixtures/fake_clock.gd` is a `SessionClock` that starts at zero and advances only when a test calls `advance_msec`.
- `tests/fixtures/multi_peer_harness.gd` builds one host and any number of client `NetworkSession` peers over fake transports, optionally attaches a `GameView` to a peer, and pumps transport events without waiting on real time.
- `tests/fixtures/wire_codec.gd` builds documented wire messages, such as an intent from a peer with no assigned slot.
- `res://main.tscn` is the boot scene. The main scene test expects a `GameView` node in the scene tree and `Button` controls whose text contains `Host Session` and `Join Session` while the screen is `TITLE`.
- Phase 6 stubs call `assert(false, "<module>.<method> is not implemented yet")` before returning a typed default. gdUnit4 reports each call as a clean test error and continues with the next test.
- The test suite runs headlessly through the vendored gdUnit4 addon. `SYS-28` checks the Godot version and GL Compatibility setting in addition to booting the main scene, so the headless run itself covers the no-missing-renderer check.
- The `REQ-1.1` acceptance test covers the M1 slice: one host starts and spawns at the Floor 1 entrance with full health. The remaining three join slots are delivered and verified in M2.
- M2 acceptance tests cover `REQ-1.2`, `REQ-1.3`, `REQ-9.1`, `REQ-11.1`, `REQ-11.2`, and `REQ-11.3`. The M2 system tests cover `SYS-1`, `SYS-12`, `SYS-13`, `SYS-26`, `SYS-27`, and `SYS-29`. The M2 integration tests cover `CON-1`, `CON-2`, `CON-3`, `CON-4`, and `CON-5`.
- M2 network tests use fake transports and fake clocks, so they never bind UDP 7777. The only test that uses a real `EnetTransport` is the `EnetTransport` unit test, which awaits Godot frames until the local connection is ready and closes both endpoints in `after_test`. No test sleeps.
- All expected values come from `REQUIREMENTS.md`, `SYSTEM.md`, `ARCHITECTURE.md`, and the approved `MODULES/*.md` files. No test uses a random value or a value invented outside those documents.
