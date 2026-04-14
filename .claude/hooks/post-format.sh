#!/usr/bin/env bash
# PostToolUse(Edit|Write|MultiEdit): Prettier + ESLint 자동 실행
set -euo pipefail

INPUT="$(cat)"
FILE="$(echo "$INPUT" | jq -r '.tool_input.file_path // ""')"

[ -z "$FILE" ] && exit 0
[ ! -f "$FILE" ] && exit 0

case "$FILE" in
  *.js|*.jsx|*.ts|*.tsx|*.mjs|*.cjs|*.json|*.md|*.css)
    cd "$CLAUDE_PROJECT_DIR"
    # Prettier (설치되어 있으면 실행)
    npx --no-install prettier --write "$FILE" >/dev/null 2>&1 || true
    # ESLint (소스 파일에 한정)
    case "$FILE" in
      *.js|*.jsx|*.ts|*.tsx|*.mjs|*.cjs)
        npx --no-install eslint --fix "$FILE" >/dev/null 2>&1 || true
        ;;
    esac
    ;;
esac
exit 0
