# ai-playbook

How I use AI agents, and everything needed to rebuild my setup on a new device, a new Claude account or a new agent.

I'm Yash: founder of an AI platform for commercial insurance broking, and a quantitative-finance researcher. Claude Code is my main tool. This repo is for me, so I can rebuild everything, and for anyone who asks "what do you use and how?".

## Start here

| If you want… | Read |
|---|---|
| **How I work with AI**: tools per job, workflows, prompts, cost, mistakes | [`playbook/`](playbook/README.md) |
| **Animations and playful extras for websites**: what I built, ideas, techniques | [`playbook/ui-effects/`](playbook/ui-effects/README.md) |
| **What's installed**, with reinstall commands | [`inventory/INVENTORY.md`](inventory/INVENTORY.md) |
| **Set up a new Mac / Windows / Linux box** | [`restore/mac.md`](restore/mac.md) · [`restore/windows.md`](restore/windows.md) · [`restore/linux.md`](restore/linux.md) |
| **Set up a Claude account** (personal or a Team org seat) | [`restore/claude-account.md`](restore/claude-account.md) |
| **Use this with Codex, Gemini, Cursor, Copilot, ChatGPT** | [`restore/other-agents.md`](restore/other-agents.md) |
| **Have an agent do the setup for you** | [`SETUP-AGENT.md`](SETUP-AGENT.md) |

## My stack at a glance

- **Agent:** Claude Code (terminal), Opus by default, with Haiku subagents for bulk reading. I use the same setup on two Claude accounts.
- **Plugins:**
  - superpowers and feature-dev for planning and building
  - caveman, ponytail and rtk to trim tokens (I [measure them](playbook/tokens.md))
  - context7 for library docs
  - codebase-memory-mcp as a code graph
  - my own [knowledge-graph](plugins/knowledge-graph/)
- **Context:** one `AGENTS.md` per repo that every agent reads, plus a `KnowledgeGraph/` folder in bigger repos and Notion as the source of truth.
- **Around it:**
  - claude.ai for planning and docs
  - Antigravity IDE as an editor and second opinion
  - Goldfish for local screen memory and reminders
  - Wispr Flow for dictation
  - Vorssaint to watch usage limits

## Copy my setup

```bash
git clone https://github.com/YashSarang/ai-playbook.git ~/ai-playbook
cd ~/ai-playbook && ./scripts/install.sh      # Mac or Linux; Windows: scripts/install.ps1
```

Or install only my plugin: `claude plugin marketplace add YashSarang/ai-playbook && claude plugin install knowledge-graph@ai-playbook`.

Or hand an agent this prompt:
> Read `SETUP-AGENT.md` in the GitHub repo `YashSarang/ai-playbook` and follow it in **restore** mode. Ask me before anything you can't undo.

## Keeping it current

After installing or changing something, run this in the repo:

> Follow `SETUP-AGENT.md` in **update** mode.

That runs `scripts/capture.sh`, updates the inventory, and commits.

## Repo map

| Path | What it is |
|---|---|
| `playbook/` | How I use AI |
| `restore/` | Setup guides per device, account and agent |
| `inventory/INVENTORY.md` | The master list. `inventory/captured/<os>/` holds raw `capture.sh` output |
| `plugins/` + `.claude-plugin/marketplace.json` | My own Claude plugins |
| `claude/captured/` | My Claude Code settings, CLAUDE.md, desktop config (redacted) |
| `machine/` | Curated `Brewfile` and dotfiles |
| `scripts/` | `install.sh` (Mac/Linux), `install.ps1` (Windows), `capture.sh`, `redact.py`, `merge-settings.py`, `hooks/pre-commit` |
| `AGENTS.md` / `CLAUDE.md` | Instructions for agents working in this repo |

## Safety

This repo is public:
- `capture.sh` copies configs through `scripts/redact.py`. It redacts tokens, keys (including keys hidden in URLs) and env values, replaces your home folder with `~` and replaces emails.
- A pre-commit hook re-scans the repo, and `.gitignore` blocks key files, `.env` files and data.
- Secrets, SSH keys, VPN profiles and project context never go here. Project context lives in each project's own private repo.


## License

MIT for my own files (scripts, plugins, docs): see [LICENSE](LICENSE). Third-party tools are linked, not copied.
