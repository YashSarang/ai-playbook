# Things to avoid (each one learned the hard way)

| What happened | Rule now |
|---|---|
| Worried the agent was making up numbers or data | Every assumed or secondary-sourced value goes in an **assumption register**, marked to be reviewed. "Don't make up data" goes in `AGENTS.md` |
| Commands given for the server failed on a wrong relative path | Commands must name the directory they run from, plus a line that verifies the result |
| Auto-submit script hit the cluster's job-submit limit | Check scheduler limits before automating submissions |
| GPU libraries didn't load on the cluster | Verify the environment before planning around a GPU |
| "Will this break the job that's running?" | The agent states its effect on running work **before** acting |
| Results contradicted the published literature | Ask the agent to reconcile against sources, not just report numbers |
| Hit the usage limit mid-task | Hand-off plan ready, second account, reminder before reset ([tokens.md](tokens.md)) |
| Session crashed or lost context mid-run | Keep state in files (knowledge graph Active state), not in the chat |
| Plugin install failed (missing dependency or marketplace) | Install from the inventory's exact commands. Node is needed for several plugin hooks |
| Denied Terminal file access by mistake | macOS: System Settings › Privacy & Security › Files and Folders / Full Disk Access |
| A password sat in plain text in a repo "for now" | Never, not even temporarily. Use a password manager or an env var outside the repo, and rotate anything that was committed |
| A key was hidden in an MCP connector URL and got committed | `scripts/redact.py` scans for keys in URLs; a pre-commit hook runs it |
| Installed lots of plugins and skills, used few | Review the inventory every few months and remove what never fires: each one costs context |
