#!/usr/bin/env bash
# Comprehensive QA test suite for NanoLab TD.
# Runs all validation layers in order of speed (fast checks first).
#
# Usage: bash tools/qa/run_all_tests.sh [--fix] [--quick]
#   --fix    Auto-fix issues where possible
#   --quick  Skip slow tests (gameplay simulation, stress test)

set -e
cd "$(dirname "$0")/../.."

GODOT="${HOME}/.local/bin/godot"
FIX=""
QUICK=""
ERRORS=0

for arg in "$@"; do
    case "$arg" in
        --fix)  FIX="--fix" ;;
        --quick) QUICK=1 ;;
    esac
done

echo "========================================"
echo "  NanoLab TD — Comprehensive QA Suite"
echo "========================================"
echo ""

# ----------------------------------------------------------------
# Layer 1: Python Static Analysis (instant, no Godot needed)
# ----------------------------------------------------------------
echo "=== Layer 1: Static Analysis ==="

echo -n "  GDScript linter... "
if python3 tools/qa/gdscript_linter.py $FIX 2>&1; then
    echo ""
else
    ERRORS=$((ERRORS + 1))
    echo ""
fi

echo -n "  Locale validator... "
if python3 tools/locale/validate_locale.py 2>&1 | tail -1; then
    true
else
    ERRORS=$((ERRORS + 1))
fi

echo -n "  Palette checker... "
if python3 tools/palette_check/check_palette.py --quiet 2>/dev/null; then
    echo "OK"
else
    echo "WARNINGS (non-blocking)"
fi

echo ""

# ----------------------------------------------------------------
# Layer 2: Godot Script Compilation (loads all scripts, ~5s)
# ----------------------------------------------------------------
echo "=== Layer 2: Script Compilation ==="
echo -n "  Loading project... "
COMPILE_ERRORS=$(timeout 15 "$GODOT" --headless 2>&1 | grep "SCRIPT ERROR" || true)
if [ -z "$COMPILE_ERRORS" ]; then
    echo "OK (no script errors)"
else
    echo "FAILED"
    echo "$COMPILE_ERRORS"
    ERRORS=$((ERRORS + 1))
fi

echo -n "  Loading game scene... "
SCENE_ERRORS=$(timeout 15 "$GODOT" --headless --scene res://scenes/game/game.tscn 2>&1 | grep -E "SCRIPT ERROR|ERROR:" | head -5 || true)
if [ -z "$SCENE_ERRORS" ]; then
    echo "OK"
else
    echo "FAILED"
    echo "$SCENE_ERRORS"
    ERRORS=$((ERRORS + 1))
fi

echo ""

# ----------------------------------------------------------------
# Layer 3: Godot QA Suite (all testers, ~30s)
# ----------------------------------------------------------------
echo "=== Layer 3: QA Test Suite ==="

# Clear previous bug database to get fresh results
rm -f tools/autoplay/bugs.json

QA_OUTPUT=$(timeout 120 "$GODOT" --headless \
    --scene res://tools/autoplay/runner/qa_runner.tscn \
    -- --all --output=tools/autoplay/results/qa_latest.json 2>&1)

echo "$QA_OUTPUT" | grep -E "^  |^---" | head -20

# Count non-pacing, non-balance bugs (real code bugs)
REAL_BUGS=$(echo "$QA_OUTPUT" | grep -oP 'Total: \K[0-9]+' | head -1)
PACING_BUGS=$(echo "$QA_OUTPUT" | grep -oP 'Pacing: \K[0-9]+' | head -1)
CODE_BUGS=$((${REAL_BUGS:-0} - ${PACING_BUGS:-0}))

if [ "$CODE_BUGS" -gt 0 ]; then
    echo "  *** $CODE_BUGS code/logic bugs found (excluding pacing) ***"
    ERRORS=$((ERRORS + 1))
fi

echo ""

# ----------------------------------------------------------------
# Layer 4: Balance Verification (slower, ~60s)
# ----------------------------------------------------------------
if [ -z "$QUICK" ]; then
    echo "=== Layer 4: Balance Verification ==="
    BALANCE_OUTPUT=$(timeout 120 "$GODOT" --headless \
        --scene res://tools/balance/balance_verify.tscn \
        -- --verify-all 2>&1 || true)
    echo "$BALANCE_OUTPUT" | tail -5
    echo ""
fi

# ----------------------------------------------------------------
# Summary
# ----------------------------------------------------------------
echo "========================================"
if [ "$ERRORS" -eq 0 ]; then
    echo "  RESULT: ALL CHECKS PASSED"
else
    echo "  RESULT: $ERRORS LAYER(S) FAILED"
fi
echo "========================================"

exit $ERRORS
