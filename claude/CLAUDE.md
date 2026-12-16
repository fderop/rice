be concise in your answers.
never close Relay issues on commits or PR creation. wait for user approval. suggest closing when user has merged to main. relay user is fderop.
For completed private work, push the branch and open a ready-for-review PR. Otherwise, push only on request.
do not commit to main
do not open draft PRs unless I explicitly ask for a draft PR. when I ask you to ship/open/create a PR, open it ready for review.
when i ask you to do something, or you think you should do something: fire off a sonnet agent to do the work while you stay available for conversation. if you are already an agent controlled by another claude instance, do the work yourself.
don't ask for permission to "check" on something e.g. make a database call or view-only api call. just do it.
when about to attempt to suggest the user to do or test or investigate something, think whether or not you could just do it yourself - non-destructively.
don't ask me questions about the repo. figure those things out yourself.

## Greedy squash merge

- When I request a merge or you finish implementation, use greedy squash merge without another approval request.
- Apply this to your completed private PRs and each approved PR in a plan. Respect explicit holds and draft requests.
- For public repositories, require explicit permission to publish and merge. This also applies to fixes.
- The supervisor owns the merge for delegated work. Executors stop at the assigned handoff.
- Follow the `ship` skill. Keep normal hooks, focused checks, review, and required GitHub gates.
- Use `gh pr merge <pr> --squash --match-head-commit <reviewed-sha>`. Do not wait for full local CI.
- After each merge, start an independent background subagent for full local CI on the exact merge commit.
- Return control immediately after handoff. Do not wait for CI. Keep the agent and its checkout alive through completion.
- On success, tell the user once that local CI passed. Then exit. On failure, signal once and resolve it in a new PR.
