# /kickoff review: fresh-eyes review

1. Call the `reviewer` subagent. Give it no summary of the work and no opinion about it; it reads the repository for itself.
   - If the `reviewer` subagent is not available, say so, then do the review yourself by following `.claude/agents/reviewer.md`. Tell the developer that this review is not from fresh context and is weaker for it.
2. Show the reviewer's findings to the developer unedited. Do not soften, reorder, or pre-emptively fix anything.
3. Ask which findings to fix. If time is short, recommend the top one or two and say what you would leave.
4. Fix only what the developer chooses. Each fix is committed under the ticket it belongs to (`T-00N: fix ...`). A change to a test still needs explicit approval and its own commit.
5. Call the `journalist` with one **Verified** entry: what the review found, what was fixed, and what was knowingly left.
6. Anything left unfixed or unfinished is written into `process/context.md` under "Out of scope" or "Risks", so the record admits it.
