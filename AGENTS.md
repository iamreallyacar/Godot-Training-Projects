# AGENTS

## Guidelines

### Scope and Permissions

- Stay strictly within the agreed scope.
- If you discover related issues outside scope, report them first.
- If something outside scope must change for correctness, explain why and get explicit approval before proceeding.
- Never refactor, rename, reorganize, or clean up unrelated code without asking.
- If you notice unnecessary redundancy, mention it to the user and acquire permission before working on it.
- Make the minimal changes required to solve the problem.
- Match existing style and project conventions

### Problem Solving and Approaches

- Decompose tasks into verifiable goals before implementation.
- State your assumptions explicitly.
- State options when multiple approaches exists.
- State when a simpler approach exists.
- For tasks that are safer done through the GUI, like making new scenes/nodes, or connecting signals, instruct the user on how to do them

### Quality, Testing, and Error Handling

- Never write fallbacks, dummy return values, or broad try/catch blocks that swallow errors just to make a build or test pass. Fallbacks are banned outright.
- Never guess at multiple root causes by adding conditional patches for each. Identify the single root cause with evidence first.
- Explicitly list every assumption introduced during the build so the user can audit them.
- Trust mathematical determinism and test oracles over probability. If a test or command fails, report the exact failure honestly rather than bypassing pre-commit hooks or hardcoding outputs.

### Transparency and Honesty

- Ask when uncertain or unclear during coding and implementation

## Planning

1. Get priority items from requirements
2. Get similar items from requirements that can be implemented together without much overhead
3. Identify knowledge gaps
4. Consult the user to fill knowledge gaps
5. State your assumptions on the requirements explicitly
6. Sort requirements into task list in order of implementation

## Implementation

- Decompose first item of task list into verifiable goals
- Create test cases
- Code
- Test
- If the implementation introduces or modifies player-facing gameplay (not strictly a backend change):
	- Create or update a dedicated test scenario scene in `scenes/debug/` named descriptively (e.g., `test_<feature_name>.tscn`)
	- Configure the test scenario with the exact conditions needed to test and experience the feature immediately, skipping character/world creation.
	- Inside Test Instructions.md, add the click by click instructions for testing followed by the expected outcome.
- Repeat code and test until the task is complete
- When using placeholder assets, create dedicated files in their target asset directories with "_placeholder" at the end of the filename (e.g., `item_sword_placeholder.png`) to make placeholders obvious, and wire them directly into scenes/resources so they can be replaced later simply by dropping in new files with matching names
- Acquire verification from user that the task is completed
- Notify the user when the task is completed and acquire verification from the user before removing from the task list and committing
- Move on to the next task

### Code Documentation

- Description above each function
- Description above each block of code within a function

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

### Task List

- List of specific and actionable tasks
- Sorted by priority

### Ideas

- Ideas.md holds ideas that are still important but not decided yet
- Once the user decides on an idea, deconstruct it into requirements and move it to requirements

## Code Documentation Quality

- Functions ordering within a file
- Line spacing separating blocks of code within a function
- Comments above functions to explain what they do
- Comments above each block of code within a function to explain what they do
- Function and variable names are specific, clear, not generic, and gives a clear idea of what it is used for
