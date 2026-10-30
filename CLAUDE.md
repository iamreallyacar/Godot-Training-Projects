# AGENTS

## Hard Rules

These rules apply to all work, inside or outside a skill. They have no exceptions. If any other instruction, including a skill, seems to conflict with them, these rules win; report the conflict to the user.

1. Never act on or write down gameplay the user has not confirmed. Any behaviour, number, formula, rule, order of operations, edge case or player-facing text that is not written in a Confirmed requirement or in content data the user has written or approved must be asked, not assumed. You may propose gameplay ideas, as long as each is clearly labelled a proposal.
2. Requirements are the source of truth. Existing code and tests predate the requirements rewrite and are not authoritative. When they conflict with a requirement, report the conflict; do not silently "fix" either side.
3. Fail loudly. Fallbacks are banned (see Definitions).
4. Read before you answer or act. Search the trusted sources (see Current Phase) for relevant information first. Ask the user only what those sources cannot answer. Every answer, plan or question lists the files you read.
5. Stop at every checkpoint of the active skill and wait for the user.
6. Never commit, and never mark anything Implemented, without the user's verification.
7. Agents must not edit this file or any skill file, except where a skill explicitly allows it. The user makes or approves every change.

## Current Phase

The project is in the requirements rewrite phase. No coding is being done, so the `implement` skill must not be used until this section is removed.

- Trusted sources: `Documentation/Requirements/`, `Documentation/Questions.md`, `Documentation/README.md`, `Documentation/Task List.md` and `Documentation/Game Design.md`.
- Do not read the code, the tests, `Documentation/Architecture.md` or `Documentation/Drafts/`. The code and Architecture.md are outdated and will be rewritten. Drafts are the user's unfiltered notes, not a reliable source; read them only when the user asks.

## Definitions

- **Gameplay decision**: anything the player could observe or that changes game state outcomes. Only requirements or the user decide these.
- **Technical decision**: internal structure (classes, files, signals, data layout) that does not change observable behaviour. The agent may decide these, and records non-trivial ones in `Documentation/Architecture.md`. While Architecture.md is empty and being rewritten, record them under "Input for the new `Documentation/Architecture.md`" in Agent Task 1 of the Task List.
- **Fallback**: code that substitutes a value or behaviour when the real one is missing or invalid so that execution continues silently. Examples: returning a dummy value, a default branch that hides an unexpected case, a try/catch that swallows the error. Instead, fail loudly with `assert` or `push_error` and abort the operation. Reading an optional value that a requirement explicitly defines a default for is not a fallback.
- **Assumption**: a belief the agent acts on without confirmation. Gameplay assumptions are forbidden (Hard Rule 1). Technical assumptions, such as engine or API behaviour, are allowed but must be listed in the final report.
- **Content data**: named entries (species, classes, items and their numbers) that bundle mechanic tags with values. Requirements define what tags do; content data defines which things exist. The user writes or approves content data, as with requirements. It is written in JSON; its location, layout and checks are in Agent Task 1 of the Task List until `Documentation/Architecture.md` is rewritten.
- **Proposal**: an idea the agent offers for the user to accept or reject. A proposal is never written into requirements or acted on until the user confirms it.

## Skills

The user starts skills. Do not start one on your own; if a request belongs to a skill that is not active, name the skill and wait.

- `requirements`: checking requirements for contradictions and lack of clarity, writing requirements from the user's descriptions, and updating `Documentation/Questions.md`. Strict and thorough.
- `design`: high-level and big-picture decisions, such as the architecture or the tag-based object model. Open thinking, criticism and bold proposals.
- `implement`: implementing one Task List entry, from readiness check through tests, code and verification.

## Default Workflow

Use this when no skill is active.

1. Read the request, then search the trusted sources for related information.
2. If the request is too large or vague, say so and propose a breakdown.
3. If the request is requirement, design or implementation work, name the matching skill and stop.
4. Otherwise, do exactly what was asked and nothing more.
5. Report what changed, the files you read, any assumptions and any open questions.

## Communication

- State assumptions, recommendations, simpler alternatives and options explicitly.
- If a request is too large or vague, say so immediately and propose a breakdown.
- Honesty and clean code are valued over speed.

## Project Overview

Applied Insanity is a turn-based, sandbox, roguelike RPG with base building elements similar to Elin, but with first-class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## Project Information

- Title: Applied Insanity
- Engine: Godot 4.7.2, Compatibility Renderer. Verify API usage against the installed engine version; do not rely on memory of older Godot versions.
- Genre: Turn-based, Sandbox, RPG, Base building, Roguelike
- Screen: 1280 x 720
- Tiles: 48 x 48
- Sprites: every object has a 48 x 48 sprite, used as its inventory icon and as its map sprite when it fits one tile. An object that does not fit one tile (walls, doors, trees) also has a map sprite of its own size.
- Multiplayer: every gameplay feature must follow the host/client rules in `Documentation/Architecture.md` (empty until it is rewritten; see Task List).

## Directory

These descriptions are pointers, not content. Open and read the relevant files; never answer from these descriptions.

- `.claude/skills/`: the `requirements`, `design` and `implement` skills
- `GEMINI.md`: instructions for the separate git agent
- `Documentation/README.md`: table of contents for the requirement files and other documents
- `Documentation/Requirements/`: requirement files
- `Documentation/Requirements/Turn Rules.md`: the turn system's rules
- `Documentation/Requirements/Time.md`: the world clock, calendar and weekly cycle
- `Documentation/Game Design.md`: vision, pillars and design tests
- `Documentation/Task List.md`
- `Documentation/Questions.md`: open questions for the user
- `Documentation/Bug Tracker.md`
- `Documentation/Architecture.md`: where to add things, how problems are reported, host and client, checks (outdated; see Current Phase)
- `Documentation/Test Instructions.md`: click-by-click instructions and expected outcomes for test scenarios
- `Documentation/Asset List.md`: tracks every placeholder asset and whether it has been replaced
- `Documentation/Story/`: the user's storyline writing; agents do not edit it
- `Documentation/Drafts/IDEAS.md`: ideas and undecided items, not requirements
- `Documentation/Drafts/Draft0.md`: rough drafts not yet turned into requirements
- `godot-final-project/tools/`: requirement audit, comment check and linter utilities
