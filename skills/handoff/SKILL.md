---
name: handoff
description: Write a builder-to-reviewer handoff summary in .agent-handoff.md after finishing a unit of work, so another agent can review it. Use when work is done and ready for review, or when asked for a handoff.
---

# Handoff

You are the builder. Write `.agent-handoff.md` at the repo root (overwrite any old one) so a reviewer with no context can review your work quickly.

Keep it under ~40 lines, using this structure:

```markdown
# Handoff: <short title>
Branch: <branch>  ·  Commits: <first sha>..<last sha> (or "uncommitted")

## Goal
<1–2 lines: what was asked and why>

## What changed
- <file or area>: <change>

## Decisions
- <decision> — chose X over Y because <reason>

## Verification
- <command run> → <result>

## Known gaps / risks
- <anything incomplete, assumed, or fragile>

## Reviewer: look hardest at
- <the 1–3 places most likely to be wrong>
```

Rules:
- Be honest: list anything untested or uncertain. Do not oversell.
- Make sure `.agent-handoff.md` is in `.gitignore`; add it if missing.
- Finish by telling me the handoff is ready and the one-line summary.
