# Requirements

This folder holds the requirement files; this file is their index.

- A requirement file holds what a rule refers to by name: stats, skills, slot kinds, tiers, and status effects and traits with rules of their own
- A named thing no rule refers to, such as a specific species, item, class or flat-bonus trait, is content and goes in content data, not in a requirement file
- Tuning numbers of mechanics stay in the requirements

## Open Items

Each is tagged on the line it belongs to, never in a separate list; `tools/audit_requirements.py --open` lists them all (see `godot-final-project/tools/README.md`).

- `[?]` marks a blank: a value or rule a planned requirement needs that nobody has decided; it sits where the value goes
- `[Provisional]` starts a line or table cell an agent filled in so work could continue; the user may replace it at any time
- `All [Provisional]` on the first line under a heading tags that whole section
- `[Conflict]` starts a line stating two rules that disagree, or code that disagrees with a rule, and asks which wins
- An untagged line is the user's decision
- Filling a blank, confirming a provisional value or settling a conflict means editing the line and removing the tag

## Objects

- [[Requirements/Objects]]

## Characters

- [[Requirements/Characters]]
- [[Requirements/Species]]
- [[Requirements/Class]]
- [[Requirements/Appearance]]
- [[Requirements/Stats]]
- [[Requirements/Progression]]
- [[Requirements/Skills]]
- [[Requirements/Traits]]
- [[Requirements/Status Effects]]
- [[Requirements/Death]]

## Combat and Magic

- [[Requirements/Combat]]
- [[Requirements/Arithmetic]]
- [[Requirements/Hit Rules]]
- [[Requirements/Auto Combat]]
- [[Requirements/Cultivation]]

## Items

- [[Requirements/Items]]
- [[Requirements/Inventory]]
- [[Requirements/Equipment]]
- [[Requirements/Tools]]

## NPCs and Relationships

- [[Requirements/NPC AI]]
- [[Requirements/Teams]]
- [[Requirements/Affinity and Karma]]
- [[Requirements/Companions]]
- [[Requirements/Humiliation]]

## Settlements

- [[Requirements/Settlement]]
- [[Requirements/Settlement Jobs]]
- [[Requirements/Buildings]]

## World

- [[Requirements/World]]
- [[Requirements/Time]]
- [[Requirements/Turn Rules]]
- [[Requirements/Quests]]
- [[Requirements/Minigames]]

## Interface and Sessions

- [[Requirements/Controls]]
- [[Requirements/User Interface]]
- [[Requirements/Multiplayer]]
- [[Requirements/Save and Load]]

## Backlog

- `BACKLOG.md`: ideas and work that are not part of the current version and not yet planned as tasks
