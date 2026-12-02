#!/usr/bin/env bash
# Link this repo's config into ~/.codex, ~/.claude and ~/.agents.
# Safe to re-run. App-managed settings remain writable files.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
stamp="$(date +%Y%m%d-%H%M%S)"

link() {  # link <source in repo> <target in home>
  local src="$repo/$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mv "$dst" "$dst.bak-$stamp"
    echo "backed up $dst -> $dst.bak-$stamp"
  fi
  ln -s "$src" "$dst"
  echo "linked $dst"
}

# Shared instructions (Codex reads this; Claude imports it via CLAUDE.md)
link AGENTS.md                 "$HOME/.codex/AGENTS.md"

# Codex owns config.toml and default.rules. Seed config only when absent.
codex_home="$HOME/.codex"
python3 "$repo/install_settings.py" "$repo" "$codex_home/config.toml" "$HOME/.claude/settings.json"
link codex/rules/default.rules "$codex_home/rules/agentic-coding.rules"
legacy_rules="$codex_home/rules/default.rules"
if [ -L "$legacy_rules" ] && [ "$legacy_rules" -ef "$repo/codex/rules/default.rules" ]; then
  rm "$legacy_rules"
fi

# Claude Code
link claude/CLAUDE.md          "$HOME/.claude/CLAUDE.md"
link claude/hooks/format.sh    "$HOME/.claude/hooks/format.sh"

# Skills: same SKILL.md format, different folders per tool
for skill in "$repo"/skills/*/; do
  name="$(basename "$skill")"
  link "skills/$name" "$HOME/.claude/skills/$name"
  link "skills/$name" "$HOME/.agents/skills/$name"
done

echo "Done. Check with /memory in Claude Code and /status in Codex."
