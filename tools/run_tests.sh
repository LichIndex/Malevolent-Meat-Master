#!/bin/sh
# v0.9.69: the whole test suite, four at a time, each test in its own user folder (XDG_DATA_HOME), so no test
# sees another's saves, logs or settings (v066, v070, v074 and v0921 used to fail only when run side by side).
#   GODOT=/path/to/godot tools/run_tests.sh [name ...]      (no names: every test)
# Prints each test's "checks:" line and every FAIL; exits 1 if anything failed or printed no result.
cd "$(dirname "$0")/.." || exit 2
G="${GODOT:-godot}"
ROOT="$(mktemp -d)"
if [ $# -gt 0 ]; then
	LIST=""
	for n in "$@"; do LIST="$LIST tests/${n}_test.tscn"; done
else
	LIST="$(ls tests/*.tscn | grep -v 'v04_test\|display_test\|fire_demo\|shots')"
fi
echo $LIST | tr ' ' '\n' | xargs -P "${JOBS:-4}" -I{} sh -c '
	n=$(basename {} .tscn); d="'"$ROOT"'/$n"; mkdir -p "$d"
	XDG_DATA_HOME="$d" timeout 900 "'"$G"'" --headless --path . "res://{}" > "$d/out.txt" 2>&1
	grep -E "^FAIL|passed, [0-9]+ failed" "$d/out.txt" | sed "s|^|$n: |"
	grep -qE "passed, [0-9]+ failed|HUB TEST DONE|^RESULT extracted=" "$d/out.txt" || echo "$n: NO RESULT"
	grep -hE "HUB TEST DONE|^RESULT extracted=" "$d/out.txt" | cut -c1-40 | sed "s|^|$n: ran: |"
' > "$ROOT/summary.txt"
cat "$ROOT/summary.txt" | sort
BAD=$(grep -cE "FAIL|NO RESULT| [1-9][0-9]* failed" "$ROOT/summary.txt")
echo "tests: $(grep -cE 'passed,|: ran: ' "$ROOT/summary.txt") ran, $BAD bad lines"
rm -rf "$ROOT"
[ "$BAD" = "0" ]
