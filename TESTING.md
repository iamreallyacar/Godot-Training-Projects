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
- `godot-final-project/tests/acceptance/`: one test per completed `REQ-X.Y` acceptance criterion; test names include `REQ_<X>_<Y>`. M1 lives in `test_requirements_m1.gd`, M2 in `test_requirements_m2.gd`, and M3 in `test_requirements_m3.gd`.
- `godot-final-project/tests/system/`: one test per delivered `SYS-X` item or milestone slice; test names include `SYS_<X>`. M1 lives in `test_system_m1.gd`, M2 in `test_system_m2.gd`, and M3 in `test_system_m3.gd`.
- `godot-final-project/tests/integration/`: one test per used `CON-X` connection; test names include `CON_<X>`. M1 lives in `test_connections.gd`, M2 in `test_connections_m2.gd`, and M3 in `test_connections_m3.gd`.
- `godot-final-project/tests/unit/`: one suite per component; test names include `<module>_<behavior>` in snake case. M2 and M3 tests are appended to the existing World State, Rules Engine, Network Session, Game View, and Dungeon Catalog suites so each component keeps one unit suite.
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
- M3 Phase 6 adds these stubs that fail with `assert(false, "<module>.<method> is not implemented yet")`: `DungeonCatalog.get_kind_name` and `get_tag_explanation`; `WorldState.get_entity`, `get_carried_objects`, `attach_object`, `detach_object`, `damage_entity`, `remove_entity`, and `add_tag`; `RulesEngine.request_attack`, `request_pick_up`, `request_drop`, and `request_throw`; `NetworkSession.send_attack`, `send_pick_up`, `send_drop`, and `send_throw`; and the `GameView` target-mode, carried-bar, inspector, visual, and health-text methods. M3 also adds the `EntityState.carrier_slot` field and the `EntityVisual` data class. The carrier field uses a Phase 6 placeholder default and Phase 7 wires the documented `-1` seed value and snapshot copy.
- M3 acceptance tests cover `REQ-2.3`, `REQ-2.4`, `REQ-2.5`, `REQ-3.1` through `REQ-3.5`, `REQ-4.1` through `REQ-4.3`, and `REQ-23.1`. The M3 system tests cover `SYS-3`, `SYS-5`, `SYS-6`, `SYS-7`, the `SYS-25` shapes and health slice, and the `SYS-27` mouse controls slice. The M3 integration tests cover `CON-1` through `CON-5`.
- `REQ-23.4` and the full `SYS-25` tag-cue completion stay with the later milestones because M3 has no healing action and no state-tag cues. M3 proves numerical health through `get_entity_health_text` and the damaged armored brute value `5/8`.
- The inspector lines are pinned to the exact text in `SYSTEM.md` and `MODULES/dungeon-catalog.md`. The M3 inspection-after-reaction test expects two Burning lines after a torch is thrown at a moss tuft, one for the thrown torch and one for the moss tuft that gained the tag.
- M3 object ids follow catalog order as `object_<n>`, and creature ids as `creature_<n>`, so tests select carried objects by those ids. The neutral `EntityVisual` returned for an unmapped kind is the color reference for the per-kind visual test; the exact neutral RGB is not fixed by the approved documents.
- All expected values come from `REQUIREMENTS.md`, `SYSTEM.md`, `ARCHITECTURE.md`, and the approved `MODULES/*.md` files. No test uses a random value or a value invented outside those documents.
