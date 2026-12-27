# Changelog

## 2026-12-27

- Token audit of both accounts (15 days of logs). `playbook/tokens.md`: new section with what was measured and what to do; tools table corrected (rtk on its default pipeline, caveman off for subagents, codebase-memory-mcp only where a repo is indexed).
- `claude/captured/`: settings now set the default subagent model, an earlier compact window and a status line; context7 and the synced superpowers plugin off; codebase-memory-mcp hooks removed; `CLAUDE.md` has a short rules block; `RTK.md` reworded. New `claude/statusline.sh`; `scripts/install.sh` installs it and restores `RTK.md`. `inventory/INVENTORY.md` follows.
- `AGENTS.md`: five standing rules added (optimise in everything, documentation in its own folder, skills and docs at the real state, tech watch, feed lessons back here).
- `claude/profile-preferences.md`: brought back in sync with that section; it also lacked the 2026-12-25 lines. `restore/claude-account.md`: paste it again on both accounts when it changes.
- New `playbook/landing-and-docs.md`: checks before a merge that deploys, upgrade rehearsal, stacked pull requests, documentation, skills and agent files.
- `playbook/orchestration.md`: fuller contract and brief, parallel builders in one repository, a reviewer who tries to break a locked rule, limits of a fake model, decisions recorded in my words.
- `playbook/workflows.md`: workflow 12, tech watch; landing step in workflow 7.
- `playbook/avoid.md`: 4 rows. `playbook/tokens.md`: effort per agent, noisy error streams. `playbook/deploy-pipeline.md`: pointer to the new page. `playbook/README.md`: index and principle 7.

## 2026-12-25

- New `playbook/orchestration.md`: how I run a job with many agents (who does what by model, sizing the process to the job, phases, briefs, author and checker kept apart, one test round on request, changing the orchestrating model, costs observed). Taken from a long session on my sites and a product demo, and from a hand-over file of a research project.
- New `playbook/research-rigour.md`: rules for research and data work (tests fixed and proved before the run, statistics simulated first, data checks, held-out data, specification edits, controls, decisions and documents).
- `playbook/avoid.md` (20 rows), `playbook/prompts.md` (9 patterns) and `playbook/workflows.md` (waiting-loop rules; workflows 7 to 11: orchestrated build, site redesign, client proposal to product demo, merging two repositories with both histories, housekeeping check) extended. `playbook/tokens.md` gained habits 8 to 14. `playbook/README.md`: model roles corrected (Fable orchestrates, Opus builds, Sonnet for look-ups, Haiku for bulk reading). `AGENTS.md`: four lines on roles, testing on request, sizing the process, and asking before stopping a process.
- `playbook/ui-effects/` extended with a product demo of my software studio: 12 catalogue entries (94 in all), a recipe for a row that sorts into a chart, 7 ideas (113) and 6 techniques (82). Read from source and test notes; nobody watched the demo while writing.
- Terminal efficiency rules added to `playbook/tokens.md` (12 rules on listing, searching, file, log, test and Git output), with a one-line pointer in `AGENTS.md`.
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
