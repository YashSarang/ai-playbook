#!/bin/sh
# Status line for Claude Code: account folder, model, effort, context in use, session cost, 5-hour and 7-day limits.
jq -r --arg a "$(basename "${CLAUDE_CONFIG_DIR:-$HOME/.claude}")" '"\($a) | \(.model.display_name) \(.effort.level // "") | ctx \(.context_window.used_percentage // 0 | floor)% | $\(.cost.total_cost_usd // 0 | . * 100 | floor / 100) | 5h \(.rate_limits.five_hour.used_percentage // 0 | floor)% | 7d \(.rate_limits.seven_day.used_percentage // 0 | floor)%"'
