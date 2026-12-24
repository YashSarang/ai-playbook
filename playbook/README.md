# How I use AI

My working setup as a solo founder (an AI platform for insurance broking) who also does quantitative-finance research. It's written for me, so I can rebuild it, and for anyone who asks what I use. The rest of the playbook:

- [workflows.md](workflows.md): the loops I repeat every week
- [prompts.md](prompts.md): phrasings that work
- [tokens.md](tokens.md): keeping cost and limits under control
- [avoid.md](avoid.md): what has gone wrong, and the rule each failure produced
- [deploy-pipeline.md](deploy-pipeline.md): how my sites get from a push to a server, and how to debug it
- [ui-effects/](ui-effects/README.md): every animation and playful extra on my sites, ideas to use next, and how to build them

## Principles

1. **One main agent and a deep setup.** Claude Code does almost all the work. Other tools are viewers, fallbacks or specialists.
2. **Plan before code.** Agents are fast at building the wrong thing. Make them plan, and make them question me, before they write a line.
3. **Context is the product.** One `AGENTS.md` per repo is read by every agent (`CLAUDE.md` just says `@AGENTS.md`). Per-repo knowledge graphs replace "go read the codebase", and Notion is the source of truth for decisions.
4. **Measure, don't trust.** Token-saving tools, model choices and claimed speedups all get checked against my own numbers.
5. **No made-up data.** Anything assumed is written down as an assumption and marked for review.

## Tool per job

| Job | Tool | Why |
|---|---|---|
| Coding, research engineering, multi-day projects | **Claude Code** (terminal), Opus by default | Best at long, multi-step work. Plugins, hooks and subagents make it mine |
| Reading or editing files next to the agent, quick second opinion | **Antigravity IDE** (free plan) | An editor view of the same repo. Its own agent gives a free second opinion; the paid models are locked on the free plan |
| Planning, strategy, "how do I set this up" questions, docs and slides | **claude.ai** (web/desktop), artifacts, Claude Docs | Better for thinking out loud than a terminal. Connectors reach Notion and Google |
| Bulk reading (papers, many files) | Claude Code **Haiku subagents** in parallel | Cheap and parallel. See [workflows.md](workflows.md#3-haiku-fan-out-for-bulk-reading) |
| Decisions, specs, tasks | **Notion** (via connector) | The source of truth that every agent can read |
| "What was I doing?", reminders, catch-up, memory for agents | **Goldfish** | Local screen memory, also an MCP server for Claude Code, Claude Desktop and Gemini |
| Dictating prompts | **Wispr Flow** | Faster than typing long context |
| Git | GitHub Desktop + terminal | |
| Quick generic questions | Whatever's open | |

## Models (Claude Code)

- **Opus**: the default for planning, code and anything multi-step.
- **Fable**: quick, cheap turns, or when Opus limits are getting close.
- **Haiku**: only for bulk subagents (one file or paper per agent).

## Two Claude accounts

I run a personal account and a Team-org account with the same setup on both (see [`../restore/claude-account.md`](../restore/claude-account.md)). I use both on the same work to spread the usage limits. When one runs low, I have the agent write a detailed hand-off plan and continue in the other ([workflows.md](workflows.md#4-cross-account-handoff)).
