# To-do

1. On screen inventory window
2. Implement health tracking and combat system (HP, damage calculation, attack action, bump-to-attack)
3. HUD (health bar and message log)
4. Implement hostile enemy AI (aggro detection, pathfinding chase, attacking player)
5. Add sprites for dropped item
6. Implement ground items and interaction (spawning items on ground, pickup and drop actions, enemy loot drops)
7. Implement item usage and consumption (consuming items from inventory to restore HP)
8. Add map obstacles and game loop (solid obstacles/walls, map clear condition, defeat/respawn screen)
9. Update save and load system to persist character HP and ground items
10. Add texture for floor tiles
11. Figure out art development pipeline
12. Document project architecture
13. Create requirements list
14. Figure out how to add cultivation elements into the idea
15. Expand on features
16. World Map
17. Implementation document restructure to something closer to requirement engineering

# Completed

## 19-Oct-2026

1. Begin implementing inventory system (no ui)

## 18-Oct-2026

1. Created version 1 character base
2. Replaced color rect with temporary character base
3. Converted feature documentation to checkbox requirements
4. Prepared code for multiplayer implementation
5. Split documentation into Features (player-facing) and Implementation (developer-facing)

## 17-Oct-2026

1. Improved turn handling to prepare for multiplayer implementation

## 16-Oct-2026

1. Added camera to player
2. Implemented energy counter into character
3. Implemented timestamps in saves
4. Implemented resume button
5. Fixed a problem where the field could still be interacted with from the pause menu
6. Reviewed code and fixed some bad practices

## 15-Oct-2026

1. Created character, species, and class logic
2. Reorganised save and load code for a modular approach
3. Split Features.md into parts
4. Investigated how exp gain and feat points work in Elin
5. New Game button always creates a new save file
6. Load Game button brings up a list of save files

## 14-Oct-2026

1. Updated Godot version to 4.7.2
2. Filled in details for Godot version
3. Created new Godot project titled Godot Final Project
4. Created gitignore file for Obsidian
5. Downloaded Obsidian for markdown documentation
6. Filled in details for resolution
7. Removed 3D view for less clutter
8. Set screen resolution
9. Created temporary main screen UI
	1. Created placeholder background
	2. Created placeholder buttons
10. Implemented functionality for Quit
11. Installed Pixelorama
12. Created a green placeholder tile
13. Created a 10 x 10 green tile field
14. Created placeholder for player sprite
15. Created working pathfinding for player
16. Made it so Esc doesn't shut down the game
17. Created a pause menu
18. Made it so the Esc key opens the pause menu
19. Made resume button functionality
20. Implemented save function
21. Implemented quit from pause menu function
22. Implemented load functionality
23. Simplified Features.md formatting
