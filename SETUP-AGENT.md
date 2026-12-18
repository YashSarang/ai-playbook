# SETUP-AGENT.md: instructions for the AI agent doing my setup

You are an AI agent (Claude, Codex, Antigravity, Gemini, Copilot or another) asked to set up or update Yash's AI environment from this repository (`ai-playbook`, public). Follow these steps in order. This file is written for you, the agent.

## Ground rules

- **This repo is public. Never put secrets or personal data in it**: API keys, tokens, passwords, SSH keys, VPN profiles, client data, home-folder paths, emails, server hostnames, project context. Before any commit run `python3 scripts/redact.py scan .` (the pre-commit hook does too). If it flags anything, fix it before you commit.
- **Ask before anything you can't undo**: deleting, overwriting a config that's already there, uninstalling, or pushing to a branch other than `main`.
- **Sign-ins are Yash's.** When a step needs a login, OAuth or a password, stop, tell Yash exactly what to click, and wait.
- **Don't guess install commands.** Use the ones in `inventory/INVENTORY.md`. If one fails, check the tool's official README and fix the inventory.
- Keep messages short. Report at the end in one list: done / needs Yash / failed.

## Step 1: Work out where you are

Decide which of these you are, because it sets what you can do:

| You are | You can | Do |
|---|---|---|
| **A** Claude chat (claude.ai / desktop / mobile) with no shell on the Mac | Read this repo, use connectors, guide clicks | Step 2A, then Step 4 |
| **B** An agent with a shell on Yash's Mac, Linux box or Windows PC (Claude Code, Codex, Antigravity, Copilot CLI) | Run commands, edit files, git | Ask which mode below, then Step 2B or Step 3, then Step 4 |
| **C** A chat assistant without plugins (ChatGPT, Gemini app) | Read files Yash uploads | Read `AGENTS.md` and `playbook/`, and follow them. Ignore the rest of this file |

**Mode:** if Yash didn't say, ask one question: *"Restore (new account, device or agent) or Update (record what changed on this machine)?"*

## Step 2A: Restore a Claude account (chat, no shell)

1. Follow `restore/claude-account.md` step by step. Ask which account (personal, or the Team org seat, where admin steps go into one request to the admin). For each step, check whether it's already done (use `ListPlugins`, `ListSkills`, `ListConnectors` or similar tools if you have them) and list for Yash only the steps that are left, as a numbered checklist with exact menu paths.
2. Compare what the account has with section 1 of `inventory/INVENTORY.md`. List anything missing.
3. If Yash wants a device set up too, tell Yash to open this repo in Claude Code on it and say "follow SETUP-AGENT.md, restore".

## Step 2B: Restore a device or agent (shell on Mac, Linux or Windows)

1. Confirm the repo is cloned: `git -C ~/ai-playbook status`. If not: `git clone https://github.com/YashSarang/ai-playbook.git ~/ai-playbook`.
2. Follow `restore/mac.md`, `restore/linux.md` or `restore/windows.md`. Run `./scripts/install.sh` (Mac/Linux; add `--no-sudo` on shared servers) or `scripts\install.ps1` (Windows). It asks before each step. If you can't answer prompts, use `--yes` / `-Yes`, but only after you tell Yash what it will install: system packages (Homebrew/apt/winget), Claude Code, uv, bun, rtk, plugins, codebase-memory-mcp and MCP servers.
3. **Settings:** `install.sh` runs `scripts/merge-settings.py`, which adds missing Claude Code settings (model, permissions, theme, auto-compact window, plugin options) without changing existing ones. Check its output. Ask Yash for any value it reports as redacted. Hooks come back from rtk and codebase-memory-mcp, not from the file.
4. **If you are not Claude Code**, also set up your own agent from `agents/using-with-other-agents.md` (your instructions file, rtk hook, plugins that support you, Goldfish MCP).
5. Verify, and report each result:
   - `claude --version` · `claude plugin list` (compare with section 2 of the inventory; superpowers and feature-dev arrive from the claude.ai account; knowledge-graph@ai-playbook comes from this repo)
   - `claude mcp list` (compare with the MCP table in section 2), `node --version`, `git lfs version`
   - `rtk gain` shows stats (not "command not found")
   - `claude mcp list` shows goldfish once the Goldfish app is installed
   - `uv --version`, `bun --version`, `git lfs version`
6. Give Yash the manual checklist the installer prints at the end (apps, account steps, secrets), with what's left.
7. Then go to Step 3 so the repo records this machine.

## Step 3: Update the repo from this machine (shell on Mac or Linux)

1. `cd ~/ai-playbook && git pull`
2. Run `./scripts/capture.sh`.
3. Read `git status` and `git diff`. Never copy third-party skills or agents into the repo: list them in the inventory with their source and install command. For every new or removed item (plugin, MCP server, brew package, app, skill, hook, setting):
   - add, change or remove its row in `inventory/INVENTORY.md`, using the same format: what it does in one line, and the exact reinstall command (from its official README);
   - if it needs installing on a new machine, add it to `scripts/install.sh` (and `scripts/install.ps1` if it runs on Windows) in the matching section, skipped when already present. For Homebrew, compare the snapshot `inventory/captured/mac/Brewfile` with the curated `machine/Brewfile` and add what's missing to the curated one, with a comment saying what it's for;
   - if it fixes or adds a problem, update section 0 "Worth fixing";
   - if it changes how a new Claude account is set up, update `restore/claude-account.md`;
   - if it changes how Yash works (a new workflow, tool-per-job, lesson), update `playbook/`.
4. If Yash created or changed one of Yash's own skills, put it in `plugins/` (one plugin per topic, `skills/<name>/SKILL.md`), list it in `.claude-plugin/marketplace.json`, raise the version in both `plugin.json` and `marketplace.json`, and run `claude plugin validate .`.
5. Add a dated entry to `CHANGELOG.md`: what changed, in one line each.
6. Run `python3 scripts/redact.py scan .` and look over the diff for personal data that doesn't belong (for example client names or private file contents). Also look for keys inside URLs (a long random string at the end of an address), personal names of other people, hostnames and usernames; the scan catches most, not all.
7. Commit and push:
   ```bash
   git add -A
   git commit -m "Update: <short summary>"
   git push
   ```
   If the push fails for lack of access, tell Yash to run `gh auth login` and give the exact command to push.

## Step 4: Finish

Reply with three short lists: **Done**, **Needs you** (with exact clicks or commands), **Failed** (with the error and the fix you'd suggest). Don't repeat the contents of files.

## Where things are

| Need | File |
|---|---|
| Everything installed, with reinstall commands | `inventory/INVENTORY.md` |
| How Yash wants agents to work | `AGENTS.md` |
| New Claude account steps | `restore/claude-account.md` |
| How Yash works with AI | `playbook/` |
| Devices | `restore/mac.md`, `restore/linux.md`, `restore/windows.md` |
| Other agents | `restore/other-agents.md` |
| Project context | each project's own private repo (not here) |
| Scripts | `scripts/install.sh`, `scripts/install.ps1`, `scripts/capture.sh`, `scripts/redact.py`, `scripts/merge-settings.py` |
| Homebrew list for a new Mac | `machine/Brewfile` (curated) |
