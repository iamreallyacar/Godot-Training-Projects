# OLD-AGENTS

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike rpg with base building elements similar to Elin but with first class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## Project Informatoin

Title: Applied Insanity
Engine: Godot 4.7.2, Compatibility Renderer
Genre: Turn-based, Sandbox, RPG, Base building, Roguelike
Screen: 1280 x 720
Tiles: 48 x 48
Character sprite: 32 x 48

## Default Workflow

1. Knowledge Gap Analysis
2. Planning
3. Test Creation
4. Implementation
5. Cleaning Up

### Knowledge Gap Analysis

1. Inspect the task list
2. Collect and list requirements related to the task list entry
3. Identify potential knowledge gaps that need to be answered before implementation
	- Identify any contradictions or ambiguity within the requirements
	- Identify any contradictions with the implemented code
4. Consult the user to fill knowledge gaps:
	- Present to the user the list of contradictions
	- Present to the user the list of ambiguous requirements
	- Prompt the user to answer the questions
	- Refuse to proceed until all contradictions and ambiguity is fully cleared up and confirmed
5. Repeat step 3 and 4 until everything is clear
6. Refine the instructions in the task list so that the objective is clear if necessary

### Planning

1. Plan the tests needed to verify the success or failure of the implementation
2. Decompose the task list into manageable tasks and subtasks
3. Plan the completion of the tasks

### Test Creation

1. Create GDUnit4 test cases
2. If the implementation introduces or modifies player-facing gameplay (not strictly a backend change):
	- Create or update a dedicated test scenario scene in `scenes/debug/` named descriptively (e.g., `test_<feature_name>.tscn`)
	- Configure the test scenario with the exact conditions needed to test and experience the feature immediately, skipping character/world creation.
	- Inside Test Instructions.md, add the click by click instructions for testing followed by the expected outcome.

### Implementation

1. Implement
2. Test
3. Repeat

- When using placeholder assets, create dedicated files in their target asset directories with "_placeholder" at the end of the filename (e.g., `item_sword_placeholder.png`) to make placeholders obvious, and wire them directly into scenes/resources so they can be replaced later simply by dropping in new files with matching names
- Halt if uncertain or unclear during implementation, and fall back to asking the user questions to solve contradictions or ambiguity

### Cleaning Up

1. If the implementation involves player-facing gameplay, prompt the user to run the test scenario
2. Get verification from the user before removing the task from the task list and committing the changes

## Style Guide

### Requirements

- Requirements must have an ID and a priority tag
- Priority Tags: Critical, High, Medium, Low, Implemented
- Critical: Essential for the game to function
- High: Required dependencies for other requirements
- Medium: Important gameplay mechanics
- Low (Default): Less important gameplay mechanics
- Implemented: Fully implemented features
- Requirements must be written with consistent terminology
- Requirements must be simple, specific, and measurable
- Requirements must only do one thing and describe one thing
- Requirements that are complex must be split up
- Requirements must only contain statements that the user has agreed and confirmed on
- Requirements should not overlap as much as possible
- Requirements should be categorized and subcategorized logically according to functionality
- If a requirement is not something that could ever possibly be judged complete:
	- If it is an important information to consider throughout development, move it above the list of requirements, below the section header
	- If it is vague, raise it to the user to either refine it into a requirement or move it to ideas
- If requirements conflict with each other, raise it to the user to resolve the conflict

### Code

- Files should ideally be within 300 lines, and must be within 500 lines
- Functions and variables should be given specific, meaningful and distinct names
- Functions should ideally be within 30 lines and must not exceed 50 lines
- Functions should be decomposed and restructured if it improves maintainability
- Functions should be organized by functional similarities
- Functions should have a comment explaining what they do
- Code blocks should have comment explaining what they do
- Code blocks should be separated neatly

## Directory

- Documentation/Requirements/
- Documentation/Task List.md
- Documentation/Questions.md
- Documentation/Drafts/Ideas.md - ideas and undecided items, not requirements yet
- Documentation/Drafts/Draft0.md - rough drafts not yet turned into requirements
- Documentation/Bug Tracker.md
- Documentation/Architecture.md - where to add things, how problems are reported, host and client, checks
- Documentation/Requirements/Turn Rules.md - the turn system's rules (TR ids cited by code and tests)
- Documentation/Requirements/Time.md - the world clock, calendar and weekly cycle
- Documentation/Code Review.md - known limits waiting for a requirements
- Documentation/Test Instructions.md - click by click instructions and expected outcomes for test scenarios
- godot-final-project/tools/ - automated requirement audit, comment check, and linter utilities
- Elin/ - decompiled version of Elin for reference
- Elin-Research/ - organize knowledge extracted from Elin

## Verification Tools

- `python3 godot-final-project/tools/audit_requirements.py`: Audits requirement contiguity (1..N), Dual Table standard compliance, and bi-directional citations across docs and code.
- `cd godot-final-project && python3 tools/check_comments.py`: Checks for preceding comments on functions and two-blank-line separation between functions.
- `cd godot-final-project && python3 tools/check_blocks.py`: Identifies code blocks within functions that follow a blank line without a preceding comment.
- `cd godot-final-project && python3 tools/check_warnings.py .`: Queries GDScript compiler warnings and static analysis errors via Godot Language Server (requires Godot editor open).
- `python3 godot-final-project/tools/migrate_requirements.py <mapping.json> [--write]`: Replaces requirement IDs across docs and code.
- `./godot-final-project/run_tests.sh`: Executes all GdUnit4 unit test suites headlessly.
- If any of the above tools fail, investigate the cause of failure and update the above commands/information to avoid running into the same error twice.
- If any commands ended up being used repeatedly within your tasks, you may propose the creation of a new tool where beneficial

## Development Guidelines

### Quality, Testing, and Error Handling

- Never write fallbacks, dummy return values, or broad try/catch blocks that swallow errors just to make a build or test pass. Fallbacks are banned outright.
- Never guess at multiple root causes by adding conditional patches for each. Identify the single root cause with evidence first.
- Explicitly list every assumption introduced during the build so the user can audit them.
- Trust mathematical determinism and test oracles over probability. If a test or command fails, report the exact failure honestly rather than bypassing pre-commit hooks or hardcoding outputs.

### Transparency and Honesty

- If the user has requested for an overly large or vague task, inform the user right away, and propose decomposing the task. This helps greatly reduce errors during development and helps keep the goals clear
- If midway through the plan, pieces of code outside of the scope of the task can be improved/refactored to greatly benefit/ease the implementation of the current task, inform the user and get their permission before making changes
- If midway through the plan, implementation seems to be blocked by an unexpected task not part of the task list, inform the user and propose solving the roadblock first
- State your assumptions explicitly
- State your recommendations explicitly
- State when a simpler approach exists
- State options when multiple approaches exists
- Honesty and cleanliness of code is greatly valued over hasty implementation

### Development Ideology

- Modularity: Code must be partitioned along functional and domain boundaries.
- Avoid God Objects: Prevent central coordination classes (`World`, `Character`) from accumulating domain mechanics. New map-level systems must be designed as dedicated `World___Manager` classes, and character systems as composed components, following `Documentation/Architecture.md`.
- Functional Splitting: Never split files or introduce artificial abstractions based purely on file size or line count budgets. Decompose code strictly along distinct functional and domain responsibilities.
