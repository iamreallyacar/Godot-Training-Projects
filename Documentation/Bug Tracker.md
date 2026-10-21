# Open

- `BUG-1` Loading a save from the pause menu while clients are connected logs `Unable to send packet on channel 0` on the host. Players are still sent back to their title screens correctly; only the error is wrong
	- Cause: `Network.disconnect_all_clients` only starts each disconnect, so the peers are still listed by `multiplayer.get_peers()`. The match that follows sends them a fresh slot list (`Slots._send_slot_lists`) over connections that are already closing
	- Fix: skip peers that are being disconnected when sending slot lists
- `BUG-2` A character with Speed 0 freezes the game the moment it needs to wait, and a character slower than Speed 2.5 logs a tick-limit error on every world-map step
	- Cause: `TurnManager.advance_ticks_until_ready` gives up after `MAX_TICK_SEARCH` ticks, and `_start_turn_cycle` then loops again with no pause and no progress
	- Fix: give speed a minimum above zero, or work out how many ticks are needed instead of counting them one at a time
- `BUG-3` Entering a map can place the player on the same tile as a hostile standing on the entry tile, which hostiles are never meant to share
	- Cause: `World.get_entry_tile` returns the middle of the edge without checking who is standing there
	- Fix: use the nearest free tile to the entry tile
- `BUG-4` A client's world clock stops at the time it joined. Nothing shows the time yet, so it isn't visible until a clock or calendar is added
	- Cause: the host only sends the clock in `_client_receive_pick_accepted`; clients never tick
	- Fix: send the clock to clients after each turn step, or each clock turn
