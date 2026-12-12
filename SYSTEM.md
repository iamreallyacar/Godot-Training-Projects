# System design

This document describes Applied Insanity from the outside only. Two timing terms are used throughout. A turn is one completed action by one character or one creature on a floor. An environmental tick resolves that floor's ongoing tag effects once and occurs after every completed turn on that floor. Each floor advances independently, and a floor with no player characters performs no turns or ticks. No real-time clock advances turns; turns occur only when an action is completed.

## BEHAVIOR

### SYS-1: Start, host, and join a session

Serves: REQ-1

One host starts a shared session for one to four players, and joining players enter the same dungeon at the Floor 1 entrance.

Check:

- Input: with no session running, the host selects Host Session.
- Expected: the host character appears on the Floor 1 entrance tile with 20/20 health, and the session accepts up to three more players.
- Input: a second player joins the session.
- Expected: the second character appears on the Floor 1 entrance tile with 20/20 health, both players see both characters, and both players can take turns.
- Input: a fifth player tries to join a session that already has four players.
- Expected: the fifth player sees "Session is full (4/4 players)." and the four characters in the session keep their positions, health, and carried objects.
- Input: a player on Floor 2 and a player on Floor 1 each take a turn.
- Expected: both turns complete without either player waiting for the other.
- Error: a player tries to join while no host is listening.
- Expected: "Could not reach host." appears within 5 seconds and the player returns to the title screen.

### SYS-2: Move and block

Serves: REQ-2.1, REQ-2.2

A character moves one tile at a time along clear orthogonal routes, and Solid objects, creatures, and floor edges block movement.

Check:

- Input: a character on an empty tile left-clicks an empty reachable tile 3 tiles away.
- Expected: the character moves exactly 1 tile toward the clicked tile along a route with no Solid object, creature, or floor edge, and that action ends the character's turn.
- Input: a Solid crate fills the only opening of a room and the player clicks a tile beyond it.
- Expected: the character stays on its current tile.
- Error: a player clicks a floor tile that is blocked or unreachable.
- Expected: "No reachable path." appears, the character stays on its current tile, and no turn passes.
- Error: a player clicks outside the floor map.
- Expected: the click is ignored, the character stays on its current tile, and no turn passes.

### SYS-3: Attack and creature turns

Serves: REQ-2.3, REQ-2.4, REQ-2.5

A player attacks an orthogonally adjacent hostile creature for 3 damage and stays in place, and hostile creatures attack adjacent players on their turns.

Check:

- Input: a 20/20 player attacks an adjacent slime with 3/3 health.
- Expected: the slime reaches 0 health and is removed from the floor in that one attack, and the player stays on its tile.
- Input: a player attacks an adjacent slime with 1/3 health.
- Expected: the slime reaches 0 health and is removed from the floor in that one attack.
- Input: a 20/20 player attacks an adjacent armored brute with 8/8 health.
- Expected: the brute reaches 5/8 health, stays on its tile, and the player stays on its tile.
- Input: an adjacent slime with 1 damage attacks a 20/20 player on its turn.
- Expected: the player reaches 19/20 health.
- Input: a player attacks a Frozen creature with 12/12 health.
- Expected: the creature is removed from the floor in that one hit.
- Error: a player attacks an empty tile or a tile more than 1 tile away.
- Expected: "No target in range." appears, no damage is dealt, and no turn passes.

### SYS-4: Wait

Serves: REQ-2.6

A player can spend one turn waiting without moving.

Check:

- Input: a player selects Wait 1 Turn.
- Expected: one turn passes, the character stays on its tile, and the character can act again when its next turn arrives.
- Error: none: waiting is always valid on the character's turn.

### SYS-5: Carry and drop

Serves: REQ-3.1, REQ-3.2, REQ-3.5

A player can pick up a non-Fixed object from the current or an orthogonally adjacent tile, carry up to 4 objects, list them, and drop one.

Check:

- Input: a player selects Pick Up on a non-Fixed torch on the character's own tile.
- Expected: the torch leaves its tile, appears in the player's carried-object list, the tile no longer holds it, and that action ends the player's turn.
- Input: a player selects Pick Up on a non-Fixed wooden crate on an orthogonally adjacent tile.
- Expected: the crate leaves its tile, appears in the player's carried-object list, and that action ends the player's turn.
- Input: a player selects Drop on a carried torch while standing on an empty tile.
- Expected: the torch appears on the player's current tile, leaves the carried-object list, and that action ends the player's turn.
- Input: a player clicks the carried-object bar while carrying 2 objects.
- Expected: both objects are listed by name and each can be selected for Throw or Drop.
- Error: a player carrying 4 objects tries to pick up a fifth.
- Expected: "Carry limit reached (4 objects)." appears, the object stays on its tile, and no turn passes.
- Error: a player selects Pick Up on a Fixed metal door.
- Expected: "Object is fixed in place." appears, the door stays on its tile, and no turn passes.

A tile may hold more than one object, and only objects carrying Solid block movement.

### SYS-6: Throw and cancel

Serves: REQ-3.3, REQ-3.4, REQ-12.3

A carried object is thrown up to 6 tiles (2 tiles if Heavy) and lands on the first tile along its path that holds a blocking object or creature, or on the target tile when clear. Throwing distinguishes physical objects from applicator containers:

- Physical objects (wooden crate, clay pot, heavy stone, edible ration, metal grate, moss tuft, explosive keg, sweetcake, torch) deal 3 impact damage to any character or creature on the landing tile (friendly fire allowed) and land intact on the tile. Physical objects do not copy their own structural/material tags onto landing targets; only a Burning torch transfers Burning on impact.
- Applicator containers (water flask -> Wet, frost flask -> Cold, acid vial -> Corroded, fixing resin -> Fixed, honey jar -> Sticky and Sweet, petrify flask -> Petrified) deal 0 impact damage, apply their payload tag(s) to every object, character, and creature on the landing tile, and break (are removed) on landing.

Check:

- Input: a player carrying a torch throws at an empty target tile 4 tiles away.
- Expected: the torch leaves the carry, lands intact on the target tile, and the action ends the turn.
- Input: a player carrying a crate throws at a tile 4 tiles away with a slime on the second tile along the path.
- Expected: the crate lands intact on the slime's tile, the slime loses 3 health, the crate does not copy Solid or Flammable onto the slime, and the action ends the turn.
- Input: a player throws a water flask at a burning or sticky teammate or wooden crate.
- Expected: the water flask breaks on landing, deals 0 damage, applies Wet to the landing target(s), and ends the turn.
- Input: a player throws a wooden crate at a teammate on an open tile within range.
- Expected: friendly fire applies—the teammate loses 3 health and does not gain Solid or Flammable.
- Input: a player throws a torch carrying Burning at an untagged moss tuft.
- Expected: the moss tuft gains Burning, the torch lands intact, and inspection lists Burning.
- Input: a Heavy stone and a normal clay pot are thrown at the same 4-tile target, with the first 2 tiles empty.
- Expected: the pot lands on the target tile, and the Heavy stone lands no farther than 2 tiles from the thrower and closer to the thrower than the pot.
- Input: while choosing a throw target, the player right-clicks or selects Cancel.
- Expected: the object stays carried, target mode closes, and no turn passes.
- Error: the player chooses a target 7 tiles away.
- Expected: "Target out of range." appears, the object stays carried, and no turn passes.

### SYS-7: Inspect names, health, and tags

Serves: REQ-4, REQ-12.1, REQ-12.2, REQ-12.3

Hovering over any floor tile or carried object inspects every entity there, showing its name, current and maximum health when it has health, every active tag with its one-line explanation, and a short behavior note for tagless special sources (spark crystal, fixing resin, petrify flask). Left-click and right-click remain reserved for interactions.

Check:

- Input: hover over a tile holding a wooden crate with 3/3 health carrying Solid and Flammable.
- Expected: the panel shows "Wooden crate", "3/3", and one line each for Solid and Flammable.
- Input: hover over a tile holding a hostile creature (for example a Burning or Frozen slime) or a player character.
- Expected: the panel shows the creature or character name, current/max health, and every active tag with its explanation.
- Input: hover over a moss tuft carrying no tags.
- Expected: the panel shows "Moss tuft" and no tag lines.
- Input: hover over a spark crystal, fixing resin, or petrify flask.
- Expected: the panel shows its name and its one-line behavior note (plus Fixed on spark crystal).
- Input: a crate gains Burning during a reaction, then the player hovers over the crate.
- Expected: Burning is listed with its explanation.
- Input: a Burning torch removes Wet from a wooden crate, then the player hovers over the crate.
- Expected: Wet is no longer listed and its rules no longer apply.
- Input: inspect entities carrying each of the 17 starter tags either naturally or via its causal reaction/source (Solid, Fixed, Fragile, Heavy, Edible, Flammable, Burning, Wet, Cold, Frozen, Conductive, Acidic, Corroded, Explosive, Sticky, Sweet, Petrified).
- Expected: every tag appears on the inspected entity with its exact explanation line below.
- Input: hover over a carried object in the carried-object bar.
- Expected: the same panel appears as for an entity on a floor.
- Input: two entities share one tile and the player hovers over that tile.
- Expected: each entity is listed separately in the inspector.
- Error: none: inspection always succeeds and never ends a turn.

The inspector uses these exact explanation lines:

```
Solid: blocks movement into its tile.
Fixed: cannot be picked up, pushed, or thrown.
Fragile: any one hit destroys it.
Heavy: flies at most 2 tiles, crushes Fragile objects, and slows the character or creature carrying it.
Edible: can be eaten to restore 5 health.
Flammable: catches Burning from nearby fire.
Burning: deals 1 damage each turn and ignites nearby Flammable objects.
Wet: prevents ignition, conducts electricity, and freezes when Cold is applied.
Cold: freezes nearby Wet objects.
Frozen: cannot act, is destroyed by one hit, and thaws after 3 turns.
Conductive: carries a shock to adjacent Conductive objects.
Acidic: corrodes objects on the same or an adjacent tile.
Corroded: strips Fixed and Solid, adds Fragile, and deals 1 damage to characters and creatures each turn.
Explosive: detonates when burned or destroyed.
Sticky: holds characters and creatures in place until washed with Wet.
Sweet: hungry creatures chase and bite it first.
Petrified: cannot act, blocks movement, and can be pushed for 3 turns.
```

### SYS-8: Stairs and floor status

Serves: REQ-5

Stepping onto a stairs tile moves the character to the paired stairs tile on the next or previous floor as part of the same move, and the status area shows the current floor out of five.

Check:

- Input: on Floor 1, the player moves onto the stairs-down tile.
- Expected: the character appears on the paired stairs-up tile on Floor 2 as part of that same move, with no second move required.
- Input: on Floor 2, the player moves onto the stairs-up tile.
- Expected: the character appears on the paired stairs-down tile on Floor 1.
- Input: a character arrives on Floor 2 through the stairs and does not move again.
- Expected: the character stays on Floor 2; only a later move off the stairs and back onto them sends the character to Floor 1.
- Input: the player looks at their status area on Floor 3.
- Expected: the status area shows "Floor 3/5".
- Error: none: stairs always resolve to their paired tile.

### SYS-9: Reach the goal

Serves: REQ-6

Stepping onto the goal on Floor 5 shows a victory message to every player while the session keeps running.

Check:

- Input: a player steps onto the goal tile on Floor 5.
- Expected: "Victory! The goal was reached, and the dungeon stays open." appears for every player in the session.
- Input: after the victory message, a player moves, attacks, inspects, or triggers a reaction.
- Expected: the action completes normally and the session keeps running.
- Input: after the victory message, a different player steps onto the goal.
- Expected: all characters, positions, health, and carried objects stay unchanged.
- Error: none: the goal remains a normal walkable tile after activation.

### SYS-10: Respawn after death

Serves: REQ-7

A player reduced to 0 health reappears at the Floor 1 entrance with full health in the same action, and the session continues.

Check:

- Input: a player at 1/20 health takes 1 damage.
- Expected: in that same action the player reappears on the Floor 1 entrance tile with 20/20 health.
- Input: a second player is on Floor 2 with 10/20 health and a carried crate when the first player dies.
- Expected: the second player keeps 10/20 health, stays on Floor 2, keeps the crate, and keeps taking turns.
- Input: after respawn, the player takes their next turn.
- Expected: no game-over screen appears and the player can move, attack, or wait on Floor 1.
- Error: none: death always respawns.

### SYS-11: Host resets the dungeon

Serves: REQ-8

Only the host can reset every floor, every creature, and every player to the starting state.

Check:

- Input: mid-session, the host selects Reset Dungeon and confirms.
- Expected: every floor returns to its starting layout and starting objects, all tags gained during play are gone, every creature is at its starting tile with starting health, every player is on the Floor 1 entrance with 20/20 health and no carried objects, and the victory message is hidden.
- Input: after a victory message, the host resets and a player then steps onto the goal.
- Expected: the victory message appears again.
- Error: a joining player looks for the reset control, or sends a reset request.
- Expected: the joining player has no Reset Dungeon control; any reset request is refused with "Only the host can reset the dungeon." and the dungeon, creatures, and characters stay unchanged.

### SYS-12: Per-floor turns and holding time

Serves: REQ-9

Each floor has its own turn order: player characters on that floor in slot order, then that floor's creatures in a fixed order. A completed turn passes to the next able character or creature, and one environmental tick follows every completed turn. Holding time freezes a floor for as long as at least one player on it holds.

Check:

- Input: a Floor 2 player holds time while a burning crate sits next to a dry crate, and a player on Floor 1 takes 10 turns.
- Expected: the dry crate on Floor 2 does not gain Burning during those 10 turns.
- Input: the Floor 2 player releases the hold and takes one action.
- Expected: Floor 2 turns resume and the dry crate gains Burning after that action.
- Input: Floor 3 holds a burning crate next to a dry crate and has no players, while players on Floor 1 take 10 turns.
- Expected: the dry crate on Floor 3 does not gain Burning.
- Input: a Floor 1 player and a Floor 2 player both play without holding, and the Floor 2 player takes three turns.
- Expected: all three Floor 2 turns resolve without waiting for the Floor 1 player.
- Input: a player completes an action.
- Expected: that character cannot act again until its next turn in the floor order, and a character on another floor is unaffected.
- Input: any player toggles Hold Time.
- Expected: the toggle does not end a turn; while any player on the floor holds, the floor performs no turns or ticks, and every gameplay action attempt on that floor is refused.
- Error: a player tries to act when it is not their turn.
- Expected: "Not your turn." appears and no turn passes.
- Error: a player tries to act on a floor while another player on it holds time.
- Expected: "Time is held." appears and no turn passes.

### SYS-13: Leave and disconnect

Serves: REQ-11

A leaving or disconnected player's character is removed, and the remaining players continue; if the host leaves, the session ends for everyone else.

Check:

- Input: in a session with three players, one joining player selects Leave Session.
- Expected: that player's character and carried objects are removed, and the remaining two players keep their health, positions, carried objects, and turns.
- Input: a joining player's connection drops without Leave Session.
- Expected: within 2 seconds that character is removed and the remaining players keep taking turns.
- Input: the host selects Return to Title.
- Expected: every remaining player is returned to the title screen and sees "Session ended by host."
- Error: none: leaving and dropping are handled without stopping the session, unless the host leaves.

### SYS-14: Chain reactions and loop guard

Serves: REQ-12.4, REQ-12.5

One action resolves all applicable tag reactions in a fixed order, and each tag effect applies to each object, character, or creature at most once in that action, so every reaction chain ends and the player's next action is accepted.

Check:

- Input: three wooden crates carrying Flammable stand in a row, and the first also carries Burning; the player takes one action.
- Expected: in that action the second crate gains Burning and then the third crate gains Burning.
- Input: a burning crate on a tile orthogonally adjacent to a wet crate; the player takes one action.
- Expected: Burning is removed from the burning crate, Wet is removed from the wet crate, neither tag is removed more than once, and the player's next action is accepted.
- Input: four wooden crates stand on a 2 by 2 block, two carrying Burning and two carrying Wet, and each crate is orthogonally adjacent to two of the others; the player takes one action.
- Expected: Burning and Wet are each removed from every crate at most once, the action completes, and the player's next action is accepted.
- Error: none: every reaction chain ends after each tag effect has applied at most once.

### SYS-15: Structural tags

Serves: REQ-13

Solid blocks movement, Fixed prevents carrying and throwing, Fragile breaks in one hit, Heavy shortens throws and slows its carrier, and Edible restores health. Fixing resin gives Fixed to a target it is thrown at or dropped on.

Check:

- Input: a crate carrying Solid fills the only opening of a room and the player clicks a tile beyond it.
- Expected: the character does not pass; after the crate loses Solid through acid corrosion, the player can walk through its tile.
- Input: a player selects Pick Up on a Fixed metal door and inspects the door.
- Expected: "Object is fixed in place." appears, the door cannot be carried or thrown, and it stays on its tile; after it loses Fixed, the player can pick it up and throw it.
- Input: a player throws fixing resin at a moss tuft carrying no Fixed.
- Expected: the fixing resin breaks on impact, deals 0 damage, and the moss tuft gains Fixed and can no longer be picked up or thrown.
- Input: a player attacks a clay pot carrying Fragile, or hits it with a thrown object.
- Expected: the pot is destroyed in that one hit and its tile becomes empty.
- Input: an object or creature carrying Fragile (such as a corroded metal door or clay pot) is hit once by an attack or thrown physical object.
- Expected: the Fragile target is destroyed in that one hit and its tile becomes empty.
- Input: a Heavy stone and a normal clay pot are thrown at the same 4-tile target.
- Expected: the Heavy stone lands no farther than 2 tiles from the thrower and closer to the thrower than the pot.
- Input: a player throws a heavy stone at a clay pot on an open tile.
- Expected: the stone lands on the pot's tile and destroys the pot.
- Input: a player character (or a creature carrying Heavy) moves on three turns on open floor without carrying Heavy, then carries a Heavy stone (or gains Heavy) and moves on three more turns.
- Expected: the actor covers 3 tiles without Heavy and 2 tiles with Heavy.
- Input: a player at 12/20 health eats an Edible ration.
- Expected: health becomes 17/20, the ration is gone, and the action ends the turn.
- Error: a player at 20/20 health selects Eat on an Edible object.
- Expected: "Already at full health." appears and no turn passes.

### SYS-16: Fire and water

Serves: REQ-14

Burning spreads to adjacent Flammable objects, deals 1 damage to characters and creatures each turn, and is stopped by Wet. A water flask thrown at or dropped on a target gives it Wet, a character or creature sharing a tile with a Burning object or hit by a thrown Burning object gains Burning, and a character or creature on a water puddle tile gains Wet.

Check:

- Input: a Flammable crate on a tile orthogonally adjacent to a Burning torch; one environmental tick resolves.
- Expected: the crate gains Burning.
- Input: a player throws a torch at an armored brute with 8/8 health, and one environmental tick resolves after the throw.
- Expected: the brute gains Burning and its health becomes 4/8.
- Input: a player throws a water flask at a dry wooden crate, picks up the Wet crate, walks to a tile orthogonally adjacent to a Burning torch, and drops the crate there; one tick resolves.
- Expected: the crate does not gain Burning; Burning is removed from the torch and Wet is removed from the crate.
- Input: a player throws a water flask at a burning crate.
- Expected: the crate loses Burning.
- Error: none: fire and water reactions always end.

A crate that gains Burning during a reaction chain also spreads fire in that same chain, at most once.

### SYS-17: Cold and freezing

Serves: REQ-15

Cold freezes Wet targets, dry targets gain Cold, Frozen creatures stop acting and break in one hit, and Frozen thaws after 3 turns or when burned. A frost flask thrown at a target gives it Cold, and melting Frozen removes Burning from the adjacent fire source.

Check:

- Input: a player throws a water flask at a wooden crate, then throws a frost flask at the crate; the next turn on that floor resolves.
- Expected: the crate loses Wet and gains Frozen.
- Input: a player throws a frost flask at a dry crate; the next turn resolves.
- Expected: the crate gains Cold and does not gain Frozen.
- Input: a player throws a water flask and then a frost flask at a guardian with 12/12 health; the next turn resolves, then the guardian's turn arrives.
- Expected: the guardian gains Frozen and does not move or attack.
- Input: a player hits the Frozen guardian once.
- Expected: the guardian is removed in that one hit.
- Input: the Frozen guardian sits next to a Burning campfire; the next turn resolves.
- Expected: Frozen is removed, Wet is added, and the campfire loses Burning.
- Input: a Frozen guardian is neither hit nor melted for three turns on its floor.
- Expected: Frozen is removed and the guardian moves and attacks again.
- Error: none: thawing and melting are handled by the same tick.

### SYS-18: Electricity through conductors

Serves: REQ-16

Wet objects conduct while Wet is active, and a spark source discharges on each environmental tick to damage each connected Conductive object once. Losing Wet removes Wet-granted Conductive from any object, character, or creature that is not inherently conductive (such as metal doors and metal grates).

Check:

- Input: a player throws a water flask at a dry wooden crate.
- Expected: the water flask breaks with 0 damage, the crate gains Wet and Conductive, and inspection lists both tags; when the crate later loses Wet (for example via fire or freezing), Conductive is removed too.
- Input: three metal grates carrying Conductive with 3/3 health stand in a row, and a spark source is orthogonally adjacent to the first.
- Expected: the shock reaches all three, each loses 1 health to 2/3, and each is damaged once.
- Input: the Wet wooden crate from the first check sits between two metal grates carrying Conductive, with the spark source adjacent to one grate.
- Expected: the shock passes through the Wet crate and reaches the other metal object.
- Input: four metal grates carrying Conductive with 3/3 health stand on a 2 by 2 block, each orthogonally adjacent to two others, with a spark source adjacent to one.
- Expected: each loses 1 health to 2/3, no object is damaged twice, and the player's next action is accepted.
- Error: none: the shock stops after each Conductive object is damaged once.

A shock damages every object, character, or creature carrying Conductive in the connected orthogonal network, once per discharge.

### SYS-19: Acid corrosion

Serves: REQ-17

An acid source gives Corroded to every other object on its tile or an orthogonally adjacent tile on each tick, and an acid vial thrown at an object or creature gives it Corroded. Corroded strips Fixed and Solid to add Fragile, and deals 1 damage to a character or creature on each of its turns.

Check:

- Input: a player picks up a metal grate, drops it on a tile orthogonally adjacent to an acid pool; one tick resolves.
- Expected: the metal grate gains Corroded.
- Input: a player throws an acid vial at the metal door.
- Expected: the door gains Corroded.
- Input: a player throws an acid vial at the metal door carrying Solid and Fixed; one tick resolves.
- Expected: the door loses Fixed and Solid, gains Fragile, can be picked up, and one hit destroys it.
- Input: a player throws an acid vial at an acid slime at 1/4 health, then the slime's turn resolves.
- Expected: the acid vial breaks with 0 impact damage, the acid slime carries Corroded, takes 1 corrosion damage on its turn, reaches 0 health, and is removed.
- Error: none: Corroded is added once and does not stack.

### SYS-20: Explosives

Serves: REQ-18

An Explosive detonates once when burned or destroyed, deals 2 damage to adjacent characters and creatures, ignites adjacent Flammable objects, and chains to adjacent Explosives.

Check:

- Input: an Explosive keg on a tile orthogonally adjacent to a Burning torch; one tick resolves.
- Expected: the keg detonates once, is removed, and each character or creature on an orthogonally adjacent tile loses 2 health.
- Input: a dry wooden crate stands next to an Explosive keg, and the keg is ignited by a Burning torch; one tick resolves.
- Expected: the crate gains Burning.
- Input: two Explosive kegs stand on adjacent tiles, and a Burning torch is placed next to the first; one tick resolves.
- Expected: the first detonates, the second detonates in the same reaction chain, both are gone, and neither detonates again.
- Input: a player corrodes an Explosive keg so it gains Fragile, then hits the keg once.
- Expected: the keg is destroyed in that one hit and detonates once.
- Error: none: each Explosive detonates at most once per action.

### SYS-21: Sticky traps

Serves: REQ-19

A sticky surface gives Sticky to any character or creature that steps onto its tile. Sticky holds characters and creatures in place, prevents their moves, and is washed away by Wet.

Check:

- Input: a player steps onto a sticky surface tile.
- Expected: the player gains Sticky and the next move action leaves the player on the same tile.
- Input: a player throws a water flask at the stuck player or drops it on them.
- Expected: Sticky is removed and the next move takes the player to a different tile.
- Input: a player throws a honey jar carrying Sticky and Sweet at a knight with 8/8 health.
- Expected: the knight gains Sticky and Sweet when the jar hits.
- Input: three turns pass on the floor of a stuck player without a wash.
- Expected: the player stays stuck and each move leaves the player on the same tile.
- Error: none.

### SYS-22: Sweet food and hungry creatures

Serves: REQ-20

Hungry creatures chase and bite Sweet targets before players.

Check:

- Input: a player throws a honey jar at a knight with 8/8 health to give it Sweet; a hungry beast then has the Sweet knight 4 tiles away and a player 2 tiles away.
- Expected: on its turns the hungry beast moves toward the Sweet knight and bites it when adjacent, ignoring the player.
- Input: a sweetcake carrying Sweet stands 2 tiles away from a hungry creature.
- Expected: the creature moves toward the sweetcake, bites it, and the sweetcake is destroyed in that bite.
- Input: the sweetcake is destroyed, and a player is the only remaining target.
- Expected: the creature resumes chasing the player.
- Error: none.

A hungry creature's bite deals 2 damage to a character or creature and destroys an Edible or Sweet object in one bite.

### SYS-23: Petrified statues

Serves: REQ-21

Petrified creatures stop acting, block movement, and can be pushed as statues until the tag ends after 3 turns.

Check:

- Input: a player throws a petrify flask at a knight with 8/8 health.
- Expected: the knight gains Petrified, stops taking turns, and blocks movement through its tile.
- Input: an orthogonally adjacent player clicks the Petrified knight with an empty tile directly beyond it.
- Expected: the knight moves one tile away, the player moves into the tile the knight left, and the action ends the player's turn. (Clicking a Petrified creature from more than 1 tile away is not a push and follows normal movement refusal.)
- Input: three turns pass on the floor of the Petrified knight.
- Expected: Petrified is removed, the knight takes turns again, and it can no longer be pushed as a statue.
- Error: a player throws fixing resin at the knight, petrifies it, and tries to push it while it carries Fixed.
- Expected: "Cannot push." appears, neither the knight nor the player moves, and no turn passes.
- Error: a player tries to push the Petrified knight with a wall directly beyond it.
- Expected: "Cannot push." appears, neither the knight nor the player moves, and no turn passes.

A petrify flask applies Petrified when it is thrown at a creature or when a creature enters its tile or an orthogonally adjacent tile, and it does not reapply while the creature stays.

### SYS-24: The five-floor dungeon

Serves: REQ-22

Every session uses the same five hand-built floors in order, with fixed sizes and starting contents, and the goal on Floor 5.

Floor sizes: Floor 1 is 16 by 12 tiles, Floor 2 is 18 by 12, Floor 3 is 18 by 14, Floor 4 is 20 by 14, and Floor 5 is 20 by 14. Floor 1 has one entrance tile where players spawn and respawn. Each floor has stairs to the next floor and, except Floor 1, stairs back to the previous floor.

Terrain fixtures (campfire, water puddle, acid pool, frost vent, honey spill, and spark crystal) carry Fixed so they remain anchored to the floor unless corroded.

Check:

- Input: a new session on Floor 1.
- Expected: the floor is 16 by 12 and contains at least 1 campfire with Burning and Fixed, 1 torch with Burning, 2 wooden crates with Solid and Flammable and 3 health, 1 water puddle with Wet and Fixed, 1 water flask with Wet, 1 edible ration with Edible, 1 clay pot with Fragile, 1 heavy stone with Solid and Heavy, 2 moss tufts with no tags, 2 hostile slimes with 3 health, and stairs down to Floor 2.
- Input: a new session on Floor 2.
- Expected: the floor is 18 by 12 and contains 1 metal door with Solid, Fixed, Conductive, and 6 health sealing the dividing wall, 1 acid pool with Acidic and Fixed, 1 acid vial with Acidic, 1 water puddle with Wet and Fixed, 1 water flask with Wet, 1 fixing resin that applies Fixed on impact, 1 spark crystal with Fixed separated by a 1-tile gap from 4 metal grates with Conductive and 3 health, 1 acid slime with 4 health, and stairs up and down.
- Input: a new session on Floor 3.
- Expected: the floor is 18 by 14 and contains 1 frost vent with Cold and Fixed, 1 frost flask with Cold, 1 water puddle with Wet and Fixed, 1 water flask with Wet, 2 explosive kegs with Explosive, Flammable, and 3 health, 1 heavy stone with Solid and Heavy, 1 clay pot with Fragile, 1 armored brute with 8 health, 2 slimes with 3 health, and stairs up and down.
- Input: a new session on Floor 4.
- Expected: the floor is 20 by 14 and contains 1 honey jar with Sticky and Sweet, 1 honey spill with Sticky and Fixed, 1 sweetcake with Sweet and Edible near the player side, 1 water flask with Wet, 2 hungry beasts with 5 health, 1 knight with 8 health, 1 petrify flask that acts as a petrifying source, and stairs up and down.
- Input: a new session on Floor 5.
- Expected: the floor is 20 by 14 and contains 1 campfire with Burning and Fixed, 1 water puddle with Wet and Fixed, 1 water flask with Wet, 1 frost vent with Cold and Fixed, 1 acid pool with Acidic and Fixed, 1 acid vial with Acidic, 1 spark crystal with Fixed, 1 honey jar with Sticky and Sweet, 1 sweetcake with Sweet and Edible, 1 petrify flask that acts as a petrifying source, 1 guardian with 12 health, stairs up, and the goal.
- Input: two separate sessions, compare Floor 1 and Floor 5.
- Expected: sizes, layouts, and starting objects are identical.
- Error: none: the dungeon is fixed.

### SYS-25: Visual shapes and tag cues

Serves: REQ-23

Every kind of object, creature, and tile has a distinct programmatic shape, each of the seven state tags has a distinct cue, and health is shown numerically.

Check:

- Input: compare a slime with a wooden crate on the same floor without inspecting.
- Expected: each appears as a visible shape, and the two kinds differ in silhouette and color.
- Input: compare a moss tuft carrying Burning with a moss tuft carrying no tag.
- Expected: the Burning moss tuft shows an orange flame flicker and the other shows none.
- Input: compare a moss tuft carrying Burning, a wooden crate carrying Wet, a wooden crate carrying Frozen, a metal grate carrying Corroded, a hungry beast carrying Sticky, a sweetcake carrying Sweet, and a knight carrying Petrified.
- Expected: each shows a different cue: orange flame flicker, blue droplets, cyan ice border, green drips, amber globs, pink sparkles, and a grey stone overlay.
- Input: a player at 12/20 health looks at their health display, then heals to 20/20.
- Expected: the display shows 12/20 and then 20/20.
- Error: none: cues are always visible.

Shapes are generated by the game at runtime with no external image files: for example, the player is a blue rounded square, a slime is a green circle, an acid slime is a yellow-green downward triangle, a wooden crate is a brown square, a water puddle is a blue oval, a metal door is a tall grey rectangle, a moss tuft is a small green cluster, stairs are a wide striped bar, and the goal is a gold ring.

## EXTERNAL INTERFACES

### SYS-26: Network session interface

Serves: REQ-1, REQ-11

Players connect over ENet over UDP port 7777, with one host and up to three joining players.

Check:

- Input: the host selects Host Session; a second machine selects Join with a blank address.
- Expected: the second machine joins as slot 2; a blank address means localhost.
- Input: a joining machine enters a reachable host address.
- Expected: it joins into the next free slot 2, 3, or 4 and spawns at the Floor 1 entrance.
- Failures:
  - Malformed address -> "Enter a valid address." and no connection attempt.
  - No host listening -> "Could not reach host." within 5 seconds.
  - Fourth slot filled -> "Session is full (4/4 players)." and existing players stay unchanged.
  - The operating system cannot open UDP 7777 -> "Could not start session." and the title screen remains.
  - A client stops responding -> its character is removed within 2 seconds.
  - The host closes the session -> every remaining player sees "Session ended by host." and returns to the title screen.
- Limits: one host and at most 3 joining players, for 4 total; the port is fixed at UDP 7777 and the join screen has no port field.

### SYS-27: Mouse and optional keyboard interface

Serves: REQ-10

Every gameplay and interface action is reachable with a mouse, and keyboard shortcuts are optional.

Check:

- Input: a player using only a mouse starts a session, joins, moves, attacks, waits, picks up, drops, throws, cancels a throw, eats, inspects by hovering, holds time, releases a hold, changes floor, resets the dungeon as host, and leaves.
- Expected: every one of those actions completes; the on-screen keypad (with digits, dot, Backspace, and Clear) allows address entry without a keyboard, hovering inspects tiles and carried items, and left/right clicks remain reserved for interactions.
- Input: a player never presses a key.
- Expected: every action above stays available.
- Input: optional keys W, A, S, D or arrow keys move, Space waits, H toggles hold, and Esc cancels target mode or opens the menu.
- Expected: each shortcut performs the same action as its mouse control, and no action depends on a key.
- Failures:
  - Click on a blocked or unreachable floor tile -> "No reachable path." and no turn.
  - Click outside the floor map -> ignored, with no turn.
  - Click while it is not the player's turn -> "Not your turn." and no turn.
  - Click while the player's floor is held -> "Time is held." and no turn.
  - Throw target beyond the throw range -> "Target out of range." and the object stays carried.
  - Missing keyboard -> not a failure; all controls remain.
- Limits: carry 4 objects; throw range 6 tiles, or 2 tiles for a Heavy object; target mode closes on click, right-click, or Cancel.

## CONSTRAINTS

### SYS-28: Engine and renderer

Reason: V1 targets Godot 4.7.2 and must run with the GL Compatibility renderer on modest hardware.

The game is a Godot 4.7.2 project that runs with the GL Compatibility renderer.

Check:

- Input: launch the project in Godot 4.7.2.
- Expected: it runs with the Compatibility renderer and shows no missing-renderer error.

### SYS-29: Host authority

Reason: Up to four players share one dungeon, and one machine must decide every result so the copies cannot diverge.

The host machine decides every movement, attack, reaction, reset, and death result, and joining players only request actions.

Check:

- Input: a joining player requests a move through a Solid crate.
- Expected: the host refuses the move, and every machine shows the character on the same unchanged tile.

### SYS-30: Finite deterministic reactions

Reason: Every tag combination must end in a predictable result without freezing the game.

Every action's reaction chain applies each tag effect to each object, character, or creature at most once and produces the same tags, health, and positions for the same starting state and action.

Check:

- Input: run the same action twice from the same starting state with four wooden crates on a 2 by 2 block, two carrying Burning and two carrying Wet, each orthogonally adjacent to two others.
- Expected: both runs produce identical tags, health, and positions, both actions complete, and the next action is accepted in both.