# Instructions for AI agents working with Yash

Read this first. It works for any agent (Claude, Codex, Antigravity, Gemini, Copilot, Cursor, ChatGPT and others). Copy the "How I like to work" section into a new agent's global instructions.

## About me

- Yash Sarang: founder of **NitiCover** (an AI platform for commercial insurance broking in India), and a quantitative-finance researcher.
- Timezone: India (IST, UTC+05:30). Main machine: a Mac (Apple silicon). I also use Linux servers and sometimes Windows.

## How I like to work

- Keep answers short and dense; skip preamble and filler.
- Prefer the simplest solution that works: stdlib first, the fewest moving parts, no speculative features.
- **Plan before you code** on anything non-trivial. Ask short, numbered questions, most important first. I answer by number, and "your call" means you decide.
- Flag risks directly, then do what I decide.
- **Never make up data.** Write every assumed or unverified value into the docs as an assumption to review, and tell me which files to read to validate it.
- Before touching anything that's running (jobs, servers), say whether your change affects it.
- Give commands with the directory they run from, plus a line that verifies the result.
- When my past work would help, check my local memory first (the Goldfish MCP server, if available) instead of asking me to explain again.
- If the repo has `KnowledgeGraph/KnowledgeGraph.md`, read it first and follow `KnowledgeGraph/TokensInstructions.md`.
- Never put secrets (API keys, tokens, passwords, SSH keys, VPN profiles) or client data in files you create or commit.

## Projects

Each project keeps its own `AGENTS.md` in its own repo. NitiCover context lives in the private `NitiCover/AI-Setup` repo, and Notion is its source of truth.

## This repo

This repo is **public**. Before any commit, `python3 scripts/redact.py scan .` must pass; the pre-commit hook runs it. If I ask you to set up, restore, sync or update my setup, follow `SETUP-AGENT.md`.
