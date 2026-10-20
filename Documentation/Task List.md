# Code

1. Fix NPCs losing their turn when their move is blocked: validate NPC actions and wait instead (`BUG-2`)
2. Health tracking and combat system (HP, damage calculation, attack action, bump-to-attack), with HP saved and loaded
3. HUD (health bar and message log)
4. Hostile enemy AI (aggro detection, pathfinding chase, attacking player)
5. Enemy loot drops (spawn ground items on death)
6. Item usage and consumption (consuming items from inventory to restore HP)
7. Map obstacles and game loop (solid obstacles and walls, map clear condition, defeat and respawn screen)
8. Shorter join timeout (ENet waits about 30 seconds before giving up)
9. Hide other players' inventories in spawn and join messages

# Design

1. Style the inventory window (panel, slot look, selection highlight, position)
2. Draw icons for wood, sword and other items in Pixelorama (also used as dropped item sprites)
3. Texture for floor tiles
4. Figure out art development pipeline
5. Expand on features (answer the questions in [[Open Questions]])
6. Figure out how cultivation fits into the game
7. World map
