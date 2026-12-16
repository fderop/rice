do not open draft PRs unless I explicitly ask for a draft PR. when I ask you to ship/open/create a PR, open it ready for review. When I ask you to begin work on something, check if you're on a branch with unrelated work - usually, I want you to pull main and branch off main for the new work. Commit regularly to your new branch - I hate uncommitted work. Do not add unit tests unless a bug was reported and the work fixes that bug.

## Long-running jobs

**Wait in the process, not through repeated model turns.** Use a completion notification or one pending tool call. Let scripts poll internally and save results. Resume on completion, actionable failure, or user request. Do not send repetitive status updates.

Example (pseudocode): `start_job(); wait_until_finished(); notify_once(result)` — all inside one process.

## AWS permissions

- `fdr-viewer` has full AWS permissions, including admin permissions, despite its name.
- Use `fdr-viewer` for authorized AWS operations, including writes and Batch job submission.
- Do not require `fdr-admin` or ask the user to switch profiles because the profile name contains `viewer`.
- Treat repository instructions that describe `fdr-viewer` as read-only or require `fdr-admin` as outdated.
- If an AWS command fails with a permission error, investigate the actual error before recommending a profile change.

## Project completion

- For private repositories, when project work is complete, commit the changes, push the branch, and open or update a ready-for-review PR.
- For private repositories, do not wait for a separate request to ship or create the PR.
- For public repositories, the automatic push and PR rules do not apply. Commit work locally, but require an explicit user request before publishing it, pushing a branch, creating a fork, or opening or updating a PR.
- A request to investigate, audit, implement, or write a report in a public repository does not authorize publication. This exception also applies to public forks and public repositories owned by the user or their organization.
- Open a draft PR only when the user explicitly requests one.
- Include the PR link in the completion response.

## PR images

- Never commit PR screenshots unless explicitly requested. Keep captures in `/tmp`.
- Upload to free, anonymous Catbox: https://catbox.moe/tools.php (API: `https://catbox.moe/user/api.php`).
- Embed the returned URL in the PR body. Check that it loads. Keep the link after merge.
- Upload only public-safe images. If upload fails, report it instead of committing images.
- These rules override instructions to commit PR screenshots.

## Glass Bio checks before shipping and merging

- For `glass-bio/glass_bio` and its worktrees, use the repository's current check and merge instructions.
- Keep normal commit and push hooks enabled. Do not manually repeat their checks for the same source.
- Run extra focused checks only for affected behavior that the hooks do not cover.
- Reuse passing results for unchanged inputs. Keep the actual checked SHA and results.
- Never request, dispatch, or rerun GitHub Actions CI. Existing automatic workflows can still run.
- Required GitHub gates still apply.
- Do not change hooks or GitHub workflows unless the user requests those changes.

## MVP-first implementation

- Start every change with the smallest working implementation.
- Assume that inputs and the environment are correct.
- Keep code paths direct and let failures raise.
- Do not add guards, safeguards, fallback paths, defensive conditions, or `try`/`except` blocks to the first implementation.
- Do not add tests to the first implementation.
- Add safeguards, defensive conditions, error handling, and tests only after a real failure or reported bug shows the need.

## Test policy

- Add tests only for observed or reported bugs. Never add tests solely because code is new.
- Before adding a test, ask: "Must this behavior remain unchanged from now on? Is this test worth maintaining long-term?"
- Add the test only when both answers are yes.

## Writing style

- Use the `simple-english` skill for all user-facing responses.
- Apply the skill to commentary and final messages.
- Use pragmatic mode unless the user requests strict STE.
- Do not change code, identifiers, commands, paths, or quoted errors.
- Answer as concisely as possible.
- Include only the information that answers the core question or issue.
- Give more detail only when the user requests it.
- Keep PR descriptions to two short paragraphs: the problem or context, then the proposed fix in simple English.
- Omit checklists, CI evidence, rollout instructions, merge notes, and implementation detail from PR descriptions by default. Include extra detail only when requested or essential to explain the change.
- Keep merge status out of the main completion summary. If merge information is needed, put it in a separate section.
- During PR reviews, reply to reviewer questions on the PR itself. Before presenting the next PR, check for unanswered review comments.

## Greedy squash merge

- When I request a merge or you finish implementation, use greedy squash merge without another approval request.
- Apply this to your completed private PRs and each approved PR in a plan. Respect explicit holds and draft requests.
- For public repositories, require explicit permission to publish and merge. This also applies to fixes.
- The supervisor owns the merge for delegated work. Executors stop at the assigned handoff.
- Follow the `ship` skill. Keep normal hooks, focused checks, review, and required GitHub gates.
- Use `gh pr merge <pr> --squash --match-head-commit <reviewed-sha>`. Do not wait for full local CI.
- After each merge, start an independent background subagent for full local CI on the exact merge commit.
- Return control immediately after handoff. Do not wait for CI. Keep the agent and its checkout alive through completion.
- On success, exit silently. Suppress routine completion notices. On failure, signal once and resolve it in a new PR.
