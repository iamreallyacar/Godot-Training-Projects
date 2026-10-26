# Requirements

Description: This document outlines the structure and format for documenting requirements
Purpose: To ensure that requirements have thorough coverage over the scope of the project, are individually verifiable, and easy to locate

## Structure

- Characters
	- Character Control
	- NPC Growth
	- Team Rules
	- Friendly Team
	- Hostility
	- Combat Stats
	- Survival Stats
	- Element Affinity
	- General Stats
	- Social
	- Progression Flow
	- Trait Points
	- Skills
	- Production
	- Collection
	- Combat
	- Traits
	- Appearance
	- Species Groups
	- Species Properties
	- Class
- Character Restructured
	- Important Information
	- Species
	- Class
	- Appearance
	- Skills
	- Combat Stats
	- Survival Stats
	- Element Affinity
	- General Stats
	- Traits
	- Progression
- Combat
- Cultivation
- Minigames
- Multiplayer
- NPC AI
- Objects
- Quests
- Relationships
- Requirements
- Save and Load
- Settlement
- Turn Rules
- User Interface
- World

## Format

### Functional Requirements Table
Used for system rules, mechanics, logic, algorithms, state transitions, and constraints:

| ID  | Requirements | Priority |
| --- | ------------ | -------- |
|     |              |          |

### Entity Catalog Table
Placed immediately below the matching functional requirements section to enumerate bounded game content entities (e.g. Stats, Skills, Equipment Types, Tools, Stations, Roles, Tiers) with domain-specific columns and a tracking status:

| Entity Name | Category | Primary Attributes / Functions | Trigger / Condition | Status |
| :--- | :--- | :--- | :--- | :--- |
|      |      |                                |                     |        |

## Standards

- Two table formats are recognized:
	- **Functional Requirements Table**: `| ID | Requirements | Priority |` for system logic and behavioral constraints
	- **Entity Catalog Table**: Domain-specific columns placed directly below the relevant requirement section for bounded game content rosters
- Functional requirements define how systems operate and reference the catalog; catalogs enumerate the specific entities and their properties
- ID should be composed of three alphabets + a hyphen + a number (exception: `Turn Rules.md` uses immutable `TR-` IDs)
- Priority and Catalog Status:
	- Critical
	- High
	- Medium
	- Low
	- Implemented
- Requirements within each prefix section must be contiguous and numbered sequentially without gaps
- Requirements must be written with consistent terminology
- Requirements must be simple, specific, and measurable
- Requirements must only do one thing and describe one thing
- Requirements that are complex must be split up
- When a requirement is split, the first part keeps its id and the new parts take the next free number
- Requirements must only contain statements that the user has confirmed on
- Requirements should not overlap as much as possible
- Requirements should be categorized and subcategorized
- Requirements that need to be repeated across multiple categories should utilize wikilinks instead of being rewritten
