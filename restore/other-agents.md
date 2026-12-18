# Using this repo with other AI agents

| Agent | How it picks up this repo | Extras worth installing |
|---|---|---|
| **Claude Code** | Reads `CLAUDE.md` when run inside the repo | `./scripts/install.sh` adds rtk, caveman, ponytail and the knowledge-graph plugin |
| **Codex (OpenAI)** | Reads `AGENTS.md` | `rtk init -g --codex` · `codex plugin marketplace add DietrichGebert/ponytail && codex plugin add ponytail@ponytail` |
| **Google Antigravity** (`agy`, IDE) | Point it at `AGENTS.md`; settings to copy: `inventory/captured/mac/antigravity-config.json` | `rtk init --agent antigravity` · `agy plugin install https://github.com/DietrichGebert/ponytail` |
| **Gemini CLI** | Reads `GEMINI.md` by default; add `"context": {"fileName": ["AGENTS.md", "GEMINI.md"]}` to `~/.gemini/settings.json`, or copy `AGENTS.md` to `GEMINI.md` | `rtk init -g --gemini` · `gemini extensions install https://github.com/JuliusBrussee/caveman` |
| **GitHub Copilot CLI** | Reads `AGENTS.md` | `copilot plugin marketplace add DietrichGebert/ponytail && copilot plugin install ponytail@ponytail` |
| **Cursor** | Reads `AGENTS.md` | `rtk init -g --agent cursor` |
| **ChatGPT, Gemini app, other chat assistants** | Upload `AGENTS.md` and the context files of the project you need to its project or knowledge area, and put "Follow AGENTS.md" in its custom instructions | ponytail also installs in the ChatGPT app: Settings › Plugins › Add plugin marketplace › `DietrichGebert/ponytail` |

**Superpowers** also exists for other agents: Cursor `/add-plugin superpowers` · Gemini CLI `gemini extensions install https://github.com/obra/superpowers` · Antigravity `agy plugin install https://github.com/obra/superpowers`.

**Goldfish** works with any agent that supports MCP: point it at `/Applications/Goldfish.app/Contents/MacOS/goldfish-mcp` (stdio), as in `inventory/captured/mac/gemini-settings.json`. Agents that can read skills can also use `~/.agents/skills/goldfish/SKILL.md`.

Check the install commands against each tool's README before running them; these tools change often.

**knowledge-graph** (this repo's plugin) works with any agent. Copy `plugins/knowledge-graph/skills/knowledge-graph/templates/` into `<repo>/KnowledgeGraph/`, then tell the agent: *"Follow the setup steps in plugins/knowledge-graph/skills/knowledge-graph/SKILL.md for this repo."*
