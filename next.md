# /kickoff next: work the next ticket

Work exactly one ticket, then stop.

## 1. Check the environment (first use in a conversation only)

Do these silently and report only problems, in one line each:

- **Agreement loaded?** The contents of `process/context.md` should already be in your context through the working agreement. If they are not, read `process/context.md` and `.claude/rules/working-agreement.md` now and tell the developer: "The agreement did not load automatically; I have read it by hand."
- **Subagents available?** `journalist` and `reviewer` should be among the subagents you can call. If `journalist` is missing, say so and write journal entries yourself, in the format at the top of `process/JOURNAL.md`.
- **Fresh session?** If this conversation is the one that ran `/kickoff` (the kickoff hand-over is above), stop. The test guard, the agreement, and the subagents load only when a session starts, so work done here runs without them. Tell the developer to open a new conversation and type `/kickoff next` there.
- **Kicked off?** If `process/context.md` is still an empty template or `process/tickets/todo/` has no tickets, stop and tell the developer to run `/kickoff` first.

## 2. Pick the ticket

Take the lowest-numbered file in `process/tickets/todo/`. If there are none, say every ticket is done and suggest `/kickoff review`.

Never take a ticket from `process/tickets/backlog/`. A backlog ticket moves to `todo/` only when the developer says so, with `git mv`.

State the ticket in two lines: its id and title, and its "Done when" list. If something in it is ambiguous in a way that changes what you build, ask one question. Otherwise start.

## 3. Do the work

Follow the working agreement. In particular:

- **`logic` ticket:** write the failing test, run it and show it failing, commit it as `T-00N test: ...`, then implement until it passes.
- **`ui` ticket:** implement, run the app, and check each "Done when" line. Say plainly which lines you could not verify yourself, so the developer can look.
- **`chore` ticket:** make the change and run whatever proves it (build, lint, tests).

Use the repo's existing components, tokens, names, and libraries. Stop and ask before adding a dependency or touching files outside the ticket.

## 4. Close the ticket

1. Tick a "Done when" box only if the code matches its wording exactly. If what was built differs from the wording, even for a good reason, leave the box unticked and explain in "Result". An explanation does not turn a box into a tick.
2. Fill in "Result": what was built and what changed from the plan.
3. Move the file to `process/tickets/done/` with `git mv`.
4. Call the `journalist` with the facts: ticket id, what was built, any decision or rejected option, anything that broke, who decided, and the commit or test names as evidence.
5. Run tests and lint, then commit: `T-00N: summary`.

## 5. Report and stop

Reply with three short lines and nothing more:

- **Done:** what now exists.
- **Verified:** what you ran or checked, and what the developer still needs to look at.
- **Next:** the id and title of the next ticket, or "none".

Then stop. Do not start the next ticket. The developer reads the diff and types `/kickoff next` when ready.
