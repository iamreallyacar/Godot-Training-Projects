# Characters

- A character is an object with the Character tag (see [[Requirements/Objects]])
- The Character tag requires the Actor, Health, Spirit, Stamina, Hunger, Sleep, Attributes, Skills, Progression, Cultivation, Body, Appearance, Humiliation, Inventory and Affinity tags
- [Provisional] A tag whose system is not built yet is left out of the tags the Character tag requires, and is added when that system is built
- Karma is a property of the Character tag (see [[Requirements/Affinity and Karma#Karma]])
- Each character has exactly one species tag (see [[Requirements/Species]])
- Each character has exactly one class tag (see [[Requirements/Class]])
- [Provisional] Characters have no class tag until classes exist
- Each character has a name
- Each character has a tool belt; it is used only while the character is controlled by a player (see [[Requirements/Inventory#Tool Belt]])
- Monsters are characters
- A player controls exactly one character at a time
- Player-controlled and computer-controlled characters share the same progression system (see [[Requirements/Progression]])

## Actor

- The Actor tag gives an object a Next Turn and turns (see [[Requirements/Turn Rules]])
- The Actor tag requires the Attributes tag

## Gender

- Gender has no mechanic; it is a roleplay choice
- The gender tags are Girl and Boy
- A character can have the Girl tag, the Boy tag, both or neither
