# Documentation

## Other Documents

- [[Game Design]]: design principles every new system must follow, for agents and developers
- [[Agent Task List]]: current phase, next steps and backlog
- [[User Task List]]: the user's own tasks
- [[Agent Notepad]]: notes agents keep between sessions
- [[Architecture]]: where to add things, host and client, checks
- [[Bug Tracker]]
- [[Test Manual]]: manual playtest checks for what is built now
- [[Asset List]]: placeholder assets and whether they are replaced
- [[Ideas]]: the user's ideas and undecided items, not requirements; agents ignore it
- `Story/`: the user's storyline writing

# First-Version Scope

- Every system is in the first version unless it is listed here
- A deferred system keeps its requirements, but it is not built in the first version
- Rules in other files that refer to a deferred system apply only once that system is in scope
- Open items in a deferred system wait until it is brought into scope

Deferred systems:

- Cultivation: [[Requirements/Cultivation]]
- Minigames: [[Requirements/Minigames]]
- Offspring (mating, eggs, hatching): [[Requirements/Companions#Offspring]]
- Livestock production (milk, eggs, pasture, the Lactation and Egg Laying skills): [[Requirements/Settlement Jobs#Livestock]]
- Relocation Deeds: [[Requirements/Settlement#Relocation Deeds]]
- Dungeons: [[Requirements/World#Dungeons]]
- The Humiliation value (its debuff, the Humble and Brat traits, Therapy, and Humiliation from deaths and duels): [[Requirements/Humiliation#Humiliation]]; challenge duels and Memory of Defeat stay in the first version

# Open Items

Each is tagged on the line it belongs to; `python3 godot-final-project/tools/audit_requirements.py --open` lists them all.

- `[?]` marks a blank: a value or rule a planned requirement needs that nobody has decided; it sits where the value goes
- `[Provisional]` starts a line or table cell an agent constructed from the patterns of existing equations so the game can be built; the user may replace it at any time
- `All [Provisional]` on the first line under a heading tags that whole section
- `[Conflict]` starts a line stating two rules that disagree, or code that disagrees with a rule, and asks which wins
- An untagged line is the user's decision
- Filling a blank, confirming a provisional value or settling a conflict means editing the line and removing the tag

# Requirements

## Objects

- [[Requirements/Objects]]: objects, tags, content entries, combining tags, location, control, click resolution, sprites

## Characters

- [[Requirements/Characters]]: what every character has
- [[Requirements/Species]]: equipment slots and base stats per species
- [[Requirements/Class]]: starting classes
- [[Requirements/Appearance]]: appearance components and portrait
- [[Requirements/Stats]]: stat catalog
- [[Requirements/Progression]]: attributes, Potential, skill, attribute and character exp
- [[Requirements/Skills]]: skill rules and skill catalog
- [[Requirements/Traits]]: trait points and trait fruits
- [[Requirements/Status Effects]]: status effect catalog
- [[Requirements/Death]]: player death, death penalties, resident and party member respawn

## Combat and Magic

- [[Requirements/Combat]]: wielding style
- [[Requirements/Arithmetic]]: integer division, curve, rnd and roll
- [[Requirements/Hit Rules]]: hit check
- [[Requirements/Auto Combat]]: single attacks and Auto Combat preferences
- [[Requirements/Cultivation]]: tiers, map SP, breakthrough, manuals

## Items

- [[Requirements/Items]]: categories and currency
- [[Requirements/Inventory]]: inventory, tool belt, gifts, ground items
- [[Requirements/Equipment]]: weapons, armor and equipment catalog
- [[Requirements/Tools]]: tools, harvesting and tool catalog

## NPCs and Relationships

- [[Requirements/NPC AI]]: NPC kinds, respawn and replacement, behavior, levelling
- [[Requirements/Teams]]: groups, relations, attacking
- [[Requirements/Affinity and Karma]]: Affinity tiers and Karma
- [[Requirements/Companions]]: residents, livestock, pets, slaves, masters, party, offspring
- [[Requirements/Humiliation]]: Humiliation, challenge duels, Memory of Defeat

## Settlements

- [[Requirements/Settlement]]: claiming, Home Settlement, building, storage, NPC classes
- [[Requirements/Settlement Jobs]]: resident work, food, livestock
- [[Requirements/Buildings]]: building parts and production stations

## World

- [[Requirements/World]]: maps, Danger, enemy spawning, world map, dungeons
- [[Requirements/Time]]: world clock, calendar, weekly cycle
- [[Requirements/Turn Rules]]: energy, when time moves, turn order and costs
- [[Requirements/Quests]]: main quests, town quests, Reputation
- [[Requirements/Minigames]]: Taiko Drum

## Interface and Sessions

- [[Requirements/Controls]]: mouse buttons, pathfinding, field interactions, gifts, throwing
- [[Requirements/User Interface]]: screens, menus, HUD, Info Hub
- [[Requirements/Multiplayer]]: joining, character slots, host controls
- [[Requirements/Save and Load]]: saving, autosave, loading
