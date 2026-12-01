#!/usr/bin/env bash
# Link this repo's config into ~/.codex, ~/.claude and ~/.agents.
# Safe to re-run. Existing real files are backed up as <file>.bak-<timestamp>.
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

# Codex. config.toml is also written by the Codex app (model, plugins, MCP),
# so back it up and merge our settings into it instead of symlinking.
if [ -f "$HOME/.codex/config.toml" ]; then
  cp "$HOME/.codex/config.toml" "$HOME/.codex/config.toml.bak-$stamp"
fi
python3 "$repo/codex/merge_config.py" "$repo/codex/config.toml" "$HOME/.codex/config.toml"
link codex/rules/default.rules "$HOME/.codex/rules/default.rules"

# Claude Code
link claude/CLAUDE.md          "$HOME/.claude/CLAUDE.md"
link claude/settings.json      "$HOME/.claude/settings.json"
link claude/hooks/format.sh    "$HOME/.claude/hooks/format.sh"
chmod +x "$repo/claude/hooks/format.sh"

# Skills: same SKILL.md format, different folders per tool
for skill in "$repo"/skills/*/; do
  name="$(basename "$skill")"
  link "skills/$name" "$HOME/.claude/skills/$name"
  link "skills/$name" "$HOME/.agents/skills/$name"
done

echo "Done. Check with /memory in Claude Code and /status in Codex."
