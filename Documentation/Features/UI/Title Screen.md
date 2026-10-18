---
status: in-progress
priority: medium
scripts:
  - title_screen.gd
  - save_load_menu.gd
  - save_manager.gd
---
# Title Screen

> First screen of the game: start a new game, load or resume a save, change settings, or quit.

## Requirements

### New Game

- [x] New Game always creates a new save file
- [ ] New Game goes to [[Character Creation]] instead of the game scene

### Load Game

- [x] Load Game opens the list of save files

### Resume

- [x] Resume continues the most recent save
- [x] Resume is disabled when no save exists

### Settings

- [ ] Settings button opens [[Settings]] (graphics and sound tabs only)

### Quit

- [x] Quit shuts down the game

### Background

- [ ] Replace placeholder background

## Design notes

- Game settings only affect the current save, so they should not be reachable from the title screen. Only graphics and sound settings belong here.

## Implementation

- Scenes/scripts: `title_screen.tscn`, `title_screen.gd`, `save_load_menu.tscn`
- Current behaviour: New Game clears pending save data, assigns a new save file name and loads `game_scene.tscn`, a static 10 x 10 field
- Settings button exists but its `pressed` signal is not connected
- Background is a placeholder `ColorRect`

## Open questions

> [!question] Should the title screen show the timestamp of the save that Resume will load?
