# Open

- `BUG-3` Entering a map can place the player on the same tile as a hostile standing on the entry tile, which hostiles are never meant to share
	- Cause: `World.get_entry_tile` returns the middle of the edge without checking who is standing there
	- Fix: use the nearest free tile to the entry tile
