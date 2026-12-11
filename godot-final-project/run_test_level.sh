#!/bin/bash
# Runs one gdUnit4 test level in tests/ headlessly. Exit code 0 means all passed.
set -u
cd "$(dirname "$0")"

level="${1:-}"
case "$level" in
	unit|integration|system|acceptance) ;;
	*)
		echo "Usage: $0 <unit|integration|system|acceptance>" >&2
		exit 2
		;;
esac

if ! mkdir -p "${XDG_DATA_HOME:-$HOME/.local/share}/godot" 2>/dev/null; then
	export XDG_DATA_HOME="${TMPDIR:-/tmp}/godot_data"
	mkdir -p "$XDG_DATA_HOME"
fi

GODOT_BIN="${GODOT_BIN:-$(command -v godot)}" bash ./addons/gdUnit4/runtest.sh \
	-a "res://tests/$level" -c --headless --ignoreHeadlessMode
