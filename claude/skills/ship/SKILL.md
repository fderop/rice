---
name: ship
description: Ship the current branch as a PR. Runs local checks (prettier + ruff), pushes, opens or updates the PR with a concise body including where human steering was needed. Also use for greedy squash merge and CI supervision after merge.
allowed-tools: [Bash, Agent, Read, Grep, Glob]
---

For an existing PR merge request, go directly to **Greedy squash merge**.

## Steps

1. **Preflight** (parallel): current branch (abort if main/master), `git status --porcelain` (if dirty, ask commit/abort), check for upstream.

2. **Local checks** (parallel, only if configured):
   - Prettier: `npx prettier --check .` where `package.json` has prettier or a prettier config exists.
   - Ruff: `ruff check . && ruff format --check .` where `pyproject.toml`/`ruff.toml`/`.ruff.toml` exists.
   
   On failure: autofix (`prettier --write`, `ruff format`, `ruff check --fix`), commit fixes tersely, continue. If not autofixable, stop and show user.

3. **Push**: `git push -u origin HEAD`.

4. **Detect PR**: `gh pr view --json number,title,body,url 2>/dev/null`.

5. **Draft body** from `git log <base>..HEAD` + `git diff <base>...HEAD` (base via `gh repo view --json defaultBranchRef`, fallback `main`):

   ```
   ## Summary
   <1–3 terse bullets>
   
   ## Notes
   <where user corrected/redirected/made judgment calls not obvious from diff — from THIS conversation. Omit section if work was smooth.>
   
   ## Test plan
   - [ ] <checklist>
   ```
   
   Title ≤70 chars, imperative.

6. **Create/update**:
   - New: `gh pr create --title ... --body "$(cat <<'EOF' ... EOF)"`.
   - Existing: `gh pr edit <number> --title ... --body ...`.

7. Follow the greedy squash merge rules below. Report the PR URL. Follow global Relay instructions.

## Greedy squash merge

When the user requests a merge or implementation is complete, proceed without another approval request.
Respect public repository restrictions, explicit holds, draft requests, and delegated review boundaries.
For a supervised plan, only the supervisor merges.

1. Complete review, normal hooks, focused checks, and required GitHub gates. Never bypass branch protection.
2. Check the base branch and reviewed head SHA. If the head changed, review the new head.
3. Run `gh pr merge <pr-url> --squash --match-head-commit <reviewed-sha>` without a full local CI wait.
4. Check `gh pr view <pr-url> --json state,mergeCommit`. Only after GitHub reports MERGED, use `mergeCommit.oid` for CI.
5. Start a background subagent that can continue after the parent returns. Give it the instructions below, repository, PR URL, base, merge SHA and notification channel.
6. Record the handoff and follow repository rules for Relay and cleanup. Preserve the separate CI checkout.
7. Return the PR link immediately. Leave CI pending. Do not poll the agent. Let it report success directly to the user.

### Background CI subagent

- Use an isolated clean worktree at the supplied merge SHA. Fetch that commit and check HEAD before the run.
- Run the full repository suite locally once per merge. For Glass Bio, run `just ci`.
- Never dispatch or rerun remote CI. Leave GitHub workflows and schedules unchanged.
- Wait in one process. Save the command, SHA, log and exit status outside Git.
- After the run, remove only your disposable worktree after checking for user files and unsaved work.
- On success, tell the user once that local CI passed for the PR. Then exit.
- On failure, signal the parent once with the PR, SHA, failed check, and log path. Include launch failures and interrupted runs.
- For a fix, follow repository tracking rules and use a fresh branch from the latest base. Open a separate ready-for-review PR.
- Link the original PR and failure. Keep the original merge intact. Respect public publication limits.
- Apply greedy squash merge to the reviewed fix. If the same failure persists, investigate the cause before another fix.
