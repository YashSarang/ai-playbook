# New Linux machine

```bash
git clone https://github.com/YashSarang/ai-playbook.git ~/ai-playbook
cd ~/ai-playbook && ./scripts/install.sh            # asks about sudo
./scripts/install.sh --no-sudo                      # shared server: user-local only
```

| Box | What you get |
|---|---|
| **Shared server, no sudo** (university cluster, someone else's machine) | Everything in `~/.local`: Claude Code, uv, bun, plugins, MCP servers, settings. If `node` is missing, install it with nvm (ponytail's hooks need it). Skip Goldfish and GUI apps |
| **Own VM, with sudo** | Plus apt/dnf packages: git, git-lfs, python3, nodejs, gh |
| **Desktop Linux** | As above, plus Antigravity / VS Code / Cursor from their sites. Claude desktop isn't on Linux: use claude.ai in the browser |

On a server:
- **Make a new SSH key for every device** and add it to the server. Never copy private keys between machines.
- Keep long jobs under the scheduler (SLURM) or `tmux`, not in a Claude Code foreground shell. See [the remote compute loop](../playbook/workflows.md#2-remote-compute-loop-gpu-cluster--server).
- Turn off MCP servers that need a browser sign-in if you can't do the OAuth flow there (`/mcp` › disable).
- Remote Control (driving the session from another device) can be switched off by a Team org's policy. Use the personal account, or ask the admin.
