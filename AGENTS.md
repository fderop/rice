# Rice

## Publish every change

The user authorizes agents to push, open PRs, squash merge, and delete merged branches in `fderop/rice`. This permission applies only to this public repository.

1. Start each change on a branch from the latest `origin/main`. Never push directly to `main`.
2. Review the diff for private data. Commit only the intended changes and push the branch.
3. Open or update a ready-for-review PR against `main`. Respect explicit draft requests and holds.
4. Follow the `ship` skill. After review and required checks pass, squash merge the reviewed head without another approval request.
5. Confirm the merge on GitHub. Start local CI on the merge commit and clean up temporary worktrees.
6. Delete the remote and local PR branches if they still point to the merged PR head. Preserve newer work and active checkouts.
7. Report the PR link. The CI agent announces success once before it exits.

## Sync local skills

Copy each local skill edit to the matching file in `claude/skills/` or `codex/skills/`. Publish it through the same PR process. Keep the sync instruction immediately below the YAML metadata in every `SKILL.md`.
