#!/usr/bin/env bash
# Claude Code PostToolUse hook: auto-format the file Claude just edited.
# Reads the hook payload (JSON) on stdin and formats by file extension,
# only if the matching formatter is installed. Never fails the edit.

file=$(jq -r '.tool_input.file_path // empty')
[ -z "$file" ] || [ ! -f "$file" ] && exit 0

case "$file" in
  *.py)
    command -v ruff >/dev/null && ruff format --quiet "$file" ;;
  *.ts|*.tsx|*.js|*.jsx|*.json|*.css)
    # Use the project's local Biome if present.
    dir=$(dirname "$file")
    root=$(cd "$dir" && git rev-parse --show-toplevel 2>/dev/null)
    [ -n "$root" ] && [ -x "$root/node_modules/.bin/biome" ] \
      && "$root/node_modules/.bin/biome" format --write "$file" >/dev/null 2>&1 ;;
  *.swift)
    command -v swift-format >/dev/null && swift-format format -i "$file" ;;
  *.rs)
    command -v rustfmt >/dev/null && rustfmt --quiet "$file" ;;
esac
exit 0
