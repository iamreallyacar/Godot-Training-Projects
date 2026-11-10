#!/bin/bash
# Runs every test in tests/ without opening the editor, then the requirement audit. Exit code 0 means all passed
cd "$(dirname "$0")"

# Ensure user data home is writable for Godot in isolated environments
if ! mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}" 2>/dev/null; then
	export XDG_DATA_HOME="${TMPDIR:-/tmp}/godot_data"
	mkdir -p "$XDG_DATA_HOME"
fi

# Tests run headless, so no window opens or takes focus. --windowed opens one, for a test that needs a real display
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
# The Hyprland rule that sends test windows to workspace 9 matches native Wayland windows only,
# so the editor's Play button, which runs under XWayland, is left alone
elif [ -n "$WAYLAND_DISPLAY" ]; then
	extra_args+=("--display-driver" "wayland")
fi

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}" bash ./addons/gdUnit4/runtest.sh -a res://tests "${extra_args[@]}" "${godot_args[@]}"
test_result=$?

python3 tools/audit_requirements.py || exit 1
exit $test_result
