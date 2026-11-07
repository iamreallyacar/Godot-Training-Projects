# User Interface

## General

- Screen: 1280 x 720
- Player-facing text is English only; there are no translation keys
- No accessibility options (such as colorblind modes or text scaling) are planned

## Dialogue Window

- Talking to an NPC opens a window listing all its dialogue options (for example Store or Humiliation Treatment)
- There are no branching dialogue trees and no speech bubbles

## Title Screen

- Title Screen has a New Game Button
- New Game Button opens the Character Creation Screen
- Title Screen has a Load Game Button
- Load Game Button opens the Save List
- Title Screen has a Resume Button
- Resume Button loads the most recent save file
- Resume Button is disabled when there are no saves
- Title Screen has a Let Others Join Checkbox
- The Let Others Join Checkbox hosts the joined world upon entering the game
- Title Screen has an Address Input Field
- Title Screen has a Join Game Button
- The Join Game Button connects to the IP address specified in the Address Input Field
- Title Screen has a Test Maps button
- Test Maps Button opens the Test Map Menu
- Test Maps Button is visible only in debug builds
- Title Screen has a Settings Button
- Settings Button opens the Settings Screen
- Title Screen has a Quit Button
- Quit Button closes the game
- Title Screen displays a message dialog when disconnected from a game session
- [Provisional] Until Character Creation exists, the New Game Button starts the game at once
- [Provisional] Join Game shows that it is connecting, and New Game and Join Game wait until it ends; an address that does not answer ends it after about 30 seconds with a message

## Pause Menu

- Pressing Esc toggles the Pause Menu open and closed
- Pause Menu does not pause game
- Pause Menu has a Resume Button
- Resume Button closes the Pause Menu
- Pause Menu has a Save Game Button, shown only in the host's window
- Save Button saves the current game
- [Provisional] The Pause Menu shows the result of saving as a line of text
- Pause Menu has a Load Game Button, shown only in the host's window
- Load Game Button opens the Save List
- Pause Menu has a Settings Button
- Settings Button opens the Settings Screen
- Pause Menu has an Exit to Title Button
- Exit to Title Button quits the game and switches to the Title Screen
- Exit to Desktop Button closes the game

## Character Creation

- Character Creation screen has an Appearance Editor taking up the right half
- Character Creation screen has a Character Editor taking up the left half
- Character Editor has a Name Field
- Name Field cannot be empty
- Character Editor has a Gender Dropdown Menu
- Character Editor has a Species Dropdown Menu
- Character Editor has a Class Dropdown Menu
- The Species Dropdown Menu lists only species whose content entry can be picked
- The Class Dropdown Menu lists only classes whose content entry can be picked
- A character is created with one species, one class and one gender (Girl or Boy)
- Having both genders or none is possible only later in the game (see [[Requirements/Characters#Gender]])
- Character Editor has a Create Button
- Create Button confirms the creation of a new save and starts the game

## Save List

- Save List shows a list of all Save Entries with the most recently saved at the top
- Save Entries show the save file name, Character Name, Time Played, and Last Saved Date and Time
- Clicking a Save Entry selects it and shows its details on the side
- Double clicking a Save Entry loads it directly
- Save List has a Delete Button
- Delete Button deletes the selected Save Entry
- Delete Button invokes a confirmation popup
- Save List has a Load Button
- Load Button loads the selected Save Entry
- Save List has a Back Button
- Back Button returns to the previous screen

## Settings

- Settings Screen has a Back Button
- Back Button returns to the previous screen
- Settings Screen has an Audio Settings Tab
- Audio Settings Tab has Master, Music, and Sound Effects volume sliders
- Audio Settings are saved across sessions
- Settings Screen has a Display Settings Tab
- Display Settings Tab has a Fullscreen Toggle and Resolution Dropdown Menu
- Display Settings are saved across sessions
- Settings Screen has a Game Settings Tab if in game
- Game Settings Tab has Auto Attack Settings Section

## Game Screen

- Camera follows the Player Character
- Game Screen has a Tool Belt on the Bottom Center
- Game Screen has a Hud on the Bottom Center, above the Tool Belt
- Game Screen has an Inventory Window on the Bottom Right
- Game Screen has an Equipment Slot Window on the Bottom Right, on the left of the Inventory Window
- Game Screen has an Info Hub on the Top Center
- Game Screen has a Pause Button on the bottom left
- Pause Button opens the Pause Menu
- Game Screen has a Inventory Button on the bottom left, below the Pause Button
- Inventory Button toggles the Inventory Window open and closed
- Game Screen has a Clock on the top left
- Game Screen has an Announcement Log on the top left, below the Clock
- Game Screen has an Event Log on the top left, below the Announcement Log

### Clock

- Clock shows the current time
- Clock shows the current day of the week
- Clock shows the current date
- Clock shows when time is held on the player's map (see [[Requirements/Turn Rules#Hold]])
- Clock shows who is holding

### Announcement Log

- Announcement Log displays world announcements

### Event Log

- Event Log displays combat events
- Event Log displays dialogues

### Tool Belt

- Left-clicking a tool onto a Tool Belt slot assigns it to that slot
- Right-clicking an inactive tool on the Tool Belt slot holds that tool
- Right-clicking an active tool on the Tool Belt stores away the held tool
- Right-clicking a different tool slot in the Tool Belt switches to holding that tool
- Right-clicking a tool inside the Inventory directly holds that tool

### HUD

- HUD has a HP bar
- HP bar displays HP and Max HP
- HUD has a SP bar
- HUD has a STA bar
- HUD has a HGR bar
- HUD has a SLP bar

### Inventory

- Inventory Window shows the slot count of the player character's Inventory (set in content)
- Pressing I toggles the Inventory Window open and closed
- Hovering over an item shows a Tooltip
- Tooltip shows the item's name
- Tooltip shows the item's category tags as its type (see [[Requirements/Items#Categorization]])
- Tooltip lists the object's tags
- Tooltip shows the item's stats
- Tooltip shows the item's description
- Closing the Inventory Window puts held items back into the inventory
- Grabbing an item or furniture does not close the Inventory Window

#### Left Click

- Left-clicking an occupied inventory slot picks up the item onto the cursor
- Left-clicking an empty slot while holding an item places the item in that slot
- Left-clicking an occupied slot while holding a different item swaps the items
- Left-clicking an occupied slot while holding the same item merges the stacks
- Left-clicking an empty Equipment Slot while holding an item equips it
- Left-clicking an equipped Equipment Slot un-equips the item to the cursor
- Left-clicking an equipped Equipment Slot while holding another Equipment swaps them
- Clicking outside the Inventory Window drops the held item onto the player's tile
- Dropping an item takes one turn

#### Right Click

- Right-clicking an item in the inventory follows the Inventory Right-Click Ranking (see [[Requirements/Objects#Inventory Right-Click Ranking]])

#### Middle Click

- Middle-clicking an item in the inventory opens a Context Menu with its outranked interactions and the actions not handled by left or right click (see [[Requirements/Inventory#Mouse Controls]])
- Context Menu for food has an option to grab it as a carried item for gifting
- Context Menu for building parts has an option to grab them as a carried item
- Context Menu for furniture has an option to grab it as a carried item

### Info Hub

- Info Hub shows the object in focus, whatever its tags (see [[Requirements/Controls#Focus]])
- Info Hub disappears completely when no object is in focus
- Info Hub shows information in 5 rows
- Info Hub shows only the rows and values for the tags the object has
- Info Hub Row 1 shows the name, coloured by the viewing player's relation (see [[Requirements/Teams#Display]]), and the gender tags the object has
- Every object shows at least its name (for example, a chest shows "Chest")
- Info Hub Row 2 shows the HP, SP, STA, HGR and SLP the object has
- When a tile has other objects the player can see, Info Hub shows a count of them (e.g. "+2 more")

## World Map Screen

On the world map, hovering over entities is disabled, and the Info Hub displays the Danger rating of the player's current tile.

- World Map Screen displays the player position coordinates
- World Map Screen displays the current biome
- World Map Screen displays the current region name
- Pause Button remains accessible on the World Map Screen
- Inventory Button remains accessible on the World Map Screen
- Hovering over a tile displays an enter prompt icon if the tile has a local map
- Info Hub displays the Danger rating of the player's current tile
- World Map Screen displays icons on tiles with settlements
- World Map Screen displays icons on tiles with dungeons
- World Map Screen displays icons on tiles with special locations
