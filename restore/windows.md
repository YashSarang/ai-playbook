# New Windows PC

In PowerShell:

```powershell
winget install --id Git.Git -e
git clone https://github.com/YashSarang/ai-playbook.git $HOME\ai-playbook
cd $HOME\ai-playbook
powershell -ExecutionPolicy Bypass -File scripts\install.ps1
```

It installs these through winget, then sets up Claude Code, uv, bun, plugins, MCP servers and settings, the same as on the Mac:
- Git (with LFS)
- GitHub CLI
- Node LTS
- GitHub Desktop

Differences from the Mac:
- **rtk** and **codebase-memory-mcp**: follow their READMEs for Windows. Or run Claude Code inside **WSL** (Ubuntu) and use [linux.md](linux.md), which gives you the full setup.
- **Goldfish** and **Vorssaint** are Mac apps. Skip them unless a Windows build exists.
- Install Claude desktop, Antigravity and Wispr Flow from their websites.
- Paths: `~/.claude` is `%USERPROFILE%\.claude`.

Then do the Claude account steps in [claude-account.md](claude-account.md), and run `/mcp` in Claude Code to sign in.
