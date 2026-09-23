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

# Text files must be UTF-8; a NUL byte means UTF-16 slipped in (README.md did once).
wide=$(cd "$PROJECT" && find . \( -path ./.godot -o -path ./.git \) -prune -o -type f \( \
	-name '*.md' -o -name '*.gd' -o -name '*.tscn' -o -name '*.tres' -o -name '*.godot' \
	-o -name '*.cfg' -o -name '*.import' -o -name '*.uid' -o -name '*.sh' -o -name '*.yml' \
	-o -name '*.json' \) -print0 | xargs -0 grep -laP '\x00' || true)
if [ -n "$wide" ]; then
	echo "$wide"
	echo "gates: FAIL — text file(s) not UTF-8 (NUL bytes found)"
	exit 1
fi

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
