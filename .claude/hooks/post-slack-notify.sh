#!/usr/bin/env bash
# PostToolUse(Edit|Write|MultiEdit): 작업 완료 Slack 알림
set -euo pipefail

INPUT="$(cat)"
TOOL="$(echo "$INPUT" | jq -r '.tool_name // ""')"
FILE="$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')"
ERR="$(echo "$INPUT" | jq -r '.tool_response.error // ""')"

if [ -n "$ERR" ] && [ "$ERR" != "null" ]; then
  STATUS="실패 ($ERR)"
else
  STATUS="성공"
fi

bash "$CLAUDE_PROJECT_DIR/.claude/hooks/slack-notify-project.sh" \
  post "$TOOL" "$FILE" "$STATUS" || true
exit 0
