# Claude Code + Codex: AI Software Engineering Command Centre

## 1. Objective

Build a personal engineering environment in which Claude Code and Codex collaborate on software projects, independently challenge decisions, and accelerate experimentation while keeping the developer in control and learning alongside the agents.

The key principle is complementary roles, not permanently assigning one model to a particular specialty. Use one agent to implement and the other to independently verify; rotate roles based on observed performance and usage limits.

## 2. Collaboration workflows

| Workflow | Process | Best for |
|---|---|---|
| Implement–review–refine (default) | Define acceptance criteria → agent A implements → agent B independently reviews → A addresses valid findings → verify → human approval | Features, fixes, refactoring |
| Parallel development | Agree on interfaces → assign independent tasks and worktrees → integrate → verify combined changes | Larger applications |
| Competing solutions | Both agents independently propose solutions → compare trade-offs → human chooses → implement | Architecture, difficult bugs, novel algorithms |
| Single agent | One agent implements and verifies | Small, low-risk changes |

ChatGPT can assist with requirements, research, architectural trade-offs and learning. Claude Code and Codex can alternate as implementer and reviewer. The human owns consequential decisions and release approval. Cross-model review reduces dependence on one model but does not guarantee correctness.

## 3. Shared development environment

Use GitHub as the durable source of truth, an IDE for inspection and debugging, and separate terminal sessions or agent interfaces for execution.

### Git worktrees

For independent tasks, isolate branches and working directories:

```bash
# Run from the project repository, with an up-to-date main branch.
git worktree add -b feat/frontend ../app-claude main
git worktree add -b feat/backend ../app-codex main

# Separate terminals:
cd ../app-claude && claude
# In another terminal, starting from the original repository:
cd ../app-codex && codex
```

Worktrees isolate file edits and staging, but not all resources. Allocate separate ports, test databases and temporary paths where necessary. Coordinate shared contracts and dependency changes. Reviewers should inspect the exact implementation revision rather than a stale branch. For uncommitted changes, provide an immutable snapshot or diff and its base revision.

### Shared context

```text
project/
  AGENTS.md             # Canonical engineering rules
  CLAUDE.md             # Claude-specific entry point
  README.md             # Setup and project overview
  docs/
    PRD.md              # Requirements and acceptance criteria
    ARCHITECTURE.md     # System design
    DECISIONS.md        # Decisions and rationale
    API.md              # Shared interface contracts
    TASKS.md            # Ownership and progress
    HANDOFF.md          # Optional handoff context
  src/
  tests/
```

Keep documentation proportional to project complexity. Use the existing `agentic-coding` configuration as the starting point; do not replace existing app settings during installation. The repository contents have not been inspected for this summary.

Claude Code entry point (confirm import behavior with the installed version):

```markdown
# Claude Code instructions

@AGENTS.md
```

Keep shared rules in one canonical file. Synchronize committed documentation between worktrees; worktrees do not automatically share uncommitted files. Use task-specific handoffs to avoid concurrent edits to a single status file.

## 4. Engineering and approval rules

- Agents may autonomously inspect code, make scoped local edits, and run local checks and tests.
- Surface consequential architecture, dependency and shared-interface decisions for human approval before proceeding.
- Explain key decisions by default; switch to concise teaching mode when asked why. Treat experiments as learning sessions, recording hypotheses, results and lessons.
- Do not weaken tests to make them pass, overwrite another agent's work, expose credentials, force-push or alter production resources without authorization.
- Before committing, run the complete existing unit and integration suites against the exact staged code. An isolated snapshot is preferable when unstaged changes could affect results.
- Before pushing or deploying, run both complete suites against the exact outgoing revision and present the tested revision, commands and results. Any subsequent code change invalidates that evidence. Block release if required suites fail or cannot run; disclose blockers rather than silently skipping checks.
- Require explicit human approval before pushing or deploying. Automated review does not replace this gate.

### Agent handoff contract

Record task ID, owner, base and candidate revision (or snapshot identifier), acceptance criteria, changed files, decisions and assumptions, test commands/results, review findings, unresolved blockers and recommended next action.

### Reusable prompts

**Implementer:** Read shared instructions and relevant project context. Implement the assigned task within scope. Explain key decisions, surface consequential choices before acting, add tests, and provide a handoff with verification evidence. Do not push or deploy without approval.

**Reviewer:** Independently review the exact candidate against requirements and its base. Identify correctness, security, performance and test coverage issues. Report severity, file references, evidence and suggested fixes. Do not edit unless assigned to do so.

**Architecture challenger:** Independently challenge assumptions, complexity, scaling bottlenecks and failure modes. Compare alternatives and distinguish demonstrated issues from preferences. Do not implement until the human chooses a direction.
