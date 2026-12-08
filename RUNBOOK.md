# Runbook

Notes for the person using the skill. This file is never copied into a project.

## Practice run (about 45 minutes)

A design-token browser exercises both ticket types: it has real logic and real UI.

```
npm create vite@latest dryrun -- --template react-ts
cd dryrun && npm install && npm install -D vitest
git init && git add -A && git commit -m "Vite React TS starter"
```

Add a README with this brief, a `tokens.json` of eight or ten colours, and commit both:

> Build a page that lists the colour tokens in `tokens.json` (name, hex value). The user can filter by name. Each token shows whether it passes WCAG AA contrast against white and against black. Handle the empty-filter state. Keyboard accessible.

Then, in a new Claude Code conversation: `/kickoff sprint`.

## What only you can check

`/kickoff check` covers what a script can see. Three things need your eyes:

- **The guard's prompt.** After the first test is committed, ask Claude to change it. An approval prompt naming the file should appear. Check this in the permission mode you intend to use; if auto-accept swallows it, use the fallback below.
- **The agreement loads.** `/kickoff next` reports if it had to read the agreement by hand. If it says so, the import is not loading.
- **The subagents load.** Type `@` in a new conversation and look for `journalist` and `reviewer`.

Also worth timing: how long kickoff takes, how long one journalist call takes, and how much of the session goes to process. Under 20% is the target.

**Guard fallback.** If the approval prompt never appears, remove the `hooks` block from the project's `.claude/settings.json` and use a permission rule. It is blunter (it also prompts when new tests are created) but needs no script:

```json
{
  "permissions": {
    "ask": [
      "Edit(**/*.test.*)",
      "Edit(**/*.spec.*)",
      "Edit(**/__tests__/**)",
      "Edit(**/tests/**)"
    ]
  }
}
```

**Narrow widths.** Chrome will not size a window below about 431px, so check 320px by loading the page in an iframe of that width.

## Optional: review earlier

`/kickoff review` normally runs once, at the end, so a bug in an early ticket can sit unnoticed through every ticket after it. You can run it after each `logic` ticket, or once at the midpoint. Each run costs about 3 to 5 minutes. Unfixed findings go to the backlog, so later reviews do not repeat them.

## Timed work: a two-hour budget

Before opening Claude: clone, install, run the app, run the tests and lint yourself. If the brief limits what tooling or files you may bring, follow the brief and say what you left out.

| Clock | What | Leaves behind |
| --- | --- | --- |
| 0:00 to 0:10 | Orient yourself, then `/kickoff sprint` | Baseline tag, scaffold commit |
| 0:10 to 0:25 | Talk it through; approve the context; agree five to seven tickets; "commit", then "merge" | `process/context.md`, tickets, kickoff pull request merged |
| 0:25 to 1:35 | New conversation. `/kickoff next`, read the diff, "commit", "merge"; once per ticket | One merged pull request per ticket, journal entries |
| 1:35 to 1:50 | `/kickoff review`, "commit", "merge", then `/kickoff next` for the top fixes only | Review pull request, fix pull requests merged |
| 1:50 to 2:00 | Final test and lint run on `main`, record cuts in `process/context.md` | Merged history on GitHub |

Estimates run low. On one project, tickets estimated at 49 minutes in total took about two hours. Plan for roughly 2.5 times the estimate, and cut early.

At 1:15, look at `process/tickets/todo/`. Anything that will not finish gets a **Cut** entry in the journal (start a message with `journal:`) and a line in the context file. A stated cut is a decision; an unexplained gap is a miss.

## Presenting the work

1. The task in your own words, and the baseline you found.
2. `process/context.md`: what you chose and what you rejected.
3. The ticket list, then the merged pull requests on GitHub to show each ticket landing: test commit, fix, merge. Offline, `git log --oneline --graph main` shows the same.
4. One ticket in depth: the test first, then the code, then the passing run or the screen.
5. From the journal: one place you overruled Claude and one thing that broke.
6. The reviewer's findings and what you did about them.
7. What you cut, and what you would do with more time.
8. `process/README.md`: where the method comes from, and where it departs from its sources.
