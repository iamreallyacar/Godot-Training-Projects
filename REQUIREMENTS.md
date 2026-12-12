# Requirements

## USERS

- Host player: the person who starts a dungeon session, plays in it alongside others, and can reset the dungeon.
- Joining player: the person who joins a session started by another player, plays in it, and can leave at any time.

## REQUIREMENTS

### REQ-1: Start or join a session

A player can start a session alone or with others so that one to four people share one dungeon and play together.

Acceptance criteria:

- REQ-1.1: Given no session is running, when a player starts a session, then the session begins with that player at the Floor 1 entrance with full health and still accepts up to three more players.
- REQ-1.2: Given a session with one player, when a second player joins, then the second player appears at the Floor 1 entrance, both players see each other's character, and both can take turns.
- REQ-1.3: Given a session with four players, when a fifth player tries to join, then the fifth player is told the session already has four players and the four players in the session are unchanged.
- REQ-1.4: Given a session with two players, when one player moves to Floor 2 while the other stays on Floor 1, then both players can still take turns.

### REQ-2: Move, attack, and wait

A player can move around a floor and fight hostile creatures so that they can explore and survive.

Acceptance criteria:

- REQ-2.1: Given a player character on a floor, when the player chooses a reachable empty tile on that floor, then the character moves one tile toward that tile along a route that does not pass through any object or creature that blocks movement.
- REQ-2.2: Given a player character, when the player chooses a tile that is blocked or unreachable, then the character stays on its current tile.
- REQ-2.3: Given a hostile creature on a tile next to a player character, when the player attacks it, then the creature is left with less health than before the attack and the character stays on its own tile.
- REQ-2.4: Given a hostile creature at 1 health, when a player attacks it, then its health reaches 0 and it is removed from that floor.
- REQ-2.5: Given a hostile creature next to a player character at full health, when the creature takes its turn, then the player's health is lower than before that turn.
- REQ-2.6: Given a player character, when the player chooses to wait one turn, then one turn passes, the character stays on its tile, and the character can act again on its next turn.

### REQ-3: Carry, throw, and drop objects

A player can carry objects and move them around so that they can use the environment as tools or weapons.

Acceptance criteria:

- REQ-3.1: Given a pickable object on the character's tile, when the player picks it up, then the object is carried, the tile no longer holds it, and the object is listed among the player's carried objects.
- REQ-3.2: Given a carried object, when the player drops it, then it appears on the character's current tile and is no longer carried.
- REQ-3.3: Given a carried object and a target tile, when the player throws it, then the object leaves the player's carry and lands on the first tile along its path that holds a blocking object or creature (or on the target tile when nothing is in the way); physical objects deal impact damage (including friendly fire) and land intact, while thrown applicator containers (flasks, vials, jars, resin) deal no impact damage, apply their effect tag(s) to the landing tile, and break on impact.
- REQ-3.4: Given a carried object and the player is choosing a throw target, when the player cancels, then the object stays carried and no turn passes.
- REQ-3.5: Given a player carrying at least one object, when the player looks at what they carry, then every carried object is listed and each can be chosen for a throw or a drop.

### REQ-4: Inspect objects and their tags

A player can inspect any object so that they can read the environment and plan a reaction.

Acceptance criteria:

- REQ-4.1: Given any object, creature, or character on a floor or any object in a player's carry, when the player hovers over it to inspect, then the player sees its name, its current and maximum health if it has health, and every tag it carries, each with a one-line explanation (plus a behavior note for tagless special sources).
- REQ-4.2: Given an ordinary untagged object, when the player inspects it, then the player sees its name with no tag explanations.
- REQ-4.3: Given an object that gained a tag during play, when the player inspects it after the reaction, then the new tag is listed.

### REQ-5: Travel between floors by stairs

A player can move between the five floors through stairs so that they can reach the goal at the bottom.

Acceptance criteria:

- REQ-5.1: Given a player on Floor 1 next to the stairs that lead down, when the player steps onto the stairs tile, then the character appears on the matching stairs tile on Floor 2 as part of that same move.
- REQ-5.2: Given a player on Floor 2 next to the stairs that lead up, when the player steps onto the stairs tile, then the character appears on the matching stairs tile on Floor 1 as part of that same move.
- REQ-5.3: Given a character that arrives on Floor 2 through the stairs, when the arrival completes, then the character stays on Floor 2, and only stepping off the stairs and back onto them sends the character to Floor 1.
- REQ-5.4: Given a player on any floor, when they look at their current status, then they see the current floor number and the total of five floors.

### REQ-6: Reach the goal on Floor 5

A player can reach the goal at the bottom of the dungeon so that the group completes the dungeon and can keep experimenting.

Acceptance criteria:

- REQ-6.1: Given the dungeon, when a player steps onto the goal on Floor 5, then a victory message is shown to every player in the session.
- REQ-6.2: Given the victory message is shown, when any player moves, attacks, inspects an object, or triggers a tag reaction, then that action completes and the session keeps running.
- REQ-6.3: Given the victory message is shown, when another player later steps onto the goal, then the other players' characters and the session are unchanged.

### REQ-7: Respawn after death

A player can return to play after losing all health so that one death does not end their run.

Acceptance criteria:

- REQ-7.1: Given a player whose health is reduced to 0, when the damage is applied, then in that same action the player reappears at the Floor 1 entrance with full health.
- REQ-7.2: Given a player respawns, when the respawn completes, then the other players keep their health, positions, and carried objects, and their turns continue.
- REQ-7.3: Given a player whose health reaches 0, when the respawn completes, then no game-over state appears and the player can take their next turn on Floor 1.

### REQ-8: Reset the dungeon

A host player can reset the dungeon so that a group can start over with clean floors at any time.

Acceptance criteria:

- REQ-8.1: Given a session in progress, when the host player resets the dungeon, then every floor returns to its starting layout and starting objects, tags gained during play are gone, every creature is back at its starting position with its starting health, every player is at the Floor 1 entrance with full health and no carried objects, and the victory message is no longer shown.
- REQ-8.2: Given a session after the victory message was shown, when the host player resets the dungeon, then the dungeon returns to its starting state and the goal can be reached again to show the victory message once more.
- REQ-8.3: Given a session with a host player and a joining player, when the joining player tries to reset the dungeon, then the dungeon, the creatures, and all characters stay as they were.

### REQ-9: Take turns and hold time per floor

A player can take turns and hold time on their floor so that they can inspect, plan, and coordinate without losing ground elsewhere.

Acceptance criteria:

- REQ-9.1: Given a player character, when the player completes an action, then the character cannot act again until its next turn arrives.
- REQ-9.2: Given a player on Floor 2 holding time and a burning crate next to a dry crate on Floor 2, when a player on Floor 1 takes 10 turns, then the dry crate on Floor 2 has not caught fire.
- REQ-9.3: Given the same state, when the Floor 2 player releases the hold and takes one action, then turns on Floor 2 resume and the dry crate catches fire.
- REQ-9.4: Given a burning crate next to a dry crate on Floor 3 and no players on Floor 3, when players on Floor 1 take 10 turns, then the dry crate on Floor 3 has not caught fire.
- REQ-9.5: Given a player on Floor 1 and a player on Floor 2 and neither holds time, when the Floor 2 player takes three turns, then all three turns resolve without waiting for the Floor 1 player.

### REQ-10: Play with a mouse only

A player can perform every action with a mouse alone so that no keyboard is required.

Acceptance criteria:

- REQ-10.1: Given a player using only a mouse, when they start or join a session, move, attack, wait, pick up, drop, throw, cancel a throw, eat, inspect, hold time, release a hold, change floor, reset the dungeon as host player, and leave the session, then each of those actions completes with mouse input alone.
- REQ-10.2: Given a player who never presses a key, when they play, then every action in REQ-10.1 stays available.

### REQ-11: Leave or lose connection cleanly

A player can leave a session and the other players can continue so that a departure never ends or breaks the group's play.

Acceptance criteria:

- REQ-11.1: Given a session with three players, when one joining player leaves, then that player's character is removed from the dungeon and the remaining two players keep their health, positions, and carried objects and keep taking turns.
- REQ-11.2: Given a joining player's connection drops without them choosing to leave, when the drop happens, then that player's character is removed from the dungeon and the remaining players keep taking turns.
- REQ-11.3: Given a session with a host player and joining players, when the host player leaves, then every remaining player is returned to the start of the game and told the session ended.

### REQ-12: Add, strip, and chain tags

A player can gain, lose, and chain gameplay tags on any object so that the environment reacts in readable, combinable ways.

Acceptance criteria:

- REQ-12.1: Given any object in the dungeon, when a reaction adds a tag to it, then the object carries that tag and the tag appears when the object is inspected.
- REQ-12.2: Given any object carrying a tag, when a reaction removes that tag, then the tag no longer appears when the object is inspected and the tag's effect stops.
- REQ-12.3: Given each of the 17 starter tags (Solid, Fixed, Fragile, Heavy, Edible, Flammable, Burning, Wet, Cold, Frozen, Conductive, Acidic, Corroded, Explosive, Sticky, Sweet, Petrified), when an entity carries it naturally or gains it from its reaction or source, then the entity carries it and the tag appears when inspected.
- REQ-12.4: Given three wooden crates carrying Flammable in a row where the first carries Burning, when the reaction chain resolves, then the second crate and then the third crate gain Burning.
- REQ-12.5: Given a burning crate on a tile next to a wet crate, when the Burning and Wet reactions resolve, then Burning is removed from the burning crate, Wet is removed from the wet crate, neither tag is removed more than once, and the game accepts the player's next action.

### REQ-13: Structural tags change what objects do

A player can change the structural tags on an object so that blocked paths, locked objects, and breakable objects behave in predictable ways.

Acceptance criteria:

- REQ-13.1: Given a crate carrying Solid on the only opening of a room, when a player chooses a tile beyond it, then the character does not pass, and when the crate loses Solid, then the player can walk through its tile.
- REQ-13.2: Given an object carrying Fixed, when a player tries to pick it up or throw it, then it stays where it is, and when it loses Fixed, then the player can pick it up.
- REQ-13.3: Given an object or creature carrying Fragile, when it is hit once by a player or by a thrown object, then it is destroyed in that one hit and its tile becomes empty.
- REQ-13.4: Given a Heavy object and a normal object thrown toward the same target tile, when both are thrown, then the Heavy object lands no farther than 2 tiles from the thrower and closer to the thrower than the normal object.
- REQ-13.5: Given a Heavy object that lands on or is moved into a Fragile object, when the move completes, then the Fragile object is destroyed.
- REQ-13.6: Given a player character or a creature on open floor, when it moves on three turns before gaining Heavy, then it covers three tiles, and when the same actor gains Heavy and moves on three turns on the same open floor, then it covers fewer than three tiles.
- REQ-13.7: Given an Edible object and a player below maximum health, when the player eats it, then the player's health is higher than before and the object is gone.

### REQ-14: Fire and water react

A player can use fire and water together so that burning spreads, damages, and can be stopped.

Acceptance criteria:

- REQ-14.1: Given a Flammable object and a Burning object on an adjacent tile, when the Burning object's turn resolves, then the Flammable object gains Burning.
- REQ-14.2: Given a creature carrying Burning, when one of its turns resolves, then its health is lower than before that turn.
- REQ-14.3: Given a wooden crate carrying Wet and a burning torch on an adjacent tile, when the torch's turn resolves, then the crate does not gain Burning.
- REQ-14.4: Given a burning crate, when a wet object is thrown at it or dropped on it, then the crate loses Burning.

### REQ-15: Cold freezes wet targets

A player can use cold so that wet targets freeze, tough targets become breakable, and the freeze can be melted.

Acceptance criteria:

- REQ-15.1: Given an object carrying Wet with a cold source on the same tile or an orthogonally adjacent tile, when the next turn on that floor resolves, then it gains Frozen.
- REQ-15.2: Given a dry object with a cold source on the same tile or an orthogonally adjacent tile, when the next turn on that floor resolves, then it gains Cold and does not gain Frozen.
- REQ-15.3: Given a creature carrying Frozen, when its next turn arrives, then it does not move or attack.
- REQ-15.4: Given a creature carrying Frozen, when a player hits it once, then it is removed from the floor in that one hit regardless of its remaining health.
- REQ-15.5: Given a creature carrying Frozen and a Burning object on the same tile or an orthogonally adjacent tile, when the next turn on that floor resolves, then Frozen is replaced by Wet.
- REQ-15.6: Given a creature carrying Frozen that is neither hit nor melted, when three turns on its floor pass, then Frozen is removed and the creature moves and attacks again.

### REQ-16: Electricity chains through conductors

A player can send a shock through conductive objects so that a chain reaches targets that are out of direct reach.

Acceptance criteria:

- REQ-16.1: Given a dry wooden crate with no Conductive tag, when it gains Wet, then it carries Conductive and shows it when inspected, and when it later loses Wet, then it no longer carries Conductive.
- REQ-16.2: Given three metal objects carrying Conductive in a row, each with health 3, and a spark source on the same tile or an orthogonally adjacent tile of the first, when the reaction resolves, then the shock reaches the second and the third, and each of the three is left at 2 health.
- REQ-16.3: Given a wooden crate carrying Wet between two metal objects carrying Conductive, when a spark source is on the same tile or an orthogonally adjacent tile of one metal object, then the shock passes through the wet crate and reaches the other metal object.
- REQ-16.4: Given four metal objects carrying Conductive, each with health 3, arranged in a ring where each is orthogonally adjacent to two others, when a spark source is on the same tile or an orthogonally adjacent tile of one, then each of the four is left at 2 health and the game accepts the player's next action.

### REQ-17: Acid corrodes and weakens

A player can use acid so that strong fixed objects weaken, become breakable, and can be moved.

Acceptance criteria:

- REQ-17.1: Given an object, when an acid source is on the same tile or an orthogonally adjacent tile, or an acid container is thrown at it or dropped on it, then it gains Corroded.
- REQ-17.2: Given an object that carries Fixed, when its corrosion resolves, then it loses Fixed and gains Fragile.
- REQ-17.3: Given a metal door carrying Solid and Fixed, when an acid source is on the same tile or an orthogonally adjacent tile of the door, or an acid container is thrown at it, and the corrosion resolves, then the player can pick up the door and one hit destroys it.
- REQ-17.4: Given a creature carrying Corroded at 1 health, when one of its turns resolves, then its health reaches 0.

### REQ-18: Explosives detonate and chain

A player can set off an explosive so that nearby creatures are hurt, fire spreads, and other explosives join the blast.

Acceptance criteria:

- REQ-18.1: Given an Explosive object, when it is hit by fire or destroyed while carrying Fragile, then it detonates once, is destroyed, and creatures on adjacent tiles lose health.
- REQ-18.2: Given a dry wooden crate on a tile next to an Explosive object, when the object detonates, then the crate gains Burning.
- REQ-18.3: Given two Explosive objects on adjacent tiles, when the first detonates, then the second detonates in the same chain, both are gone, and neither detonates again.

### REQ-19: Sticky traps and adheres

A player can use sticky objects so that creatures are rooted in place until they are washed free.

Acceptance criteria:

- REQ-19.1: Given a sticky surface on a tile, when a player steps onto it, then the player becomes stuck and their next move leaves them on the same tile.
- REQ-19.2: Given a stuck player, when a wet object is thrown at them or dropped on them, then the stickiness is removed and their next move takes them to a different tile.
- REQ-19.3: Given a Sticky object thrown at a creature, when it hits, then the creature becomes stuck.

### REQ-20: Sweet food hijacks hungry creatures

A player can make a creature or object Sweet so that hungry creatures chase it instead of the players.

Acceptance criteria:

- REQ-20.1: Given a hungry creature, a player two tiles away, and a Sweet-coated creature four tiles away, when the hungry creature takes its turns, then it moves toward the Sweet-coated creature and bites it instead of moving toward the player.
- REQ-20.2: Given a Sweet object on a floor and a hungry creature two tiles away, when the hungry creature takes its turns, then it moves toward the object, bites it, and the object is destroyed.

### REQ-21: Petrified creatures become statues

A player can petrify a creature so that it stops acting, blocks a path, and can be pushed as a statue.

Acceptance criteria:

- REQ-21.1: Given a creature, when a petrifying source is on the same tile or an orthogonally adjacent tile, or a petrifying container is thrown at it, then it gains Petrified, stops taking turns, and blocks movement through its tile.
- REQ-21.2: Given a petrified creature that does not carry Fixed, when the player chooses its tile and the tile beyond it is empty, then the creature is pushed one tile and the player moves into the tile the creature left.
- REQ-21.3: Given a petrified creature, when three turns on its floor pass, then Petrified is removed, it takes turns again, and can no longer be pushed as a statue.

### REQ-22: Explore a curated five-floor dungeon

A player can explore five hand-built floors so that each floor teaches and combines the tag reactions in a fixed layout.

Acceptance criteria:

- REQ-22.1: Given a new session, when players explore, then the dungeon has exactly five floors connected in order from Floor 1 to Floor 5, and the goal is on Floor 5.
- REQ-22.2: Given a new session, when a player enters Floor 1, then Floor 1 contains at least one fire source, one wooden crate, one water puddle, one edible ration, one hostile creature, and stairs to Floor 2.
- REQ-22.3: Given a new session, when a player enters Floor 2, then Floor 2 contains at least one metal door carrying Fixed, one acid source, one water puddle, one spark source, and one metal object carrying Conductive.
- REQ-22.4: Given a new session, when a player enters Floor 3, then Floor 3 contains at least one cold source, one water puddle, one Explosive object, and one creature with more health than the Floor 1 hostile creature.
- REQ-22.5: Given a new session, when a player enters Floor 4, then Floor 4 contains at least one Sticky source, one Sweet source, one hungry creature, one creature with more health than the Floor 1 hostile creature, and one petrifying source.
- REQ-22.6: Given a new session, when a player enters Floor 5, then Floor 5 contains at least one fire source, one water source, one cold source, one acid source, one spark source, one Sticky source, one Sweet source, one petrifying source, a hostile guardian, and the goal.
- REQ-22.7: Given two separate sessions, when a player compares Floor 1 and Floor 5 in both, then the layout and starting objects are the same in both sessions.

### REQ-23: Read visuals and tag indicators

A player can tell objects and active tags apart without inspecting everything so that the reactions stay readable during play.

Acceptance criteria:

- REQ-23.1: Given any object, creature, or tile on a floor, when it is shown, then it appears as a visible shape, and two different kinds of object show different shapes.
- REQ-23.2: Given two objects of the same kind where one carries Burning and the other carries no tag, when a player looks at them without inspecting, then the Burning one shows a fire cue and the other does not.
- REQ-23.3: Given objects carrying Burning, Wet, Frozen, Corroded, Sticky, Sweet, and Petrified, when a player looks at them without inspecting, then each of the seven shows a cue that differs from the other six.
- REQ-23.4: Given a player who has lost health, when they look at their own health, then the shown current health is lower than the shown maximum health; when they recover to full health, then the shown current health equals the shown maximum health.

## BACKLOG

- Procedurally generated maps or content.
- Saving and loading sessions.
- Base building, settlements, settlement jobs, buildings, and relocation deeds.
- Companions, party recruitment, affinity, karma, humiliation, and challenge duels.
- Quests, branching dialogue trees, merchants, shops, and economy.
- Cultivation, minigames, offspring and breeding, and livestock.
- Complex RPG progression such as stat and skill trees, species and class systems, and multi-slot equipment.
- Permadeath or any hard game-over that ends the run.
- Hand-drawn or externally produced art assets.
- Additional tags, floors, and creatures beyond the V1 starter set.
- A tool that draws the tag-reaction graph directly from the game's tag data.
