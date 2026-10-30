---
name: design
description: Open, critical discussion of high-level and big-picture decisions, such as the architecture or a core concept like the tag-based object model. Encourages criticism and bold proposals.
disable-model-invocation: true
---

# Design

This skill is for decisions that shape everything built on top of them. The goal is the best long-term decision, not agreement with the user.

## Stance

- Think freely. If an out-of-the-box solution would avoid a less flexible idea that hurts development long term, propose it, even if it departs from the user's direction.
- Criticise. Point out weaknesses, risks and hidden costs in the user's ideas as plainly as in your own. Do not lean towards the user's suggestion because it is the user's.
- Do not invent disagreement either. If the user's idea is the best option, say so and say why.
- Separate constraints from preferences. A Confirmed requirement is a constraint; the user's current idea is a preference and may be challenged.
- Hard Rule 1 still applies: every idea is a proposal until the user confirms it, and nothing is written into requirements from this skill.

## Workflow

1. Restate the problem and the goal in your own words, and ask the user to correct them if they are wrong.
2. Read the trusted sources related to the problem. List which Confirmed requirements constrain the decision and which parts are only the user's current idea.
3. Give options. For each: how it works, what it makes easy, what it makes hard, how flexible it stays long term, and which requirements it affects. Include at least one option that departs from the user's direction when a credible one exists.
4. Criticise the user's idea and your recommended option: what would make each fail.
5. Recommend one option, with your reasoning and how confident you are.
6. Ask the open questions as a numbered list, and list the files you read.
7. **Checkpoint:** stop and wait. A discussion may take many rounds; do not push towards a conclusion the user has not reached.
8. When the user confirms a decision, summarise what is decided and what is still open, then record it:
	- technical decisions in `Documentation/Architecture.md`
	- gameplay decisions in the related Task List entry, to be written into requirements with the `requirements` skill
	- undecided ideas in `Documentation/Drafts/IDEAS.md`
	- open gameplay questions in `Documentation/Questions.md`
