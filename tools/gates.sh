#!/usr/bin/env bash
# The smoke gate: check every text file is UTF-8, import every asset headless,
# parse every .gd file, run the main scene for FRAMES frames, then run the
# discovery test, the fox test, the camera test, the sow test, the courtship
# test and the piglets test. Fails on a bad encoding, a non-zero exit, any
# engine or script error line, or if any test does not report PASS.
# Godot exits 0 even after a SCRIPT ERROR, so the log is the evidence.
set -uo pipefail

GODOT=${GODOT:-godot}
FRAMES=${FRAMES:-300}
PROJECT=${PROJECT:-.}
log=$(mktemp)
canary=$(mktemp)
latin=$(mktemp)
clean=$(mktemp)
trap 'rm -f "$log" "$canary" "$latin" "$clean"' EXIT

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

# Prove the check tells good from bad here before trusting a clean result: it
# must flag a NUL file and a Latin-1 file, and pass a clean UTF-8 one. Without
# grep -P it would pass everything; without iconv it would flag everything.
printf 'a\000b' >"$canary"
printf 'caf\351\n' >"$latin"
printf 'caf\303\251\n' >"$clean"
if [ "$(not_utf8 "$canary" "$latin" "$clean")" != "$(printf '%s\n%s' "$canary" "$latin")" ]; then
	echo "gates: FAIL — the encoding check cannot run here (it needs grep -P and iconv)"
	exit 1
fi

# The files to check: tracked and untracked-but-not-ignored in a git checkout,
# otherwise everything outside .godot/ and .git/; minus the patterns
# .gitattributes marks binary, so the two lists cannot drift apart.
if git -C "$PROJECT" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
	mapfile -d '' candidates < <(git -C "$PROJECT" ls-files -z --cached --others --exclude-standard)
else
	mapfile -d '' candidates < <(cd "$PROJECT" && find . \( -path ./.godot -o -path ./.git \) -prune \
		-o -type f -print0)
fi
mapfile -t binary_patterns < <(awk '$2 == "binary" { print $1 }' "$PROJECT/.gitattributes" 2>/dev/null)
text_files=()
for file in "${candidates[@]}"; do
	[ -f "$PROJECT/$file" ] || continue
	for pattern in "${binary_patterns[@]}"; do
		# The pattern is a glob on purpose.
		[[ ${file##*/} == $pattern ]] && continue 2
	done
	text_files+=("$file")
done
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
run --fixed-fps 60 --script res://tools/test_discovery.gd
run --fixed-fps 60 --script res://tools/test_fox.gd
run --fixed-fps 60 --script res://tools/test_camera.gd
run --fixed-fps 60 --script res://tools/test_sow.gd
run --fixed-fps 60 --script res://tools/test_courtship.gd
run --fixed-fps 60 --script res://tools/test_piglets.gd

# Colour codes may precede the tag, so the pattern is not anchored.
errors=$(grep -E "(SCRIPT ERROR|USER ERROR|ERROR|Parse Error):" "$log")
if [ -n "$errors" ]; then
	echo "$errors"
	echo "gates: FAIL — $(printf '%s\n' "$errors" | wc -l) error line(s)"
	exit 1
fi
for test in discovery fox camera sow courtship piglets; do
	if ! grep -q "test_$test: PASS" "$log"; then
		cat "$log"
		echo "gates: FAIL — the $test test did not report PASS"
		exit 1
	fi
done
echo "gates: PASS — import clean, scripts parse, $FRAMES frames, the discovery, fox, camera, sow, courtship and piglets tests without errors ($(grep -c "WARNING:" "$log") warning line(s))"
