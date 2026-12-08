# /kickoff review: fresh-eyes review

1. Check that every branch is merged (`git branch --no-merged main`). If one is not, stop and ask, as `/kickoff next` does. Then `git switch main`, `git pull --ff-only` if there is an `origin`, and `git switch -c review-YYYY-MM-DD` with today's date.
2. Call the `reviewer` subagent. Give it no summary of the work and no opinion about it; it reads the repository for itself.
   - If the `reviewer` subagent is not available, say so, then do the review yourself by following `.claude/agents/reviewer.md`. Tell the developer that this review is not from fresh context and is weaker for it.
3. Before anything else, write the reviewer's findings unedited to `process/reviews/YYYY-MM-DD.md` (add `-2`, `-3` if that file exists), commit it as `T-000: record review YYYY-MM-DD`, and push. The findings must outlive this conversation.
4. Show the findings to the developer unedited. Do not soften, reorder, or pre-emptively fix anything.
5. Ask which findings to fix. If time is short, recommend the top one or two and say what you would leave.
6. Turn every finding into a ticket, from `process/tickets/TEMPLATE.md`, numbered after the highest existing ticket, with a line pointing to the review file. Findings the developer chose to fix go in `process/tickets/todo/`; the rest go in `process/tickets/backlog/`. Do not move findings into `process/context.md`: "Out of scope" records what was agreed before the work, not what was found after it. Fix nothing on this branch.
7. Call the `journalist` with one **Verified** entry: what the review found, what will be fixed, and what was knowingly left.
8. Commit as `T-000: file review findings as tickets`, push, and stop with: "Say "commit" to open a pull request for the review. Once it is merged, "kickoff next" works each fix on its own branch."

A change to a test still needs explicit approval and its own commit, whichever branch it is on.
