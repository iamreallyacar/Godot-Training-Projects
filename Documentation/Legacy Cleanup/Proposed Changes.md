# Proposed Changes

Proposed wording only. The user applies these. Agents may not edit `AGENTS.md` beyond its Verification Tools section, and this task may not edit `Documentation/Task List.md`. Each change shows the current text (**Before**) and the proposed text (**After**). Line breaks and tabs in the Before blocks match the current files.

The proposals use no requirement IDs. `audit_requirements.py` scans every `.md` under `Documentation/`, so an ID quoted here would become a dangling citation once that prefix exists again.

---

## 1. `AGENTS.md`

### 1.1 Hard Rule 3: replace with a Legacy reference rule

**Before**

```markdown
3. Requirements are the source of truth. Existing code and tests predate the requirements rewrite and are not authoritative. When they conflict with a requirement, report the conflict; do not silently "fix" either side.
```

**After**

```markdown
3. Requirements are the source of truth. Legacy reference: the code and tests from before the rebuild are archived under the git tag `legacy-v0` and are never authoritative.
	- Read them only through `git show legacy-v0:<path>` (find paths with `git ls-tree -r --name-only legacy-v0`). Never check them out or copy files from them.
	- Use them only for engine or API technique, such as ENet setup, atomic file writes or GdUnit4 usage. Never take gameplay from them: no behaviour, number, formula, rule, order of operations, edge case or player-facing text.
	- List every legacy file you read, and what you used from it, in the Final Report.
	- When code or tests written during the rebuild conflict with a requirement, report the conflict; do not silently "fix" either side.
```

### 1.2 Workflow step 1.3: second bullet

**Before**

```markdown
3. Identify:
	- contradictions or ambiguity within those requirements
	- contradictions between the requirements and the existing code or tests
	- any gameplay detail needed for implementation that no requirement states
```

**After**

```markdown
3. Identify:
	- contradictions or ambiguity within those requirements
	- contradictions between the requirements and the code or tests written during the rebuild (legacy code is never compared against; see Hard Rule 3)
	- any gameplay detail needed for implementation that no requirement states
```

### 1.3 Current Phase: add the phases

**Before**

```markdown
## Current Phase

The project is in the requirements rewrite phase. No coding is being done.

- Trusted sources: `Documentation/Requirements/`, `Documentation/Questions.md`, `Documentation/README.md` and `Documentation/Task List.md`.
- Do not read the code, the tests, `Documentation/Architecture.md` or `Documentation/Drafts/`. The code and Architecture.md are outdated and will be rewritten. Drafts are the user's unfiltered notes, not a reliable source; read them only when the user asks.
- Until this section is removed, ignore Workflow steps that refer to the code, tests or Architecture.md.
```

**After**

```markdown
## Current Phase

The project moves through these phases in order. Each phase starts only when the user says so. The user updates the "Current phase" line.

1. **Requirements rewrite**: the user answers `Documentation/Questions.md`; agents help through Requirements Work. No coding. This continues alongside the later phases.
2. **Triage**: every file in `godot-final-project/` is classified in `Documentation/Legacy Cleanup/Triage.md`. Done.
3. **Clean slate**: tag the current commit `legacy-v0`, then remove everything Triage marks delete or rewrite later.
4. **Architecture**: rewrite `Documentation/Architecture.md` from scratch.
5. **Rebuild**: one Task List entry per session through the Workflow, in the order the Task List gives.

Current phase: 1 and 2.

- Trusted sources: `Documentation/Requirements/`, `Documentation/Questions.md`, `Documentation/README.md` and `Documentation/Task List.md`. From phase 4, also the rewritten `Documentation/Architecture.md`. From phase 5, also the code and tests written during the rebuild.
- Until phase 3 is done, do not read the code or the tests in `godot-final-project/` unless the user authorizes it for a task. After phase 3, legacy code is read only under Hard Rule 3.
- Until phase 4 is done, do not read `Documentation/Architecture.md`; it describes the legacy code.
- Do not read `Documentation/Drafts/`. Drafts are the user's unfiltered notes, not a reliable source; read them only when the user asks.
- Until phase 5, ignore Workflow steps that refer to the code, tests or Architecture.md.
```

### 1.4 New rule: per-entry data files

Proposed as a new Hard Rule 9, because it applies in every phase. It could go in Current Phase instead if the user would rather keep the Hard Rules short.

**Before**

```markdown
8. Read before you answer or act. Search the trusted sources (see Current Phase) for relevant information first. Ask the user only what those sources cannot answer. Every answer, plan or question lists the files you read.
```

**After**

```markdown
8. Read before you answer or act. Search the trusted sources (see Current Phase) for relevant information first. Ask the user only what those sources cannot answer. Every answer, plan or question lists the files you read.
9. Do not read per-entry data files (one file per item, species, class or similar entry, such as `godot-final-project/data/items/`) unless the task concerns those specific entries. Learn the data format from `Documentation/Architecture.md` and the schema script instead. When a task does concern specific entries, read only those entries.
```

### 1.5 Final Report: a line for legacy use (supports 1.1)

**Before**

```markdown
4. Technical decisions and assumptions
5. Conflicts found between requirements, code and tests
6. Open questions
```

**After**

```markdown
4. Technical decisions and assumptions
5. Conflicts found between requirements, code and tests
6. Open questions
7. Legacy files read through `legacy-v0`, and what was used from each (Hard Rule 3), or "none"
```

### 1.6 Directory: new entries (optional)

The `godot-final-project/scenes/debug/` entry was already removed, with the user's permission (2026-10-29).

**Before**

```markdown
- `godot-final-project/tools/`: requirement audit, comment check and linter utilities
```

**After**

```markdown
- `Documentation/Legacy Cleanup/`: triage of the legacy code and the clean-slate plan
- `godot-final-project/data/`: per-entry data files (see Hard Rule 9)
- `godot-final-project/tools/`: requirement audit, comment check and linter utilities
```

---

## 2. `Documentation/Task List.md`

### 2.1 Agent Task: replace items 2 and 3

**Before**

```markdown
## Agent Task

1. Guide user to complete answering all the questions
2. Inspect code part by part and remove code that conflicts with requirements
3. Restructure code base for a more sustainable and maintainable architecture in the long run, and update architecture.md
```

**After**

```markdown
## Agent Task

1. Guide user to complete answering all the questions
2. Clean slate (done on 2026-10-29 apart from the commit; see the Clean slate result in `Documentation/Legacy Cleanup/Triage.md`)
	1. Tag the current commit `legacy-v0` and confirm with `git show legacy-v0:godot-final-project/project.godot`
	2. Edit `project.godot`: remove the three autoload entries, unset `run/main_scene`, remove the `toggle_inventory` input action. Keep `assets/`
	3. Delete every file Triage marks delete or rewrite later, with its `.uid` file; keep `tests/` with a `.gitkeep`
	4. Delete the local `.godot/` and `reports/` folders (git-ignored; Godot regenerates `.godot/`)
	5. Check: the editor opens with no script errors, `run_tests.sh` exits 0 with "No test cases found", and the Verification Tools show no findings
3. Rewrite `Documentation/Architecture.md` from scratch, without reading the old version. It covers:
	1. Folder layout, and where each kind of code goes (managers, components, actions, UI)
	2. Host and client rules every feature follows
	3. How failures are reported, with no fallbacks (replacing the default-on-bad-value patterns listed in Triage)
	4. Data layout: thousands of item entries (and species, classes and similar) live as data files outside `Documentation/Requirements/`, are found by id, and are checked when loaded (a missing or repeated id fails loudly). The requirements hold the rules and fields; the data files hold the entries. Where each entry's numbers are confirmed is a question for the user
	5. Save format and versioning
	6. Regression suite, so earlier features don't break: every Implemented requirement keeps at least one test; every task runs all suites and is not Done while any fails; a test for an Implemented requirement changes only when the user changes that requirement
	7. Test scenario scenes and their shared harness
	8. Updating `tools/audit_requirements.py` to the new requirement ID format, once the user settles that format
4. Rebuild, one entry per session through the Workflow, in dependency order. Start a system only when all of its requirements are Confirmed:
	1. Arithmetic
	2. Stats, Progression
	3. Time, Turn Rules
	4. Map and movement
	5. Hit Rules
	6. Later systems are added here by the user as their requirements are Confirmed
```

---

## Notes for the user

- **Infrastructure in the rebuild order.** The order in 2.1 is the one given in the brief. It has no slot for the infrastructure the triage removes: networking, save files, title screen and pause menu, test-scenario harness. `Turn Rules.md` already refers to saving, loading and returning to the title screen, and `AGENTS.md` says every gameplay feature follows the host/client rules. You may want an "infrastructure skeleton" entry before or alongside step 3. That entry would still need its own Confirmed requirements (for example from `Multiplayer.md` and `Save and Load.md`).
- **"Map and movement"** is my label. It is probably `World.md` plus the pathfinding parts of `Controls.md`; that is your call.
- **"Fully Confirmed" cannot be checked yet.** The user decided (2026-10-29) not to add IDs, Priority or Status while requirements are still being rearranged. Step 4's gate and Hard Rule 4 (cite requirement IDs) therefore need another way to cite and confirm requirements before the rebuild starts, or the IDs get added once the arrangement settles.
- **Current Phase (1.3).** The clean slate is done, so if 1.3 is applied, its "Current phase" line should name phases 1 and 4 (or whichever you start next), and phase 3 should read "Done".
- **Hard Rule 3's technique allowance.** The infrastructure most likely to be read for technique (save I/O, typed save reading, settings) is also the most fallback-heavy. The Architecture.md failure-reporting section (2.1, item 3.3) should exist before any legacy file is read.
