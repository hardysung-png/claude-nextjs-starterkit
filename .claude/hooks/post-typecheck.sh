#!/usr/bin/env bash
# PostToolUse(Edit|Write|MultiEdit): TypeScript 파일 수정 후 tsc --noEmit
set -euo pipefail

INPUT="$(cat)"
FILE="$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')"

case "$FILE" in
  *.ts|*.tsx)
    cd "$CLAUDE_PROJECT_DIR"
    OUTPUT="$(npx --no-install tsc --noEmit 2>&1 || true)"
    if [ -n "$OUTPUT" ]; then
      echo "⚠️ tsc --noEmit 결과 (상위 30줄):" >&2
      echo "$OUTPUT" | head -n 30 >&2
    fi
    ;;
esac
exit 0
