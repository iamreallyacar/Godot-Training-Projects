# Game Design

For agents and developers. This sheet describes the design decisions every system must follow, so a new system fits the game that already exists.

- Requirements say what the game does; this sheet says how systems are designed so that they fit together
- [[Architecture]] says where code goes; this sheet says what shape a system should have before any code is written
- When principles conflict, the one listed first wins

## Design Principles

### 1. Everything Is an Object with Tags

This is the most important principle. The full rules are in [[Requirements/Objects]].

- Every thing in the game is an object: characters, items, NPCs, furniture, trees and so on
- Tags bring along functions to objects: what an object is and does comes from its tags, not from a fixed type
- Traits, status effects, species and classes are tags too
- Any combination of tags must be possible, even one no gameplay produces (for example an NPC that is an armor piece when worn)
- [Provisional] A combination that reaches behaviour no requirement plans fails with an error until a rule is added for it
- Only the tags that apply to an object's current location work (for example a merchant worn as armor can't sell)
- A player is a controller, not a kind of thing: players and NPCs follow the same rules, and any exception is stated in the requirements (for example NPCs suffer no penalty for dying)
- A named thing such as Human or Warrior is a content entry: a bundle of tags with values, written as JSON content data

A new feature is a new tag, or a change to an existing one:

- A tag declares its properties, required tags, interactions, stat modifiers and the events it reacts to
- Interactions belong to tags, so a feature reaches every object that has the tag (for example Attack comes from Health, so anything with Health can be attacked)
- To extend a tag, add a sub-tag that requires it and plugs into it (for example General Merchant requires Dialogue and adds a Store option)
- When two tags give the same property, the property's merge rule decides the result, so every new property states its merge rule
- Players can see every tag and its description in game, so every tag needs one

What to avoid:

| Don't | Do |
| :--- | :--- |
| Check what kind of thing an object is (`if object is Merchant`) | Check for the tag that gives the behaviour |
| Say a kind of thing lacks a feature (bosses can't be recruited) | Give the feature a property or condition that any object can meet (Affinity thresholds) |
| List features per kind in a table of flags | Use kinds only as examples of tag combinations |
| Add a new base class or a new sort of thing to the game | Add tags to objects |
| Fall back to a default when tags combine in an unplanned way | Fail with an error: behaviour no requirement plans never produces a silent result |

### 2. Integrated Systems, Modular Implementation

Systems should feel like one game to the player, and be separate pieces to the developer. Integration keeps the game from feeling scattered in too many directions. Modularity keeps bugs easy to narrow down and catch.

Integrated, in the design:

- A new system connects to what already exists; a system that connects to nothing is a design problem
- Systems act on the same things: objects, tags, stats, tiles and turns. A system should not invent a private version of any of these
- Shared rules stay shared (for example Humiliation, Starvation and Fatigue are separate systems, but all lower attributes through the one percentage modifier rule in [[Requirements/Arithmetic]])

Modular, in the code:

- Each system has one clear owner for its rules and state, and one place to change them
- Systems meet through objects, tags, stats and events, not through each other's internals
- Removing or breaking a system should affect only the things that use it
- A rule can be tested on its own, without running the rest of the game
- A wrong result should trace back to one tag, one formula or one system

Connection is what the player feels. It is not a reason to couple the code.

### 3. Tunable Balance Formulas

This is much lower priority than the principles above. It should never shape a system's design, and it should never block one.

- A formula that affects game balance, such as damage calculation, has its numbers plugged in as constants that are easy to tweak
- Constants are named for what they mean, not buried as literal numbers (for example `EvaMultiplier` in [[Requirements/Hit Rules#Hit Check]])
- Changing the balance means changing a constant, not rewriting a formula

## Checklist for a New System

1. Which tags does it add or extend, and what does each tag declare?
2. Does it work on any object with those tags, whatever else that object is?
3. Which existing systems does it connect to, and through what?
4. Does it still work with up to 4 players on different maps?
5. Can it be tested and debugged on its own?
6. Are the numbers in its balance formulas adjustable constants?
