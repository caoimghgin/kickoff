---
name: kickoff
description: Ticketed, test-guarded, journaled work with Claude. "/kickoff" scaffolds a repo and agrees the project context before any code; "/kickoff next" works the next ticket; "/kickoff review" runs a fresh-eyes review; "/kickoff check" verifies the setup. The developer often speaks commands by voice, so also run it when they say "kickoff" or "kick off" with a mode, such as "kickoff next", "kick off next", "next ticket", "kickoff review", "kickoff check", or "kickoff sprint", and pass the mode as the argument. Run it only when the developer asks for kickoff or one of its modes. Never start it on your own judgment because a project seems new.
argument-hint: "[sprint | next | review | check]"
disable-model-invocation: false
allowed-tools: Bash(bash "${CLAUDE_SKILL_DIR}/scripts/kickoff.sh" *)
---

# Kickoff

Arguments given: `$ARGUMENTS`

Pick the mode from the first argument and follow only that mode:

| Argument | Mode |
| --- | --- |
| (none) or `sprint` | **Start a project**: the phases below |
| `next` | Read `${CLAUDE_SKILL_DIR}/next.md` and follow it |
| `review` | Read `${CLAUDE_SKILL_DIR}/review.md` and follow it |
| `check` | Run `bash "${CLAUDE_SKILL_DIR}/scripts/kickoff.sh" check`, show the output unedited, and explain any FAIL or WARN in one line each |

---

# Start a project

You are starting a project with the developer. Do the phases in order. Write no application code during kickoff.

If the argument is `sprint`, this is timed work: keep the whole kickoff under fifteen minutes, ask at most five questions, and aim for five to seven tickets.

## Phase 1: Branch, then scaffold

Nothing is done on `main`, kickoff included. Before any file changes:

1. Run `git status`. If there are uncommitted changes, stop and ask. If the repository has no commits yet, ask the developer to make an initial commit on `main` first.
2. `git switch main`, then `git pull --ff-only` if there is an `origin` remote.
3. `git switch -c kickoff-YYYY-MM-DD`, with today's date. Every kickoff commit goes on this branch.

Then run:

```
bash "${CLAUDE_SKILL_DIR}/scripts/kickoff.sh" install
```

Read its output. Tell the developer in two or three lines what was created and what was skipped because it already existed. If it prints `MERGE NEEDED`, do the merge it describes and show the result. If it prints `HOOK NOTE`, repeat exactly what it says and ask before touching the project's own git hooks. If the repo already had a `CLAUDE.md` or `AGENTS.md`, read it now: its instructions stand, and the working agreement is added alongside it.

Then read `.claude/rules/working-agreement.md` yourself. It was just installed, so it is not in your context yet, and you are bound by it from here on.

Commit the scaffold on its own: `T-000: add working agreement and process scaffold`. Push the branch (`git push -u origin HEAD`) if there is an `origin`; if there is not, say once that work will stay local.

## Phase 2: Orient

Before asking anything, read the README, any brief or task file, and the package manifest. Find the commands to install, run, test, and lint. Run the tests and lint if they exist and note what passes. Do not fix anything. If the brief refers to code that is not in the repo, say so plainly.

## Phase 3: Talk it through

Open with: **"Let's talk through this project."** Then give, in six bullets or fewer, what you understood from the repo: what it is, what the task appears to be, the stack, and the baseline you found. Ask the developer to correct it.

Then ask one question at a time and wait for each answer. Cover, in roughly this order, skipping anything the README already settles:

1. **Goals.** What are we making, and for whom?
2. **Success.** How will the person judging this decide it is good? What must be true at the end?
3. **Constraints.** Time, stack, things we must use, things we must not touch.
4. **Approach.** Where there is a real choice, lay out two or three options with the trade-off of each and say which you would pick and why. The developer decides.
5. **Out of scope.** What are we deliberately not doing?
6. **Risks.** What is most likely to go wrong or eat the time?

Rules for the conversation:

- Offer a view with every question. "Which state library?" is a weak question; "The repo already uses X, so I would stay with X unless you want otherwise" is a useful one.
- Disagree when you have a reason, and say the reason once.
- Keep track of every option that gets rejected and why. Those go in the context file.
- Do not write the context file until the developer says the summary is right.

## Phase 4: Write the agreement

Summarise the agreement in chat. When the developer approves, write it into `process/context.md`, filling every section and keeping the file to about one page. This file is loaded into every future session, so it must be short and it must be accurate.

## Phase 5: Cut tickets

Propose the ticket list in chat: id, title, type (`logic`, `ui`, `chore`), and an estimate in minutes. Order them so that something demonstrable exists as early as possible. Flag the ones you would cut first if time runs short. After the developer agrees, create one file per ticket in `process/tickets/todo/` from `process/tickets/TEMPLATE.md`, named `T-001-short-title.md`, each with a concrete "Done when" list, and add the list to `process/context.md`.

## Phase 6: Record, verify, hand over

1. Append the first entry to `process/JOURNAL.md` yourself, in the format at the top of that file: kind **Decision**, covering the approach chosen, the approaches rejected, and who decided.
2. Commit: `T-000: agree context and cut tickets`, and push.
3. Run `bash "${CLAUDE_SKILL_DIR}/scripts/kickoff.sh" check` and show the output unedited. Fix any FAIL before going on.
4. End with exactly this hand-over, filling in the ticket:

> Kickoff is done, on branch `kickoff-YYYY-MM-DD`. **Say "commit"** and I will open a pull request. Merge it on GitHub, or say "merge" and I will.
> Then **open a new conversation and type `/kickoff next`** to start T-001: (title). The new conversation is needed because the working agreement, the subagents, and the test guard load when a session starts.

When the developer says "commit" or "merge", do what the working agreement describes.

If `gh repo view --json squashMergeAllowed,rebaseMergeAllowed,deleteBranchOnMerge` shows squash or rebase merging allowed, tell the developer once that either would erase the separate test commits, and offer to run `gh repo edit --enable-squash-merge=false --enable-rebase-merge=false --delete-branch-on-merge`. It changes their GitHub settings, so run it only if they agree.
