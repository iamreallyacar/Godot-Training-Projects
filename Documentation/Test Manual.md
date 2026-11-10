# Test Manual

Manual playtest checks for what is built now, played on a normal New Game. Each check names the requirement heading it checks, so a failure points to a rule. Agents add, change or remove checks whenever what is playable changes.

## How to Test

- Run the game from the editor, or with `godot --path godot-final-project` from the repository root. A second window for multiplayer is a second run of the same command
- Keep the Output panel or the terminal visible. Any red error or `SCRIPT ERROR` fails the check you were doing, even if the game looks fine. Known: `BUG-7` (an X11 `BadWindow` line)
- Maps are generated anew each game, so no check depends on a tile. What is fixed: the area around each map's center is always open; on the Field you start beside the center, a Slime starts 3 tiles right and 2 up, and the Trail is 3 left and 2 down; on the Forest you arrive on the Trail at the center, with a Slime 3 right and 2 up and a Troll 5 left and 3 up
- Time moves only while a player acts, so an enemy moves only when you do
- Sight ranges: Human 8, Troll 7, Slime 6 tiles
- A failure goes in `Documentation/Bug Tracker.md`, or tell an agent the check's id and what happened instead
- Copy the checkboxes into a note for each run if you want a record

## Title Screen

- [ ] **T1** Open the game. Expect: the Title Screen with New Game, a Let Others Join checkbox, an address field and Join Game. ([[Requirements/User Interface#Title Screen]])
- [ ] **T2** Click New Game. Expect: the game starts at once on the Field, with no character creation. ([[Requirements/User Interface#Title Screen]])
- [ ] **T3** With nothing hosting, leave the address blank and click Join Game. Expect: "Connecting...", New Game and Join Game wait, and after about 30 seconds a message says it could not reach the address. ([[Requirements/User Interface#Title Screen]])

## Moving

- [ ] **M1** Tap W, A, S and D. Expect: one step per tap, and the Slime moves only when you do. ([[Requirements/Controls#Controls]], [[Requirements/Turn Rules#When Time Moves]])
- [ ] **M2** Hold W and D together. Expect: diagonal steps up-right. ([[Requirements/Controls#Controls]])
- [ ] **M3** Hold one direction key. Expect: a step each turn at a steady pace, about 5 a second. ([[Requirements/Turn Rules#Pacing]])
- [ ] **M4** Walk into water, a tree and a rock. Expect: no step and no time passes, so the Slime does not move. ([[Requirements/World#Terrain]], [[Requirements/Tools#Tools]])
- [ ] **M5** At the map edge, step diagonally into it. Expect: blocked, no slide along the edge, no time passes. ([[Requirements/Controls#Controls]])
- [ ] **M6** Left-click a tile behind trees or water. Expect: the character walks there around them. ([[Requirements/Controls#Pathfinding]])
- [ ] **M7** Left-click a tree or a tile you cannot reach. Expect: the character walks to the nearest reachable tile and stops. ([[Requirements/Controls#Pathfinding]])
- [ ] **M8** During a long walk, press a direction key or click elsewhere. Expect: the walk stops and the new action happens. ([[Requirements/Controls#Pathfinding]])
- [ ] **M9** Left-click a tile on the far side of the Trail. Expect: the walk goes around the Trail, not over it. ([[Requirements/Controls#Pathfinding]])

## Tooltip

- [ ] **H1** Hover the Slime. Expect: its name in red, then "Left click" and "Right click" lines saying what each does. ([[Requirements/Controls#Mouse Buttons]], [[Requirements/Teams#Display]])
- [ ] **H2** Hover a tree, a rock and the Trail. Expect: each name, and no line for a button with nothing to do. ([[Requirements/Controls#Mouse Buttons]])
- [ ] **H3** Hover your own tile. Expect: no tooltip. ([[Requirements/Controls#Focus]])

## Combat

- [ ] **C1** Stand next to the Slime and left-click it. Expect: one attack, the damage or "miss" above it for under a second, the Slime answers, and the HP bar shows "HP x / y" when you are hit. ([[Requirements/Auto Combat#Single Attacks]], [[Requirements/User Interface#HUD]])
- [ ] **C2** Left-click the Slime from a few tiles away. Expect: the character walks towards the clicked tile and does not attack or follow the Slime. ([[Requirements/Auto Combat#Single Attacks]])
- [ ] **C3** Right-click the Slime from a distance. Expect: Auto Combat walks to it and attacks every turn until it is defeated, then stops. ([[Requirements/Auto Combat#Auto Combat]])
- [ ] **C4** Start Auto Combat, then press a direction key or left-click a tile. Expect: Auto Combat stops. ([[Requirements/Controls#Pathfinding]])
- [ ] **C5** Defeat an enemy. Expect: it disappears, drops nothing and never comes back. ([[Requirements/Death#Defeat and Drops]])

## Enemies

- [ ] **E1** Come within 6 tiles of the Slime and keep acting. Expect: it steps towards you once per turn and attacks when next to you. ([[Requirements/NPC AI#Sight]], [[Requirements/Teams#Fighting]])
- [ ] **E2** Get out of its sight, behind obstacles or further than 6 tiles. Expect: it walks to where it last saw you and stops there. ([[Requirements/NPC AI#Sight]])
- [ ] **E3** Lead the Slime to the Trail and take it. Expect: the Slime stops beside the Trail and does not follow. ([[Requirements/World#Entering and Leaving Maps]])

## Maps

- [ ] **W1** Step onto the Field's Trail. Expect: you arrive on the Forest's Trail, at its center, and are not sent straight back. ([[Requirements/World#Entering and Leaving Maps]])
- [ ] **W2** Step off the Forest's Trail and back on. Expect: you return to the Field, beside its Trail. ([[Requirements/World#Entering and Leaving Maps]])
- [ ] **W3** Look at both maps. Expect: the Field is grass, in slightly different heights, with dirt patches, and the Forest mostly forest floor with more trees; both have water, trees and rocks, and look different in each new game. ([[Requirements/World#Wild Map Generation]])
- [ ] **W4** In the Forest, fight the Slime and the Troll. Expect: both come at you. You will usually lose; that is the known balance item, not a bug. ([[Requirements/Teams#Fighting]])
- [ ] **W5** Leave the Field's Slime next to the Trail, spend many turns in the Forest, then return. Expect: the Field's Slime has not moved since you left. ([[Requirements/Turn Rules#When Time Moves]])

## Death

- [ ] **D1** Die, for example in the Forest. Expect: you wake at once on the Field's start tile with full HP and can act at once. ([[Requirements/Death#Player Death]])
- [ ] **D2** Die during Auto Combat or a walk. Expect: it does not continue after you wake. ([[Requirements/Death#Player Death]])
- [ ] **D3** Die with the Field's Slime still near the start tile. Expect: it may start a new fight; nothing protects you on waking, which is known. ([[Requirements/Death#Player Death]])

## Save and Load

- [ ] **S1** Press Esc twice. Expect: the Pause Menu opens with Resume, Save Game and Load Game, then closes. Resume also closes it. ([[Requirements/User Interface#Pause Menu]])
- [ ] **S2** Click Save Game. Expect: "Saved to save_N", where N is one above the highest existing save. Saving again names the same save. ([[Requirements/Save and Load#Saving]])
- [ ] **S3** After saving, move, take damage and defeat an enemy, then Load Game. Expect: a Save List with name and date, newest at the top; loading brings back your map, tile and HP, and the enemies as they were. ([[Requirements/User Interface#Save List]], [[Requirements/Save and Load#Loading]], [[Requirements/Save and Load#Save Contents]])
- [ ] **S4** Save while on the Forest, go to the Field, then load. Expect: you are back on the Forest. ([[Requirements/Save and Load#Save Contents]])
- [ ] **S5** Start a walk or Auto Combat, then load mid-way. Expect: it does not continue after loading. ([[Requirements/Save and Load#Loading]])
- [ ] **S6** Close the game, start it again, New Game, save. Expect: a new save number, and the old save is still in the Save List. ([[Requirements/Save and Load#Saving]])

## Multiplayer

Two windows on one computer: window A hosts, window B joins.

- [ ] **N1** A: tick Let Others Join, New Game. B: leave the address blank, Join Game. Expect: B shows "Connecting...", then the game, with B's character one tile to the right of A's start. ([[Requirements/Multiplayer#Joining]], [[Requirements/Multiplayer#Character Slots]])
- [ ] **N2** Hover the other player in each window. Expect: their name in blue. ([[Requirements/Teams#Display]])
- [ ] **N3** Move and fight in one window. Expect: the other window shows the moves and the damage numbers. ([[Requirements/Multiplayer#Shared World]])
- [ ] **N4** Act only in B. Expect: in A, the enemies move and A's character waits. ([[Requirements/Turn Rules#Multiplayer and Defeat]])
- [ ] **N5** Walk onto the other player's tile. Expect: you can share it. ([[Requirements/Teams#Tiles]])
- [ ] **N6** B takes the Trail while A stays on the Field, and both keep playing. Expect: both maps keep working; each window shows only its own map. ([[Requirements/Multiplayer#Shared World]])
- [ ] **N7** Open the Pause Menu in B. Expect: Resume only, no Save Game or Load Game. ([[Requirements/Multiplayer#Host Controls]])
- [ ] **N8** Close B, then start it again and join. Expect: B's character vanishes from A's map, then comes back on the same map and tile with the same HP. ([[Requirements/Multiplayer#Character Slots]])
- [ ] **N9** A saves, then loads while B is connected. Expect: B returns to the Title Screen with "The host loaded a save." B joins again and sees the loaded state. Known: a faded number may show once after rejoining (`BUG-8`). ([[Requirements/Save and Load#Loading]])
- [ ] **N10** Close A while B is connected. Expect: B returns to the Title Screen with "The host left the game." ([[Requirements/Multiplayer#Host Controls]])
- [ ] **N11** Optional, five windows: A hosts and four join. Expect: the first three get in, and the fourth is told "This game session is full." ([[Requirements/Multiplayer#Joining]])

## Exported Pack

- [ ] **X1** From `godot-final-project/`, run `godot --headless --path . --export-pack "Linux" /tmp/ai_pack/applied_insanity.pck`, then `godot --main-pack /tmp/ai_pack/applied_insanity.pck`. Repeat T2, C3, S2, S3, and N1 with the pack as one window and the editor run as the other. Expect: all pass as before. (Hardening Slice)

## Not Built Yet

Do not test these; they are missing on purpose:

- Title Screen: Load Game, Resume, Settings, Quit, Test Maps, Character Creation, and a way back to the Title Screen from the host's game
- Middle click and its menu, tooltips for empty tiles, mouse wheel focus, holding time with H
- World map, entering maps with E, walking off the map edge, dungeons
- Items, inventory, drops, loot, respawns, Home Settlement, party members
- Save List details, Delete, autosave, unsaved-changes and host warnings
- HUD bars other than HP, the clock and calendar
