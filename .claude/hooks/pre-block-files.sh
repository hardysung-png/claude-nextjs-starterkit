#!/usr/bin/env bash
# PreToolUse(Edit|Write|MultiEdit): .env, package-lock.json 수정 차단
set -euo pipefail

INPUT="$(cat)"
FILE="$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')"
BASENAME="$(basename "$FILE")"

case "$BASENAME" in
  .env|.env.*|package-lock.json)
    echo "❌ 차단: '$BASENAME' 은(는) 보호 대상 파일로 수정할 수 없습니다." >&2
    bash "$CLAUDE_PROJECT_DIR/.claude/hooks/slack-notify-project.sh" \
      block "Edit/Write" "$FILE" "보호 파일 수정 차단" || true
    exit 2
    ;;
esac
exit 0
