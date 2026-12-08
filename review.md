# /kickoff review: fresh-eyes review

1. Call the `reviewer` subagent. Give it no summary of the work and no opinion about it; it reads the repository for itself.
   - If the `reviewer` subagent is not available, say so, then do the review yourself by following `.claude/agents/reviewer.md`. Tell the developer that this review is not from fresh context and is weaker for it.
2. Before anything else, write the reviewer's findings unedited to `process/reviews/YYYY-MM-DD.md` (today's date; add `-2`, `-3` if that file exists) and commit it: `T-000: record review YYYY-MM-DD`. The findings must outlive this conversation.
3. Show the findings to the developer unedited. Do not soften, reorder, or pre-emptively fix anything.
4. Ask which findings to fix. If time is short, recommend the top one or two and say what you would leave.
5. Fix only what the developer chooses. Each fix is committed under the ticket it belongs to (`T-00N: fix ...`). A change to a test still needs explicit approval and its own commit.
6. Call the `journalist` with one **Verified** entry: what the review found, what was fixed, and what was knowingly left.
7. File every finding left unfixed as its own ticket in `process/tickets/backlog/`, from `process/tickets/TEMPLATE.md`, numbered after the highest existing ticket, with a line pointing to the review file. Commit them: `T-000: file review findings to backlog`. Do not move them into `process/context.md`; "Out of scope" records what was agreed before the work, not what was found after it.
