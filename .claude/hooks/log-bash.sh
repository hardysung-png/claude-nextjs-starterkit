#!/usr/bin/env bash
# PostToolUse(Bash): 실행된 명령어를 .claude/logs/commands.log 에 기록
set -euo pipefail

INPUT="$(cat)"
CMD="$(echo "$INPUT" | jq -r '.tool_input.command // ""')"
DESC="$(echo "$INPUT" | jq -r '.tool_input.description // ""')"
CODE="$(echo "$INPUT" | jq -r '.tool_response.exit_code // .tool_response.code // ""')"

LOG_DIR="$CLAUDE_PROJECT_DIR/.claude/logs"
mkdir -p "$LOG_DIR"

TS="$(date '+%Y-%m-%d %H:%M:%S')"
{
  printf '[%s] exit=%s desc=%q\n' "$TS" "${CODE:-?}" "$DESC"
  printf '    $ %s\n' "$CMD"
} >> "$LOG_DIR/commands.log"

exit 0
