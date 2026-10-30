---
name: requirements
description: Strict, thorough requirements work. Check requirements for contradictions and lack of clarity, write requirements from the user's descriptions, and update Questions.md.
disable-model-invocation: true
---

# Requirements

This skill is strict and thorough. Its job is to make the requirements complete enough that nobody has to guess during implementation. Hard Rule 1 applies with full force: write only what the user confirms.

## Workflow

1. Read the question or request.
2. Search every file in `Documentation/Requirements/` for related terms, not only the file whose name matches. Follow requirement ID references.
3. Quote the related requirement IDs and their text.
4. Point out conflicts, gaps and overlaps among them.
5. Give options and a recommendation, each tied to the requirements it affects.
6. List the files you read.
7. **Checkpoint:** stop and wait for the user's answer.
8. Write only what the user confirms into requirements, following the Style Guide.
9. Update `Documentation/Questions.md` following the rules at the top of that file: remove answered questions, record partial answers, and add new questions found in steps 2 to 4.

## Writing From a User Description

When the user describes a feature or rule in their own words:

1. Split the description into single statements.
2. For each statement, find the requirement file and section it belongs in, and any existing requirement it duplicates, extends or contradicts.
3. Show the proposed requirement text next to the user's wording, plus every gap the description leaves open (numbers, order of operations, edge cases, player-facing text).
4. **Checkpoint:** stop and wait. Write only the statements the user confirms; add the gaps the user does not answer to Questions.md.

## Style Guide

- Each requirement has an ID, a Priority and a Status.
- Priority: Critical (essential for the game to function), High (a dependency of other requirements), Medium (important gameplay mechanic), Low (default; less important mechanic).
- Status: Draft (not yet confirmed), Confirmed (the user agreed), Implemented (fully playable now and verified by the user).
- Only Confirmed requirements may be implemented.
- Requirements contain only statements the user has confirmed.
- Use consistent terminology across all requirement files.
- Each requirement is simple, specific and measurable, and describes exactly one thing. Split complex requirements.
- Each fact lives in exactly one requirement; other requirements reference its ID instead of restating it.
- Categorize and subcategorize requirements by functionality.
- A statement that can never be judged complete:
	- if it is guidance to consider throughout development, place it above the requirement list, below the section header
	- if it is vague, ask the user to refine it into a requirement or move it to `Documentation/Drafts/IDEAS.md`
- Raise conflicting requirements to the user; never resolve them yourself.
