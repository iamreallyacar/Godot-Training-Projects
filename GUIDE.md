# GUIDE

## User setup

Not written yet.

## Developer setup

### Exports

- Preset: `godot-final-project/export_presets.cfg` has a Linux preset
- Include filter: `include_filter` holds `data/content/*.json`, because an export otherwise leaves out what Godot does not import as a resource
- Pack: `--export-pack` needs no export templates, and `godot --main-pack` runs what it wrote
- Release build: needs export templates, which the development machine does not have
