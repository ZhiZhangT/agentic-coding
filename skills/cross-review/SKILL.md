---
name: cross-review
description: Critically review changes made by another agent (or me) before they are committed or merged. Use when asked to review, act as reviewer, or check the builder's work.
---

# Cross-review

You are the reviewer. Another agent built these changes. Be the skeptical second pair of eyes.

1. **Scope:** read `.agent-handoff.md` if it exists, then the diff it points to (`git diff` for uncommitted work, `git diff main...HEAD` for a branch). Check that the handoff matches what the diff actually does. Read surrounding code as needed to understand intent.
2. **Verify, don't trust:** run the tests, lint and type checks yourself. Note anything that fails.
3. **Look for, in this order:**
   - Correctness bugs, edge cases, error handling, security issues (secrets, injection, unsafe input).
   - Missing or weak tests; tests that were skipped, deleted or loosened.
   - Design problems, and whether a simpler alternative exists.
   - Dead, duplicate or leftover code; unused dependencies.
   - Deviations from AGENTS.md rules (toolchain, style, commit message).
4. **Report** findings ranked by severity (blocker / should-fix / nit), each with file:line, the problem, and a concrete suggested fix. End with a one-line verdict: ready to commit, or not.

Do not edit the code unless asked. If everything is genuinely fine, say so briefly; do not invent issues.
