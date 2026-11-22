#!/bin/bash
# The deep unattended run (v0.9.84): a check before every release. See dev/deep_soak.gd.
#   GODOT=/path/to/godot tools/release/deep_soak.sh [minutes=30 scale=8 start=35 stash=1000 builds=6]
# Exits 0 only if the run prints SOAK OK and no script error.
cd "$(dirname "$0")/../.." || exit 2
GODOT="${GODOT:-godot}"
export HOME_SOAK="$(mktemp -d)"
out="$(XDG_DATA_HOME="$HOME_SOAK" timeout 1500 "$GODOT" --headless --path . res://dev/deep_soak.tscn -- "$@" 2>&1)"
echo "$out" | grep -a "^SOAK"
errs="$(echo "$out" | grep -a -c "SCRIPT ERROR\|String formatting error")"
rm -rf "$HOME_SOAK"
if [ "$errs" != "0" ]; then
  echo "deep soak: $errs script error line(s)"
  echo "$out" | grep -a -A3 "SCRIPT ERROR\|String formatting error" | head -20
  exit 1
fi
echo "$out" | grep -a -q "^SOAK OK" || { echo "deep soak: no SOAK OK line"; exit 1; }
