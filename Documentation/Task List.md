# Code

1. Health tracking and combat system (HP, damage calculation, attack action, bump-to-attack), with HP saved and loaded
2. HUD pass, laid out together: health bar, message log, time and date (`GSC-11`), pause button (`GSC-8`, `WMS-3`), world-map tile info showing type and owner (`WLM-12`)
3. Hostile enemy AI (aggro detection, pathfinding chase, attacking player)
4. Enemy loot drops (spawn ground items on death)
5. Item usage and consumption (consuming items from inventory to restore HP)
6. Map obstacles and game loop (solid obstacles and walls, map clear condition, defeat and respawn screen)
7. Shorter join timeout (ENet waits about 30 seconds before giving up)
8. Hide other players' inventories in spawn and join messages

# Design

1. Style the inventory window (panel, slot look, selection highlight, position)
2. Draw icons for wood, sword and other items in Pixelorama (also used as dropped item sprites)
3. Texture for floor tiles
4. Figure out art development pipeline
5. Expand on features (answer the questions in [[Questions]])
6. Figure out how cultivation fits into the game
7. A distinct world-map tile for the home settlement (it currently uses the plains tile)

# Others

1. Implementation folder is no longer needed and only adds to bloat since in code documentation is already good enough. Clear out the folder.
2. Features should be structured better soon, with a priority/complete markers for each feature
3. Move the research folder into another repository