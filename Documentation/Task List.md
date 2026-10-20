# Code

1. Style the inventory window (panel, slot look, selection highlight, position)
2. Confirm before Return to Title or Quit when there's unsaved progress
3. Character slots and slot picker for joining players (see [[Implementation/Multiplayer#Character Slots]])
4. Fix the world clock bug where a faster NPC blocks a player's step while time advances (do with the world clock, see [[Implementation/World#World Clock]])
5. Health tracking and combat system (HP, damage calculation, attack action, bump-to-attack), with HP saved and loaded
6. HUD (health bar and message log)
7. Hostile enemy AI (aggro detection, pathfinding chase, attacking player)
8. Enemy loot drops (spawn ground items on death)
9. Item usage and consumption (consuming items from inventory to restore HP)
10. Map obstacles and game loop (solid obstacles and walls, map clear condition, defeat and respawn screen)
11. Test loading a save from the pause menu while clients are connected
12. "Connecting…" message and a shorter join timeout
13. Hide other players' inventories in spawn and join messages

# Design

1. Draw icons for wood, sword and other items in Pixelorama (also used as dropped item sprites)
2. Texture for floor tiles
3. Figure out art development pipeline
4. Expand on features (answer the questions in [[Open Questions]])
5. Figure out how cultivation fits into the game
6. World map
