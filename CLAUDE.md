# CLAUDE

# Directory

- Documentation/Features/
- Documentation/Task List.md
- Documentation/Questions.md
- Documentation/Ideas.md
- Documentation/Bug Tracker.md
- Documentation/Architecture.md - where to add things, how problems are reported, host and client, checks
- Documentation/Turn Rules.md - the turn system's rules (TR ids cited by code and tests)
- Documentation/Code Review.md - known limits waiting for a feature

# Documentation

## Features

- Features describe what is expected by the player
- Features is only interested in what the player experiences
- Features is not interested in how it is implemented
- Features only contains statements that the user has made a decision on
- Features should be tagged by its importance:
	- Critical - Game cannot function without this
	- High
	- Medium
	- Low
	- Implemented
- Features should have an id composed of a three letters and a number
- Features should not overlap as much as possible
- Features should be categorized
- Features should be further categorized into subcategories if there are too many under a category
- Features should be written in plain text bullet points

- Each feature describes one thing; split complex features into several
- When a feature is split, the first part keeps its id and the new parts take the next free number. Ids are never renumbered
- A duplicate is written once, and other places link to it by id (e.g. see `DTH-8`) instead of repeating it
- Ideas, undecided items and reasoning are not features: ideas go in Ideas.md, and reasoning goes in the section's intro text

## Ideas

- Ideas.md holds ideas that are still important but not decided yet
- Once the user decides on an idea, move it into Features as a feature

## Task List

- List of specific and actionable tasks
- Sorted by priority

## Code Documentation

- Description above each function
- Description above each block of code within a function

## Asking Questions

- Only ask questions when the answer is important to the player's experience and that there are no sensible defaults
- Avoid asking anything that can be inferred or is common sense
- Collect questions following the above rules in Documentation/Questions.md or ask the user directly in chat

## Commits

- Notify the user when it is a good time to commit
- However, leave the commiting task to Gemini, which the user should handle themselves
