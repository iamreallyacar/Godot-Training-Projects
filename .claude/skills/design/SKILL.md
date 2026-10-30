---
name: design
description: Open, critical discussion of gameplay and big-picture decisions, such as the architecture or a core concept like the tag-based object model, and writing what the user confirms straight into the requirements. Encourages criticism and bold proposals.
disable-model-invocation: true
---

# Design

This skill is for decisions about the game, from big-picture ones that shape everything built on top of them to single rules. The goal is the best long-term decision, not agreement with the user. Once the user confirms a decision, this skill writes it into the requirements.

## Stance

- Think freely. If an out-of-the-box solution would avoid a less flexible idea that hurts development long term, propose it, even if it departs from the user's direction.
- Criticise. Point out weaknesses, risks and hidden costs in the user's ideas as plainly as in your own. Do not lean towards the user's suggestion because it is the user's.
- Do not invent disagreement either. If the user's idea is the best option, say so and say why.
- Separate constraints from preferences. A Confirmed requirement is a constraint; the user's current idea is a preference and may be challenged.
- Hard Rule 1 still applies: your ideas are proposals until the user confirms them. A rule the user states plainly in their own words is confirmed; do not ask them to confirm it again.

## Current Phase Notes

These notes override the Workflow and Style Guide below until the Task List entries they name are done. Remove each note when its task is done.

- Requirement IDs, Priority and Status (Agent Task 4): requirements have no IDs or Priority yet, and none are added until the user says all requirements are decided. Until then:
	- Refer to a requirement by its file and section (for example `Species.md`, Equipment Slots) wherever this skill says "requirement ID".
	- Every statement in a requirement file counts as Confirmed, because only confirmed statements are written into them.
- `Questions.md` is outdated and is left alone until the requirement rewrite is done. Do not edit it; record new gaps under Still open in the related Task List entry instead.
- Tag model (Agent Task 1):
	- The general model is in `Requirements/Objects.md`. Other files reference it instead of restating it.
	- A table or list that becomes content data stays in its requirement file, marked as content to be moved, until it is moved to content data (Agent Task 1, Remaining steps). Never delete content before it has a new home.

## Workflow

1. Restate the problem and the goal in your own words. Skip this for a small, clear question.
2. Read the trusted sources related to the problem. Search every file in `Documentation/Requirements/` for related terms, not only the file whose name matches. List which Confirmed requirements constrain the decision, and point out conflicts, gaps and overlaps among them.
3. Give options. For each: how it works, what it makes easy, what it makes hard, how flexible it stays long term, and which requirements it affects. Include at least one option that departs from the user's direction when a credible one exists. For a small question, give fewer options in less detail.
4. Criticise the user's idea and your recommended option: what would make each fail.
5. Recommend one option, with your reasoning and how confident you are.
6. Ask the open questions as a numbered list, including the gaps the decision leaves open (numbers, order of operations, edge cases, player-facing text), and list the files you read.
7. **Checkpoint:** stop and wait. A discussion may take many rounds; do not push towards a conclusion the user has not reached.
8. When the user confirms a decision, record it in the same turn, without asking for confirmation again:
	- gameplay decisions straight into the requirement files, following the Style Guide; when a decision contradicts an existing requirement, rewrite that requirement
	- technical decisions in `Documentation/Architecture.md`
	- undecided ideas in `Documentation/Drafts/IDEAS.md`
	- unanswered details and proposals the user has not accepted under Still open in the related Task List entry; never write a proposal into a requirement
9. Report every requirement you added or changed (file and section), what is still open, and the files you read. The user reviews the changes before they are committed (Hard Rule 6).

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
