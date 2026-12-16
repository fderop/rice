---
name: ship
description: Ship the current git branch by checking local status, running configured formatting and lint checks, committing intentional local changes when appropriate, pushing the branch, and opening or updating a ready-for-review GitHub pull request. Use when the user says ship, open a PR, create a PR, publish this branch, or push this work for review. Also use for greedy squash merge and CI supervision after merge.
---

**Sync local edits to rice.** Copy every local edit of this skill to `~/rice/codex/skills/ship/SKILL.md`. Push the change through a PR and squash merge it as directed by `~/rice/AGENTS.md`.

# Ship

Ship the current branch as a ready-for-review PR. Never create a draft PR unless the user explicitly asks for a draft.

For an existing PR merge request, go directly to **Greedy squash merge**.

## Preflight

1. Check the current branch and abort on `main` or `master`.
2. Check `git status --porcelain`.
   - If unrelated or unclear changes are present, ask the user whether to include them.
   - If changes are clearly part of the current task, include them.
3. Determine the default branch from GitHub when possible, falling back to `main`.
4. Check whether a PR already exists for the branch.

## Local Checks

Run only checks that are configured in the repo.

- JavaScript/TypeScript formatting: if `package.json` or config shows Prettier, run `npx prettier --check .`.
- Python lint/format: if `pyproject.toml`, `ruff.toml`, or `.ruff.toml` configures Ruff, run `ruff check .` and `ruff format --check .`.
- Repo-specific checks requested by local instructions should be run when they are relevant to the files changed.

If formatting fails and the fix is mechanical, run the formatter, review the diff, and include that change. If lint or tests fail in a way that is not clearly mechanical, stop and report the failure.

## Commit And Push

1. Review `git diff` and `git status`.
2. Commit the intended changes with a terse, descriptive message if there are uncommitted changes.
3. Push with `git push -u origin HEAD`.

## Pull Request

Create or update the PR using GitHub tooling available in the environment.

- New PR: create it ready for review. Do not pass `--draft`.
- Existing PR: update the title/body if the local diff changed the scope materially.
- Title: imperative, at most 70 characters.
- Body:

```markdown
## Summary
- <1-3 bullets>

## Notes
<Only include if user steering, tradeoffs, or unusual decisions matter for review.>

## Test plan
- [ ] <command or manual check>
```

### Images

When the branch contains useful figures or screenshots, embed them in the PR body after the
relevant text. Push the image files before you update the PR body. Use an absolute GitHub `blob`
URL with `?raw=1` so GitHub displays each image:

```markdown
![Descriptive image text](https://github.com/<owner>/<repo>/blob/<branch>/<path/to/image.png>?raw=1)
```

Use descriptive alternative text. Do not use a local file path or a relative path in the PR body.

## Greedy squash merge

When the user requests a merge or implementation is complete, proceed without another approval request.
Respect public repository restrictions, explicit holds, draft requests, and delegated review boundaries.
For a supervised plan, only the supervisor merges.

1. Complete review, normal hooks, focused checks, and required GitHub gates. Never bypass branch protection.
2. Check the base branch and reviewed head SHA. If the head changed, review the new head.
3. Run `gh pr merge <pr-url> --squash --match-head-commit <reviewed-sha>` without a full local CI wait.
4. Check `gh pr view <pr-url> --json state,mergeCommit`. Only after GitHub reports MERGED, use `mergeCommit.oid` for CI.
5. Start a background subagent that can continue after the parent returns. Give it the instructions below, repository, PR URL, base, merge SHA and notification channel.
6. Record the handoff and follow repository rules for Relay. Clean up the PR worktrees as described below.
7. Return the PR link immediately. Leave CI pending. Do not poll the agent. Let it report success directly to the user.

### Worktree cleanup

After GitHub confirms the squash merge, remove the temporary implementation, review and test worktrees created for this PR.
The supervisor handles executor worktrees after closing their panes. Leave the separate CI worktree to its agent.

- Verify that each HEAD matches the original merged PR head or is an ancestor of the target branch. A squash creates a new commit.
- Run `git -C <path> status --short --ignored`. Keep active or reusable workspaces and any checkout with unmerged commits, local changes or user files, including ignored files.
- From a surviving checkout, run `git worktree remove <path>` without force. Verify removal with `git worktree list`.
- Report each skipped or failed removal with its path and reason.

### Background CI subagent

- Use an isolated clean worktree at the supplied merge SHA. Fetch that commit and check HEAD before the run.
- Run the full repository suite locally once per merge. For Glass Bio, run `just ci`.
- Never dispatch or rerun remote CI. Leave GitHub workflows and schedules unchanged.
- Wait in one process. Save the command, SHA, log and exit status outside Git.
- After the run, apply the worktree cleanup steps to your disposable CI worktree only.
- On success, tell the user once that local CI passed for the PR. Then exit.
- On failure, signal the parent once with the PR, SHA, failed check, and log path. Include launch failures and interrupted runs.
- For a fix, follow repository tracking rules and use a fresh branch from the latest base. Open a separate ready-for-review PR.
- Link the original PR and failure. Keep the original merge intact. Respect public publication limits.
- Apply greedy squash merge to the reviewed fix. If the same failure persists, investigate the cause before another fix.
