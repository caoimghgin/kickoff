# Kickoff

A Claude Code skill for building software with an AI agent in a way you can explain afterwards: agree the context before any code, work in small tickets, guard the tests, and keep a record of the decisions.

## Install

```
git clone https://github.com/caoimghgin/kickoff.git ~/.claude/skills/kickoff
```

Update later with `git -C ~/.claude/skills/kickoff pull`.

Working on the skill itself from a clone elsewhere? Run `bash install.sh` to copy it into place.

## Use

Open a Claude Code conversation in any git repository.

| Command | What it does |
| --- | --- |
| `/kickoff` | Installs the scaffold, reads the repo, talks the project through with you, writes the agreed context, cuts tickets, and checks the setup |
| `/kickoff sprint` | The same, for timed work: at most five questions, five to seven tickets |
| `/kickoff next` | Branches from `main`, works the next ticket, then stops so you can read the diff and open a pull request |
| `/kickoff review` | A second agent with fresh context reviews the whole change against the tickets |
| `/kickoff check` | Verifies the setup and prints a pass or fail list |

The usual run is `/kickoff`, then a **new conversation**, then `/kickoff next` once per ticket, then `/kickoff review`.

Nothing is ever done on `main`. Kickoff works on a `kickoff-YYYY-MM-DD` branch, and each ticket on a branch named after it, pushed after every commit. When a branch is ready, **say "commit"**: Claude opens a pull request. You merge it on GitHub, or **say "merge"** and Claude merges it with a merge commit (never a squash, so the failing-test commit stays visible) and deletes the branch. If you start the next ticket while a pull request is still open, Claude stops and asks. Without GitHub, "merge" merges locally.

## What it adds to a project

| Path | Purpose |
| --- | --- |
| `process/context.md` | The agreement made before any code: goals, success criteria, constraints, the approach chosen, the approaches rejected |
| `process/tickets/` | One file per unit of work, moved from `todo/` to `done/`. Work found later waits in `backlog/` |
| `process/reviews/` | Each review's findings, saved unedited before any fix |
| `process/JOURNAL.md` | Decisions, overrulings, and breakages, written when they happened |
| `process/README.md` | Why the work is done this way, with sources |
| `.claude/rules/working-agreement.md` | The agent's standing instructions. A rule file, so it sits beside an existing `CLAUDE.md` or `AGENTS.md` and replaces neither |
| `.claude/agents/` | Two subagents: a journalist and a reviewer |
| `.claude/hooks/` | Two checks, described below |

Nothing that already exists is overwritten, and running `/kickoff` twice is safe.

## The two checks

- **Test guard.** Before the agent edits a test that is already committed, Claude Code asks you to approve. New and uncommitted tests can be written freely. The guard loads when a session starts, so it is not active in the conversation that ran `/kickoff`; `/kickoff next` refuses to run there.
- **Ticket ids and branches.** A git `commit-msg` hook rejects any commit whose message does not start with the id of an existing ticket, such as `T-003: add empty state`, and any commit made directly on `main` other than a merge. It applies to your own commits too.

Limits worth knowing: the test guard covers the agent's file-editing tools, so a shell command could still rewrite a test; git hooks are not copied when a repository is cloned; and `git commit --no-verify` bypasses the ticket check. The working agreement forbids all three workarounds, and the reviewer reports any test changed after its first commit.

## More

`RUNBOOK.md` has a practice exercise, a two-hour time budget, and an outline for presenting the work afterwards.
