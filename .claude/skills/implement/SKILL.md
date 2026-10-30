---
name: implement
description: Implement exactly one Task List entry, from a strict requirements readiness check through planning, tests, code and verification.
disable-model-invocation: true
---

# Implement

## Rules

These add to the Hard Rules in CLAUDE.md.

1. Work on exactly one Task List entry per session, the one the user names. If none is named, ask.
2. Every gameplay function and every test cites the requirement ID(s) it implements or verifies. Gameplay code without a requirement must not be written.
3. If a gameplay detail turns out to be missing at any step, stop and ask (Hard Rule 1). Never fill it in to keep going.

## Definitions

- **Done**: every item in the Done Checklist is satisfied.

## Workflow

Each phase ends with a checkpoint. At a checkpoint, present the result and wait for the user's approval before continuing.

### 1. Readiness Check

This is the last check that the requirements are complete enough to implement without guessing.

1. Read the Task List entry the user named.
2. Search every requirement file for requirements related to it, following ID references, and list their IDs.
3. List every gameplay detail the implementation needs (behaviour, numbers, formulas, order of operations, edge cases, player-facing text, which side runs it in multiplayer). Next to each, give the Confirmed requirement ID that states it.
4. Identify:
	- details with no Confirmed requirement
	- contradictions or ambiguity within the related requirements
	- contradictions between the requirements and the existing code or tests
5. If anything is found in step 4, present it as numbered questions, tell the user to resolve them with the `requirements` skill, and stop. Do not plan around a gap.
6. Repeat until nothing is found.
7. If needed, refine the Task List entry so its objective is clear.
8. If the task covers more than about five requirement IDs or touches more than two systems, propose splitting it.

**Checkpoint:** the user confirms that the requirements are ready.

### 2. Planning

1. Define the contracts: the public interface between systems that this task adds or changes.
	- Class names, and each public function's signature, parameters, return value and requirement ID(s)
	- Signals and their arguments
	- Data each function reads or changes
	- Which side runs it in multiplayer (host or client)
	- The invalid inputs and states it rejects, and how it fails loudly
	- Do not plan private helpers or internals; those are decided during implementation.
2. List the tests that will verify each requirement ID through the contracts, including failure cases. Tests check behaviour described by requirements, not structure (for example, not "function exists").
3. Break the task down into subtasks.
4. List the files to create or modify.
5. List the technical decisions and assumptions.

**Checkpoint:** the user approves the contracts and the plan.

### 3. Test Creation

1. Write GdUnit4 tests for each requirement ID in the plan. Each test cites its requirement ID. Tests must be written, run, and shown to fail before implementation begins.
2. Run the tests and confirm each fails for the right reason: the missing behaviour, not a syntax error, missing file or broken setup. Include the failing output in the Final Report.
3. Never weaken, skip or delete a test to make it pass. If a test seems wrong, report it to the user.

### 4. Implementation

1. Implement until the tests pass, keeping to the approved contracts. Do not edit the tests.
2. If a contract must change, stop and ask the user before changing it, then update the affected tests with the user's approval.
3. Placeholder assets go in their target asset directory with `_placeholder` at the end of the filename (e.g. `item_sword_placeholder.png`). Wire them directly into scenes and resources so they can be replaced by dropping in a file with the matching name. Add every new placeholder to `Documentation/Asset List.md`.
4. If the implementation changes player-facing gameplay:
	- Create or update a test scenario scene in `godot-final-project/scenes/debug/` named `test_<feature_name>.tscn`, set up with the exact conditions needed to try the feature immediately, skipping character and world creation.
	- Add click-by-click instructions and the expected outcome to `Documentation/Test Instructions.md`.
5. If the work is blocked by something outside the task, or a refactor outside the task's scope would greatly help, stop and propose it. Do not do it without permission.

### 5. Verification and Clean Up

1. Complete the Done Checklist.
2. Send the Final Report.
3. If the change is player-facing, ask the user to run the test scenario.

**Checkpoint:** the user verifies. Only then remove the task from the Task List, mark requirements Implemented, and commit.

## Done Checklist

Run each tool through its command in Verification Tools.

- [ ] `audit_requirements` passes
- [ ] `check_comments` passes
- [ ] `check_blocks` passes
- [ ] `check_warnings` shows no new warnings (needs the Godot editor open; if it is not, say so in the report)
- [ ] `run_tests` passes, with no tests skipped or weakened
- [ ] Every requirement ID in the plan has at least one test
- [ ] Test scenario and Test Instructions updated (if player-facing)
- [ ] Architecture.md updated for any new system or non-trivial technical decision

## Final Report

End every task with:

1. Files changed
2. Requirement IDs covered, and any contract changes
3. Tests added, and the test results (exact output of any failures)
4. Technical decisions and assumptions
5. Conflicts found between requirements, code and tests
6. Open questions

## Code Style Guide

### Structure

- Split code along functional and domain boundaries.
- Avoid god objects. Coordination classes must not accumulate domain mechanics; see `Documentation/Architecture.md` for where each kind of code goes.
- Size limits are triggers, not reasons to split. Files should be within 300 lines and functions within 30 lines. When a file exceeds 500 lines or a function exceeds 50 lines, look for a missing domain boundary. If there is none, stop and ask the user; never split artificially.

### Naming and Comments

- Give functions and variables specific, meaningful and distinct names.
- Group functions by functional similarity.
- Every function has a preceding comment explaining what it does and why, citing the requirement ID(s) it implements.
- Each code block inside a function is preceded by a comment explaining its intent, not restating the code.
- Separate functions with two blank lines.

### Errors

- No fallbacks (see Definitions in CLAUDE.md).
- Never guess at several root causes by adding a patch for each. Find the single root cause with evidence first.
- Report failures exactly. Never bypass hooks, hardcode outputs or edit tests to hide a failure.

## Verification Tools

- `python3 godot-final-project/tools/audit_requirements.py`: audits requirement ID contiguity (1..N), Dual Table standard compliance, and bi-directional citations across docs and code.
- `cd godot-final-project && python3 tools/check_comments.py`: checks for preceding comments on functions and two-blank-line separation between functions.
- `cd godot-final-project && python3 tools/check_blocks.py`: finds code blocks inside functions that follow a blank line without a preceding comment.
- `cd godot-final-project && python3 tools/check_warnings.py .`: queries GDScript compiler warnings and static analysis errors through the Godot Language Server (requires the Godot editor open).
- `python3 godot-final-project/tools/migrate_requirements.py <mapping.json> [--write]`: replaces requirement IDs across docs and code.
- `./godot-final-project/run_tests.sh`: runs all GdUnit4 test suites headlessly.
- If a tool fails because of how it is invoked, find the cause, correct the command in this section only, and mention the edit in the Final Report. This is the only part of this skill an agent may edit.
- If you run the same commands repeatedly, you may propose a new tool.
