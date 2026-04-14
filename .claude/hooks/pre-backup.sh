#!/usr/bin/env bash
# PreToolUse(Edit): .env, config 계열 파일 수정 전 .claude/backups/ 로 백업
set -euo pipefail

INPUT="$(cat)"
FILE="$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')"

[ -z "$FILE" ] && exit 0
[ ! -f "$FILE" ] && exit 0

BASENAME="$(basename "$FILE")"

# .env* 또는 이름에 "config"가 포함된 파일을 백업 대상으로 판단
case "$BASENAME" in
  .env|.env.*|*config*|*.config.*)
    BACKUP_DIR="$CLAUDE_PROJECT_DIR/.claude/backups"
    mkdir -p "$BACKUP_DIR"
    TS="$(date '+%Y%m%d-%H%M%S')"
    cp -p "$FILE" "$BACKUP_DIR/${TS}-${BASENAME}" 2>/dev/null || true
    ;;
esac
exit 0
