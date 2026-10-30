# Turn Rules

These rules describe how the turn system works. They were agreed with the user on 2026-10-21. They are rules for the code, not player features.

## Energy and Time

- A tick is the smallest step of time (see [[Requirements/Time#World Clock]])
- Every Actor has energy (see [[Requirements/Characters#Actor]])
- Energy is stored as a debt: energy is 0 or below
- An Actor can act when its energy is 0
- Acting spends 10,000 energy
- Spending 10,000 energy is one turn
- Each tick, every Actor gains energy equal to its SPD (see [[Requirements/Stats]])
- Energy gained cannot raise energy above 0
- Energy cannot be saved up while an Actor is idle
- A new Actor starts with energy 0
- A new Actor can act at once
- Energy is kept through saving, loading and changing maps
- A player who dies has their energy set to 0 (see [[Requirements/Death#Player Death]])
- Only Actors on loaded maps gain energy
- Only Actors on loaded maps act
- A loaded map is a map with a player on it
- All loaded maps share one clock
- All loaded maps share one turn order

## When Time Moves

- Time moves only while a player has an action
- Time also moves while a player is still paying off a multi-turn action, such as a world map step
- When no player needs time, time stops at once
- NPCs that are ready when time stops still take their turns first
- Before any time passes, player actions that cannot make progress are cancelled
- Only one turn cycle runs at a time
- Loading a save stops the turn cycle
- Returning to the title screen stops the turn cycle

## Pacing

- Ready Actors act one after another in logic
- After all ready Actors on a tick have acted, the game waits before the next tick
- The wait is 0.2 seconds at base
- The wait is `0.2 seconds × 100 / mean player Spd`
- The wait has a minimum
- Animations of different Actors can play at the same time

## Who Acts

- When several Actors are ready on the same tick, player-controlled characters act before computer-controlled ones
- Players act in slot order: 1, 2, 3, 4
- NPCs act by map, then by entity id
- NPC order is fixed
- A player with no action is left out of the turn order
- A player with no action has their energy recovered to 0
- A ready NPC can never use up the turn of a player with no action
- Time can still pass for everyone else while a player has no action
- A player who clicks after being idle is already ready
- That player acts on the very next step
- That player gains no extra turns, because energy cannot go above 0

## What a Turn Costs

- Only the turn cycle spends energy
- Energy is always spent before the action runs
- An action that does something costs one turn
- A world map step costs 5 turns (see [[Requirements/World#Movement]])
- An auto attack's chasing step on the world map costs 5 turns
- Multi-turn costs are paid up front
- A world map step happens at once and the player then waits the remaining turns
- A player action that does nothing costs nothing
- A player keeps their turn when their action does nothing
- A blocked move does nothing
- A drop whose items are already gone does nothing
- Waiting is not doing nothing
- Clicking your own tile waits one turn
- Waiting costs one turn
- An NPC's turn costs at least one turn
- An NPC action that cannot happen becomes a wait
- Walking onto items picks them up as part of the step
- Picking up items costs nothing extra

## Player Actions Over Several Turns

- A player's action continues over their turns
- An action does one step per turn
- Walking a path is such an action
- Chasing with an auto attack is such an action
- An action continues until it finishes or is cancelled
- A new click replaces the current action
- The new action starts on the player's next turn
- The old path is dropped
- An auto attack hits the target if it is beside the actor
- Otherwise an auto attack takes one step closer
- Each of these costs one turn
- When no step can get an auto attack any closer, the action ends
- That ending spends no turn, like any other action that cannot make progress

## Multiplayer and Defeat

- Only the host decides turns
- Clients send actions to the host
- Clients are told the results
- Clients keep no turn order of their own
- Players on different maps share the turn order
- While one player acts, the other players' maps tick too
- While one player acts, NPCs on the other maps act
- While one player acts, the idle player waits
- A defeated NPC leaves the map at once, except an NPC that loses a challenge duel (see [[Requirements/Humiliation#Challenge Duels]])
- A player who dies is moved home at once (see [[Requirements/Death#Player Death]])
- A player who dies has their current action cancelled
