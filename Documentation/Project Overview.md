# Project Overview

Title: (undecided)
Engine: Godot 4.7.2 Compatibility
Resolution:
- Screen: 1280 x 720
- Tiles: 48 x 48
- Character Sprite: 32 x 48
- Character Portraits: 240 x 320
Description:
- Turn based
- Sandbox
- RPG
- Base Building
- Roguelike

This a hobby project heavily inspired by Elin and Amazing Cultivation Simulator.

Although this project takes heavy inspiration from Elin, it aims to solve a few problems and complexity posed by Elin to make development easier.

## Problems

1. Elin has no native solution for multiplayer
	-  Only tick when a player makes an action.
	- If one player is actively making an action whilst the other is idle, the idle player defaults to waiting.
2. Elin's world is isometric so using arrow keys or wasd are not intuitive.
	- Use regular, straight square tiles instead of isometric
3. Player and npc sprites don't match portrait which ruins immersion
	- Map parts of sprites to parts of portraits
	- Blue long hair on sprite will automatically give a blue long hair on portrait.
	- Standardize portrait dimensions, like the face shape etc.
	- To separate unique npcs, give them unique accessories on their portrait and sprite
4. Buildings can only have 1 floor
	- Make it so ladders can be purchased.
	- Putting it against the wall indoors will create an identical space above.
	- Putting ladders should also make mining any of the walls of the building impossible to simplify problems.
	- Ladders should also not be able to mine unless the upper floor that it leads to is completely cleared.
5. Riding and Hosting (symbiosis) takes out the need to manage team battle strategies and adds complexity
	- Don't implement these features

## Complexity

1. Player sprite has different look for looking left right up and down, and animation for actions. However, npc characters don't and always face forward, except for non humanoids (they face the two diagonals forward)
	- The player character having directional sprites don't add much value to the game. All humanoid character sprites should only face forward. The non humanoids character sprites either face left or right since facing forward will look very awkward for them.
2. Each attribute like str or end affects a variety of different stats which adds a layer of complexity
	- Only use simple stats like str affecting attack damage
3. Player character feat and npc character feat works differently
	- Player character and npc character should both have a similar progression system.
	- Npc characters should be given an advantage in some other ways to encourage players recruiting allies
