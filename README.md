# README

## Description

Applied Insanity is a turn-based, sandbox, roguelike RPG with base building elements. It is heavily inspired by Elin, but has first-class multiplayer support and cultivation elements like in Amazing Cultivation Simulator.

## First-Version Scope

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

## Design Principles

Requirements say what the game does; these principles say what shape a new system takes so it fits the game. When two conflict, the one listed first wins.

### Everything Is an Object with Tags

The rules are in [[Requirements/Objects]]; this is how to design with them.

- What an object is and does comes from its tags: check for the tag that gives a behaviour, never what kind of thing an object is (`if object is Merchant`)
- A feature is a property or condition any object can meet (Affinity thresholds), never a kind of thing that lacks it (bosses can't be recruited)
- Kinds such as merchant or boss are only examples of tag combinations: no table of feature flags per kind, no new base class or new sort of thing
- Any combination of tags must be possible, even one no gameplay produces, such as an NPC that is an armor piece when worn; the flexibility is for gameplay, not only for development
- A player is a controller, not a kind of thing: players and NPCs follow the same rules, and any exception is stated in the requirements (NPCs suffer no penalty for dying)
- A new feature is a new tag, or a sub-tag that requires an existing tag and plugs into it (General Merchant requires Dialogue and adds a Store option)
- Maps are not objects: they keep their own mechanics

### Integrated Systems

- A new system connects to what already exists; a system that connects to nothing is a design problem
- Systems act on the same objects, tags, stats, tiles and turns, never on a private version of their own
- Shared rules stay shared: Humiliation, Starvation and Fatigue are separate systems, but all lower attributes through [[Requirements/Arithmetic#Percentage Modifiers]]
- Connection is what the player feels, not a reason to couple the code; how the code stays modular is under Layers in `Documentation/Architecture.md`

### Checklist for a New System

1. Which tags does it add or extend, and what does each tag declare?
2. Does it work on any object with those tags, whatever else that object is?
3. Which existing systems does it connect to, and through what?
4. Does it still work with up to 4 players on different maps?
5. Can it be tested and debugged on its own?

## Requirements

The requirement files are in `Requirements/`.

- A requirement file holds what a rule refers to by name: stats, skills, slot kinds, tiers, and status effects and traits with rules of their own
- A named thing no rule refers to, such as a specific species, item, class or flat-bonus trait, is content and goes in `godot-final-project/data/content/`
- Tuning numbers of mechanics stay in the requirements

### Open Items

Each is tagged on the line it belongs to, never in a separate list; `python3 godot-final-project/tools/audit_requirements.py --open` lists them all.

- `[?]` marks a blank: a value or rule a planned requirement needs that nobody has decided; it sits where the value goes
- `[Provisional]` starts a line or table cell an agent filled in so work could continue; the user may replace it at any time
- `All [Provisional]` on the first line under a heading tags that whole section
- `[Conflict]` starts a line stating two rules that disagree, or code that disagrees with a rule, and asks which wins
- An untagged line is the user's decision
- Filling a blank, confirming a provisional value or settling a conflict means editing the line and removing the tag

### Objects

- [[Requirements/Objects]]: objects, tags, content entries, combining tags, location, control, click resolution, sprites

### Characters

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

### Combat and Magic

- [[Requirements/Combat]]: wielding style
- [[Requirements/Arithmetic]]: integer division, curve, rnd and roll
- [[Requirements/Hit Rules]]: hit check
- [[Requirements/Auto Combat]]: single attacks and Auto Combat preferences
- [[Requirements/Cultivation]]: tiers, map SP, breakthrough, manuals

### Items

- [[Requirements/Items]]: categories and currency
- [[Requirements/Inventory]]: inventory, tool belt, gifts, ground items
- [[Requirements/Equipment]]: weapons, armor and equipment catalog
- [[Requirements/Tools]]: tools, harvesting and tool catalog

### NPCs and Relationships

- [[Requirements/NPC AI]]: NPC kinds, respawn and replacement, behavior, levelling
- [[Requirements/Teams]]: groups, relations, attacking
- [[Requirements/Affinity and Karma]]: Affinity tiers and Karma
- [[Requirements/Companions]]: residents, livestock, pets, slaves, masters, party, offspring
- [[Requirements/Humiliation]]: Humiliation, challenge duels, Memory of Defeat

### Settlements

- [[Requirements/Settlement]]: claiming, Home Settlement, building, storage, NPC classes
- [[Requirements/Settlement Jobs]]: resident work, food, livestock
- [[Requirements/Buildings]]: building parts and production stations

### World

- [[Requirements/World]]: maps, Danger, enemy spawning, world map, dungeons
- [[Requirements/Time]]: world clock, calendar, weekly cycle
- [[Requirements/Turn Rules]]: energy, when time moves, turn order and costs
- [[Requirements/Quests]]: main quests, town quests, Reputation
- [[Requirements/Minigames]]: Taiko Drum

### Interface and Sessions

- [[Requirements/Controls]]: mouse buttons, pathfinding, field interactions, gifts, throwing
- [[Requirements/User Interface]]: screens, menus, HUD, Info Hub
- [[Requirements/Multiplayer]]: joining, character slots, host controls
- [[Requirements/Save and Load]]: saving, autosave, loading
