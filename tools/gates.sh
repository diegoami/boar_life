#!/usr/bin/env bash
# The smoke gate: check every text file is UTF-8, import every asset headless,
# parse every .gd file, then run the main scene for FRAMES frames. Fails on a
# bad encoding, a non-zero exit, or any engine or script error line.
# Godot exits 0 even after a SCRIPT ERROR, so the log is the evidence.
set -uo pipefail

GODOT=${GODOT:-godot}
FRAMES=${FRAMES:-300}
PROJECT=${PROJECT:-.}
log=$(mktemp)
canary=$(mktemp)
latin=$(mktemp)
trap 'rm -f "$log" "$canary" "$latin"' EXIT

# Prints each file that is not clean UTF-8. UTF-16 is valid UTF-8 byte by byte
# when the text is ASCII, so NUL bytes are checked separately (README.md was
# UTF-16 once).
not_utf8() {
	local file
	for file in "$@"; do
		if grep -qaP '\x00' "$file" || ! iconv -f UTF-8 -t UTF-8 "$file" >/dev/null 2>&1; then
			echo "$file"
		fi
	done
}

# Prove the check can see both faults here before trusting a clean result:
# without grep -P or iconv it would pass everything.
printf 'a\000b' >"$canary"
printf 'caf\351\n' >"$latin"
if [ "$(not_utf8 "$canary" "$latin" | wc -l)" -ne 2 ]; then
	echo "gates: FAIL — the encoding check cannot run here (it needs grep -P and iconv)"
	exit 1
fi

# Every file except the binary types .gitattributes names.
mapfile -d '' text_files < <(cd "$PROJECT" && find . \( -path ./.godot -o -path ./.git \) -prune \
	-o -type f ! -name '*.glb' ! -name '*.fbx' ! -name '*.png' ! -name '*.jpg' \
	! -name '*.wav' ! -name '*.ogg' -print0)
bad=$(cd "$PROJECT" && not_utf8 "${text_files[@]}")
if [ -n "$bad" ]; then
	echo "$bad"
	echo "gates: FAIL — text file(s) not UTF-8"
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
