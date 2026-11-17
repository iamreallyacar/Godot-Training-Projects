# CLAUDE

## GUIDELINES

- Task decomposition: always decompose tasks before writing them into the task list
- Relevant contexts: discover any relevant documentation or code before starting any tasks
- Assumptions: if you had to make any assumptions to carry out a task, clearly state the assumptions you had to make
- Transparency: before beginning any work, clearly state the goal you are working towards
- Failures: if you fail to resolve an error more than three times within a session, cleanly remove any new code that may have introduced the error, stop, and report the problem to the user
- Clean solutions: if an idea, requirement, or implementation is not very well thought out and pose risks for technical debt in the future, stop before implementing, investigate better solutions, explain the risks to the user, and propose your alternative solutions
- Contradictions: if instructions or documentation files relevant to the assigned task has contradictions that obstructs the task, investigate the contradiction, explain it to the user, and provide the user suggestions
- Knowledge gaps: if instructions or documentation files relevant to the assigned task has knowledge gaps that obstructs the task, has no obvious options, and assumptions would be difficult to change down the line, investigate the knowledge gap, explain it to the user and provide the user suggestions
- Subagents: if a task has clear parts that can be completed in isolated sessions with no issues, you may opt to deploy subagents to keep the session context clean. Every subagent runs on Sonnet: always pass model "sonnet" explicitly when launching one, never Opus or Fable, unless the user names a different model for that task. Subagents may also be utilized to perform review at the end of tasks with a fresh and less biased context
- Long waits: subagents never wait on slow work such as bulk downloads, long builds, or rate-limited services, because a subagent cannot idle and must poll, and every poll costs a full turn. Split the work instead: a subagent prepares a script and its inputs, the main agent runs the script as a background task and idles until it is notified, then a subagent handles the results. The script writes its full log to a file and prints only a short summary, works sequentially with pauses when the service is rate limited, and only one script runs against the same service at a time
- Test driven development: tests should be written before code. When requirement changes, tests should be changed before code.
- Small steps: build one visible step at a time, then stop so the user can look at it
- Questions: ask the user only when the work cannot continue without their answer, and keep replies short
- Provisional: the open item tags are under Open Items in `Requirements/README.md`. When a small piece that is easy to swap out later is missing, such as a formula or a number, put in the simplest option that fits and mark it `[Provisional]` so work continues; when the missing decision shapes future code, is hard to reverse, or other features or requirements will depend on it, stop and ask instead
- Nothing silent: every rule, system or number you invent is marked `[Provisional]`
- Open items and tasks: they only cover gaps, contradictions and work the user asked for, never ideas for new content (such as "are there bosses?" or "does Affinity decay?"); if a requirement works as written, there is no question to ask
- Hardening: a Hardening Slice follows every feature slice: it fixes what the feature slice showed and adds no player-facing content. A hardening step is built only when it fixes a risk that exists now; anything waiting on a system or a measured problem goes to Deferred Hardening in `TASKS.md`
- Slice scope: build what the current slice needs, and put content a slice uses into content data as it is needed, not the whole catalog at once. After a Hardening Slice, ask the user which system to build next
- Requirement tracking: a test cites each requirement heading it checks, and Slice Status in `TASKS.md` is updated with every change; the rules are under Tracking in `TESTING.md`
- Closing: when the user ends the session, update Next Session in `TASKS.md` and every file the session's work changed; assume the next session starts fresh

## CODING STYLE GUIDE

- Function and variables should be given specific and distinguishable names
- Comments should only be written for things the code cannot explain itself
- Files and functions should each do one job at one level of detail; split code out when it represents its own concept or is reused elsewhere
- Fail loudly: errors should show up clearly, be acknowledged, and not suppressed away
- Strict typing: use the strictest type checking the language and project tooling support, annotate function signatures and public interfaces, and avoid escape hatches such as any, untyped casts, or ignore directives unless a comment explains why they are needed
- Config variables: values that may change between environments, deployments, or project version should be read from configs instead of being hardcoded, never commit secrets, and document each new variable where the project documents its config
- GDScript typing: the project treats untyped code as a compile error, tests included; a value from a Dictionary, an Array or a `Variant` goes into a typed local before it is passed on or called: `var first: StringName = pair[0]`, not `String(pair[0])`
- Long linear code, such as a `match` or a list of checks, may stay long
- Past about 60 lines in a function or 400 in a file, stop and review: split it if a real concept is hiding inside, otherwise leave it; these numbers prompt a review, they are not limits
- Every file keeps a one-line comment at the top saying what it is for, and test files keep their `# Covers:` lines
- Config in this project: the tuning numbers of balance formulas. In `damage = a × ATK`, `a` is a named constant at the top of the rule script that owns the formula, named for what it means (such as `MELEE_EVA_MULTIPLIER`), never a literal number inside the formula
- GDScript functions are separated by two blank lines; `godot-final-project/tools/check_spacing.py` checks this

## DOCUMENTATION STYLE GUIDE

- Applies to every markdown file
- First heading is always title of the markdown file
- Line break before and after each heading except for the first
- Line break before and after lists
- Headings, plain text, bullet points, numbered lists, and tables
- No bold, italics, underline, or strike through
- Bullet points and numbered lists should be combined if they share a subject and trigger
- Documents should not hold duplicate information. Each piece of information should only have one source of truth
- Checkboxes (`- [ ]`) only in `PLAYTEST.md`, where the user ticks off checks
- Split a bullet that needs a second "if"
- Use `Label: value` for numbers and short facts
- Keep correct grammar; fragments are fine; drop a word only if the line still has one meaning
- Link only when the rule depends on the target, as `[[File#Heading]]`
- Use a table only for a grid of data, with no padding spaces; content tables move to content data
- Keep requirement headings stable: tests, code comments and Slice Status cite them (see Tracking in `TESTING.md`)
- Replace outdated text in the same edit; never append beside it
- `TASKS.md` holds only what is left to do, and Slice Status; a fresh agent must be able to pick up the next step from it
- `TASKS.md`: a finished step or slice is deleted, keeping only what it leaves open; how it works goes in `ARCHITECTURE.md` or in the code's comments
- `TASKS.md`: a settled decision moves to the file where it applies, and its line there goes
- `TASKS.md`: Next Session is overwritten each session and holds only what that session needs
- `TASKS.md` never holds history, dates or session notes
- `TASKS.md` size: past about 15,000 characters, stop and review what no longer earns its place; this prompts a review, it is not a limit
- `ARCHITECTURE.md` size: past about 20,000 characters, stop and review what no longer earns its place; this prompts a review, it is not a limit
- These rules apply to new text and to existing lines when a task touches them; there is no dedicated rewrite pass

## COMMIT MESSAGE STYLE GUIDE

- 

## RESPONSE STYLE GUIDE

- Language: responses should be written in easy to understand high school level language where possible
- Start your responses with the goal of the assigned task
- Within your responses, group your actions sequentially into sections, explain the actions you carried out within each sections and why you performed them.

## VERIFICATION TOOLS

- Run the headless tests on every change, then check the test count: a script that fails to compile gives "no test cases" with exit code 0, and can leave an old test report and a passing audit
- Take 1 to 3 frames per visible step with `godot-final-project/tools/capture.gd` and look at them; do not use computer use
- Verify Godot API usage against the installed engine version; do not rely on memory of older Godot versions

## DIRECTORY

- `CLAUDE.md`: instructions for agents working in this project
    - Guidelines
    - Coding style guide
    - Documentation style guide
    - Commit message style guide
    - Response style guide
    - Verification tools
    - Directory
- `README.md`: general overview of the project
    - Project overview (title, description, stack)
    - Purpose
    - Scope
- `GUIDE.md`: guidance for users
    - User setup, including how to clone and set up to begin using the project
    - Developer setup: developer setup including steps to clone and set up the project for development
- `ARCHITECTURE.md`: how the code is divided, the rules it must follow, how data moves through it while it runs, and where new code goes
    - Structure: mermaid diagram and description of code architecture that describes how responsibility is divided in the code base
    - Design: design choices and rules that must be followed as a result
    - Data flow: mermaid diagram to show data flow and description of how data flows when the project runs
    - Systems: one short section per system naming the part that owns it, the rules it keeps, and where its detailed documentation lives
    - Extending: where to add new systems
- `TASKS.md`: progress tracking for agents and developers
    - Milestones
    - Handover
    - Task list
- `Requirements/`: requirement folder
    - `Requirements/README.md`: index of the requirement files, with one line on what each file covers
    - `Requirements/BACKLOG.md`: ideas and work that are not part of the current version and not yet planned as tasks
- `API.md`: the interfaces between the project's parts and to the outside world: routes, messages, request and answer shapes, error format, and the conventions they follow
- `TESTING.md`: how the project is tested: test levels and what each covers, tools, fixtures and helpers, known gaps, and pitfalls when writing tests
- `BUGS.md`: unresolved bugs
- `PLAYTEST.md`: the user's manual playtest checks
- `ASSETS.md`: every asset and whether it is still a placeholder
- `Notes/`: the user's own notes, ideas and story writing; not for agents, and `.claudeignore` hides it
- `godot-final-project/`: the Godot project; its structure is in `ARCHITECTURE.md`
- `godot-final-project/tools/`: game capture, requirement audit and code checks; `tools/README.md` says what each script does and how to run it, so check it before writing a helper script
