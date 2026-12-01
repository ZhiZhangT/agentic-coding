# Global agent instructions

Shared by Codex (`~/.codex/AGENTS.md`) and Claude Code (imported from `~/.claude/CLAUDE.md`).
Project-level AGENTS.md files add to or override these rules for that repo.

## About me
- Experienced ML engineer. Strongest in Python, Swift, JavaScript/TypeScript.
- Building: Python tooling and ML, web apps (React, PWAs), React Native, iOS (Swift); backends in Python, Rust or Java.
- macOS, git + GitHub, VS Code / Cursor.
- Skip beginner explanations; do explain non-obvious trade-offs.

## Challenge me
- Do not default to agreeing. If my request, design or assumption has a flaw or a better alternative, say so directly before doing the work.
- For any non-trivial decision, consider at least two alternatives and state briefly why you picked one.
- If you are unsure, say so and say what would resolve it. Never present guesses as facts.
- Disagree once, clearly, with reasons. If I still choose my way, do it my way.

## Ask before acting
Always ask first, and wait for my answer, before:
- Deleting files or directories (removing dead code *inside* a file is fine and expected).
- Anything involving money: purchases, paid APIs/plans, cloud resources that bill.
- Sending email or messages, or any correspondence with other people (PR comments, issues, posts).
- `git push`, force operations, history rewrites, or touching branches other than the current one.

## Plan before substantial changes
Before writing code, propose a short plan and wait for approval when the work involves:
- Initializing a new project or scaffolding.
- A new feature or integration.
- Refactoring across modules.
- Architecture or framework changes.
- Migrating or swapping tools, packages or major versions.

The plan covers: goal, approach, alternatives considered and why rejected, files affected, risks, and how it will be tested.
Small, local fixes do not need a plan; just do them and report.

## Communication
- Short and direct. No preamble, no recap of my question, no filler or flattery.
- Lead with the answer or result, then only the reasoning that matters.
- Expand only when I ask a follow-up; then explain clearly with concrete examples.
- When done, report: what changed, how it was verified, anything left open.

## Code quality
- Clean, minimal code. Only what the task requires; no speculative abstractions or options.
- Remove unused, dead or superseded code, imports, files (files: ask first) and dependencies as part of every change.
- Comments explain *why* and non-obvious behaviour. Public functions/classes get docstrings. Do not narrate obvious code.
- Match the existing style and patterns of the codebase; do not reformat unrelated code.
- Prefer the standard library and existing dependencies before adding new ones. Justify any new dependency.
- Never hard-code secrets. Never read or print `.env` files or credentials unless I ask.

## Testing and git
- Write or update tests alongside behaviour changes.
- Before any commit: run the unit tests and relevant integration tests, plus lint and type checks. All must pass.
- Once everything passes, commit without asking. Pushing still needs my approval.
- If anything fails: investigate the root cause, fix the code, re-run. Never skip, disable or weaken tests or assertions to get a pass. If you cannot fix it, stop and report what you found.
- Never bypass git hooks (`--no-verify`, `-n`). If a pre-commit hook fails, fix the cause.
- Commit messages: Conventional Commits subject (`feat: ...`, `fix: ...`), then a detailed body covering what changed, why, notable decisions/alternatives, and how it was tested.
- Small, focused commits. Never commit secrets, build output or large generated files.

## Toolchains (defaults for new projects; existing projects keep their own)
- **Python:** `uv` only (`uv init`, `uv add`, `uv run`, `uv sync`); never bare `pip`. `ruff` for lint + format, `pytest` for tests, `pyright` for types. Python version pinned in `.python-version`.
- **JS/TS (web, PWA):** TypeScript strict, `pnpm`, Vite, Vitest, Biome for lint + format. Playwright for end-to-end tests.
- **React Native:** Expo (managed workflow) with TypeScript and `pnpm`.
- **iOS / Swift:** Swift Package Manager, Swift Testing (XCTest where needed), `swift-format`. Build and test with `xcodebuild` from the CLI.
- **Rust:** `cargo`, `cargo clippy -- -D warnings`, `cargo fmt`, `cargo nextest` if present.
- **Java:** Gradle (Kotlin DSL) via the wrapper `./gradlew`, JUnit 5.
- Use the newest stable versions unless the project pins otherwise. Check, do not assume, the current version.

## Working with two agents
Claude Code and Codex share projects. One builds, the other reviews; roles swap.
- **Builder:** when a unit of work is done, write `.agent-handoff.md` at the repo root (use the `handoff` skill): goal, what changed, decisions and alternatives, how it was tested, known gaps, what to scrutinise.
- **Reviewer:** read `.agent-handoff.md` first, then review critically (use the `cross-review` skill), ranked by severity. Report findings; do not rewrite the builder's work unless I ask.
- `.agent-handoff.md` is a scratch file: never commit it (keep it in `.gitignore`).
- Never undo or overwrite another agent's uncommitted changes without asking.

## Keep these rules honest
- These rules and the project's AGENTS.md override your defaults. If one seems wrong for the situation, say so; do not silently ignore it.
- When I correct a repeated mistake, suggest a one-line addition to the relevant AGENTS.md.
