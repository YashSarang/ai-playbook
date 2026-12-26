# Workflows I repeat

## 1. Plan, grill, build

For anything bigger than a one-line fix.

1. **Load context once.** *"Understand the whole codebase and load the context a complex model needs."* With a [knowledge graph](../plugins/knowledge-graph/) this step is cheap.
2. **`/plan`:** *"Understand what has been done, plan what's next, and verify it makes sense."*
3. **Grill.** *"Grill me for any questions you have. One thing at a time."* I answer the numbered questions with numbers (`1. yes 2. no 3. your call`).
4. **Build** with a stop condition: *"Go ahead and do everything, then stop if nothing else can be done without my decisions."*
5. **Assumption register.** *"If anything is assumed, state it in the docs, mark it 'to be reviewed', and list which files I need to read to validate it."*
6. **Audit sweep** at the end: *"Are all files updated? Any stale documents I should delete?"* Skills, plugins and agent files count too ([landing-and-docs.md](landing-and-docs.md#skills-plugins-and-agent-files)).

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
- Waiting loops wait on a process id, or on a pattern that cannot match itself (`pgrep -f "[s]ome.module"`). Plain `pgrep -f` finds the loop's own shell and never ends.
- Every waiting loop has a time limit.
- Note the job number and check the queue yourself: an agent can miss the end of a job when the connection drops. Then wake it with a message.
- Look for dead loops once a day. Stop only what you started.
- Put the cluster access rules in the agent's brief: own folder, one job at a time, check the queue first. Briefs that said "CPU only on the laptop" left a cluster idle for hours.

## 3. Haiku fan-out for bulk reading

For literature reviews, auditing many files, or summarising a folder of documents.

> *"Run Haiku agents: one per paper in `papers/`. Each one fills `reviews/<paper>.md` with what's new versus what we already have. Then you merge."*

- One cheap subagent per item, all in parallel. The main agent only merges.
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

## 7. Orchestrated build with subagents

For work that ships to clients or the public. A small prototype gets a light build and a short check instead.

1. **Scout** in the main session with a handful of commands: which repos, which files, what is running.
2. **Understand.** Four or five readers report back.
3. **Design.** The orchestrator writes the shared contract before any parallel work starts.
4. **Build.** One agent per area, each with its own files, told to compile only. A closer runs type check, lint and build once at the end.
5. **Ask me.** Then one test round, one fix pass, and close.
6. **Land it** and bring documents and skills to the real state ([landing-and-docs.md](landing-and-docs.md)).

Each phase is a separate run, and the orchestrator reads the results in between. It gives me one line at each phase change and says at the end what nobody tested. Roles, briefs, checks and costs are in [orchestration.md](orchestration.md).

## 8. Site redesign

1. **Claims audit.** List every testimonial, number, team member and legal name on the site. Ask me about them item by item, in numbered questions. What I cannot confirm goes to a future-scope file.
2. **Research** references on the web, even for a small UI task. My verdict on a first redesign was "generic". Keep client and personal names out of the searches.
3. **Build**, following [How I add motion to a site](ui-effects/README.md#how-i-add-motion-to-a-site). Any test round still waits for my yes.
4. **Look at every page type**, not only the home page, and at a real phone height (390x664).
5. **Two versions** when the choice is mine, such as old fonts or new: run both locally, let me look, then deploy the one I choose.
6. **Deploy** ([deploy-pipeline.md](deploy-pipeline.md)). Confirm that the run succeeded and that the live domain shows the change.
7. **Record** what was built in [ui-effects/](ui-effects/README.md).

Never link internal running systems or their login pages from a public site.

## 9. From a client proposal to a product demo

For a proposal that did not go ahead but holds a general idea.

1. **Fence the client's material.** Their documents stay in one named folder of a private repo. Only the general idea is reused, and the client is never named outside that folder.
2. **Agree the smallest demo.** Real or mocked data, which screens, who will see it? Hardcoded screens are often enough.
3. **Fix a small vocabulary and one loop.** Mine had eight words and one loop: measure, issue, trade, retire, seal. A new domain is then one data file and one document.
4. **Research domains with one template**, so the documents can be compared. Of 24 domains, 12 fitted and got a document. Keep them all in one catalogue, with the reasons.
5. **Let research change the plan.** One domain already had a national platform: I kept the document, narrowed its scope and recorded the finding.
6. **Label every screen as demo data.** No claims of savings, users or approvals.
7. **Before every commit**, search the rest of the repo for the client's name, phone numbers, emails and prices.

## 10. Merge two repositories into one, keeping both histories

Each old repo gets its own folder in the new one. The new repo needs one commit first; an empty one will do (`git commit --allow-empty -m "start"`). Then run this in the new repo's root, once per old repo, with a different remote name each time:

```bash
git remote add <old> <url> && git fetch <old>
git merge -s ours --no-commit --allow-unrelated-histories <old>/<branch>
git read-tree --prefix=<folder>/ -u <old>/<branch>
git commit
```

Verify with the raw log, because condensed output can hide merge commits:

```bash
rtk bypass git log --graph --oneline
```

It must show one merge commit per old repo, with that repo's history behind it. I delete the old repos myself: a token without the `delete_repo` scope cannot.

## 11. Housekeeping check

For *"what is running on this Mac, and is it still doing anything?"* These commands only read. They show the busiest processes, the waiting loops, and the size of a temporary folder:

```bash
ps -axro pid,ppid,etime,%cpu,rss,command | cut -c1-200 | head -20
ps -axo pid,ppid,etime,command | grep -E '[w]hile |[u]ntil ' | cut -c1-200
du -sh <temporary folder>
```

- **Judge a waiting loop by what it waits for.** Does that process, job or file still exist, or can it still appear? Check the cluster queue before calling a loop dead: three of mine were waiting for real jobs.
- **Look for orphans:** a background job whose case was replaced or whose output file is gone.
- **Check the temporary folder** after a test round. Browser profiles once reached about 40 GB.
- **Report** what is running, who started it, whether it can still finish, and what it costs.
- **Ask me before stopping or deleting anything.** It may belong to another agent. An agent stops only what it started.

## 12. Tech watch

*"Checking the internet every once in a while for any improved variations"* of the architectures, stacks and techniques in use.

- **When:** at the start of substantial work, or when the last check recorded in the project is older than about a month. Not on small tasks.
- **Sources:** release notes, official documentation and the maintainers' own repositories, each with its date. Blog posts only point the way.
- **Searches carry no private names:** no client, company, repository or unreleased product.
- **Output:** one row per item: what we use, what is new, a verdict (**adopt, trial, hold or leave**), effort, risk, source and date.
- **Record it in the project,** with the date of the check, so the next session does not repeat it.
- **Change the stack only on my word.** A newer version is not a reason by itself; name the gain.
