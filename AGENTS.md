# AGENTS

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike rpg with base building elements similar to Elin but with first class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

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
- Notes:
	- If any of the above tools fail, investigate the cause of failure and update the above commands/information to avoid running into the same error twice.
	- If any commands ended up being used repeatedly within your tasks, you may propose the creation of a new tool where beneficial

### Scope

- Focus within the scope of the task
- If the scope of the task given is large, propose breaking down the task into smaller parts before execution

### Coding Style

- Files should ideally be written within 300 lines
- Functions and variables should be given specific, meaningful and distinct names
- Functions should ideally be  written within 30 lines and should not exceed 50 lines if possible
- Functions should be broken down if it improves maintainability and that the split cleanly separates functionalities
- Functions should be organized by functional similarities within a file
- Functions should have a comment before explaining what they do
- Code Blocks should have comment before explaining what they do
- Code Blocks should be separated neatly by empty lines within a function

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
2. Collect and list requirements related to the task list entry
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

- Priority Tags:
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
- Requirements must only contain statements that the user has confirmed on
- Requirements should not overlap as much as possible
- Requirements should be categorized and subcategorized
- Requirements that need to be repeated across multiple categories should utilize wikilinks instead of being rewritten
- If a requirement is not something that could ever possibly be judged complete:
	- If it is an important information to keep in mind, move it above the list of requirements, right below the section header
- If requirements conflict with each other

### Questions and Ideas

- Questions.md holds the list of unanswered questions by the user
- Ideas.md holds ideas jotted down by the user that has not been turned into requirements
