# To-do

## Inventory (current goal)

1. Style the inventory window (panel, slot look, selection highlight, position)
2. Draw icons for wood, sword and other items in Pixelorama (also used as dropped item sprites)

## Combat and Gameplay

1. Health tracking and combat system (HP, damage calculation, attack action, bump-to-attack), with HP saved and loaded
2. HUD (health bar and message log)
3. Hostile enemy AI (aggro detection, pathfinding chase, attacking player)
4. Enemy loot drops (spawn ground items on death)
5. Item usage and consumption (consuming items from inventory to restore HP)
6. Map obstacles and game loop (solid obstacles and walls, map clear condition, defeat and respawn screen)

## Multiplayer

1. Stable player names (profiles), so clients keep their character after rejoining
2. Test loading a save from the pause menu while clients are connected
3. "Connecting…" message and a shorter join timeout
4. Hide other players' inventories in spawn and join messages

## Fixes and Polish

1. Confirm before Return to Title or Quit when there's unsaved progress
2. Fix the world clock bug where a faster NPC blocks a player's step while time advances (do with the world clock, see [[Implementation/World#World Clock]])

## Art

1. Texture for floor tiles
2. Figure out art development pipeline

## Design and Documentation

1. Expand on features (answer the open questions in the Features docs)
2. Figure out how cultivation fits into the game
3. World map
4. Restructure the Implementation docs to be closer to requirements engineering

# Completed

## 20-Oct-2026

1. Implemented the drop action: drops from an inventory slot onto your own tile for one turn, joining a matching pile (`GRD-5`)
2. Added removing from a specific inventory slot
3. Removed finished tasks: picking up, updating a pile's count and the wait action (done on 19-Oct-2026)
4. Added the on-screen inventory window: toggled with I or a button, select a slot and drop 1 or all

## 19-Oct-2026

1. Implemented inventory data: item resources, 50-slot stacking inventory, saved with characters, synced to its owner
2. Added "Let others join" so loaded and resumed games can be hosted
3. Fixed refused old saves being overwritten by the next save
4. Fixed actions getting stuck while NPCs finish their turns
5. Added Return to Title to the pause menu
6. Added the Entity base class and items on the ground (spawned, saved and synced)
7. Updated the Implementation docs for all of the above
8. Removed tasks covered by existing docs: "Document project architecture" (Implementation docs) and "Create requirements list" (Features docs)
9. Decided how picking up works: walking onto an item picks it up for free, clicking your own tile picks up (1 turn) or waits (1 turn)

## 18-Oct-2026

1. Created version 1 character base
2. Replaced color rect with temporary character base
3. Converted feature documentation to checkbox requirements
4. Prepared code for multiplayer implementation
5. Split documentation into Features (player-facing) and Implementation (developer-facing)
6. Implemented first version of multiplayer: host and join, host-run turns, synced spawns and moves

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
