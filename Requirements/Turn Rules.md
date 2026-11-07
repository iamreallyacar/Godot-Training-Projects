# Turn Rules

These rules describe how the turn system works. They were agreed with the user on 2026-10-21. They are rules for the code, not player features.

## Next Turn

- A tick is the unit time is measured in (see [[Requirements/Time#World Clock]])
- Every Actor has a Next Turn: the number of ticks until it can act (see [[Requirements/Characters#Actor]])
- An Actor can act when its Next Turn is 0
- One turn lasts `10,000 / SPD` ticks (see [[Requirements/Stats]])
- This length is exact and is not rounded
- Acting adds the length of the action's turns to Next Turn
- A change of SPD applies from the Actor's next action
- As time moves, Next Turn counts down
- Next Turn never goes below 0
- Turns cannot be saved up while an Actor is idle
- A new Actor starts with Next Turn 0
- A new Actor can act at once
- Next Turn is kept through saving, loading and changing maps
- A player who dies has their Next Turn set to 0 (see [[Requirements/Death#Player Death]])
- Next Turn counts down only for Actors on active maps
- Only Actors on active maps act
- An active map is a map where time is moving (see [[#When Time Moves]])
- All active maps share one clock
- All active maps share one turn order

## When Time Moves

- A player needs time while they have an action
- A player also needs time while still paying off a multi-turn action, such as harvesting
- [Provisional] A player also needs time while paying off a one-turn action, so time moves until their Next Turn reaches 0 and NPCs answer every step
- Time moves on a map while a player on that map needs time and no player on that map is holding
- Time does not move on any other map
- A player's actions never move time on a map they are not on
- The clock advances while time moves on at least one map
- The clock advances at the same rate however many maps are active
- A world map step also advances the clock directly, without moving time on any other map (see [[Requirements/World#Movement]])
- When a map stops being active, time stops on it at once
- NPCs that are ready when time stops on their map still take their turns first
- Before any time passes, player actions that cannot make progress are cancelled
- Only one turn cycle runs at a time
- Loading a save stops the turn cycle
- Returning to the title screen stops the turn cycle

## Hold

- A player holds by keeping the H key pressed
- There is no toggle
- Holding stops time on the holder's map for every player on that map
- Holding does not affect other maps
- A hold lasts until the player releases it or is no longer on that map
- Several players on a map can hold at once
- Time stays stopped until no player on that map is holding
- An action clicked during a hold is queued until time moves
- A player can leave a map during a hold, which ends their hold

## Pacing

- Ready Actors act one after another in logic
- Ticks pass at a constant rate while time is moving
- The rate is `50,000 / mean player SPD` ticks per second
- Mean player SPD counts only players on active maps
- A turn at mean player SPD takes 0.2 seconds
- The number of Actors does not change the rate
- Sleeping fast-forwards only while no other player needs time
- No other action fast-forwards
- [Provisional] While sleeping fast-forwards, ticks pass at `2,000,000 / mean player SPD` per second, which is 40 times the normal rate (8 hours in 4 seconds at a mean SPD of 100)
- [Provisional] If another player needs time during sleep, the rest of the 8 hours passes at the normal rate
- Animations of different Actors can play at the same time

## Who Acts

- When several Actors are ready on the same tick, player-controlled characters act before computer-controlled ones
- Players act in slot order: 1, 2, 3, 4
- NPCs act by map, then by entity id
- NPC order is fixed
- A player with no action is left out of the turn order
- A player with no action still has their Next Turn count down to 0
- A ready NPC can never use up the turn of a player with no action
- Time can still pass for everyone else on the map while a player has no action
- A player who clicks after being idle is already ready
- That player acts on the very next step
- That player gains no extra turns, because Next Turn cannot go below 0

## What a Turn Costs

- Only the turn cycle adds to Next Turn
- Next Turn is always added to before the action runs
- An action that does something costs one turn
- A world map step's cost is in [[Requirements/World#Movement]]
- An auto attack's chasing step on the world map costs the same as a world map step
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
- [Provisional] An action that costs 0 turns runs at once, even while its player is paying off a turn
- [Provisional] An action that costs 0 turns skips the queue, so it does not replace the action waiting or under way
- [Provisional] An action that costs 0 turns has one step and never continues
- [Provisional] An action taken on a turn costs at least one turn, so only an action that skips the queue costs 0
- [Provisional] An action's cost is read when it is paid, so each step of an action that continues pays what it costs then
- [Provisional] An Actor's turn starts once it has paid and before its action runs. If the start of its turn defeats it or makes its action impossible, the action is dropped and the turn stays spent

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
- Players on different active maps share the turn order
- While one player acts, a map with no player who needs time stays frozen
- While one player acts, an idle player on the same map waits
- A defeated NPC leaves the map at once, except an NPC that loses a challenge duel (see [[Requirements/Humiliation#Challenge Duels]])
- A player who dies is moved home at once (see [[Requirements/Death#Player Death]])
- A player who dies has their current action cancelled
