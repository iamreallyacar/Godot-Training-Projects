# CLAUDE

IMPORTANT: CLAUDE.MD IS BEING REWRITTEN. EVERY RULE HERE APPLIES IN FULL UNTIL IT IS CHANGED

## Methodology

- Incremental Development
- Spec Driven Development
- Test Driven Development

## Current Phase

- The requirements phase is closed. The project is building the First Slice in `Documentation/Agent Task List.md`, which is the framework every later feature builds on; the Second Slice follows it
- Build only what the current slice needs. The First Slice is allowed to build a framework piece before any content needs it, but only a piece that meets its membership rule in the task list, and each with one minimal real user in the same slice
- Requirements, open questions and `[Provisional]` items never block code
- When something needed is missing, pick the simplest option that fits the requirements, write it into the requirements marked `[Provisional]`, list it under Provisional Equations in `Documentation/Questions.md`, and keep going
- Build one visible step at a time, then stop so the user can look at it
- Within a step, ask the user only when the work cannot continue without their answer
- Never add anything silently: every invented rule, system or number is marked `[Provisional]`

## Design Philosophy

- Modularity
- Maintainability
- Flexibility

## Coding Standards

- Each file should be 300 lines at most
- Each function should be 50 lines at most
- Balance formulas use named constants that are easy to adjust; this never shapes or blocks a system's design (see Tunable Balance Formulas in `Documentation/Game Design.md`)
- Fail loudly: a missing value, an impossible state or behaviour no requirement plans is an error, never a fallback or a default

## Communication

- Honesty and clean solutions are heavily valued over speed.
- State assumptions and recommendations explicitly.
- If a request is too large and risky to complete in one go, carry out task decomposition, then inform the user you have opt to perform a task decomposition first.

## Guidelines

- At the start of each session, clearly define the success criteria of the session so that the session can be carried out productively with an end goal in mind
- Read relevant documents before responding to ensure that your response aligns with existing information
- Questions for the user (`Documentation/Questions.md`) only point out contradictions or gaps: a missing formula, number, rule or decision that a planned requirement needs in order to function, or two documents that disagree. Never ask questions that explore possibilities of new content or features (for example "are there bosses?", "does Affinity decay?", "should species have special abilities?"). If a requirement works as written, there is no question to ask.
- The same rule applies to the task list (`Documentation/Agent Task List.md`): tasks and their open items only cover gaps, contradictions and work the user asked for, never ideas that explore new content.
- Track implementation against requirements by heading, as described under Tracking in `Documentation/Architecture.md`: tests cite the headings they check, and Slice Status in the task list is updated with every change.

## Key Instructions

- Closing: if it's clear the user intends to close the session, ensure everything that needs to be remembered for the upcoming session is stashed away somewhere, the task list is updated, and everything is committed and pushed by the end of the session.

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

- .claude/skills/: currently empty.
- Documentation/README.md: table of contents for the requirement files
- Documentation/Requirements/: requirement files
- Documentation/Requirements/Turn Rules.md: the turn system's rules
- Documentation/Requirements/Time.md: the world clock, calendar and weekly cycle
- Documentation/Game Design.md: design principles every new system must follow
- Documentation/Agent Task List.md: current phase, next steps and backlog for agents
- Documentation/User Task List.md: the user's own tasks
- Documentation/Agent Notepad.md: notepad for agents to keep information that are important to bring to the next session but don't fit elsewhere
- Documentation/Questions.md: open questions for the user
- Documentation/Bug Tracker.md: track unresolved bugs
- Documentation/Architecture.md: structure of the code, where to add new code
- Documentation/Asset List.md: used to track implementation of assets; tracks placeholder asset and whether it has been replaced with real assets
- Documentation/Story/: game storyline; agents ignore
- Documentation/Drafts/: user's brain dump and notes directory; agents ignore
- godot-final-project/: the Godot project; its structure is in `Documentation/Architecture.md`
- godot-final-project/tools/: requirement audit, comment check and linter utilities
