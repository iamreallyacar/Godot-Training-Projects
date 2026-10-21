# Code Review

The review (phases 0 to 6) is finished; its history is in git. What it produced lives on in `Architecture.md` (where to add things, reporting problems, host and client, checks) and `Turn Rules.md`.

## Waiting for a Feature

Known limits, left until the feature that needs them:

- [ ] **Pathfinding rebuilds its whole grid on every lookup and ignores terrain** - Extension, Medium (High once maps get obstacles)
	- `Pathfinder.find_path` clears the region and re-marks every blocked tile each call. No tile is ever solid
	- When maps get walls or obstacles: build static walls once per map from tile data, separate from character positions (updated as they move)
- [ ] **Team rules are if-chains** (`Character.are_teams_hostile`, `can_teams_share_tile`) - Extension, Low
	- The Relationships feature will want a team-to-team table
- [ ] **Settings are read and written by hand per key** - Extension, Low
	- Make it generic once a second setting is added
