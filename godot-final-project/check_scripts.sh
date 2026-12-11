#!/bin/bash
# Strict GDScript build/typecheck and lint check for project scripts.
set -u
cd "$(dirname "$0")"

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}"
if [ -z "$GODOT_BIN" ] || [ ! -x "$GODOT_BIN" ]; then
	echo "Godot binary not found. Set GODOT_BIN to the Godot 4.7.2 executable." >&2
	exit 1
fi

if ! mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/godot" 2>/dev/null; then
	export XDG_DATA_HOME="${TMPDIR:-/tmp}/godot_data"
	mkdir -p "$XDG_DATA_HOME"
fi

if ! "$GODOT_BIN" --headless --path . --import >/dev/null 2>&1; then
	echo "Godot import failed." >&2
	"$GODOT_BIN" --headless --path . --import
	exit 1
fi

status=0
while IFS= read -r -d '' script_path; do
	relative_path="${script_path#./}"
	output="$("$GODOT_BIN" --headless --path . --check-only --script "res://$relative_path" 2>&1)"
	if [ $? -ne 0 ] || printf '%s\n' "$output" | grep -qE 'SCRIPT ERROR|Parse Error|ERROR:'; then
		echo "Script check failed: $relative_path"
		printf '%s\n' "$output"
		status=1
	fi
done < <(find src tests -name '*.gd' -print0 | sort -z)

if [ "$status" -eq 0 ]; then
	echo "All project scripts passed the strict GDScript check."
fi
exit "$status"
