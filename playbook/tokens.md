# Tokens, cost and usage limits

On a subscription the limit is the weekly cap, not money. Everything here is about getting more work out of the same cap. **Try each tool and measure it yourself:** published benchmarks vary a lot, and some put the real saving at a few percent of total spend.

## Habits (free, biggest effect)

1. **One task per session.** Every turn re-bills the whole context, so long sessions cost quadratically.
2. **Compact or clear after a break.** The prompt cache expires when you go idle (often about 5 minutes), and the next turn re-bills everything at full price.
3. **Turn off MCP servers a repo doesn't need:** `/mcp` › disable. Each one loads its tool schemas into every session.
4. **Keep `CLAUDE.md` / `AGENTS.md` short:** pointers, not content. `/doctor` flags bloat.
5. **Knowledge graph instead of exploration** ([plugin](../plugins/knowledge-graph/)): the agent reads a 2k-token map, not the codebase.
6. **Cheapest model that can do the job.** Haiku for bulk reading, Sonnet for look-ups and mechanical work, Opus for building, Fable to orchestrate and check. Neither Fable nor Opus should read 30 papers itself.
7. **Never dump big files.** Ask for `grep`, `tail` or `jq` extracts.
8. **Set the model and the effort on every subagent call.** An agent with no model set inherits the costly one.
9. **Keep the orchestrator's turns short.** It runs on the costly model, so it delegates the reading and gets reports back.
10. **Start independent agents in one message,** so they run in parallel.
11. **Compile only during a build, then one test round at the end,** when I say so. Automatic testing burned tokens on work that was still changing.
12. **Verify in batches.** One checker for several finished pieces reads the rules around the code once.
13. **One long agent run beats several short resumes.** A resumed agent re-reads its context.
14. **Testers return contact sheets** (many screenshots tiled into one image), so the orchestrator opens two images, not forty.

What real runs cost, by type of work: [orchestration.md](orchestration.md#costs-observed).

## Terminal efficiency rules

For every agent that runs shell commands. The `rtk` forms assume [rtk](https://github.com/rtk-ai/rtk) is installed; without it, use the plain command with the same limits.

1. Never recursively list an entire repository using `ls -R`, `ls -laR`, or `tree` without a specific reason.
2. Use `rtk ls` for directory exploration, and restrict exploration to the relevant subdirectory.
3. Use `rtk find` to locate files by name instead of recursively listing directories.
4. Use `rtk grep` with specific patterns and directories. Avoid searching the entire repository unless necessary.
5. Exclude `node_modules`, `.git`, `dist`, `build`, `.next`, virtual environments, caches, and generated datasets from searches.
6. Never dump entire large files when only a section is required. Use targeted line ranges.
7. For JSON, CSV, logs and large datasets, return schemas, summaries, counts and relevant samples instead of full contents.
8. For test runs, report failures and relevant error context rather than dumping every passing test.
9. For Git, prefer concise status, diff statistics and targeted diffs.
10. Reuse previously discovered repository structure and file paths instead of rediscovering them repeatedly.
11. When output is truncated, retrieve only the missing section rather than repeating the entire command.
12. Batch related terminal operations when doing so does not compromise error handling or clarity.
13. Some tools print long hints to the error stream on every call. In scripts, send that stream to a file and read it only when the exit code is not 0, so real errors are not lost.

The objective is to minimise unnecessary terminal output without sacrificing debugging accuracy.

## Tools (installed; measure them)

| Tool | What it does | How to measure |
|---|---|---|
| [rtk](https://github.com/rtk-ai/rtk) | A hook that condenses shell and read output before the model sees it. Keep the pipeline on `rtk:default`: the `delegate-reads` pipeline blocks file reads and sends large files to another provider | `rtk gain` |
| [caveman](https://github.com/JuliusBrussee/caveman) | Terse replies with less filler (claims ~65–75% fewer *output* tokens; output is a small share of total spend). Off for subagents: their reports must be complete | Compare `/cost` or usage on similar tasks with it on and off |
| [ponytail](https://github.com/DietrichGebert/ponytail) | "Lazy senior dev": smallest change that solves the task. Needs Node for its hooks | `/ponytail-gain` |
| [codebase-memory-mcp](https://github.com/DeusData/codebase-memory-mcp) | A code knowledge graph. The agent queries symbols instead of grepping and reading files. Worth its hooks only in a repo that is indexed; otherwise remove them | Fewer Read calls per task |

## What 15 days of logs showed (2026-12-27)

Measured from the session logs of both accounts, priced at list price. Measure again before trusting any of it on another setup.

| Finding | Share of cost | What to do |
|---|---|---|
| Subagents | 82% | The model and the brief of each agent decide the bill, not the main session |
| The strongest model used as a subagent | 27% | Set `CLAUDE_CODE_SUBAGENT_MODEL=opus` as the default. A model named on the call or in the agent definition still wins |
| Cache rebuilt after a wait of more than 5 minutes | 12% | A subagent's cache lasts 5 minutes (the main session's 1 hour). A subagent never sleeps or polls: it starts the job and returns |
| Fixed cost of starting one subagent | 43–47k tokens each | Fewer, longer agents. Do a handful of tool calls yourself |
| rtk | saved 0.4% | It also refused 378 calls and returned nothing for `git diff --no-index`. Exclude `cat`, `head`, `tail`, `git diff --no-index`, `git log -1`, and never read empty output as "no difference" |
| caveman | can touch about 1% | Output is a small share. Keep it for reading comfort, not for cost |

- A long main session re-sends its whole context on every request. Set `CLAUDE_CODE_AUTO_COMPACT_WINDOW` (a token count, 100000 or more) so it compacts earlier; subagents follow it too.
- A plugin or hook that was not used in two weeks is switched off. Each one adds text to every session and every subagent. A synced claude.ai plugin is switched off with `"<name>@synced": false` in `enabledPlugins`.
- Two rule sets that disagree cost more than either. Put your own short rules in `~/.claude/CLAUDE.md` and say they outrank plugins and skills.
- A status line shows model, effort, context in use, session cost and both limits at all times: [`claude/statusline.sh`](../claude/statusline.sh).
- Check a setting in the official documentation before you rely on it; names and precedence change between versions.

## Watching limits

- **Vorssaint** (Mac menu bar) shows Claude Code, Codex and Copilot usage limits at a glance.
- A Goldfish reminder fires the day before the weekly reset, so unused quota gets spent.
- Two accounts with the same setup: hand off between them when one runs low ([workflows](workflows.md#4-cross-account-handoff)).
- Know where heavy compute runs: don't run long jobs on the laptop when a server exists.
