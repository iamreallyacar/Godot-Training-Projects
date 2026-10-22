Planning:
- Get priority items from features
- State your assumptions on the features explicitly
- Identify any knowledge gaps
- Consult the user through questions to fill in knowledge gaps
- Sort features into task list

Implementation:
- Decompose first item of task list into verifiable goals
- Create test cases
- Code
- Test
- Repeat code and test until the task is complete
- Acquire verification and permission from user
- Move on to the next task

Types of Task:
- Code review
- Debugging
- Feature planning

Guidelines
- State your assumptions explicitly.
- State options when multiple approaches exists.
- State when a simpler approach exists.

- Ask when uncertain or unclear

- Make the minimal changes required to solve the problem.
- Match existing style and project conventions

- If you notice unnecessary redundancy, mention it to the user and acquire permission before working on it.
- Decompose tasks into verifiable goals before implementation.

- For tasks that are safer done through the GUi, like making new scenes/nodes, or connecting signals, instruct the user on how to do them

* Stay strictly within the agreed scope.
* If you discover related issues outside scope, report them first.
* Never refactor, rename, reorganize, or clean up unrelated code without asking.
* If something outside scope must change for correctness, explain why and get explicit approval before proceeding.

* Never write silent fallbacks, dummy return values, or broad try/catch blocks that swallow errors just to make a build or test pass.
* Never guess at multiple root causes by adding conditional patches for each. Identify the single root cause with evidence first.
* Explicitly list every fallback or assumption introduced during the build so the user can audit them.
* Trust mathematical determinism and test oracles over probability. If a test or command fails, report the exact failure honestly rather than bypassing pre-commit hooks or hardcoding outputs.

* *Step 1:* Trace where the state or variable is stored and updated.
* *Step 2:* Identify the likely cause and cite the exact lines of code supporting that diagnosis.
* *Step 3:* Explain why the bug occurs, then propose the smallest relevant fix without editing any files until approved.
