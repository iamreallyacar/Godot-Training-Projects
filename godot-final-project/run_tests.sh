#!/bin/bash
# Runs gdUnit4 tests in tests/ headlessly by default. Exit code 0 means all passed.
cd "$(dirname "$0")"

# Ensure user data home is writable for Godot in isolated environments
if ! mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/godot" 2>/dev/null; then
	export XDG_DATA_HOME="${TMPDIR:-/tmp}/godot_data"
	mkdir -p "$XDG_DATA_HOME"
fi

godot_args=()
windowed=false
for arg in "$@"; do
	if [ "$arg" = "--windowed" ]; then
		windowed=true
	else
		godot_args+=("$arg")
	fi
done

extra_args=()
if [ "$windowed" = false ]; then
	extra_args+=("--headless" "--ignoreHeadlessMode")
elif [ -n "$WAYLAND_DISPLAY" ]; then
	extra_args+=("--display-driver" "wayland")
fi

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}" bash ./addons/gdUnit4/runtest.sh -a res://tests "${extra_args[@]}" "${godot_args[@]}"
