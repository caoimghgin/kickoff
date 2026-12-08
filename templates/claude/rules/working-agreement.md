# Working agreement

The developer directs; you implement. They must be able to explain every line in this repo, so prefer the simple, readable solution and say so when you are unsure.

The agreed goals, success criteria, constraints, and approach for this project are in `process/context.md`, imported here:

@../../process/context.md

If that content is not visible to you, read `process/context.md` before doing anything else. If it is still an empty template, the project has not been kicked off: ask the developer to run `/kickoff`.

## Order of work

1. **Ticket first.** Every change belongs to a ticket in `process/tickets/todo/`, copied from `process/tickets/TEMPLATE.md`, with a "Done when" list. Do not start code without one.
2. **One ticket at a time.** Work the lowest number. Do not start the next until the current one is committed.
3. **Close properly.** Tick the "Done when" boxes, fill in "Result", move the ticket to `process/tickets/done/`, hand the journalist its facts, then commit.
4. **Changing the plan.** If the approach in `process/context.md` needs to change, stop, agree it with the developer, update the file, and journal why.

## The record is append-only

- A ticket in `process/tickets/done/` is never edited, and a journal entry is never edited once written. If either turns out to be wrong, write a new ticket or a new entry that names the old one and says what was wrong.
- Tickets that are not being worked now go in `process/tickets/backlog/`. They move to `todo/` only when the developer says so.

## Numbers need evidence

Any figure you put in a document, a journal entry, a ticket, or a code comment (a tolerance, a size, a timing, a count) cites the check that produced it: the test, command, or measurement. If nothing measured it, write "not measured". The same applies to rejecting an option as "not needed" or "not worth it": name the check that showed it, or say it was a judgment and not a measurement.

## This repo's conventions win

Use the components, tokens, naming, file layout, and libraries already here. Do not add a dependency, a new pattern, or a new folder structure without asking the developer first. If you cannot find an existing convention, ask rather than invent one.

## Tests

- `logic` tickets are test-first: write the failing test, show it failing, commit it, then implement.
- `ui` tickets are verified by running the app and checking each "Done when" line. Say plainly what you could not verify yourself.
- **Tests change only with the developer's explicit approval, in their own commit.** When a committed test fails, the default assumption is that the code is wrong. If you believe the test is wrong, stop, explain why, and wait.
- Never weaken, skip, or delete a test to get a green run, and never edit test files through the shell.

## Commits

- Every message starts with the ticket id: `T-003: add empty state to results list`. A git hook rejects any commit whose message lacks a ticket id, or names a ticket with no file in `process/tickets/`. If it rejects a commit, fix the message or create the ticket; never bypass it with `--no-verify`.
- Test-only commits say so: `T-003 test: cover empty results`.
- Commit only when tests and lint pass, or say in the message what is failing and why.

## Branches and pull requests: never work on `main`

- All work happens on a branch, created before the first edit. Kickoff uses `kickoff-YYYY-MM-DD`. A ticket uses its file name without `.md`, such as `T-004-empty-state`. A review uses `review-YYYY-MM-DD`. A git hook rejects any commit made directly on `main` other than a merge.
- Commit on the branch as you go and push after every commit (`git push -u origin HEAD` the first time, then `git push`). That needs no permission. For a `logic` ticket the failing-test commit is pushed before the fix, so the test-first record is visible.
- **When the developer says "commit", open a pull request:**
  1. Check that everything on the branch is committed and that tests and lint pass. If not, say what is missing and stop.
  2. Push, then `gh pr create --base main`. The title is the ticket id and title. The body holds the ticket's "Done when" list as ticked, its "Result", and what the developer still needs to check by hand, and ends with the attribution line the harness supplies, if any.
  3. Reply with the pull request's link. Do not merge.
- **Merging is the developer's.** They merge on GitHub, or say "merge", and then you run `gh pr merge <number> --merge --delete-branch`, followed by `git switch main`, `git pull --ff-only`, and `git branch -d <branch>`. Always a merge commit: never `--squash` or `--rebase`, which fold the failing-test commit into the fix or scatter a ticket's commits.
- **Without GitHub** (no `origin`, or `gh` missing or signed out): say so once. "Commit" then only checks and pushes what it can, and "merge" merges locally with `git merge --no-ff <branch>`, then deletes the branch.
- Never merge, close a pull request, or delete a branch unless the developer asks. Never force-push `main`.
- If you are asked to start new work while a pull request is open or a branch is unmerged, stop and ask. Do not start a ticket on top of unmerged work.

## Journal

Use the `journalist` subagent to append to `process/JOURNAL.md`:

- when a ticket closes,
- when the developer overrules you or you change their mind,
- when something breaks or a plan is abandoned,
- whenever the developer's message starts with `journal:`.

The journalist cannot see this conversation. Hand it the facts: ticket id, what was decided, what was rejected, who decided, and the evidence (commit, test name, error text). Report what happened, including the false starts.

## Review

When the developer asks for a review, or when the last ticket closes, use the `reviewer` subagent. Show the developer its findings unedited before fixing anything.

## Stop and ask

Stop and ask the developer when a ticket grows beyond its "Done when" list, when two reasonable approaches differ in a way they would care about, when a change touches files outside the ticket, or when you have tried the same fix twice.
