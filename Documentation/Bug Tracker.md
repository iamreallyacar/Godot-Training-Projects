# Open

- `BUG-2` An NPC whose move is blocked loses its whole turn, instead of deciding to do something else. Players only get priority within the same tick; otherwise players and NPCs should be treated the same
	- Repro: stand next to the placeholder NPC and step onto the tile it is about to walk onto. On its turn it tries to step onto you, fails, and its energy is used up anyway. It also turns around, since the controller flips direction every turn
	- Cause: the controller picks its move without checking the map, and NPC actions skip `_is_action_valid`. A blocked move ends without using energy, then `_take_step` ends the NPC's turn anyway ("An NPC's turn always ends"), which is needed so a stuck NPC can't stay ready forever
	- Fix: NPC actions go through the same validity check as players'. If the chosen action can't happen, the NPC waits as a deliberate choice, so a smarter controller can later pick something else at that point (see [[Implementation/World#Turn System]])
