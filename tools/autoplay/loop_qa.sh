#!/bin/bash
# Automated QA loop helper for Claude Code /loop command.
# Runs the full QA suite and outputs results for Claude to analyze.
#
# Usage (from Claude Code):
#   /loop 10m "Run tools/autoplay/loop_qa.sh, read the results JSON, fix any auto-fixable bugs"

set -e

GODOT=~/.local/bin/godot
PROJECT=~/games
RESULTS_DIR=tools/autoplay/results
QA_OUTPUT=$RESULTS_DIR/qa_latest.json

echo "=== Running QA Suite ==="
$GODOT --headless --path "$PROJECT" \
  --scene res://tools/autoplay/runner/qa_runner.tscn \
  -- --output=$QA_OUTPUT 2>&1 | tail -20

echo ""
echo "=== Results ==="
cat "$PROJECT/$QA_OUTPUT"

echo ""
echo "=== Heuristic Bot (levels 1-10) ==="
$GODOT --headless --path "$PROJECT" \
  --scene res://tools/autoplay/runner/autoplay_runner.tscn \
  -- --mode=heuristic --levels=1-10 2>&1 | tail -15

echo ""
echo "=== Generate Report ==="
python3 "$PROJECT/tools/autoplay/reports/report_formatter.py" \
  "$PROJECT/$RESULTS_DIR/" 2>&1 | head -40
