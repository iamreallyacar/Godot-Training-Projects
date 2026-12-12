# AGENTS

## WORKFLOW

Start every session by reading `TASKS.md` to see the current status, active milestone, and what comes next.

Keep layer boundaries crisp using three terms only:

- **System**: the whole product seen from the outside as one sealed box.
- **Component**: one major architectural part named in `ARCHITECTURE.md`.
- **Module**: a file, class, or function inside a component.

### Part 1: Specification (Phases 0–4, once per version)

Each layer keeps the layer below it accountable and traces upward (`README` <- `REQUIREMENTS` <- `SYSTEM` <- `ARCHITECTURE` <- `TASKS`):

0. **Project brief (`README.md`)**: Why the project exists, what is in and out of scope, and the core user flow.
1. **Requirements (`REQUIREMENTS.md`)**: User problems, acceptance criteria, and constraints. No technology or implementation choices.
2. **System design (`SYSTEM.md`)**: Observable external behavior, interfaces, data formats, edge cases, and failure handling. No internal code structure.
3. **Architecture (`ARCHITECTURE.md`)**: Components, responsibilities, acyclic connections, data flows, key technical decisions, and stack/tooling invariants. No function signatures or class internals.
4. **Milestones (`TASKS.md`)**: Ordered, balanced vertical slices delivering working end-to-end value (avoid both mega-milestones and tiny micro-slices).

**Execution rule**: Run straight through Phases 0–4 in one continuous pass without pausing for routine phase approvals. Stop mid-way only if you hit a genuine decision affecting direction, scope, UX, constraints, risk, or long-term consequences. Before presenting the package, run one fresh-context subagent pass over Phases 0–4 to catch contradictions, missing edge cases, or layer leaks. Present the completed Phases 0–4 package (plus diagrams if helpful) once for user approval before writing code.

### Part 2: Milestone Execution (repeats for each milestone in `TASKS.md`)

1. **Slice & Black-Box Contract Tests**:
   - Break the active milestone into 3–8 concrete vertical tasks in `TASKS.md` (do not write `MODULES/*.md` function blueprints).
   - Write a small, focused set of black-box behavioral/contract tests directly from `SYSTEM.md` and `REQUIREMENTS.md` covering core rules and subtle edge cases. Keep them purely black-box—no empty unit stubs and no fragile DOM selectors.
   - Ensure the project has a single deterministic `verify` command (strict typecheck, lint, format check, build, and full test suite).

2. **Build & Test (task by task)**:
   - Implement each task against real running code, adding unit, integration, and UI/E2E tests alongside it. For browser/UI flows that open views, dialogs, or controls, assert real viewport visibility (`toBeInViewport()` or equivalent), not just DOM presence.
   - Run `verify` after each task until it exits `0`, then make one clean atomic commit per task.

3. **Fresh Adversarial Verification**:
   - Once all milestone tasks are committed and `verify` is green, launch a **fresh subagent** with zero builder chat history—give it only `README.md`, `REQUIREMENTS.md`, `SYSTEM.md`, `ARCHITECTURE.md`, the milestone git diff, and the runnable repository.
   - The verifier must actively try to break the milestone:
     - **Correctness & edge cases**: Probe boundary values, failure recovery, concurrency/ordering, data integrity, and security/trust boundaries against `SYSTEM.md`. Write failing regression tests for any real bugs found.
     - **Live active check**: Run and exercise the real app (interactive flows, viewport fit, reload/error states) rather than auditing statically.
     - **Test signal & maintainability**: Flag tests that merely mirror implementation, god-files, swallowed errors, type escape hatches, or boundary violations.
   - Fix confirmed defects (keeping new regression tests intact) and re-run `verify`. If a finding remains unresolved after two fix passes, stop and escalate to the user.
   - Update `TASKS.md` (and any higher doc whose truth changed), then present a concise milestone summary and what to playtest.

### Changes & Upstream Fixes

- **Going back up**: If implementation exposes a gap or contradiction in a higher spec, update the highest affected doc first (asking the user only if it changes direction, scope, UX, constraints, or risk) before continuing.
- **Post-completion changes**: Enter at the highest layer whose truth changes:
  - *Single bug fix (specs still hold)*: write a failing regression test -> fix -> `verify` -> fresh adversarial verification -> commit.
  - *Small feature or bundled fixes*: update only affected higher docs, append a milestone in `TASKS.md`, and run Part 2.
  - *Major new version or scope change*: start at Phase 0 (`README.md`).

## GUARDRAILS

- **User involvement**: Stop and ask the user only for decisions affecting project direction, scope, user experience, constraints, risk, or long-term consequences—plus the consolidated Phases 0–4 approval and milestone playtests. For small, easily reversible choices, decide autonomously and note them in your summary.
- **Purpose check**: Keep work strictly inside the scope of `README.md`. Do not invent unrequested features or UI. Treat the five-floor dungeon as a sandbox test map, not a puzzle game: design mechanics that make sense in a real sandbox rather than bending rules to satisfy a puzzle.
- **Test integrity**: Never edit, skip, or weaken an existing passing test to make broken code pass. If an existing test is genuinely wrong or outdated, stop and explain why to the user before changing it.
- **Deterministic verification**: Never declare a task or milestone done while `verify` fails. Rely on compiler, linter, and executable test checks rather than manual promises.
- **Atomic commits**: Commit one logical change per task with a concise imperative message. Never push or merge without user approval.
- **Single source of truth**: Keep each fact in one document and reference it elsewhere instead of duplicating it.

## CODE STYLE

- **Meaningful names**: Give files, functions, and variables specific, unambiguous names.
- **Focused structure**: Keep files and functions cohesive at one level of detail; split growing files before they become monoliths. Extract helpers only for real concepts or actual reuse.
- **Why-only comments**: Explain non-obvious intent or invariants; never restate what the code already says.
- **Explicit errors**: Never swallow errors or fall back to silent defaults. Catch only for real recovery (retry or documented fallback) with clear logging; otherwise propagate with context.
- **Strict typing**: Use the strictest type/compiler settings available. Annotate public interfaces and avoid `any`, untyped casts, or lint/type ignores unless justified by an inline comment.
- **Config & secrets**: Keep environment-specific values in documented config and fixed values in named constants. Never commit secrets.

## REPOSITORY MAP

- `AGENTS.md`: workflow, guardrails, and code style
- `README.md`: project brief, scope, and user flow
- `REQUIREMENTS.md`: user needs, acceptance criteria, and constraints
- `SYSTEM.md`: external behavior, interfaces, edge cases, and failure handling
- `ARCHITECTURE.md`: components, connections, data flows, and technical invariants
- `TASKS.md`: current status, milestones, and active milestone tasks
