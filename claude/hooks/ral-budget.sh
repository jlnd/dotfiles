#!/usr/bin/env bash
# Per-turn RAL AI budget notice, run from Claude Code hooks. The budget covers
# all models used through the RAL AI gateway (AgentGateway), not just Claude.
#   start  (UserPromptSubmit): snapshot current spend for this session
#   stop   (Stop):             compare to snapshot; if delta >= threshold,
#                              print a systemMessage with turn cost + remaining
#                              (or the amount over budget, once past it)
#                              and post a macOS notification
# Never blocks or fails the turn: any error exits 0 silently.

THRESHOLD="${RAL_BUDGET_THRESHOLD:-0.10}"
STATE_DIR="${TMPDIR:-/tmp}/ral-budget-notice"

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
override=""
printf '%s\n' "$out" | grep -Eq '^Override Active:[[:space:]]*Yes' && override=" (override active)"

case "$mode" in
  start)
    mkdir -p "$STATE_DIR" && printf '%s\n' "$spend" > "$state_file"
    ;;
  stop)
    [ -f "$state_file" ] || exit 0
    before=$(cat "$state_file")
    msg=$(awk -v b="$before" -v a="$spend" -v t="$THRESHOLD" -v r="$remaining" -v w="$weekly" -v o="$override" 'BEGIN {
      d = a - b
      if (d + 0.000001 < t) exit 1
      # "Remaining" bottoms out at $0.00, so work out the overage from spend.
      over = a - w
      if (w != "" && over >= 0.005)
        printf "💰 This turn: $%.2f · Over budget: $%.2f past $%.2f%s", d, over, w, o
      else
        printf "💰 This turn: $%.2f · Remaining: $%.2f of $%.2f", d, r, w
    }') || exit 0
    # Front-ends that don't render hook systemMessages (e.g. T3 Code) still get a notification.
    osascript -e "display notification \"${msg#💰 }\" with title \"RAL AI budget\"" >/dev/null 2>&1 &
    jq -cn --arg m "$msg" '{systemMessage: $m}'
    ;;
esac
exit 0
