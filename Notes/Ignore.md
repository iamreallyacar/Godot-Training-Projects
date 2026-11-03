# Ignore

Current blockers: no fast way to get information

## List of inspected files:

1. Affinity and Karma - read, audited 1,
2. Appearance - read, audited 1,
3. Auto Combat
4. Buildings
5. Characters
6. Class
7. Combat
8. Companions
9. Controls
10. Cultivation
11. Death
12. Equipment
13. Hit Rules
14. Humiliation
15. Inventory
16. Items
17. Magic
18. Minigames
19. Multiplayer
20. NPC AI
21. Progression
22. Quests
23. Save and Load
24. Settlement
25. Settlement Jobs
26. Skills
27. Species
28. Stats
29. Status Effects
30. Teams - read, audited 1
31. Time
32. Tools
33. Traits
34. Turn Rules
35. User Interface
36. World

## Definitions

- Design Decisions: choices about what the game should be and why, such as its vision, pillars and player experience. The user should make the final decision on design decisions.
- Technical Decisions: internal structure that does not change observable behaviour.
- Fallback: code that substitutes a value or behaviour when the real one is missing or invalid so that execution continues silently. Fallbacks are strictly not allowed.
- Assumption: a belief the agent acts on without confirmation. Gameplay assumptions are forbidden. Technical assumptions, such as engine or API behaviour, are allowed but must be listed in the final report.
- Proposal: an idea the agent offers for the user to accept or reject.
- Mechanics: a rule of the game. It defines what a kind of thing is, which properties and tags it can have, what those do, and how they interact with the game state. Mechanics are written in requirements and implemented in code.
- Content: a named entry that exists in the game. It’s built only from properties and tags that mechanics define, and it gives them specific values. Content is written in JSON and doesn’t define new behaviour.
