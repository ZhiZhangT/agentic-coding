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
| `claude/settings.json` | merged into `~/.claude/settings.json` | Adds missing permission rules and the format hook while preserving existing values and hooks |
| `claude/hooks/format.sh` | `~/.claude/hooks/format.sh` | Auto-format each file after Claude edits it |
| `codex/config.toml` | `~/.codex/config.toml` on first install | Defaults for sandbox and approval mode. Existing files are kept byte for byte |
| `codex/rules/default.rules` | `~/.codex/rules/agentic-coding.rules` | Approval rules loaded alongside Codex's own `default.rules` |
| `skills/handoff/` | both skill folders | Builder writes `.agent-handoff.md` for the reviewer |
| `skills/cross-review/` | both skill folders | Reviewer checklist |
| `templates/project/` | copy into each new repo | Project instructions, Git hooks, verification script and ignore rules |
| `chat/` | paste into app settings | Claude chat preferences, ChatGPT custom instructions |

## Install (macOS)

```bash
git clone https://github.com/<you>/agentic-coding.git ~/agentic-coding
~/agentic-coding/install.sh
```

The installer needs Python 3.8 or later. It links instructions, skills, and hooks into the app folders, backing up regular files replaced by those links. App settings stay writable. For an existing Codex installation, apply any defaults you want from `codex/config.toml` through the app or your local config. For Claude, rerun the installer to add new defaults. An unrelated symlink at `~/.claude/settings.json` is left for its owner to manage. The format hook needs `jq`.

Edit the linked instructions, skills, and hooks in this repo to track how they evolve.

## New project

```bash
cp ~/agentic-coding/templates/project/{AGENTS.md,CLAUDE.md,lefthook.yml,.gitignore} .
mkdir -p scripts
cp ~/agentic-coding/templates/project/scripts/verify-snapshot.sh scripts/
lefthook install
```

The Python template runs the full `uv run pytest -q` suite on the staged tree before commit and on each distinct outgoing commit tip before push. Configure pytest discovery to include unit and integration tests, and put required test fixtures and setup in the repository or provide them through the local test environment. Adapt the verification script and project instructions together for other stacks.

To get results before deciding on a push or deployment, run the same verifier with the intended revision. Replace `HEAD` below with the exact commit SHA for a different target.

```bash
bash scripts/verify-snapshot.sh revision HEAD
```

## Reusing this
Fork it, then rewrite the "About me" and toolchain sections of `AGENTS.md` and the `chat/` texts to match yourself.
