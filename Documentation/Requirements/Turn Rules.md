# Turn Rules

How the turn system works, agreed with the user on 2026-10-21. These are rules for the code, not player features: each one names the features it supports (e.g. `TRN-2`).

The code and tests cite these ids. `TurnLog.check` reports a broken rule as `Rule TR-n broken`, and test comments name the rule they check. Ids are never renumbered; a rule that no longer applies is marked Removed.

## Energy and Time

| ID   | Requirements                                                                                                                                                                                                                           | Priority    |
| ---- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| TR-1 | A character acts when its energy reaches zero debt (stored as `current_energy >= 0`). Acting spends energy (10,000 per turn, stored as `Character.ENERGY_PER_TURN`), and each tick every acting character gains Speed in energy towards 0 (`TRN-2`) | Implemented |
| TR-2 | Energy never goes above zero, so turns can't be saved up while idle                                                                                                                                                                    | Implemented |
| TR-3 | Every 100 ticks is one clock turn, so the clock moves like a Speed 100 character (`CLK-1` to `CLK-3`)                                                                                                                                 | Implemented |
| TR-4 | New characters start with zero debt (energy = 0) and can act at once (`TRN-7`). Energy is kept through saving, loading and changing maps (`SDT-3`), except after defeat (see `TR-25`)                                               | Implemented |
| TR-5 | Only characters on loaded maps (maps with a player on them) gain energy and act (`CLK-5`). All loaded maps share one clock and one turn order                                                                                        | Implemented |

## When Time Moves

| ID    | Requirements                                                                                                                                                                                    | Priority    |
| ----- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| TR-6  | Time moves only while a player has an action, or is still paying off a multi-turn action such as a world-map step (`TRN-1`)                                                                     | Implemented |
| TR-7  | Once no player needs time, it stops straight away, but NPCs who are already ready still take their turns first (`TRN-8`)                                                                        | Implemented |
| TR-8  | Before any time passes, player actions that can't make progress are cancelled (`CLK-4`)                                                                                                        | Implemented |
| TR-9  | Only one turn cycle runs at a time. Loading a save or returning to title stops it                                                                                                              | Implemented |
| TR-10 | Ready characters act sequentially in logic; turns are paced at a simulation rate (0.2s base, governed by mean player speed) once all ready characters on the current tick have acted, allowing concurrent animation (`TRN-5`) | Implemented |

## Who Acts

| ID    | Requirements                                                                                                                                                                                 | Priority    |
| ----- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| TR-11 | When several characters are ready on the same tick, players go before NPCs (`TRN-3`). Players go in slot order (1, 2, 3, 4). NPCs go in a fixed order: by map, then by entity id            | Implemented |
| TR-12 | A player with no action is left out of the turn order. Their energy recovers to zero and stays there, so a ready NPC can never use up their turn, and time can still pass for everyone else | Implemented |
| TR-13 | A player who clicks after being idle is already ready, so they act on the very next step (`TRN-4`). They gain no extra turns, since energy can't go above zero                               | Implemented |
| TR-14 | Removed: idle players no longer wait out the last turn of a cycle, since `TR-12` leaves them out entirely                                                                                     | Removed     |

## What a Turn Costs

| ID    | Requirements                                                                                                                                                                                                                         | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- |
| TR-15 | An action that does something costs one turn. A step on the world map costs 5 turns (`WLM-3`), and so does an auto attack's chasing step on the world map. Only the turn cycle spends energy, always before the action runs         | Implemented |
| TR-16 | Multi-turn costs are paid up front. The world-map step happens at once and the player then waits 5 turns, rather than waiting first and stepping at the end                                                                         | Implemented |
| TR-17 | A player action that ends up doing nothing costs nothing and the player keeps their turn (blocked move `MOV-11`; a drop whose items are already gone). Waiting is not doing nothing: clicking your own tile waits one turn and costs one turn (`MOV-4`) | Implemented |
| TR-18 | An NPC's turn always costs at least one turn, even if its action did nothing. An NPC action that can't happen becomes a wait                                                                                                        | Implemented |
| TR-19 | Walking onto items picks them up as part of the step, at no extra cost (`GRD-2`)                                                                                                                                                     | Implemented |

## Player Actions Over Several Turns

| ID    | Requirements                                                                                                                                                                                                       | Priority    |
| ----- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ----------- |
| TR-20 | A player's action continues over their turns, one step per turn (walking a path, chasing with an auto attack), until it finishes or is cancelled                                                                   | Implemented |
| TR-21 | A new click replaces the current action and starts on the player's next turn; the old path is dropped                                                                                                             | Implemented |
| TR-22 | An auto attack hits the target if it is beside the actor, otherwise takes one step closer; each costs one turn. Once no step can get it any closer, the action ends without spending a turn, like any other action that can't make progress (`TR-8`) | Implemented |

## Multiplayer and Defeat

| ID    | Requirements                                                                                                                                          | Priority    |
| ----- | ----------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| TR-23 | Only the host decides turns. Clients send actions and are told the results; they keep no turn order of their own                                      | Implemented |
| TR-24 | Players on different maps share the turn order: while one player acts, the other player's map ticks too, its NPCs act, and the idle player waits (`TRN-4`, `CLK-3`) | Implemented |
| TR-25 | A defeated NPC leaves the map at once. A defeated player is moved home at once with full HP and full energy, and their current action is cancelled (`DTH-1`, `DTH-2`) | Implemented |
