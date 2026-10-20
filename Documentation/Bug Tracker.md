# Open

- `BUG-3` Loading a save from the pause menu while clients are connected logs `Unable to send packet on channel 0` on the host. Players are still sent back to their title screens correctly; only the error is wrong
	- Cause: `Network.disconnect_all_clients` only starts each disconnect, so the peers are still listed by `multiplayer.get_peers()`. The match that follows sends them a fresh slot list (`Slots._send_slot_lists`) over connections that are already closing
	- Fix: skip peers that are being disconnected when sending slot lists
