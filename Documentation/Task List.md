# Code

1. Confirm before leaving the game with unsaved changes: Load, Return to Title, Quit and closing the window (`SAV-7`, `SAV-8`)
2. Warn the host before leaving the game that other connected players will be disconnected (`HST-5`)
3. Tell clients sent back to the title screen that the host closed the current save (`HST-4`)
4. Fix the world clock bug where a faster NPC blocks a player's step while time advances (do with the world clock, see [[Implementation/World#World Clock]])
5. Health tracking and combat system (HP, damage calculation, attack action, bump-to-attack), with HP saved and loaded
6. HUD (health bar and message log)
7. Hostile enemy AI (aggro detection, pathfinding chase, attacking player)
8. Enemy loot drops (spawn ground items on death)
9. Item usage and consumption (consuming items from inventory to restore HP)
10. Map obstacles and game loop (solid obstacles and walls, map clear condition, defeat and respawn screen)
11. Test loading a save from the pause menu while clients are connected
12. Shorter join timeout (ENet waits about 30 seconds before giving up)
13. Hide other players' inventories in spawn and join messages

# Design

1. Style the inventory window (panel, slot look, selection highlight, position)
2. Draw icons for wood, sword and other items in Pixelorama (also used as dropped item sprites)
3. Texture for floor tiles
4. Figure out art development pipeline
5. Expand on features (answer the questions in [[Open Questions]])
6. Figure out how cultivation fits into the game
7. World map
