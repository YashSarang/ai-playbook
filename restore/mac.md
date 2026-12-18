# New Mac

```bash
git clone https://github.com/YashSarang/ai-playbook.git ~/ai-playbook
cd ~/ai-playbook && ./scripts/install.sh
```

The script asks before each step:
- Xcode tools and Homebrew, then `machine/Brewfile` (rtk, node, git-lfs, gh and apps)
- git identity
- Claude Code, uv and bun
- the rtk hook
- Claude Code plugins, codebase-memory-mcp and MCP servers
- third-party skills
- settings merge (`scripts/merge-settings.py` adds what's missing and never overwrites)
- pre-commit secret scan

Then by hand:
1. `gh auth login`
2. The Claude account steps: [claude-account.md](claude-account.md), for both accounts.
3. Install the apps that aren't in the Brewfile: Goldfish, Wispr Flow, Vorssaint, Claude Duet, Antigravity. Goldfish brings back its MCP server and skill.
4. In Claude Code, `/mcp` to sign in to context7, Firecrawl and Swiggy.
5. Check: `rtk gain`, `claude plugin list`, `claude mcp list`.

Mac-only details: the Claude desktop Cowork folder is `~/Claude`. If Terminal loses file access, re-enable it in System Settings › Privacy & Security.
