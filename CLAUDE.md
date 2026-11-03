# CLAUDE

## Methodology

- Incremental Development
- Spec Driven Development
- Test Driven Development

## Current Phase

- The requirements phase is closed and the First Slice, the framework, is done. Every feature slice is followed by a Hardening Slice; the current one is in `Documentation/Agent Task List.md`
- Build what the current slice needs
- Requirements and open items (`[?]`, `[Conflict]`, `[Provisional]`) never block code
- When something needed is missing, pick the simplest option that fits the requirements, write it into the requirements marked `[Provisional]`, and keep going
- Build one visible step at a time, then stop so the user can look at it
- Within a step, ask the user only when the work cannot continue without their answer
- Never add anything silently: every invented rule, system or number is marked `[Provisional]`
- Note: user is manually vetting requirement files and simplifying requirements to streamline focus
- Vetted: affinity and karma, appearance, arithmetic, teams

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

## Writing Requirements

Applies to new text and to existing lines when a task touches them; no dedicated rewrite pass.

- Combine lines into one bullet only when they share a subject and a trigger; split a bullet that needs a second "if"
- State each fact once, in the file that owns it
- Use `Label: value` for numbers and short facts
- Keep correct grammar; fragments are fine. Drop a word only if the line still has one meaning
- Link only when the rule depends on the target, as `[[File#Heading]]`
- Use a table only for a grid of data, with no padding spaces; content tables move to `data/`
- Mark gaps and contradictions with the tags under Open Items in `Documentation/README.md`, never in a separate list
- Keep headings stable: tests and Slice Status cite them

## Agent Document Upkeep

`Documentation/Architecture.md` and `Documentation/Agent Task List.md` are trimmed as part of every update, so they never need a cleanup pass. Replace outdated text in the same edit; do not append beside it.

- Architecture.md says how the code is now and where new code goes: structure, reasons, what must stay true, engine workarounds, and measured limits that still affect decisions. A fresh agent must be able to place new code correctly from it
- It holds no history, dates, plans, session notes, test results, or detail the code already shows
- The task list holds only what is left to do and Slice Status. A fresh agent must be able to pick up the next step from it
- A finished step or slice is deleted, keeping only what it leaves open; how it works goes in Architecture.md
- Next Session is overwritten each session and holds only what that session needs
- Slice Status keeps every Partial and Not started row with its Missing cell, as short as it can be; Done rows are deleted when their slice finishes
- A decision that is settled moves to where it applies, and its task list line goes
- Past about 30,000 characters in Architecture.md or 15,000 in the task list, stop and review what no longer earns its place. These numbers prompt a review; they are not limits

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
- Open items (see Open Items in `Documentation/README.md`) only point out contradictions or gaps, on the line they belong to: a missing formula, number, rule or decision that a planned requirement needs in order to function, or two documents that disagree. Never add open items or ask questions that explore possibilities of new content or features (for example "are there bosses?", "does Affinity decay?", "should species have special abilities?"). If a requirement works as written, there is no question to ask.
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
- Documentation/README.md: table of contents for the requirement files, and the open item tags
- Documentation/Requirements/: requirement files
- Documentation/Requirements/Turn Rules.md: the turn system's rules
- Documentation/Requirements/Time.md: the world clock, calendar and weekly cycle
- Documentation/Game Design.md: design principles every new system must follow
- Documentation/Agent Task List.md: current phase, next steps and backlog for agents
- Documentation/Agent Notepad.md: notepad for agents to keep information that are important to bring to the next session but don't fit elsewhere
- Documentation/Bug Tracker.md: track unresolved bugs
- Documentation/Test Manual.md: the user's manual playtest checks; update it whenever what is playable changes
- Documentation/Architecture.md: structure of the code, where to add new code
- Documentation/Asset List.md: used to track implementation of assets; tracks placeholder asset and whether it has been replaced with real assets
- godot-final-project/: the Godot project; its structure is in `Documentation/Architecture.md`
- godot-final-project/tools/: game capture, requirement audit and code checks. `tools/README.md` says what each script does and how to run it; check it before writing a helper script
