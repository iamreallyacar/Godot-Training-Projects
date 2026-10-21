# CLAUDE

# Directory

- Documentation/Features/
- Documentation/Task List.md
- Documentation/Questions.md
- Documentation/Bug Tracker.md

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
