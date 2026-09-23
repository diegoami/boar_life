#!/usr/bin/env bash
# The smoke gate: import every asset headless, parse every .gd file, then run
# the main scene for FRAMES frames. Fails on a non-zero exit or on any engine or
# script error line.
# Godot exits 0 even after a SCRIPT ERROR, so the log is the evidence.
set -uo pipefail

GODOT=${GODOT:-godot}
FRAMES=${FRAMES:-300}
PROJECT=${PROJECT:-.}
log=$(mktemp)
trap 'rm -f "$log"' EXIT

run() {
	"$GODOT" --headless --path "$PROJECT" "$@" >>"$log" 2>&1
	local status=$?
	if [ $status -ne 0 ]; then
		cat "$log"
		echo "gates: FAIL — godot $* exited $status"
		exit 1
	fi
}

run --import

# Parse every script, so one that no scene loads is still checked.
while IFS= read -r script; do
	run --check-only --script "res://${script#./}"
done < <(cd "$PROJECT" && find . -name '*.gd' -not -path './.godot/*' | sort)

run --quit-after "$FRAMES"

# Colour codes may precede the tag, so the pattern is not anchored.
errors=$(grep -E "(SCRIPT ERROR|USER ERROR|ERROR|Parse Error):" "$log")
if [ -n "$errors" ]; then
	echo "$errors"
	echo "gates: FAIL — $(printf '%s\n' "$errors" | wc -l) error line(s)"
	exit 1
fi
echo "gates: PASS — import clean, $FRAMES frames without errors ($(grep -c "WARNING:" "$log") warning line(s))"
