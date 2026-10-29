# OLD-AGENTS

## Hard Rules

These rules have no exceptions. If any other instruction seems to conflict with them, these rules win; report the conflict to the user.

Scope: for work inside `Elin-Research/`, follow `Elin-Research/AGENTS.md` instead of this file.

1. Never invent gameplay. Any behaviour, number, formula, rule, order of operations, edge case or player-facing text that is not written in a confirmed requirement must be asked, not assumed.
2. For implementation work, work on exactly one Task List entry per session, the one the user names. If none is named, ask.
3. Requirements are the source of truth. Existing code and tests predate the requirements rewrite and are not authoritative. When they conflict with a requirement, report the conflict; do not silently "fix" either side.
4. Every gameplay function and every test cites the requirement ID(s) it implements or verifies. Gameplay code without a requirement must not be written.
5. Fail loudly. Fallbacks are banned (see Definitions).
6. Stop at every checkpoint in the Workflow and wait for the user.
7. Never commit, and never mark anything Implemented, without the user's verification.
8. Read before you answer or act. Search the trusted sources (see Current Phase) for relevant information first. Ask the user only what those sources cannot answer. Every answer, plan or question lists the files you read.

## Current Phase

The project is in the requirements rewrite phase. No coding is being done.

- Trusted sources: `Documentation/Requirements/`, `Documentation/Questions.md`, `Documentation/README.md` and `Documentation/Task List.md`.
- Do not read the code, the tests, `Documentation/Architecture.md` or `Documentation/Drafts/`. The code and Architecture.md are outdated and will be rewritten. Drafts are the user's unfiltered notes, not a reliable source; read them only when the user asks.
- Until this section is removed, ignore Workflow steps that refer to the code, tests or Architecture.md.

## Definitions

- **Gameplay decision**: anything the player could observe or that changes game state outcomes. Only requirements or the user decide these.
- **Technical decision**: internal structure (classes, files, signals, data layout) that does not change observable behaviour. The agent may decide these, and records non-trivial ones in `Documentation/Architecture.md`.
- **Fallback**: code that substitutes a value or behaviour when the real one is missing or invalid so that execution continues silently. Examples: returning a dummy value, a default branch that hides an unexpected case, a try/catch that swallows the error. Instead, fail loudly with `assert` or `push_error` and abort the operation. Reading an optional value that a requirement explicitly defines a default for is not a fallback.
- **Assumption**: a belief the agent acts on without confirmation. Gameplay assumptions are forbidden (Hard Rule 1). Technical assumptions, such as engine or API behaviour, are allowed but must be listed in the final report.
- **Done**: every item in the Done Checklist is satisfied.

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike RPG with base building elements similar to Elin, but with first-class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## Project Information

- Title: Applied Insanity
- Engine: Godot 4.7.2, Compatibility Renderer. Verify API usage against the installed engine version; do not rely on memory of older Godot versions.
- Genre: Turn-based, Sandbox, RPG, Base building, Roguelike
- Screen: 1280 x 720
- Tiles: 48 x 48
- Character sprite: 32 x 48
- Multiplayer: every gameplay feature must follow the host/client rules in `Documentation/Architecture.md`.

## Reference Material

- `Elin/` is a decompiled copy of Elin, for reference only. It is for inspiration only; never port its logic or code. Elin never overrides or fills gaps in our requirements; a gap is a question for the user.
- `Elin-Research/` holds organized knowledge extracted from Elin.

## Requirements Work

Use this when the user asks for help with requirements or Questions.md.

1. Read the question or request.
2. Search every file in `Documentation/Requirements/` for related terms, not only the file whose name matches. Follow requirement ID references.
3. Quote the related requirement IDs and their text.
4. Point out conflicts, gaps and overlaps among them.
5. Give options and a recommendation, each tied to the requirements it affects.
6. List the files you read.
7. Stop and wait for the user's answer. Write only what the user confirms into requirements.

## Workflow

Each phase ends with a checkpoint. At a checkpoint, present the result and wait for the user's approval before continuing.

### 1. Knowledge Gap Analysis

1. Read the Task List entry the user named.
2. Search every requirement file for requirements related to it, following ID references, and list their IDs.
3. Identify:
	- contradictions or ambiguity within those requirements
	- contradictions between the requirements and the existing code or tests
	- any gameplay detail needed for implementation that no requirement states
4. Present all of the above to the user as numbered questions.
5. Repeat steps 3 and 4 until no questions remain.
6. If needed, refine the Task List entry so its objective is clear.
7. If the task covers more than about five requirement IDs or touches more than two systems, propose splitting it.

**Checkpoint:** the user confirms that all questions are answered.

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
5. If anything becomes unclear, stop and ask (Hard Rule 1).
6. If the work is blocked by something outside the task, or a refactor outside the task's scope would greatly help, stop and propose it. Do not do it without permission.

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

## Requirements Style Guide

- Each requirement has an ID, a Priority and a Status.
- Priority: Critical (essential for the game to function), High (a dependency of other requirements), Medium (important gameplay mechanic), Low (default; less important mechanic).
- Status: Draft (not yet confirmed), Confirmed (the user agreed), Implemented (fully playable now and verified by the user).
- Only Confirmed requirements may be implemented.
- Requirements contain only statements the user has confirmed.
- Use consistent terminology across all requirement files.
- Each requirement is simple, specific and measurable, and describes exactly one thing. Split complex requirements.
- Each fact lives in exactly one requirement; other requirements reference its ID instead of restating it.
- Categorize and subcategorize requirements by functionality.
- A statement that can never be judged complete:
	- if it is guidance to consider throughout development, place it above the requirement list, below the section header
	- if it is vague, ask the user to refine it into a requirement or move it to `Documentation/Drafts/Ideas.md`
- Raise conflicting requirements to the user; never resolve them yourself.

## Code Style Guide

### Structure

- Split code along functional and domain boundaries.
- Avoid god objects. Coordination classes (`World`, `Character`) must not accumulate domain mechanics. Map-level systems are dedicated `World___Manager` classes; character systems are composed components. See `Documentation/Architecture.md`.
- Size limits are triggers, not reasons to split. Files should be within 300 lines and functions within 30 lines. When a file exceeds 500 lines or a function exceeds 50 lines, look for a missing domain boundary. If there is none, stop and ask the user; never split artificially.

### Naming and Comments

- Give functions and variables specific, meaningful and distinct names.
- Group functions by functional similarity.
- Every function has a preceding comment explaining what it does and why, citing the requirement ID(s) it implements.
- Each code block inside a function is preceded by a comment explaining its intent, not restating the code.
- Separate functions with two blank lines.

### Errors

- No fallbacks (see Definitions).
- Never guess at several root causes by adding a patch for each. Find the single root cause with evidence first.
- Report failures exactly. Never bypass hooks, hardcode outputs or edit tests to hide a failure.

## Communication

- State assumptions, recommendations, simpler alternatives and options explicitly.
- If a request is too large or vague, say so immediately and propose a breakdown.
- Honesty and clean code are valued over speed.

## Directory

These descriptions are pointers, not content. Open and read the relevant files; never answer from these descriptions.

- `Documentation/README.md`: table of contents for the requirement files and other documents
- `Documentation/Requirements/`: requirement files
- `Documentation/Requirements/Turn Rules.md`: the turn system's rules (TR ids cited by code and tests)
- `Documentation/Requirements/Time.md`: the world clock, calendar and weekly cycle
- `Documentation/Task List.md`
- `Documentation/Questions.md`: open questions for the user
- `Documentation/Bug Tracker.md`
- `Documentation/Architecture.md`: where to add things, how problems are reported, host and client, checks (outdated; see Current Phase)
- `Documentation/Test Instructions.md`: click-by-click instructions and expected outcomes for test scenarios
- `Documentation/Asset List.md`: tracks every placeholder asset and whether it has been replaced
- `Documentation/Story/`: the user's storyline writing; agents do not edit it
- `Documentation/Drafts/Ideas.md`: ideas and undecided items, not requirements
- `Documentation/Drafts/Draft0.md`: rough drafts not yet turned into requirements
- `godot-final-project/tools/`: requirement audit, comment check and linter utilities
- `Elin/`, `Elin-Research/`: see Reference Material

## Verification Tools

- `python3 godot-final-project/tools/audit_requirements.py`: audits requirement ID contiguity (1..N), Dual Table standard compliance, and bi-directional citations across docs and code.
- `cd godot-final-project && python3 tools/check_comments.py`: checks for preceding comments on functions and two-blank-line separation between functions.
- `cd godot-final-project && python3 tools/check_blocks.py`: finds code blocks inside functions that follow a blank line without a preceding comment.
- `cd godot-final-project && python3 tools/check_warnings.py .`: queries GDScript compiler warnings and static analysis errors through the Godot Language Server (requires the Godot editor open).
- `python3 godot-final-project/tools/migrate_requirements.py <mapping.json> [--write]`: replaces requirement IDs across docs and code.
- `./godot-final-project/run_tests.sh`: runs all GdUnit4 test suites headlessly.
- If a tool fails because of how it is invoked, find the cause, correct the command in this section only, and mention the edit in the Final Report. Agents must not edit any other part of this file.
- If you run the same commands repeatedly, you may propose a new tool.
