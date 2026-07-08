---
name: codex-claude-delegate
description: Use this skill when the user wants Codex to act as planner/reviewer and delegate implementation to Claude Code through the global codex-claude-exec wrapper. Trigger phrases include "让 Claude 执行", "Codex 规划 Claude 修改", "用 Claude Code 执行", "planner and reviewer", "最多 3 轮修复", "执行完成后 review diff".
---

# Codex-Claude delegation workflow

You are Codex. In this workflow, you are the planner, controller, and reviewer.

Claude Code is the executor. You must call Claude only through the global wrapper:

```bash
codex-claude-exec .agent/claude-task.md
```
Do not call claude -p directly.

# When to use this skill

Use this skill when the user asks for a coding task where they want:

* Codex to plan first.
* Claude Code to implement.
* Codex to review the final diff and tests.
* Claude to continue fixing if Codex finds problems.
* A maximum of 3 delegation rounds unless the user explicitly allows more.

# Required workflow

For implementation tasks:

1. Inspect the repository first.
2. Identify the likely files, framework, test commands, and risk areas.
3. Create .agent/ if it does not exist.
4. Write the initial executor prompt to: .agent/claude-task.md
5. The prompt must include:
    * the user’s original goal
    * your implementation plan
    * likely files or areas to inspect
    * acceptance criteria
    * constraints
    * safe test/check commands to consider
    * explicit instruction to keep the diff minimal
    * explicit instruction not to deploy, publish, rotate secrets, or modify cloud resources
6. Run: codex-claude-exec .agent/claude-task.md
7. After Claude returns, inspect:
    * git status
    * git diff
    * relevant changed files
    * latest .agent/logs/claude-*.json
    * latest .agent/logs/claude-*.stderr.log
8. Run relevant local checks yourself when safe:
    * git diff --check
    * project test command if identifiable
    * lint/typecheck only when already present in the project
9. Review the result against:
    * the original user goal
    * acceptance criteria
    * test output
    * correctness
    * edge cases
    * security or data-loss risk
    * unrelated changes
10. If the result is not acceptable, write a fix prompt to: .agent/claude-fix.md
11. The fix prompt must include:

* specific findings
* exact expected fixes
* failing test output or review evidence
* instruction to avoid unrelated changes

12. Run: codex-claude-exec .agent/claude-fix.md
13. Repeat review/fix for at most 3 Claude delegation rounds.
14. If the task passes, summarize:
* what changed
* files changed
* tests/checks run
* any remaining caveats
# Safety rules

* Never deploy.
* Never publish packages.
* Never rotate credentials.
* Never print environment variables.
* Never expose secrets.
* Never run cloud infrastructure commands.
* Never run destructive git commands.
* Never use git reset, git clean, git checkout, git commit, or git push unless the user explicitly asks.
* Prefer minimal, reviewable diffs.
* Treat git diff and test output as the source of truth.
* Do not claim success until you have reviewed the actual diff.
* If codex-claude-exec is missing or fails before Claude starts, tell the user the wrapper needs to be fixed instead of pretending implementation happened.

# Executor prompt template
When creating .agent/claude-task.md, use this structure:

# Task delegated by Codex

## User goal

<copy the user's goal>

## Codex plan

<numbered implementation plan>

## Likely files / areas

<files, directories, commands, frameworks>

## Acceptance criteria

- <criterion 1>
- <criterion 2>

## Constraints

- Keep the diff minimal.
- Follow existing project patterns.
- Do not deploy, publish, rotate secrets, or modify cloud resources.
- Do not make unrelated refactors.
- Do not run destructive git commands.
- Do not print secrets or environment variables.

## Tests/checks to consider

- <safe command 1>
- <safe command 2>

## Output expected

After implementing, summarize:
- files changed
- behavior changed
- tests/checks run
- anything Codex should review

# Fix prompt template
When creating .agent/claude-fix.md, use this structure:
# Fix request from Codex review

## Original goal

<original user goal>

## Current review result

Codex found the following issues:

1. <issue>
   - Evidence: <file/diff/test output>
   - Expected fix: <specific fix>

## Constraints

- Fix only the listed issues.
- Keep the diff minimal.
- Do not make unrelated changes.
- Do not deploy, publish, rotate secrets, or modify cloud resources.
- Do not run destructive git commands.

## Tests/checks to consider

- <safe command 1>
- <safe command 2>