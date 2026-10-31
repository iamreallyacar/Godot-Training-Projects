#!/bin/bash
# Runs every test in tests/ without opening the editor, then the requirement audit. Exit code 0 means all passed
cd "$(dirname "$0")"

# Ensure user data home is writable for Godot in isolated environments
if ! mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}" 2>/dev/null; then
	export XDG_DATA_HOME="${TMPDIR:-/tmp}/godot_data"
	mkdir -p "$XDG_DATA_HOME"
fi

extra_args=()

# Detect if running in headless environment without an accessible display server
has_display=true
if [ -z "$DISPLAY" ]; then
	if [ -z "$WAYLAND_DISPLAY" ] || [ ! -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then
		has_display=false
	fi
fi

if [ "$has_display" = false ] || [[ "$*" == *"--headless"* ]]; then
	if [[ "$*" != *"--headless"* ]]; then
		extra_args+=("--headless")
	fi
	if [[ "$*" != *"--ignoreHeadlessMode"* ]]; then
		extra_args+=("--ignoreHeadlessMode")
	fi
fi

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}" bash ./addons/gdUnit4/runtest.sh -a res://tests "${extra_args[@]}" "$@"
test_result=$?

python3 tools/audit_requirements.py || exit 1
exit $test_result
