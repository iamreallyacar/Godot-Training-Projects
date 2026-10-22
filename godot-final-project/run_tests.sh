#!/bin/bash
# Runs every test in tests/ without opening the editor. Exit code 0 means all passed
cd "$(dirname "$0")"
GODOT_BIN="${GODOT_BIN:-$(command -v godot)}" bash ./addons/gdUnit4/runtest.sh -a res://tests "$@"
