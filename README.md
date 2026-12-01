# agentic-coding

My shared configuration for **Claude Code** and **OpenAI Codex**: one `AGENTS.md` that both tools read, plus settings, permission rules, skills and project templates. One agent builds, the other reviews, and the roles can swap.

## How the sharing works
- Codex reads `~/.codex/AGENTS.md`.
- Claude Code reads `~/.claude/CLAUDE.md`, which contains just `@~/.codex/AGENTS.md` plus a few Claude-only lines.
- Both tools use the same `SKILL.md` format; skills are linked into `~/.claude/skills/` and `~/.agents/skills/`.
- In each project, `AGENTS.md` holds the project rules and `CLAUDE.md` is the one line `@AGENTS.md`.

## Contents

| File | Installed as | Purpose |
|---|---|---|
| `AGENTS.md` | `~/.codex/AGENTS.md` | Global rules for both agents |
| `claude/CLAUDE.md` | `~/.claude/CLAUDE.md` | Imports `AGENTS.md` + Claude-only notes |
| `claude/settings.json` | `~/.claude/settings.json` | Permissions (ask/deny) + format hook |
| `claude/hooks/format.sh` | `~/.claude/hooks/format.sh` | Auto-format each file after Claude edits it |
| `codex/config.toml` | merged into `~/.codex/config.toml` | Codex sandbox and approval mode (merged, not linked, because the Codex app writes to that file too) |
| `codex/rules/default.rules` | `~/.codex/rules/default.rules` | Commands Codex must always ask about |
| `skills/handoff/` | both skill folders | Builder writes `.agent-handoff.md` for the reviewer |
| `skills/cross-review/` | both skill folders | Reviewer checklist |
| `templates/project/` | copy into each new repo | `AGENTS.md`, `CLAUDE.md`, `lefthook.yml`, `.gitignore` |
| `chat/` | paste into app settings | Claude chat preferences, ChatGPT custom instructions |

## Install (macOS)

```bash
git clone https://github.com/<you>/agentic-coding.git ~/agentic-coding
~/agentic-coding/install.sh
```

The installer symlinks the files into `~/.claude`, `~/.codex` and `~/.agents`, and backs up any existing file as `<file>.bak-<timestamp>`. Re-running it is safe. The format hook needs `jq` (included with recent macOS).

Edit files in this repo, not the symlinks, and commit changes to track how the rules evolve.

## New project

```bash
cp ~/agentic-coding/templates/project/{AGENTS.md,CLAUDE.md,lefthook.yml,.gitignore} .
lefthook install
```

## Reusing this
Fork it, then rewrite the "About me" and toolchain sections of `AGENTS.md` and the `chat/` texts to match yourself.
