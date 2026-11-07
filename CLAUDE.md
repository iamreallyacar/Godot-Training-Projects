# CLAUDE

## GUIDELINES

- Large tasks: if the task given is large, decompose the task list first before starting.
- Assumptions: if you had to make any assumptions to carry out a task, clearly state the assumptions you had to make.
- Failures: if you run into errors more than three times within a session, cleanly remove the problematic code, and report the failure to the user.
- Clean solutions: if an idea, requirement, or implementation is not very well thought out and pose risks for technical debt in the future, stop before implementing, explain the risks to the user, and propose a cleaner alternative
- Transparency: before beginning any work, clearly state the goal you are working towards
- Relevant contexts: discover any relevant documentation or code before starting any tasks
- Knowledge gaps: if instruction or documentation files relevant to the task has contradictions or knowledge gaps that obstructs the task, mark the problematic instructions or statements within the files
- Language: responses should be written in easy to understand high school level language where possible

## CODING STYLE GUIDE

- Function and variables should be given specific and distinguishable names
- Comments should be written for things the code cannot explain itself
- Files and functions should each do one job at one level of detail; split code out when it represents its own concept or is reused elsewhere, never only to reduce length
- Fail loudly: errors should show up clearly, be acknowledged, and not suppressed away.
- Existing code should be cleaned up if you stumble upon them and they very clearly violate the above rules
- Strict typing: use the strictest type checking the language and project tooling support, annotate function signatures and public interfaces, and avoid escape hatches such as any, untyped casts, or ignore directives unless a comment explains why they are needed
- Config variables: do not hardcode values that may change between environments or deployments; read them from the project's existing config mechanism, never commit secrets, and document each new variable where the project documents its config
- GDScript typing: the project treats untyped code as a compile error, tests included; a value from a Dictionary, an Array or a `Variant` goes into a typed local before it is passed on or called: `var first: StringName = pair[0]`, not `String(pair[0])`
- Long linear code, such as a `match` or a list of checks, may stay long
- Past about 60 lines in a function or 400 in a file, stop and review: split it if a real concept is hiding inside, otherwise leave it; these numbers prompt a review, they are not limits
- Every file keeps a one-line comment at the top saying what it is for, and test files keep their `# Covers:` lines
- Balance formulas use named constants that are easy to adjust

## DOCUMENTATION STYLE GUIDE

- Applies to every markdown file
- First heading is always title of the markdown file
- Line break before and after each heading except for the first
- Line break before and after bullet lists
- Headings, plain text, bullet points, and tables
- No bold, italics, underline, or strike through
- Bullet points should be combined if they share a subject and trigger
- Split a bullet that needs a second "if"
- State each fact once, in the file that owns it
- Use `Label: value` for numbers and short facts
- Keep correct grammar; fragments are fine; drop a word only if the line still has one meaning
- Link only when the rule depends on the target, as `[[File#Heading]]`
- Use a table only for a grid of data, with no padding spaces; content tables move to `godot-final-project/data/`
- Keep headings stable: tests and Slice Status cite them
- These rules apply to new text and to existing lines when a task touches them; there is no dedicated rewrite pass

## VERIFICATION

- Run the headless tests on every change, then check the test count: a compile failure can leave an old test report and a passing audit
- Take 1 to 3 frames per visible step with `godot-final-project/tools/capture.gd` and look at them; do not use computer use
- Verify Godot API usage against the installed engine version; do not rely on memory of older Godot versions

## PROJECT OVERVIEW

- Title: Applied Insanity
- Description: a turn-based, sandbox, roguelike RPG with base building elements. Heavily inspired by Elin, but with first-class multiplayer support and cultivation elements like in Amazing Cultivation Simulator
- Stack: Godot 4.7.2 with the Compatibility Renderer, GDScript, gdUnit4 for tests, Python for the tools in `godot-final-project/tools/`

## DIRECTORY

- `Documentation/README.md`: table of contents for the requirement files, first-version scope and the open item tags
- `Documentation/Agent Task List.md`: task list
- `Documentation/Architecture.md`: code architecture
- `Requirements/`: requirement folder
- `Documentation/Game Design.md`: design principles every new system must follow
- `Documentation/Agent Notepad.md`: notes agents keep between sessions
- `Documentation/Bug Tracker.md`: unresolved bugs
- `Documentation/Test Manual.md`: the user's manual playtest checks; update it whenever what is playable changes
- `Documentation/Asset List.md`: placeholder assets and whether they have been replaced
- `Notes/`: the user's own notes, ideas and story writing
- `godot-final-project/`: the Godot project; its structure is in `Documentation/Architecture.md`
- `godot-final-project/tools/`: game capture, requirement audit and code checks; `tools/README.md` says what each script does and how to run it, so check it before writing a helper script
