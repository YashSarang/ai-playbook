# Inventory: everything in my AI setup

Last full review: **18 December 2026**, from `capture.sh` on my Mac (macOS 27.3, Apple silicon) and both Claude accounts. Raw data: `inventory/captured/mac/` and `claude/captured/`.

Keep this current: follow `SETUP-AGENT.md` in update mode after you install or change anything.

## 0. Worth fixing

| Issue | Why it matters | Fix |
|---|---|---|
| **Node isn't installed** | ponytail's hooks run on Node; without it every hook call errors (harmlessly, but noisily) | `brew install node` (in `machine/Brewfile`) |
| **git-lfs isn't installed** | `~/.gitconfig` sets the LFS filter as *required*, so cloning a repo that uses LFS fails | `brew install git-lfs && git lfs install` |
| **Rotate the Scraper MCP key** | Its connector URL contained a key that was pushed in the old private repo's history | Regenerate it in Scraper MCP. The public repo starts from fresh history |
| **Unused connectors needing sign-in** | They show in every Claude Code session as "needs authentication" and cost context | Sign in to the ones you use; remove the rest |
| **context7 needs sign-in** | The plugin is on, but its MCP server can't fetch docs until you authenticate | `/mcp` in Claude Code › context7 › authenticate |
| **linkedin MCP fails to connect** | "Connection closed" on start | Check `uvx mcp-server-linkedin` runs by hand, or remove it |
| Duplicate `PATH` line in `~/.zshrc` | `~/.local/bin` is added twice (codebase-memory-mcp installer) | Delete one of the two lines |
| Many installed skills never fire | Each one costs context in every session | Review this list every few months ([playbook/avoid.md](../playbook/avoid.md)) |

## 1. Claude accounts (claude.ai, web and desktop)

Two accounts with the same setup ([`restore/claude-account.md`](../restore/claude-account.md)): **personal**, and a **member seat on a Team org** (some steps need the admin there). I use both on the same work to spread the usage limits.

**My own plugins** (this repo's marketplace `ai-playbook`)
| Plugin | What it does |
|---|---|
| knowledge-graph 1.0.0 | Sets up and maintains a `KnowledgeGraph/` context cache in any repo, plus token-efficiency rules (`plugins/knowledge-graph/`) |

Work-project context (NitiCover) lives in its own private repo with its own plugin marketplace.

**Catalogue plugins** (also sync into Claude Code and Cowork when signed in)
| Plugin | Version | Source |
|---|---|---|
| Superpowers: coding workflow (brainstorming, plans, TDD, debugging, code review, worktrees, verification) | 7.1.0 | Jesse Vincent (obra), MIT. Claude Code: `superpowers@claude-plugins-official` |
| Feature Dev: `/feature-dev` with code-explorer, code-architect, code-reviewer agents | 1.0.1 | Anthropic. Claude Code: `feature-dev@claude-plugins-official` |
| Productivity | 1.3.1 | Anthropic |
| Operations | 1.3.0 | Anthropic |
| Founder: 14 founder skills (validate idea, pricing, pitch deck, fundraising…) | 2.5.1 | Emotix, MIT |

**Built-in skills switched on**: docs, google-workspace, xlsx, pptx, pdf, docx, deep-research, skill-creator, import-memory, morning, computer-use, chrome-browser, built-in-browser.

**Connectors**
| State | Connectors |
|---|---|
| Connected (both accounts) | Notion, Gmail, Google Calendar, Drive, Docs, Sheets, Slides, Meetings, plus built-in Claude Docs and Claude Data |
| Connected on one account | Figma (Team), Canva, ProductHunt, Scraper MCP, numlookupapi (personal) |
| Added, not signed in | Granola, Asana, Atlassian, Box, HubSpot, Intercom, Linear, monday.com, Slack, Wispr Flow, Metricool, Leadconnectorhq, Pumpgtm, Sloosh |

**Team org restrictions seen**: Claude Code Remote Control is disabled by org policy.

**Settings**: preferred browser **built-in**; memory off.

**Claude desktop app** (`claude/captured/claude_desktop_config.json`): Cowork files folder `~/Claude`, browser tools on, preferred browser built-in, web search on, scheduled tasks on (Cowork and Code).

## 2. Claude Code (terminal) — v2.1.352

**Settings** (`claude/captured/settings.json`; `scripts/merge-settings.py` restores them):
model `opus` · permissions `auto` · theme dark · auto-compact window 1M per model, capped by `env.CLAUDE_CODE_AUTO_COMPACT_WINDOW=400000` · `env.CLAUDE_CODE_SUBAGENT_MODEL=opus` · caveman off for subagents (`env.CAVEMAN_SUBAGENT_MATCHER`) · status line `claude/statusline.sh` · push notifications on · ponytail options `ledger: true, sendNames: true`.

**Plugins**
| Plugin | Version | State | What it does |
|---|---|---|---|
| caveman@caveman | 5.1.0 | on | Terse answers, ~65–75% fewer output tokens (JuliusBrussee/caveman) |
| ponytail@ponytail | 5.4.0 | on | Simplest code that works; needs `node` (DietrichGebert/ponytail) |
| context7@claude-plugins-official | — | **off** | Up-to-date library docs via MCP (needs sign-in). Unused in 15 days of logs, 2026-12-27 |
| frontend-design@claude-plugins-official | 1.1.1 | on | Distinctive UI design guidance |
| skill-creator@claude-plugins-official | — | on | Create and test skills |
| claude-md-management@claude-plugins-official | 1.0.0 | on | Keep CLAUDE.md files tidy |
| code-review@claude-plugins-official | 1.0.1 | on | Code review command |
| code-simplifier@claude-plugins-official | 1.0.0 | on | Simplify code after changes |
| github@claude-plugins-official | — | **off** | GitHub MCP |
| playwright@claude-plugins-official | — | **off** | Browser automation MCP |
| knowledge-graph@ai-playbook | 1.0.0 | to install | My plugin, from this repo (`install.sh` adds it) |

Marketplaces: claude-plugins-official, caveman, ponytail, plus this repo (`ai-playbook`). Built-in Claude Code plugins are managed by Claude itself.

**Hooks** (re-created by their installers; not restored by hand)
| Hook | From |
|---|---|
| PreToolUse Bash, Read → `rtk hook claude` | `rtk init -g --agent claude` |
| codebase-memory-mcp hooks (PreToolUse, PostToolUse, SessionStart, SubagentStart) | Removed 2026-12-27: no project was indexed. Its installer adds them again |

**Memory files**: `~/.claude/CLAUDE.md` holds `@RTK.md` and a five-line "My rules" block that outranks plugins and skills. `RTK.md` is my own wording (output is condensed; `rtk bypass <cmd>` for exact output; empty output is not "no difference"); `install.sh` puts it back after `rtk init`. The synced claude.ai plugin `superpowers` is off (`"superpowers@synced": false`).

**MCP servers (user scope)**
| Server | Type | Re-install |
|---|---|---|
| goldfish | stdio, `/Applications/Goldfish.app/Contents/MacOS/goldfish-mcp` | Install the Goldfish app |
| codebase-memory-mcp | stdio, `~/.local/bin/codebase-memory-mcp` (v0.13.0) | Its installer (in `install.sh`) |
| linkedin | stdio, `uvx --with "fastmcp<4" mcp-server-linkedin@latest`, env `UV_HTTP_TIMEOUT` (value redacted; 300 is a safe default) | `install.sh` |
| swiggy-dineout, swiggy-food, swiggy-instamart, swiggy-scenes | HTTP, `https://mcp.swiggy.com/{dineout,food,im,scenes}` | `install.sh`, then sign in with `/mcp` |
| firecrawl | HTTP, `https://mcp.firecrawl.dev/v2/mcp` | `install.sh`, then sign in |

**Skills from others** (names in `claude/captured/skills-list.txt`; not copied here, install from source)
| Skill | Source / install |
|---|---|
| prompt-master 1.8.0 | `git clone https://github.com/nidhinjs/prompt-master.git ~/.claude/skills/prompt-master` (MIT; `install.sh` does it) |
| codebase-memory | codebase-memory-mcp installer |
| goldfish | Goldfish app |
| cardboard | Edits Cardboard video projects with the `cb` CLI; comes with the Cardboard app |
| knowledge-capture, meeting-intelligence, research-documentation, spec-to-implementation | Notion's skills for Claude (work with the Notion connector) |
| remotion-motion-graphics | Remotion motion-graphics videos (source not recorded) |

**Agents** (`claude/captured/agents-list.txt`): codebase-memory, codebase-memory-scout, codebase-memory-auditor, all from the codebase-memory-mcp installer.

**Built into Claude Code / desktop** (nothing to install): claude-artifacts (publish pages), Claude Docs, easel charts, computer use, built-in browser.

Not stored here: `~/.claude/skills/synced/` holds copies of claude.ai skills and plugins that Claude downloads again on sign-in.


## 3. Other AI agents and apps

| Item | Details |
|---|---|
| Google Antigravity CLI (`agy`); IDE used as an editor and a free second opinion next to Claude Code | v1.5.31, `~/.gemini/bin/agy`, auto-updates. Settings: auto-execute, terminal sandbox on, ask before files outside the workspace, permission preset auto, swarm plugin on (`inventory/captured/mac/antigravity-config.json`) |
| Antigravity IDE | Extension `tomoki1207.pdf` 1.2.2 |
| Gemini CLI config | `~/.gemini/settings.json` registers goldfish |
| GitHub Copilot CLI | Installed; rarely used; no custom config |
| Goldfish | Local memory of screen activity; MCP on port 3333 for Claude Code, Claude Desktop, Gemini CLI. Morning brief 09:45, evening wrap 16:45, capture always on, redaction on (`goldfish-config.toml`) |
| Claude Duet | Claude's proactive email and calendar agent (desktop app) |
| Granola | AI meeting notes (installed; not part of my recommended setup) |
| Wispr Flow | Voice dictation for long prompts (also has a claude.ai connector, not signed in) |
| Vorssaint | Menu-bar view of Claude Code, Codex and Copilot usage limits |
| `~/.agents/skills/` | Shared skills folder (goldfish) |

## 4. Mac and developer tools

| Item | Details | Re-install |
|---|---|---|
| Homebrew 7.0.21 | rtk, gh | `install.sh` |
| rtk 1.3.0 | Rust Token Killer. `cargo install rtk` is a different tool | `brew install rtk` |
| uv 0.13.15 | Pythons 3.10.22, 3.13.18, 3.15.3 (system Python is 3.9.6); no uv tools | `curl -LsSf https://astral.sh/uv/install.sh \| sh` |
| bun 1.4.5 | No global packages | `curl -fsSL https://bun.sh/install \| bash` |
| git 2.54 (Apple), gh 2.108 | LFS filter set but git-lfs missing; identity set per machine by `install.sh` | `machine/dotfiles/gitconfig` |
| Shell | `~/.zshrc`: PATH for `~/.local/bin` and bun. `~/.zprofile`: Homebrew shellenv | `machine/dotfiles/` |
| Apps | Claude, Claude Duet, Goldfish, Granola, Wispr Flow, Vorssaint, Antigravity IDE, GitHub Desktop, Chrome, Obsidian, OpenVPN Connect, AnyDesk, Discord (full list: `inventory/captured/mac/apps.txt`) | Brew casks in `machine/Brewfile`; the rest by hand (`install.sh` lists them) |

## 5. Work access (no details here)

SSH keys, server hostnames and usernames, VPN profiles: kept in the password manager, never in this public repo. On a new device, make a new SSH key and add it to each server.
