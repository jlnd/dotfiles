#!/usr/bin/env bash
# Per-turn AgentGateway spend tracker for Claude Code hooks.
#   start  (UserPromptSubmit): snapshot current spend for this session
#   stop   (Stop):             compare to snapshot; if delta >= threshold,
#                              print a systemMessage with turn cost + remaining
#                              and post a macOS notification
# Never blocks or fails the turn: any error exits 0 silently.

THRESHOLD="${RAL_BUDGET_THRESHOLD:-0.10}"
STATE_DIR="${TMPDIR:-/tmp}/claude-ral-budget"

mode="$1"
session_id=$(jq -r '.session_id // "default"' 2>/dev/null)
[ -n "$session_id" ] || session_id="default"
state_file="$STATE_DIR/$session_id"

out=$(ral budget 2>/dev/null) || exit 0
field() { printf '%s\n' "$out" | awk -F'$' -v k="$1" 'index($0, k) == 1 { gsub(/[ ,]/, "", $2); print $2; exit }'; }
spend=$(field "Current Spend:")
remaining=$(field "Remaining:")
weekly=$(field "Weekly Budget:")
[ -n "$spend" ] || exit 0

case "$mode" in
  start)
    mkdir -p "$STATE_DIR" && printf '%s\n' "$spend" > "$state_file"
    ;;
  stop)
    [ -f "$state_file" ] || exit 0
    before=$(cat "$state_file")
    msg=$(awk -v b="$before" -v a="$spend" -v t="$THRESHOLD" -v r="$remaining" -v w="$weekly" 'BEGIN {
      d = a - b
      if (d + 0.000001 < t) exit 1
      printf "💰 This turn: $%.2f · Remaining: $%.2f of $%.2f", d, r, w
    }') || exit 0
    # Front-ends that don't render hook systemMessages (e.g. T3 Code) still get a notification.
    osascript -e "display notification \"${msg#💰 }\" with title \"Claude budget\"" >/dev/null 2>&1 &
    jq -cn --arg m "$msg" '{systemMessage: $m}'
    ;;
esac
exit 0
