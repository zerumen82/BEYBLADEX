#!/usr/bin/env bash
# Acceptance suite for BEYBLADEX (headless, fixed 60 FPS).
# Usage: bash tests/run_all.sh [--render]
#   --render  also runs the windowed render captures (ui_shot, burst_shot)
# Override the Godot binary with: GODOT=/path/to/godot bash tests/run_all.sh
set -u

cd "$(dirname "$0")/.."
GODOT="${GODOT:-C:/Users/INdaHouse/Desktop/Godot_v4.8-stable_win64_console.exe}"
RENDER=0
if [ "${1:-}" = "--render" ]; then
  RENDER=1
fi

pass=0
fail=0

# Guard against a hung run (a broken scene used to wait forever).
TIMEOUT_CMD=""
if command -v timeout >/dev/null 2>&1; then
  TIMEOUT_CMD="timeout 180"
fi

run_step() {
  local label="$1"
  shift
  local out
  out=$($TIMEOUT_CMD "$GODOT" "$@" 2>&1)
  local code=$?
  # Godot puede devolver 0 aunque un script dependiente no compile.
  if [ $code -eq 0 ] && ! printf '%s\n' "$out" | grep -Eq 'SCRIPT ERROR|Parse Error|Failed to load script'; then
    pass=$((pass + 1))
    echo "PASS  $label"
  else
    fail=$((fail + 1))
    echo "FAIL  $label (exit $code)"
    echo "$out" | tail -20
  fi
}

run_step "import" --headless --path . --import --quit
run_step "smoke 600 frames" --headless --path . --fixed-fps 60 --quit-after 600

for t in tests/*_test.gd; do
  name=$(basename "$t")
  if [ "${name#diag_}" != "$name" ]; then
    continue # diagnostic traces only, no assertions
  fi
  if [ "$name" = "launch_input_test.gd" ]; then
    continue # windowed splash test, runs in --render below
  fi
  run_step "$name" --headless --path . --fixed-fps 60 --script "res://tests/$name"
done

if [ "$RENDER" = "1" ]; then
  run_step "ui_shot" --path . --fixed-fps 60 --script res://tests/ui_shot.gd
  run_step "burst_shot" --path . --fixed-fps 60 --script res://tests/burst_shot.gd
  run_step "launch_input_window" --path . --fixed-fps 60 --script res://tests/launch_input_test.gd
fi

echo "----"
echo "suite: $pass passed, $fail failed"
if [ "$fail" -eq 0 ]; then
  exit 0
fi
exit 1
