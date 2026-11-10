# TASKS

- Holds: only what is left to do, and Slice Status; a fresh agent must be able to pick up the next step from it
- A finished step or slice is deleted, keeping only what it leaves open; how it works goes in `ARCHITECTURE.md` or in the code's comments
- A settled decision moves to the file where it applies, and its line here goes
- Next Session is overwritten each session and holds only what that session needs
- Never holds: history, dates or session notes
- Size: past about 15,000 characters, stop and review what no longer earns its place; this prompts a review, it is not a limit

## Current Phase: Hardening After Each Feature Slice

A Hardening Slice follows every feature slice: it fixes what the feature slice showed and adds no player-facing content. A hardening step is built only when it fixes a risk that exists now; anything waiting on a system or a measured problem goes to Deferred Hardening. Build what the current slice needs, and put content a slice uses into content data as it is needed, not the whole catalog at once. After the Hardening Slice, ask the user which system to build next.

## Next Session

- The First Slice and its Hardening Slice are built; the user tests the game with `PLAYTEST.md`. Its checks stay in step with what is playable
- The Second Slice (Loot and Gear) is planned. Before step 1, the user audits these requirement files, in this order: Items, Inventory, Equipment, Death (Defeat and Drops), Objects (Location, Click Resolution, Inventory Right-Click Ranking), User Interface (Game Screen, Inventory), Hit Rules, Combat, Species (Equipment Slots). Start step 1 when the user says the audit is done
- `tools/audit_requirements.py` fails from the user's own requirement edits, not from code: `Teams#Relations` no longer exists (cited by `relations_test.gd`, `viewer_snapshot_test.gd`, `world_system_test.gd`, and a Slice Status row), `Teams#Attacking` no longer exists (linked from `Requirements/Auto Combat.md` and `Requirements/Controls.md`), and `export_preset_test.gd` has no citation. Fix them when the user finishes vetting those files

## Hardening Slice

Every step is built. Still to check in the real game: the fights on both maps, a client leaving and joining again, and an exported pack.

The slice is done when this flow holds in the real game: two game processes connect over ENet, on two maps each finds a Slime from content data and defeats it, the host saves and loads, and the client returns to the Title Screen, joins again and sees the same state, also from an exported pack.

## Deferred Hardening

For the Hardening Slice after the next feature slice, or sooner if a measurement or a new system needs one.

- Save size: a save per map with a small header, and a Save List that reads only headers. The largest save is about 29 KB
- Content entry on objects: objects save their entry id, and `build` takes options such as level and RNG. Built in Second Slice step 8
- Lighter snapshots: tag names only in snapshots
- `MapView` on `TileMapLayer` and sprite nodes, if drawing proves slow
- Slot rules moved from `GameHost` to `simulation/`
- A stop that works in release builds
- Remote pacing: the client sends its next step early
- Content sections: the content files still list all four sections, though each may now leave out what it does not use
- Join timeout: a peer that connects and never sends its hello stays unadmitted and holds an ENet peer slot
- Test content: `tests/fixtures/content/` is a full copy of `data/content/`; trim it to what tests need once the shipped content grows apart from it

Left open by built steps:

- NPC turns go over the 16.6 ms frame budget on crowded maps; the measurements are under Turn Cycle in `ARCHITECTURE.md`
- Test users only so far: multi-turn costs, changing a relation, `TURN_STARTED`, `Audience.everyone`, objects made by rules, and `GameWorld.gain_tag` and `lose_tag`; event subscribers and stopping an event are in the `Objects#Tags` row

## First Slice

Built: the framework, then the fight on it (pathfinding, chasing, sight, Auto Combat, player death). It stays open only until the user has played it.

Left open by it:

- Balance: arriving at the Forest puts both its enemies on the player, and in simulation the player wins that fight about 1 time in 9. The numbers are in `data/content/troll.json` and `slime.json`. Retune it in Second Slice step 7, once gear exists
- A woken player has no protection, so an enemy left near the start tile starts a new fight

## Second Slice: Loot and Gear

The first real feature slice: fighting pays off. Enemies drop items, the player picks them up, equips them, and the next fight changes. Items and inventories are what most later systems (settlements, crafting, trading, food, tools) build on, so they come first. Starts after the user has audited the requirement files listed under Next Session.

Each step is one visible step; stop after it for the user to look. Every step works for a client as well as the host, and saves and loads.

1. Ground items: the Item tag (stack limit, weight, base value) and two placeholder items in content data, lying on the Field. Drawn on the map, named in the tooltip. ([[Requirements/Items#Items]], [[Requirements/Inventory#Ground Items]], [[Requirements/Objects#Location]])
2. Picking up: the Inventory tag on characters, walking onto items, Pick within 1 tile, clicking your own tile, merging into stacks, a full inventory. ([[Requirements/Inventory#Inventory]], [[Requirements/Inventory#Ground Items]], [[Requirements/Objects#Left-Click Ranking]])
3. Inventory Window: I key and the Inventory Button, slot icons, the item tooltip (name, type, tags, stats). ([[Requirements/User Interface#Inventory]], [[Requirements/User Interface#Game Screen]])
4. Moving and dropping: the cursor moves, swaps and merges items for 0 turns; clicking outside the window drops for 1 turn. ([[Requirements/User Interface#Left Click]], [[Requirements/Inventory#Mouse Controls]])
5. Loot: loot tables in content with Drop Chance and LUK; a defeated object drops its inventory and equipment. The Slime and the Troll each drop something. ([[Requirements/Death#Defeat and Drops]])
6. Equipping: the Body tag with slot counts from the species, the Equipment Slot Window, equip by dragging or by right click (fast-equip), unequip and swap for 0 turns. ([[Requirements/Species#Equipment Slots]], [[Requirements/Equipment#Equipment]], [[Requirements/Objects#Inventory Right-Click Ranking]])
7. Gear in the fight: weapon dice, weapon type and skill, melee wielding style; armor and shields give Protection, Dodge and Armor Skill. Damage numbers change visibly. Retune the Forest fight here. ([[Requirements/Equipment#Weapons]], [[Requirements/Equipment#Armor]], [[Requirements/Combat#Melee Wielding Style]], [[Requirements/Hit Rules#Hit Check]], [[Requirements/Hit Rules#Damage Check]], [[Requirements/Hit Rules#Protection Reduction]])
8. Material and quality: dropped items roll both; they change Bonus or Protection, weight and value, and show in the tooltip. Needs the Deferred Hardening item "Content entry on objects", so build that here. ([[Requirements/Items#Material and Quality]], [[Requirements/Items#Rolling Quality]])
9. Ranged weapons: the ranged slot, range 5 with line of sight, and Adaptive Auto Combat using it when the target is far. ([[Requirements/Equipment#Weapons]], [[Requirements/Auto Combat#Auto Combat Preferences]])

Done when, in the real game, host and client each defeat an enemy, pick up its drop, equip it and see their damage or defence change, and the items, inventories and equipment come back the same after a save, a load and a client rejoin.

Not in this slice: tool belt and tools, grab, place, throw and gifts, eating, the middle-click menu, Overweight, Moni and merchants, enemy spawning, skill exp.

## Slice Status

Update this with every change; the rules are under Tracking in `ARCHITECTURE.md`. Status covers the whole heading, so a heading the slice only needs part of stays Partial. Every Partial and Not started row keeps its Missing cell, as short as it can be; Done rows are deleted when their slice finishes.

| Slice and item | Requirement | Status | Missing |
| --- | --- | --- | --- |
| 1 · Tag engine | [[Requirements/Objects#Tags]] | Partial | Only Actor, Attributes, Health and Character are mechanic tags; no stat modifiers beyond properties; subscribers, stopping an event and an event's source have test users only |
| 1 · Tag engine | [[Requirements/Objects#Lifetime]] | Partial | Declared only: temporary tags fail until a status effect needs them, and no rule removes a tag |
| 1 · Tag engine | [[Requirements/Objects#Adding a Tag Again]] | Partial | Only "nothing" works; resetting and stacking fail until a status effect needs them |
| 1 · Tag engine | [[Requirements/Objects#Combining Tags]] | Partial | Only name, sprite, interactions, Max HP flat value and attributes are in play; no rule swaps a tag in an exclusive group |
| 1 · Tag engine | [[Requirements/Objects#Location]] | Partial | Only standing can happen in play, as nothing puts an object in a container; generated order lacks Placeable and Item; no location rules beyond Actor |
| 1 · Tag engine | [[Requirements/Objects#Sprite]] | Partial | The player sprite and four item icons are smaller than 48 x 48; their sizes are in `ASSETS.md` |
| 1 · Attacks | [[Requirements/Objects#Click Resolution]] | Partial | Only Attack, Wait and Walk exist; no right-click interactions, no content overrides, no middle-click menu, though the tooltip lists what it would hold |
| 1 · Attacks | [[Requirements/Controls#Mouse Buttons]] | Partial | No middle click or context menu; the tooltip for a tile with no object is not built |
| 1 · Tag engine | [[Requirements/Characters#Characters]] | Partial | Character requires only Actor, Health and Attributes; no class, tool belt or Karma |
| 1 · Tag engine | [[Requirements/Stats#Stats]] | Partial | Only HP; no max value clamp |
| 1 · Tag engine | [[Requirements/Stats#Stat Tags]] | Partial | Only Health and Attributes; exp and Potential are not built |
| 1 · Tag engine | [[Requirements/Stats#Attributes]] | Partial | Only Max HP; no percentage modifiers; Max HP clamp is not built |
| 1 · Attacks | [[Requirements/Teams#Groups]] | Partial | Only player groups and Default Hostile are in play; no parties |
| 1 · Players | [[Requirements/Teams#Display]] | Partial | Only the tooltip's name is coloured; no names in the world or Info Hub |
| 1 · Attacks | [[Requirements/Teams#Relations]] | Partial | Relations can change and are saved, but nothing in play changes one yet; an individual NPC has no relation of its own |
| 1 · Attacks | [[Requirements/Teams#Tiles]] | Partial | No Default Friendly character is in play, so only player groups use sharing a tile |
| 1 · Walking | [[Requirements/Controls#Focus]] | Partial | Order on a tile is by relation only; no interaction rank or arrival ties, no scroll; the tooltip is a fixed box |
| 1 · Content data | [[Requirements/Objects#Content Entries]] | Partial | No generated Markdown tables |
| 1 · Content data | [[Requirements/Species#Base Stats]] | Partial | Only Human, Slime and Troll are content data; no Max Stamina or Max Carry Weight flat values |
| 1 · Maps | [[Requirements/World#Map Properties]] | Partial | Danger rating; only the Field and Forest biomes |
| 1 · Terrain | [[Requirements/World#Terrain]] | Partial | No rule changes a ground in play |
| 1 · Terrain | [[Requirements/World#Wild Map Generation]] | Partial | Generated once, with no Danger rating, no enemy spawning and no world map tile behind it |
| 1 · Terrain | [[Requirements/Tools#Tools]] | Partial | Only the Obstacle tag on trees and rocks: no tools, no Harvestable tag and no ore deposits |
| 1 · Maps | [[Requirements/World#Map Sizes]] | Partial | Only wild maps exist |
| 1 · Maps | [[Requirements/World#Entering and Leaving Maps]] | Partial | No world map, so no entering by E or the enter icon, no walking off the edge and no party members; one exit tile between two maps stands in; an NPC can take one, but only a test has one do so |
| 1 · Turn system | [[Requirements/Turn Rules#When Time Moves]] | Partial | No Hold or world map step; of the cycle stops, only loading a save is built |
| 1 · Turn system | [[Requirements/Turn Rules#Pacing]] | Partial | No sleep fast-forward; animations do not exist |
| 1 · Turn system | [[Requirements/Time#World Clock]] | Partial | No world map step moves it |
| 1 · Turn system | [[Requirements/Time#Calendar]] | Partial | The calendar is shown nowhere |
| 1 · Turn system | [[Requirements/Time#Weekly Cycle]] | Partial | The cycle comes round each week but changes nothing: no map reset or other weekly event |
| 1 · Turn system | [[Requirements/Turn Rules#What a Turn Costs]] | Partial | No multi-turn or 0-turn action exists in play; no world map, drops or pickups |
| 1 · Players | [[Requirements/Turn Rules#Multiplayer and Defeat]] | Partial | No challenge duels |
| 1 · Players | [[Requirements/Multiplayer#Character Slots]] | Partial | No slot picking or character creation; a client takes the lowest free slot |
| 1 · Players | [[Requirements/Multiplayer#Shared World]] | Partial | No parties, and no clock to share |
| 1 · Network | [[Requirements/Multiplayer#Host Controls]] | Partial | No gameplay settings; no warning before quitting, returning to the title or loading while clients are connected |
| 1 · Network | [[Requirements/User Interface#Title Screen]] | Partial | Only New Game, Let Others Join, Address and Join Game; New Game starts at once as no Character Creation exists, and nothing leads back to it from the host's game |
| 1 · Save and load | [[Requirements/Save and Load#Saving]] | Partial | A game takes its number on its first save, as nothing creates a game; no Delete, so "not reused" has nothing to do. Autosave and Leaving are not built |
| 1 · Save and load | [[Requirements/Save and Load#Save Contents]] | Partial | No items or inventories exist to save |
| 1 · Save and load | [[Requirements/Save and Load#Loading]] | Partial | No Resume or Load Game on the Title Screen, and no slot picking when clients reconnect; no warning before loading |
| 1 · Save and load | [[Requirements/User Interface#Pause Menu]] | Partial | Only Resume, Save Game and Load Game, the last two in the host's window; no Pause Button on the Game Screen |
| 1 · Save and load | [[Requirements/User Interface#Save List]] | Partial | Entries show only the name and date; no details on the side and no Delete |
| 1 · Attacks | [[Requirements/Auto Combat#Single Attacks]] | Partial | No attack preferences, so reach is always 1 tile; no middle-click Attack |
| 1 · Attacks | [[Requirements/Hit Rules#Hit Check]] | Partial | Barehanded melee only; skills and Dodge read 0 |
| 1 · Attacks | [[Requirements/Hit Rules#Damage Check]] | Partial | Barehanded only |
| 1 · Attacks | [[Requirements/Hit Rules#Protection Reduction]] | Partial | Protection and Armor Skill read 0 |
| 1 · Attacks | [[Requirements/Arithmetic#curve]] | Partial | Clamp to the integer range |
| 1 · Attacks | [[Requirements/Arithmetic#Percentage Modifiers]] | Not started | Build when the slice first needs a percentage modifier |
| 1 · Death | [[Requirements/Death#Terminology]] | Partial | No challenge duels |
| 1 · Death | [[Requirements/Death#Defeat and Drops]] | Partial | Every defeated object but a player is gone for good; no respawns, drops or loot tables; nothing stops a defeat in play |
| 1 · Walking | [[Requirements/Controls#Controls]] | Partial | No H hold |
| 1 · Walking | [[Requirements/Controls#Pathfinding]] | Partial | No world map, so a click outside the map from the edge does nothing |
| 1 · Attacks | [[Requirements/Auto Combat#Auto Combat]] | Partial | Only an Enemy can be right-clicked, so attacking a Neutral NPC cannot happen; computer control does not act through it |
| 1 · Attacks | [[Requirements/Auto Combat#Auto Combat Preferences]] | Partial | No preferences are held or set; every character fights as Adaptive, Closest and Chase |
| 1 · Enemy | [[Requirements/NPC AI#Sight]] | Partial | No mechanic raises a sight range yet; nothing blocks sight, as no Blocks Vision tag exists |
| 1 · Enemy | [[Requirements/Teams#Fighting]] | Partial | No parties, and no group but Default Hostile fights on its own in play |
| 1 · Death | [[Requirements/Death#Player Death]] | Partial | No Home Settlement, so a fixed tile stands in; no party members |
| 1 · Death | [[Requirements/User Interface#HUD]] | Partial | Only the HP bar; SP, Stamina, Hunger and Sleep do not exist |
| 2 · Ground items | [[Requirements/Items#Items]] | Not started | |
| 2 · Ground items | [[Requirements/Inventory#Ground Items]] | Not started | |
| 2 · Picking up | [[Requirements/Inventory#Inventory]] | Not started | |
| 2 · Inventory Window | [[Requirements/User Interface#Inventory]] | Not started | |
| 2 · Inventory Window | [[Requirements/User Interface#Game Screen]] | Not started | |
| 2 · Moving and dropping | [[Requirements/User Interface#Left Click]] | Not started | |
| 2 · Moving and dropping | [[Requirements/Inventory#Mouse Controls]] | Not started | |
| 2 · Equipping | [[Requirements/Species#Equipment Slots]] | Not started | |
| 2 · Equipping | [[Requirements/Equipment#Equipment]] | Not started | |
| 2 · Equipping | [[Requirements/Objects#Inventory Right-Click Ranking]] | Not started | |
| 2 · Gear in the fight | [[Requirements/Equipment#Weapons]] | Not started | |
| 2 · Gear in the fight | [[Requirements/Equipment#Armor]] | Not started | |
| 2 · Gear in the fight | [[Requirements/Combat#Melee Wielding Style]] | Not started | |
| 2 · Material and quality | [[Requirements/Items#Material and Quality]] | Not started | |
| 2 · Material and quality | [[Requirements/Items#Rolling Quality]] | Not started | |

## Backlog

None of this blocks building. Pick an item up only when the system it belongs to is being built, or when the user asks.

- Trading: its skill category and Needs column in the Skill Catalog
- Enemy groupings: the user will rethink them, including the Wanders and starting group cells of the NPC presets in `Requirements/NPC AI.md`
- Move the remaining tables marked "content, to be moved to content data" into JSON when their systems are built; delete them from the requirement file only once they are in their new home
- Rethink the weekly reset: world map steps advance the clock by 3 hours, so a week (56 steps) passes quickly, and the user expects the weekly cycle in `Requirements/Time.md` has to change
- Research game design planning for the user, if they ask
