# Changelog

## 2026-12-25

- New `playbook/ui-effects/`: a catalogue of every animation, feature and playful extra on three of my sites (how each is built, what it costs, fallbacks, bugs and fixes), 94 ideas from the web not built yet, rebuild recipes for the four biggest effects, a 65-entry technique reference, and a watch list with a refresh procedure for agents. Written from source code and articles; nothing was watched in a browser.
- `playbook/ui-effects/` extended with my software studio's site: 18 catalogue entries (82 in all), rebuild recipes for a breakable object and for one scene behind every page, 11 techniques (76), and a second research round of 13 ideas (106 open; one moved to the catalogue). Read from source, test notes and write-ups; nothing was watched in a browser.

## 2026-12-24

- New `playbook/deploy-pipeline.md`: the GitHub Actions deploy pipeline my sites share (what the shared workflows do, what a repo and the server need, troubleshooting, known limits), written up after one site's deploy turned out to have been pointing at an old server address.

## 2026-12-18 (ai-playbook)

- Repo becomes **ai-playbook**: a public guide to how I use AI plus the restore kit. Git history reset to one commit on publishing (the old history held private data); entries below are from before.
- New `playbook/`: tool per job, workflows (plan-grill-build, remote compute loop, Haiku fan-out, cross-account handoff), prompt patterns, tokens and limits, things to avoid. Drafted from Goldfish and Claude Code history, then checked with me.
- New `restore/`: `claude-account.md` (personal account plus a Team-org member seat, with an admin request list), `mac.md`, `windows.md`, `linux.md` (no-sudo server, VM, desktop), `other-agents.md`.
- `install.sh` now covers Mac and Linux (`--no-sudo`); new `install.ps1` for Windows. It sets git identity per machine and enables a pre-commit secret scan (`scripts/hooks/pre-commit`).
- New plugin **knowledge-graph** (marketplace `ai-playbook`): a per-repo `KnowledgeGraph/` context cache and token rules, which a friend and I built for a research repo, generalised here.
- Moved NitiCover context and plugin to the private `NitiCover/AI-Setup` repo, with history kept.
- Public-safety pass: `redact.py` replaces home paths with `~` and personal emails with `<email>`, keeps only real settings from the Claude desktop config, and flags both in scans. Captures go to `inventory/captured/<os>/` instead of a folder named after the hostname. SSH hosts are no longer captured. Third-party skills and agents are listed by name, not copied. Server access details removed.

## 2026-12-18 (after first capture)

- Inventory rewritten from the first `capture.sh` run: 10 Claude Code plugins (2 off), 8 user MCP servers, 9 own skills, 3 agents, rtk and codebase-memory-mcp hooks, Claude Code and desktop settings, full app list. New section 0 "Worth fixing".
- Security: redacted a key-like string in the Scraper MCP URL (the Claude MCP listing). `redact.py` now catches keys in URL paths, and `capture.sh` redacts the `claude mcp`/`plugin` listings.
- `capture.sh`: no longer copies `~/.claude/skills/synced` (claude.ai's own skills); `.gitignore` excludes it. Homebrew snapshot now goes to `inventory/captured/<host>/Brewfile`, with a fallback when `brew bundle dump` fails.
- New `machine/Brewfile` (curated): rtk, node, git-lfs, gh and 7 apps.
- `install.sh`: installs all Claude Code plugins (keeps github and playwright off), adds the 6 user MCP servers, merges settings with new `scripts/merge-settings.py`.

## 2026-12-18 (later)

- Added `SETUP-AGENT.md`: the one file to give any new Claude account or agent, with restore and update modes ending in commit and push.
- New plugins on the Claude account: Superpowers 7.1.0 (obra) and Feature Dev 1.0.1 (Anthropic). Added to the inventory, `claude/account.md` and `install.sh`.
- README: copy-paste prompts for restore and update.

## 2026-12-18

- Created the repo from a scan of the Claude account and the MacBook Air.
- Inventory: 1 own skill, 3 claude.ai plugins, 15 built-in skills, 9 connected and 17 added connectors; Claude Code with caveman, ponytail, rtk hook, goldfish MCP and skill, codebase-memory-mcp; Antigravity CLI and IDE, Gemini CLI config, Copilot CLI, Goldfish; Homebrew, uv, bun, git-lfs.
- Not yet captured (protected from the remote scan): `~/.claude`, `~/.zshrc`, Homebrew list, `/Applications`. Run `scripts/capture.sh` on the Mac.
- Moved NitiCover context into `projects/niticover/`; plugin `niticover` 1.0.0 now in the `ai-setup` marketplace.
