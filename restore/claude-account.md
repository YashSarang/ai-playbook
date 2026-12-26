# Setting up a Claude account

I keep the **same setup on two accounts**: a personal one and a member seat on a Team org. Do this on claude.ai (web or desktop) while signed in to the account. It takes about 15 minutes.

## 1. Connectors (claude.ai › Settings › Connectors, or Plugins)

**Used:** Notion, Gmail, Google Calendar, Drive, Docs, Sheets, Slides, Figma, Meetings, GitHub (lets Claude read private repos).
**Optional:** Canva, Granola, Scraper MCP, ProductHunt, numlookupapi.
**Don't add connectors you won't sign in to.** Every one shows up in Claude Code as "needs authentication" and costs context.

## 2. Plugins

- **This repo's marketplace:** Plugins › Add › Add marketplace › `YashSarang/ai-playbook` › install **knowledge-graph**.
- **Catalogue:** Superpowers (obra), Feature Dev (Anthropic), Productivity (Anthropic), Operations (Anthropic), Founder (Emotix).
- **Work-project context** lives in that project's own private repo (e.g. the company's `AI-Setup` repo). Add it as a marketplace in the same way.

## 3. Built-in skills (Plugins › Your plugins › Skills)

Turn on: docs, google-workspace, xlsx, pptx, pdf, docx, deep-research, skill-creator, import-memory, morning, computer-use, chrome-browser, built-in-browser.

## 4. Settings

- Preferred browser: **built-in**.
- Profile preferences: paste from [`../claude/profile-preferences.md`](../claude/profile-preferences.md). Paste again on **both** accounts whenever that file changes: nothing syncs it.
- Memory: optional. My long-term memory is Goldfish plus the repos.

## 5. Projects

Create one project per piece of work and sync its repo (or upload its `AGENTS.md` and context files).

## 6. Claude desktop (Mac/Windows)

Install, sign in, then: Cowork folder `~/Claude`, browser tools on, preferred browser built-in, scheduled tasks on (Cowork and Code). Install Goldfish so its MCP server is available to Claude Desktop.

## Team / Enterprise org, member seat

An admin controls part of the setup. Check what's allowed first, then **send the admin one request** listing everything you need:

| Need | Ask the admin to |
|---|---|
| Connectors above | Enable them for the org (in the org's admin settings) |
| Plugin marketplaces (`YashSarang/ai-playbook`, catalogue plugins) | Allow GitHub marketplaces / add them to the org allowlist |
| Claude Code **Remote Control** | Enable it. It was off in my org ("Remote Control is disabled by your organization's policy") |
| Claude Code on the web / scheduled tasks | Enable them if they're off |
| Usage limits | Move you to a higher-usage seat if you hit the weekly limit often |

Everything else (profile preferences, projects, built-in skills, Claude Code plugins at user scope) you can do yourself.

**Switching accounts in Claude Code:** `/login` signs in with the other account; plugins, MCP servers and hooks at user scope stay. Connectors come from whichever account is signed in.

## Not carried over

Chat history, artifacts (download and re-publish them), scheduled tasks (create them again), and memory.
