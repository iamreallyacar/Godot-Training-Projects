# CLAUDE

## Methodology

- Incremental Development
- Spec Driven Development
- Test Driven Development

## Current Phase

- The requirements phase is closed and the First Slice, the framework, is done. The project alternates between the Hardening Slice and the Second Slice in `Documentation/Agent Task List.md`
- Build what the current slice needs
- Requirements, open questions and `[Provisional]` items never block code
- When something needed is missing, pick the simplest option that fits the requirements, write it into the requirements marked `[Provisional]`, list it under Provisional Equations in `Documentation/Questions.md`, and keep going
- Build one visible step at a time, then stop so the user can look at it
- Within a step, ask the user only when the work cannot continue without their answer
- Never add anything silently: every invented rule, system or number is marked `[Provisional]`

## Design Philosophy

See Integrated Systems, Modular Implementation in `Documentation/Game Design.md`.

## Coding Standards

- Strict typing: every variable, argument and return value declares its type, and the project treats untyped code as a compile error. A value from a Dictionary, an Array or a `Variant` goes into a typed local before it is passed on or called: `var first: StringName = pair[0]`, not `String(pair[0])`. This applies to tests too. A compile failure can leave an old test report and a passing audit, so check the test count after every run
- A function does one job at one level of detail
- Split out code when the piece is a concept with its own name, or is reused or tested alone. Never split only to reduce length
- Long linear code, such as a `match` or a list of checks, may stay long
- Past about 60 lines in a function or 400 in a file, stop and review: split it if a real concept is hiding inside, otherwise leave it. These numbers prompt a review; they are not limits
- Names are specific and easy to search: `save_problems`, not `problems`
- Comment only what code cannot say: why it works this way, what must stay true, engine workarounds. If a comment explains what code does, rename or restructure the code instead
- Every file keeps a one-line comment at the top saying what it is for, and test files keep their `# Covers:` lines
- Existing code is cleaned up to these rules when a task touches it, not in a dedicated pass
- Balance formulas use named constants that are easy to adjust; this never shapes or blocks a system's design (see Tunable Balance Formulas in `Documentation/Game Design.md`)
- Fail loudly: a missing value, an impossible state or behaviour no requirement plans is an error, never a fallback or a default

## Verification

- Run the headless tests on every change
- Take 1 to 3 frames per visible step with `godot-final-project/tools/capture.gd` and look at them; do not use computer use

## Communication

- Honesty and clean solutions are heavily valued over speed.
- State assumptions and recommendations explicitly.
- If a request is too large and risky to complete in one go, carry out task decomposition, then inform the user you have opt to perform a task decomposition first.

## Guidelines

- When a request leaves the end goal open, state the goal you are working to before starting
- Read relevant documents before responding to ensure that your response aligns with existing information
- Questions for the user (`Documentation/Questions.md`) only point out contradictions or gaps: a missing formula, number, rule or decision that a planned requirement needs in order to function, or two documents that disagree. Never ask questions that explore possibilities of new content or features (for example "are there bosses?", "does Affinity decay?", "should species have special abilities?"). If a requirement works as written, there is no question to ask.
- The same rule applies to the task list (`Documentation/Agent Task List.md`): tasks and their open items only cover gaps, contradictions and work the user asked for, never ideas that explore new content.
- Track implementation against requirements by heading, as described under Tracking in `Documentation/Architecture.md`: tests cite the headings they check, and Slice Status in the task list is updated with every change.

## Key Instructions

- Closing: if it's clear the user intends to close the session, ensure that Agent Task List.md, Agent Notepad, and relevant Documentation are up to date. Irrelevant information should be cleaned up, and information relevant to future sessions should be stashed. Assume that the user will start a fresh session.

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike RPG with base building elements. Heavily inspired by Elin, but with first-class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## Project Information

- Title: Applied Insanity
- Engine: Godot 4.7.2, Compatibility Renderer. Verify API usage against the installed engine version; do not rely on memory of older Godot versions.
- Genre: Turn-based, Sandbox, RPG, Base building, Roguelike
- Screen: 1280 x 720
- Tiles: 48 x 48
- Sprites: every object has a 48 x 48 sprite, used as its inventory icon and as its map sprite when it fits one tile. An object that does not fit one tile (walls, doors, trees) should have a separate map sprite of its own size.

## Directory

These descriptions are pointers, not content. Open and read the relevant files; never answer from these descriptions.

- .claude/skills/: empty.
- Documentation/README.md: table of contents for the requirement files
- Documentation/Requirements/: requirement files
- Documentation/Requirements/Turn Rules.md: the turn system's rules
- Documentation/Requirements/Time.md: the world clock, calendar and weekly cycle
- Documentation/Game Design.md: design principles every new system must follow
- Documentation/Agent Task List.md: current phase, next steps and backlog for agents
- Documentation/Agent Notepad.md: notepad for agents to keep information that are important to bring to the next session but don't fit elsewhere
- Documentation/Questions.md: open questions for the user
- Documentation/Bug Tracker.md: track unresolved bugs
- Documentation/Architecture.md: structure of the code, where to add new code
- Documentation/Asset List.md: used to track implementation of assets; tracks placeholder asset and whether it has been replaced with real assets
- godot-final-project/: the Godot project; its structure is in `Documentation/Architecture.md`
- godot-final-project/tools/: game capture, requirement audit and code checks. `tools/README.md` says what each script does and how to run it; check it before writing a helper script
