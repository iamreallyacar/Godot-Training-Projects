# CLAUDE

IMPORTANT: CLAUDE.MD IS BEING REWRITTEN, TAKE THE INSTRUCTIONS HERE LIGHTLY

## Methodology

- Incremental Development
- Spec Driven Development
- Test Driven Development

## Progress

The project is in the initial requirements phase. No implementation should be done until the initial requirement phase is completed.

## Communication

- Honesty and clean solutions are heavily valued over speed.
- State assumptions and recommendations explicitly.
- If a request is too large and risky to complete in one go, carry out task decomposition and inform the user you have opt to perform a task decomposition first.

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike RPG with base building elements similar to Elin, but with first-class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## Project Information

- Title: Applied Insanity
- Engine: Godot 4.7.2, Compatibility Renderer. Verify API usage against the installed engine version; do not rely on memory of older Godot versions.
- Genre: Turn-based, Sandbox, RPG, Base building, Roguelike
- Screen: 1280 x 720
- Tiles: 48 x 48
- Sprites: every object has a 48 x 48 sprite, used as its inventory icon and as its map sprite when it fits one tile. An object that does not fit one tile (walls, doors, trees) also has a map sprite of its own size.
- Multiplayer: every gameplay feature must follow the host/client rules in Documentation/Architecture.md (empty until it is rewritten; see Task List).

## Directory

These descriptions are pointers, not content. Open and read the relevant files; never answer from these descriptions.

- .claude/skills/: currently empty.
- GEMINI.md: instructions for the separate git agent
- Documentation/README.md: table of contents for the requirement files and other documents
- Documentation/Requirements/: requirement files
- Documentation/Requirements/Turn Rules.md: the turn system's rules
- Documentation/Requirements/Time.md: the world clock, calendar and weekly cycle
- Documentation/Game Design.md: vision, pillars and design tests
- Documentation/Task List.md
- Documentation/Questions.md: open questions for the user
- Documentation/Bug Tracker.md
- Documentation/Architecture.md: where to add things, how problems are reported, host and client, checks (outdated; see Current Phase)
- Documentation/Test Instructions.md: click-by-click instructions and expected outcomes for test scenarios
- Documentation/Asset List.md: tracks every placeholder asset and whether it has been replaced
- Documentation/Story/: the user's storyline writing; agents ignore
- Documentation/Drafts/IDEAS.md: ideas and undecided items; agents ignore
- godot-final-project/tools/: requirement audit, comment check and linter utilities
