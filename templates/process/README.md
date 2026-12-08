# How this repo is worked

This project is built by a person directing an AI coding agent (Claude Code). This folder is the record of that process.

| File | What it is |
| --- | --- |
| `context.md` | The agreement made before any code: goals, success criteria, constraints, the approach chosen, and the approaches rejected |
| `tickets/` | One file per unit of work. `todo/` is outstanding, `done/` is finished, `backlog/` holds work found later and not yet scheduled. Commit messages start with the ticket id, so `git log --grep T-003` shows everything done for a ticket |
| `JOURNAL.md` | Decisions, overrulings, and breakages, written at the time they happened. Never edited; corrections are new entries |
| `reviews/` | Each fresh-eyes review, saved unedited before anything was fixed |

The agent's standing instructions are in `.claude/rules/working-agreement.md`. Two checks in `.claude/hooks/` enforce the rules that matter most. One asks for human approval before the agent edits a test that is already committed. The other is wired into git and rejects any commit whose message does not start with the id of an existing ticket. Git hooks are not copied when a repository is cloned, so the second check runs only in the clone where the work was done; the commit history is the evidence that it held.

## Whose advice this follows, and why

The method here leans on six sources. They were chosen on four tests:

1. **They describe their own practice.** Each has published how they work with coding agents in enough detail to copy or to argue with. Commentary about what others should do was left out.
2. **They have standing on the specific point.** One built the tool. One originated the testing practice the method depends on. The others have long public records of engineering writing that predate coding agents, so their judgment can be checked against earlier work.
3. **They can be read first-hand.** Every source is public, so anyone reviewing this repo can check a claim made in their name.
4. **They disagree with each other.** They split on where the plan should live, how strictly to test first, and whether to run agents in parallel. A panel that agreed on everything would be an echo; the disagreements are where the choices in this repo had to be made, and they are listed further down.

Two limits. This is a selection from one round of research, not a survey of the field. And everyone on it uses these tools by choice, so it contains no one who argues against working this way at all. A reader should weigh it accordingly.

### The panel

- **Boris Cherny.** Created Claude Code and leads it at Anthropic. Chosen as the person who designed the tool and has described his daily use of it. His account reaches this document through secondary reporting.
- **Simon Willison.** Co-creator of the Django web framework and creator of Datasette; author of the *Agentic Engineering Patterns* guide. Chosen for the most systematic public catalogue of working patterns, and for separating professional practice from "vibe coding".
- **Kent Beck.** Creator of Extreme Programming, the person most associated with test-driven development, and a signatory of the Agile Manifesto. Chosen because the testing rules here are his discipline applied to agents, and he has spoken about how it holds up.
- **Addy Osmani.** Engineering leader at Google and a long-standing author on web engineering. Chosen for the clearest written account of the spec-first, small-steps workflow.
- **Boris Tane.** Software engineer who published a detailed account of using Claude Code as his main tool. Chosen as the dissent on planning: he keeps the plan as a file in the repository, which is the approach taken here.
- **Anthropic's Claude Code documentation.** The vendor's own guidance. Chosen as the reference for how the tool behaves; as vendor material it is treated as authoritative on mechanics and as one opinion among several on method.

## Why it is worked this way

The practices below are not original. Each follows published guidance from the panel above. The summaries are paraphrases; read the sources before quoting anyone.

| Practice here | Who argues for it | What they say, in brief |
| --- | --- | --- |
| Agree the context and approach in writing before any code | Addy Osmani; Boris Tane; Boris Cherny | Osmani starts from a spec and a step-by-step plan. Tane keeps the plan as a markdown file he can annotate. Cherny begins most sessions in plan mode. |
| Small tickets, one commit each | Addy Osmani | Break work into focused tasks and commit after each, so every commit is a point you can return to. |
| Test first for logic; tests are not edited to make them pass | Kent Beck; Simon Willison | Beck argues test-driven development matters more with agents, because agents introduce regressions. Willison lists red/green TDD among his core patterns. |
| Run the existing tests before changing anything | Simon Willison | "First run the tests" is one of his named patterns for working in an existing codebase. |
| Give the agent a way to check its own work | Boris Cherny; Anthropic's Claude Code documentation | Cherny describes verification as the practice that most improves results. |
| A second agent with fresh context reviews the change | Boris Cherny | He describes one session writing a plan and another reviewing it cold. |
| Keep standing instructions and context short | Anthropic's Claude Code documentation; Boris Cherny | The documentation treats the context window as the main constraint: it fills quickly and quality drops as it fills. |
| The person reviews and can explain every line | Simon Willison; Addy Osmani; Kent Beck | Willison's anti-patterns include submitting code you have not reviewed. Osmani holds the engineer accountable for the result. Beck separates "augmented coding", which keeps the standards of hand-written code, from "vibe coding", which does not. |

## Where this departs from them

Stated plainly, because none of these sources would endorse all of it.

- **Plan in a file, not in plan mode.** Cherny uses Claude Code's built-in plan mode. This repo follows Tane instead: the plan is a file in the repository, so it survives the session and can be reviewed by anyone.
- **One working session, not many.** Cherny runs several sessions in parallel. Here there is one, with two narrow subagents (a journalist and a reviewer). Parallel work is harder to narrate and to review.
- **Instructions written up front.** Cherny describes an instruction file that stays short and grows from the agent's observed mistakes. The working agreement here is written in advance and is longer than he would keep it.
- **Test-first is not universal.** Beck and Willison lean on test-first as the default. Here it applies to logic. Visual work is verified by running the app against a written "Done when" list, which is a weaker check.
- **The journal costs context and time.** Nothing in these sources asks for a running record of decisions. It is kept because the people who commission the work ask how it was done, and it is written by a subagent so that it stays out of the working context.

## Sources

- Anthropic, "Best practices for Claude Code": https://code.claude.com/docs/en/best-practices
- Simon Willison, "Agentic Engineering Patterns": https://simonwillison.net/guides/agentic-engineering-patterns/
- Addy Osmani, "My LLM coding workflow going into 2026": https://addyosmani.com/blog/ai-coding-workflow/
- Kent Beck, on augmented coding (o11ycast episode 80): https://www.heavybit.com/library/podcasts/o11ycast/ep-80-augmented-coding-with-kent-beck
- Kent Beck, "TDD, AI agents and coding with Kent Beck" (The Pragmatic Engineer podcast)
- Boris Cherny's workflow, as reported by InfoQ: https://www.infoq.com/news/2026/01/claude-code-creator-workflow
- Boris Tane, on planning with markdown files in Claude Code (his blog, boristane.com)
