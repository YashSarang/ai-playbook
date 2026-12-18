# Tokens, cost and usage limits

On a subscription the limit is the weekly cap, not money. Everything here is about getting more work out of the same cap. **Try each tool and measure it yourself:** published benchmarks vary a lot, and some put the real saving at a few percent of total spend.

## Habits (free, biggest effect)

1. **One task per session.** Every turn re-bills the whole context, so long sessions cost quadratically.
2. **Compact or clear after a break.** The prompt cache expires when you go idle (often about 5 minutes), and the next turn re-bills everything at full price.
3. **Turn off MCP servers a repo doesn't need:** `/mcp` › disable. Each one loads its tool schemas into every session.
4. **Keep `CLAUDE.md` / `AGENTS.md` short:** pointers, not content. `/doctor` flags bloat.
5. **Knowledge graph instead of exploration** ([plugin](../plugins/knowledge-graph/)): the agent reads a 2k-token map, not the codebase.
6. **Haiku for bulk subagents, Opus for thinking.** Don't let Opus read 30 papers itself.
7. **Never dump big files.** Ask for `grep`, `tail` or `jq` extracts.

## Tools (installed; measure them)

| Tool | What it does | How to measure |
|---|---|---|
| [rtk](https://github.com/rtk-ai/rtk) | A hook that condenses shell and read output before the model sees it. Can hand bulk reads to a cheaper model | `rtk gain` |
| [caveman](https://github.com/JuliusBrussee/caveman) | Terse replies with less filler (claims ~65–75% fewer *output* tokens; output is a small share of total spend) | Compare `/cost` or usage on similar tasks with it on and off |
| [ponytail](https://github.com/DietrichGebert/ponytail) | "Lazy senior dev": smallest change that solves the task. Needs Node for its hooks | `/ponytail-gain` |
| [codebase-memory-mcp](https://github.com/DeusData/codebase-memory-mcp) | A code knowledge graph. The agent queries symbols instead of grepping and reading files | Fewer Read calls per task |

## Watching limits

- **Vorssaint** (Mac menu bar) shows Claude Code, Codex and Copilot usage limits at a glance.
- A Goldfish reminder fires the day before the weekly reset, so unused quota gets spent.
- Two accounts with the same setup: hand off between them when one runs low ([workflows](workflows.md#4-cross-account-handoff)).
- Know where heavy compute runs: don't run long jobs on the laptop when a server exists.
