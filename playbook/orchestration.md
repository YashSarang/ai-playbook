# Running a job with many agents

How I run work that is too big for one agent: one strong model directs, cheaper models build in parallel, and somebody other than the author checks. The rules come from three long jobs in December 2026: a set of websites with a product demo, a research project, and a multi-repository product build with about forty agents. Rules for data and results are in [research-rigour.md](research-rigour.md); what follows a large build is in [landing-and-docs.md](landing-and-docs.md).

## Who does what

| Role | Model (Claude Code) | Work |
|---|---|---|
| Orchestrator | **Fable**, the strongest and costliest | Plans, writes briefs, reads reports, looks at a few key screenshots, verifies, commits. Writes almost no code |
| Core work | **Fable** subagents, at most two at a time | Only code that every later result rests on, and independent reviews of that code |
| Builders | **Opus** subagents, in parallel | Everything else that needs judgement: building, documents, reviews outside the core |
| Scouts | **Sonnet** subagents | Mechanical work, web look-ups, finding data, syncing documents, copying between a browser and a file |
| Bulk readers | **Haiku** subagents | One file or paper each ([workflows.md](workflows.md#3-haiku-fan-out-for-bulk-reading)) |

- **At most two Fable agents at once.** Eleven at once used up the five-hour usage window in about four hours, three times in one day, and every cut-off agent had to re-read its context.
- **Set the model and the effort on every subagent call.** An agent with no model set inherits the costly one.
- **Save the strongest model for checking in batches.** After a usage reset, one agent checks several finished pieces. The costly part of a review is reading the rules around the code, and a batch pays for that once.

## Size the process to the job

- **Ask what the smallest thing is that does the job.** Real or mocked data? Which screens? Who will see it? I asked for "a small prototype" and was offered a real ledger with a trial of the stack. Four short questions settled it: a visual demo with hardcoded data.
- **A prototype nobody is buying gets a light build and a short check.** The full procedure below is for work that ships to clients or the public.
- **When the scope shrinks, stop the affected agent at once** and delete what it downloaded. The trial had already fetched 1 GB. This covers agents the orchestrator started; anything else needs my yes first.

## The phases of a run

1. **Scout** in the main session with a handful of commands: which repos, which files, what is running.
2. **Understand:** four or five readers in parallel.
3. **Design:** the documents, or the concepts to choose from.
4. **Contract:** before anyone builds, the orchestrator writes one file in the repo with the fixed decisions, the vocabulary, the file layout, the waves (what is built on what), the checks every builder runs, and what every builder replies. Many builders can then work at once without clashing.
5. **Build:** one agent per area, in separate files ([parallel builders](#parallel-builders-in-one-repository)). A closer then runs type check, lint and build once and reports the exit codes.
6. **Ask me** whether to test.
7. **One test round, one fix pass, close.** If it goes live, [land it](landing-and-docs.md).

Each phase is its own run, so the orchestrator reads the results before it starts the next. I get a one-line status at every phase change, and the orchestrator checks for hung agents instead of waiting silently: I once had to ask "isn't it taking a bit too long?".

## What the orchestrator does itself

- **Writes the contract and every brief.** Parallel builders only fit together if they read the same text.
- **Reads every report.** It never passes on "tests pass" without the counts, and repeats one cheap check of the agent's own, above all when the agent finished unusually fast.
- **Commits after each report,** with a message that states the evidence.
- **Takes the decisions I delegated,** writes each one down with the reason, and lists separately what only I can decide.
- **Records each decision of mine in the project's source of truth,** with my exact wording and the date. Until I decide, the code takes the safe default. The report lists "my readings, not your words" apart, so I can see what was guessed.
- **Asks before deleting, before pushing, and before anything that cannot be undone.**
- **Corrects its own summary in the open.** If a conclusion it gave me turns out wrong, it withdraws that conclusion by name.
- **Keeps its turns short.** It runs on the costly model too.

## Briefing an agent

Every brief states:

1. the goal, and what is already ruled out;
2. the files to read, in order;
3. the files it owns, and what it must not touch: other agents' files, running containers, secret files;
4. the resources it may use. On a compute cluster: its own folder, one job at a time, check the queue first. Briefs that said "CPU only on the laptop" left an idle cluster for hours;
5. the exact check commands and the limits: "compile only" for builders, targeted tests only and how many rounds for fixers;
6. the terminal rules in [tokens.md](tokens.md#terminal-efficiency-rules);
7. what the reply must contain, always including **what the agent did beyond the rules**. Agents bend rules in small ways: a read-only look into a forbidden database, a copied log that held tokens, an extra test round. A brief that names its limits gets an honest answer, and the orchestrator passes it on to me;
8. **"No invented facts; write 'not checked' where you did not verify."** The list of things not verified is the most useful part of a report.

Three more rules:

- **Run `date` before a date goes into a file, a name or a brief,** and tell agents to do so, above all near midnight. Turn a relative date copied from a tool ("last Thursday") into a calendar date.
- **Ask for the reading taken wherever the source is silent,** with the alternative. One paper had 46 such places.
- **Do not leave an agent alone with a long job.** It can miss the end when a connection drops or a watcher hangs. Note the job number, check the queue yourself, and wake the agent by message.

## Parallel builders in one repository

- **One working copy per builder** (a git worktree or a clone). In a shared copy, one agent's half-finished edit breaks another's build.
- **Two agents never write the same file.** Each file has one owner, listed in the briefs.
- **A change needed in somebody else's file becomes a request:** the exact edit, written in the reply. An integrator applies the requests after the merge.
- **After every merge of parallel branches, run a static check of imports and names.** A merge without conflicts, and even a compile step, can miss a name that one branch removed and another still imports.
- **A problem outside the task becomes an issue** ([landing-and-docs.md](landing-and-docs.md#merging-stacked-pull-requests)), not a fix in passing.

## Separate the author from the checker

This is for work that everything else rests on, not for a prototype. A review round needs my yes like any other test.

- **The reviewer did not write the piece,** and is briefed without the author's reasoning. It forms its own view before it reads the author's report.
- **It writes its own small implementation from the specification before opening the code.** Agreement between the author's code and the author's own reference proves little, because both carry one reading. This found real faults every time.
- **It injects faults and counts how many the tests catch,** before and after the tests are improved. First runs typically caught 55 to 75 per cent; one finished suite caught 187 of 187.
- **Every injected fault has a time limit.** One made a search loop for ever and held a cluster job for four hours.
- **After a change that touches a locked product rule, use one reviewer whose only job is to break that rule.** One found four major faults in a two-agent change within minutes. Ask for my yes in the plan, not at the end.
- **The reviewer of a results page acts as a sceptical referee.** Does each outcome follow from the test fixed in advance? Is anything claimed beyond the evidence? This removed three overclaims from one page.

## Testing: once, at the end, when I say so

My words: "when you auto test, you keep on burning tokens for no good reason".

- **During the build, compile only:** type check, lint, build. Unit tests may be written, not run.
- **One test round,** after the work is final and after I say yes. Then one fix pass. No second round unless I ask.
- **Test in a real browser.** On the product build, browser testers found nine major faults that no compile check or unit test had shown.
- **A fake model hides whole features.** Before the round, list the screens and answers a fake cannot show, and report them as never tested.
- **Keep the round in proportion.** After my yes, a small demo got 7 testers, then 5 fixers and a closer: about 2.8 million tokens. For a prototype, a few unrefined things are fine.
- **Testers return a findings list and contact sheets** (many screenshots tiled into one image). The orchestrator opens two images, not forty.
- **Count findings by severity:** blocker, major, minor, polish. Fix all blockers and majors, and minors by cost. The rest goes into a `FUTURE-SCOPE.md` in the repo.
- **Report four lists:** fixed, partly fixed, not fixed, never tested.
- **Always say what nobody tested.** On the demo that was real phones, Safari, Firefox, a screen reader and a real static host.

## Changing the orchestrating model in mid-project

The strongest model's weekly limit once ended two agents a few steps before their reports were complete. Their jobs had finished, so another model completed the reports from the job files without repeating the work. The rules that go with it:

- **Write the report as you go, with visible placeholders** for results still running. A search for the placeholders lists exactly what is missing.
- **Keep one checkpoint file:** the state of each piece, its version, how it was checked and by whom. Then a table "done by the second model, to be verified by the first", with a column for what to attack first and an empty one for the verdict.
- **Read the results, do not copy them.** One injected fault that used to be caught no longer was. It proved harmless, but only after an argument and a run of 129,024 cases.
- **Until the stronger model has verified the core,** the second model may run it for counts, consistency and speed, but shows no performance figure.
- **Tell a resumed agent that its saved edits are unreviewed.** Where tests are approved, it re-runs the whole suite first.
- **Stopping an agent mid-task wastes what it built up.** If the limits force it, save its work, and have the next agent write "state on takeover" before anything else.

## Costs observed

Rough subagent tokens from the first two jobs. Use them to judge size, not as a budget.

| Work | Agents | Tokens |
|---|---|---|
| Understand a set of repos | 5 | 0.8M |
| 12 domain documents, 400 to 500 lines each | 15 | 3.0M |
| Build a demo | 6 | 1.0M |
| Demo data and finishing | 5 | 0.7M |
| One test round | 7 | 1.5M |
| One fix pass | 6 | 1.3M |
| Write a core package with its checks | 1 package | 400,000 to 870,000 |
| Review a core package | 1 review | 300,000 to 450,000 |
| Turn a paper into a rule sheet | 1 sheet | 160,000 to 330,000 |
| Check that sheet independently | 1 check | 210,000 to 430,000 |

- Testing and fixing the demo cost more than building it.
- On the product build, the builders on the strong model were most of the cost. Document sync and copying between a browser and a file went to a cheaper model.
- One window of about five hours completes roughly one stage of work with five or six strong-model agents.
- A resumed agent re-reads its context, so several short resumes cost more than one long run.

When a run ends, do the housekeeping check in [workflows.md](workflows.md#11-housekeeping-check): leftover processes, waiting loops and temporary files.
