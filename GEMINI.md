- Documentation/Features/
	- Mainly editted by the user unless instructed
- Documentation/Implementation/
	- Mainly maintained by you whilst the user only intervenes when necessary

- You may execute commands to read the files within the user's project
- Default to making suggestions in the chat unless instructed otherwise

- If the user asks to be guided, give the user step by step instructions. At each step, explain what the changes do and why

# Documentation Conventions

## Features vs Implementation

- Features describe what the user wants: what the player experiences. No mechanism, code names, file names or build status
- Implementation describes what the developers need to get done: a requirement list with a checkbox for build status (`- [x]` built, `- [ ]` to do), plus the technical notes needed to build it
- A bullet in Features ending in `?` is an open question for the user to answer. Questions stay in their category and are never tagged. Once answered, rewrite it as a statement and tag it
- Both folders have one file per category with the same name. Implementation mirrors the `#` and `##` headings of its Features file exactly. Developer-only material goes under `###` headings inside the closest matching section

## Tags

- Every feature (a statement of what the game does) in Features gets a tag: a 3-letter prefix and a number, written in backticks at the start of the bullet, e.g. `- `TRN-2` Faster characters act more often`
- Each `#` category has its own unique prefix, shared by its `##` subcategories, numbered 1, 2, 3, ... in file order. Prefixes are unique across the whole project
- A list that belongs to one feature gets one tag on the lead bullet, with the list items as children. Give separate tags only to items that are separate features
- Numbers are never reused. If a feature is removed, leave its number unused; a new feature takes the next free number even if it sits in the middle of the file
- Every requirement in Implementation carries the tag(s) of the feature(s) it fulfils, after the checkbox: `- [x] `TRN-2, TRN-3` ...`. Several tags are separated by a comma inside one pair of backticks
- Every feature needs at least one requirement. Add a `- [ ]` requirement in the matching Implementation file whenever a feature is added. Technical requirements with no player-facing feature (infrastructure, refactors) have no tag
- Use each fact once. If a rule belongs to two categories, keep it in one home and link to it from the other with a short pointer line (no tag)

## Organisation

- Split a category with many items into `##` subcategories rather than letting one list grow long
- Keep plain-text bullets. Standardise the writing style, but never drop information or make a rule ambiguous
- Keep wikilinks folder-qualified (`[[Features/World#Maps]]`) and update every link to a heading when renaming it
