# AGENTS

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike rpg with base building elements similar Elin but with first class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## Project Informatoin

Title: Applied Insanity
Engine: Godot 4.7.2, Compatibility Renderer
Genre: Turn-based, Sandbox, RPG, Base building, Roguelike
Screen: 1280 x 720
Tiles: 48 x 48
Character sprite: 32 x 48

## Development Guidelines

### Verification Tools

- `python3 godot-final-project/tools/audit_requirements.py`: Audits requirement contiguity (1..N), Dual Table standard compliance, and bi-directional citations across docs and code.
- `cd godot-final-project && python3 tools/check_comments.py`: Checks for preceding comments on functions and two-blank-line separation between functions.
- `cd godot-final-project && python3 tools/check_blocks.py`: Identifies code blocks within functions that follow a blank line without a preceding comment.
- `cd godot-final-project && python3 tools/check_warnings.py .`: Queries GDScript compiler warnings and static analysis errors via Godot Language Server (requires Godot editor open).
- `python3 godot-final-project/tools/migrate_requirements.py <mapping.json> [--write]`: Replaces requirement IDs across docs and code.
- `./godot-final-project/run_tests.sh`: Executes all GdUnit4 unit test suites headlessly.

### Scope and Permissions

- Stay within the scope of the task.
- If you discover related issues outside scope, report them first.
- If something outside scope must change for correctness, explain why and get explicit approval before proceeding.
- Never refactor, rename, reorganize, or clean up unrelated code without asking.
- If you notice unnecessary redundancy, mention it to the user and acquire permission before working on it.
- Make the minimal changes required to solve the problem.
- Match existing style and project conventions.

### Problem Solving and Approaches

- State your assumptions explicitly.
- State your recommendations explicitly.
- State when a simpler approach exists.
- State options when multiple approaches exists.

### Quality, Testing, and Error Handling

- Never write fallbacks, dummy return values, or broad try/catch blocks that swallow errors just to make a build or test pass. Fallbacks are banned outright.
- Never guess at multiple root causes by adding conditional patches for each. Identify the single root cause with evidence first.
- Explicitly list every assumption introduced during the build so the user can audit them.
- Trust mathematical determinism and test oracles over probability. If a test or command fails, report the exact failure honestly rather than bypassing pre-commit hooks or hardcoding outputs.

### Transparency and Honesty

- If the user has requested for an overly large or vague task that poses high risk of failure, inform the user right away and propose a better solution

### Development Ideology

- Modularity: Code must be partitioned along functional and domain boundaries.
- Avoid God Objects: Prevent central coordination classes (`World`, `Character`) from accumulating domain mechanics. New map-level systems must be designed as dedicated `World___Manager` classes, and character systems as composed components, following `Documentation/Architecture.md`.
- Functional Splitting: Never split files or introduce artificial abstractions based purely on file size or line count budgets. Decompose code strictly along distinct functional and domain responsibilities.

### Development Procedure

1. Knowledge Gap Analysis
2. Planning
3. Test Creation
4. Implementation
5. Cleaning Up

### Knowledge Gap Analysis

1. Inspect the task list
2. Collect requirements related to the task list entry
3. Identify potential knowledge gaps that need to be answered before implementation
	- Identify any contradictions within the requirements and implemented code
	- Identify any unclear requirements
4. Consult the user to fill knowledge gaps:
	- Present to the user the list of contradictions
	- Present to the user the list of unclear requirements
	- Prompt the user to provide information to answer the questions
5. Repeat step 3 and 4 until everything is clear
6. Reorganize the task list

## Planning

1. Plan the tests needed to verify the success or failure of the implementation
2. Decompose the task list into manageable tasks and subtasks
3. Plan the completion of the tasks

### Test Creation

1. Create GDUnit4 test cases
2. If the implementation introduces or modifies player-facing gameplay (not strictly a backend change):
	- Create or update a dedicated test scenario scene in `scenes/debug/` named descriptively (e.g., `test_<feature_name>.tscn`)
	- Configure the test scenario with the exact conditions needed to test and experience the feature immediately, skipping character/world creation.
	- Inside Test Instructions.md, add the click by click instructions for testing followed by the expected outcome.

## Implementation

1. Implement
2. Test
3. Repeat

- When using placeholder assets, create dedicated files in their target asset directories with "_placeholder" at the end of the filename (e.g., `item_sword_placeholder.png`) to make placeholders obvious, and wire them directly into scenes/resources so they can be replaced later simply by dropping in new files with matching names
- Halt if uncertain or unclear during implementation, and fall back to asking the user questions to solve contradictions or request for information

### Cleaning Up

1. If the implementation involves player-facing gameplay, prompt the user to run the test scenario
2. Get verification from the user before removing the task from the task list and committing the changes

### Code Documentation

- Comments above functions to explain what they do
- Comments above each block of code within a function to explain what they do
- Functions ordering within a file
- Function and variable names are specific, clear, not generic, and gives a clear idea of what it is used for
- Line spacing separating blocks of code within a function

## Directory

- Documentation/Requirements/
- Documentation/Task List.md
- Documentation/Questions.md
- Documentation/Ideas.md
- Documentation/Bug Tracker.md
- Documentation/Architecture.md - where to add things, how problems are reported, host and client, checks
- Documentation/Requirements/Turn Rules.md - the turn system's rules (TR ids cited by code and tests)
- Documentation/Code Review.md - known limits waiting for a requirements
- Documentation/Test Instructions.md - click by click instructions and expected outcomes for test scenarios
- godot-final-project/tools/ - automated requirement audit, comment check, and linter utilities
- Elin/ - decompiled version of Elin for reference
- Elin-Research/ - organize knowledge extracted from Elin

## Documentation

### Requirements

- Two table formats are recognized:
	- **Functional Requirements Table**: `| ID | Requirements | Priority |` for system logic, mechanics, state transitions, algorithms, and behavioral constraints
	- **Entity Catalog Table**: Domain-specific columns (e.g. `| Entity | Category | Attributes | Trigger / Behavior | Status |`) placed immediately below the relevant requirement section for enumerating bounded game content entities (Stats, Skills, Equipment Types, Tools, Stations, Roles, Tiers)
- Functional requirements define how systems operate and reference the catalog (e.g., "Each skill has an associated attribute defined in the Skill Catalog"); catalogs enumerate the specific entities and their properties
- ID should be composed of three alphabets + a hyphen + a number (exception: `Turn Rules.md` uses immutable `TR-` IDs)
- Priority and Catalog Status:
	- Critical
	- High
	- Medium
	- Low
	- Implemented
- Requirements within each prefix section must be contiguous and numbered sequentially without gaps
- Requirements must be written with consistent terminology
- Requirements must be simple, specific, and measurable
- Requirements must only do one thing and describe one thing
- Requirements that are complex must be split up
- When a requirement is split, the first part keeps its id and the new parts take the next free number
- Requirements must only contain statements that the user has confirmed on
- Requirements should not overlap as much as possible
- Requirements should be categorized and subcategorized
- Requirements that need to be repeated across multiple categories should utilize wikilinks instead of being rewritten

### Questions and Ideas

- Questions.md holds the list of unanswered questions by the user
- Ideas.md holds ideas jotted down by the user that has not been turned into requirements
