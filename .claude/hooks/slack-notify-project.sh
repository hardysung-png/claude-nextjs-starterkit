#!/usr/bin/env bash
# 프로젝트용 Slack 알림 헬퍼
# 사용법: slack-notify-project.sh <event> <tool> <target> <status>
#   event: post | block
set -euo pipefail

# webhook URL 탐색 순서
#   1) 환경변수 SLACK_WEBHOOK_URL
#   2) ~/.claude/hooks/slack-webhook.env (SLACK_WEBHOOK_URL=... 줄)
#   3) ~/.claude/.slack-webhook 파일 내용
WEBHOOK_URL="${SLACK_WEBHOOK_URL:-}"
if [ -z "$WEBHOOK_URL" ] && [ -f "$HOME/.claude/hooks/slack-webhook.env" ]; then
  WEBHOOK_URL="$(
    grep -iE '^(Slack_Webhook_URL|SLACK_WEBHOOK_URL)=' "$HOME/.claude/hooks/slack-webhook.env" \
      | head -n1 \
      | sed -E 's/^[^=]+=//; s/^[[:space:]]*"?//; s/"?[[:space:]]*$//' \
      | tr -d '[:space:]'
  )"
fi
if [ -z "$WEBHOOK_URL" ] && [ -f "$HOME/.claude/.slack-webhook" ]; then
  WEBHOOK_URL="$(tr -d '[:space:]' < "$HOME/.claude/.slack-webhook")"
fi

# webhook 미설정 시 조용히 종료
[ -z "$WEBHOOK_URL" ] && exit 0

EVENT="${1:-post}"
TOOL="${2:-}"
TARGET="${3:-}"
STATUS="${4:-성공}"
NOW="$(date '+%Y-%m-%d %H:%M:%S')"
PROJECT="$(basename "${CLAUDE_PROJECT_DIR:-$PWD}")"

case "$EVENT" in
  block) ICON="🚫"; TITLE="위험 작업 차단" ;;
  post)  ICON="✅"; TITLE="작업 완료" ;;
  *)     ICON="📢"; TITLE="$EVENT" ;;
esac

TEXT="${ICON} *Claude Code — ${TITLE}*
• 프로젝트: \`${PROJECT}\`
• 작업: \`${TOOL}\`
• 대상: \`${TARGET}\`
• 시간: ${NOW}
• 결과: ${STATUS}"

if command -v jq >/dev/null 2>&1; then
  PAYLOAD="$(jq -n --arg t "$TEXT" '{text:$t}')"
else
  # jq 폴백: 개행 이스케이프
  ESC="$(printf '%s' "$TEXT" | sed ':a;N;$!ba;s/\n/\\n/g; s/"/\\"/g')"
  PAYLOAD="{\"text\":\"$ESC\"}"
fi

curl -sS -X POST -H 'Content-Type: application/json' \
  --data "$PAYLOAD" "$WEBHOOK_URL" >/dev/null 2>&1 || true
exit 0
