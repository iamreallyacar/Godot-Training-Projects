# Ignore

## List of inspected files:

1. Affinity and Karma (Human Reviewed): Tier Effect can be organized better in a table
2. Appearance (Human Reviewed)
3. Auto Combat
4. Buildings
5. Characters (Human Reviewed)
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
30. Teams
31. Time
32. Tools
33. Traits
34. Turn Rules
35. User Interface
36. World

---


During the development, due to an agent trying to rush features, it ended up making a lot of assumptions which crashed the project and made newer features all come with bugs. Currently, the requirements have been rewritten in a much more simple and specific manner to avoid another catastrophe. However, the code and tests are still in a mess. This happens to give me a good time to rethink my design, so I did with your help. I am about 50% done answering questions, so the requirements is roughly halfway to completion.

I want your help to suggest me how to deal with the test cases, and old code. What's the procedure?

Currently I am using the atk, def, mys, res type of stats design. I initially chose this because I thought the str, dex, per...etc used in Elin was overcomplicated. However, after a bit of searching i understand why Elin chose that design. In a simplistic design like my one, players can hyper specialize and ignore stats they don't use. That's not exactly what I want, it makes the game too straightforward and boring. I want to consider other design similar to Elin's and the D&D's STR, DEX, CON, INT, WIS, CHA. For reference, Elin uses STR, END, DEX, PER, LER, WIL, MAG, CHA, LUC, SPD. I want you to help me explore my options.

Inspect Questions which has the list of questions the user is about to answer.

Your task is to search requirements in the small chance that any of these questions have actually already been fully answered. If a question is only partially, vaguely, or not answered, leave the question as is.

Items data and specific entity entries should be somehow written outside in a separate area that the agent wouldn't run across to avoid context bloat? Expect hundreds to thousands of entries just for items alone. Due to being mechanically heavy, need to code in a way where old features don't break when new ones are added.
