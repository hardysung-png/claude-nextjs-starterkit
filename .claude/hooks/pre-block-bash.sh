#!/usr/bin/env bash
# PreToolUse(Bash): rm -rf, sudo 감지 시 차단
set -euo pipefail

INPUT="$(cat)"
CMD="$(echo "$INPUT" | jq -r '.tool_input.command // ""')"

# sudo 또는 rm -rf(플래그 조합 허용) 감지
if echo "$CMD" | grep -qE '(^|[[:space:];&|(])sudo([[:space:]]|$)'; then
  REASON="sudo 명령 감지"
elif echo "$CMD" | grep -qE 'rm[[:space:]]+(-[A-Za-z]*r[A-Za-z]*f|-[A-Za-z]*f[A-Za-z]*r|-rf|-fr)'; then
  REASON="rm -rf 감지"
else
  exit 0
fi

echo "❌ 차단: $REASON → $CMD" >&2
bash "$CLAUDE_PROJECT_DIR/.claude/hooks/slack-notify-project.sh" \
  block "Bash" "$CMD" "$REASON" || true
exit 2
