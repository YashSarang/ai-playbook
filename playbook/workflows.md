# Workflows I repeat

## 1. Plan, grill, build

For anything bigger than a one-line fix.

1. **Load context once.** *"Understand the whole codebase and load the context a complex model needs."* With a [knowledge graph](../plugins/knowledge-graph/) this step is cheap.
2. **`/plan`:** *"Understand what has been done, plan what's next, and verify it makes sense."*
3. **Grill.** *"Grill me for any questions you have. One thing at a time."* I answer the numbered questions with numbers (`1. yes 2. no 3. your call`).
4. **Build** with a stop condition: *"Go ahead and do everything, then stop if nothing else can be done without my decisions."*
5. **Assumption register.** *"If anything is assumed, state it in the docs, mark it 'to be reviewed', and list which files I need to read to validate it."*
6. **Audit sweep** at the end: *"Are all files updated? Any stale documents I should delete?"*

Useful tools along the way: `superpowers` (brainstorming, plans, TDD), `feature-dev`, and `/btw` to ask the agent's opinion without derailing the session.

## 2. Remote compute loop (GPU cluster / server)

The agent runs locally and the heavy jobs run on a server I SSH into.

1. The agent writes job scripts (SLURM) and pushes them to git.
2. I pull on the server, submit the jobs, and paste the raw output (`squeue`, errors) back into the session.
3. While jobs run, the agent works on something else: *"What can we do until the jobs finish?"*
4. Results come back through git: *"Pushed outputs. Pull and verify."*

Rules learned the hard way:
- Give commands with paths **relative to where they'll be run**, plus a line that checks it worked.
- Check the scheduler's limits (QOS, maximum submitted jobs) before writing any auto-submit loop.
- Check the GPU environment (drivers, libraries) before promising GPU speedups.
- The agent must say up front whether a change affects jobs that are already running.

## 3. Haiku fan-out for bulk reading

For literature reviews, auditing many files, or summarising a folder of documents.

> *"Run Haiku agents: one per paper in `papers/`. Each one fills `reviews/<paper>.md` with what's new versus what we already have. Then you merge."*

- One cheap subagent per item, all in parallel. The main agent (Opus) only merges.
- Add items in batches (*"added 10 more papers"*), and the agent reviews only the new ones.
- The agent searches and downloads what it can. I fetch paywalled items myself and drop them in.

## 4. Cross-account handoff

When one account nears its usage limit:

> *"Write a detailed plan I can forward to another Claude Code instance on my other account: the current state, the decisions made, the next steps in order, the files to read first, and the open questions."*

Then I `/login` with the other account, or start a session there, and paste the plan. A [knowledge graph](../plugins/knowledge-graph/) with an up-to-date **Active state** makes this almost free.

## 5. Shared context across agents

- Every repo has one `AGENTS.md`. `CLAUDE.md` contains just `@AGENTS.md`, so Claude, Codex, Cursor, Copilot and Antigravity all read the same rules.
- Big repos get a `KnowledgeGraph/` folder (the [`knowledge-graph`](../plugins/knowledge-graph/) plugin in this repo).
- Decisions live in Notion, and agents read them through the connector.

## 6. Memory and reminders with Goldfish

- *"Catch me up on what I was doing"* after a break, and *"am I missing anything?"* at the start of the day.
- Reminders for deadlines, including one the day before the Claude weekly limit resets, so unused quota doesn't go to waste.
- Agents query Goldfish over MCP for my past context, so I don't have to explain it again.
