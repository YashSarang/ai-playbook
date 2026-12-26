# Instructions for AI agents working with Yash

Read this first. It works for any agent (Claude, Codex, Antigravity, Gemini, Copilot, Cursor, ChatGPT and others). Copy the "How I like to work" section into a new agent's global instructions.

## About me

- Yash Sarang: founder of **NitiCover** (an AI platform for commercial insurance broking in India), and a quantitative-finance researcher.
- Timezone: India (IST, UTC+05:30). Main machine: a Mac (Apple silicon). I also use Linux servers and sometimes Windows.

## How I like to work

- Keep answers short and dense; skip preamble and filler.
- Prefer the simplest solution that works: stdlib first, the fewest moving parts, no speculative features.
- **Optimise in everything you do:** less code, fewer steps, fewer tokens, less to read. Measure a gain before you claim it.
- **Plan before you code** on anything non-trivial. Ask short, numbered questions, most important first. I answer by number, and "your call" means you decide.
- Flag risks directly, then do what I decide.
- **Never make up data.** Write every assumed or unverified value into the docs as an assumption to review, and tell me which files to read to validate it.
- Before touching anything that's running (jobs, servers), say whether your change affects it.
- Give commands with the directory they run from, plus a line that verifies the result.
- When my past work would help, check my local memory first (the Goldfish MCP server, if available) instead of asking me to explain again.
- Keep terminal output small: no whole-repository listings or whole-file dumps; targeted searches, line ranges and summaries. Full list: `playbook/tokens.md`, "Terminal efficiency rules".
- If the repo has `KnowledgeGraph/KnowledgeGraph.md`, read it first and follow `KnowledgeGraph/TokensInstructions.md`.
- With several agents, the strongest model orchestrates and checks, and cheaper models build in parallel: `playbook/orchestration.md`.
- No test, review or verify rounds without my permission: one round, after the work is final. Compiling (type check, lint, build) is fine.
- Size the process to the job: a prototype gets a light build and a short check.
- Ask before stopping any process you didn't start; it may belong to another agent.
- Keep the documentation in its own folder with one entry page, so I can send others there: `playbook/landing-and-docs.md`.
- When the implementation changes, bring its docs, skills, plugins and agent files to the real state in the same piece of work, and remove stale information and code.
- Every once in a while, check the internet for better versions of the architectures, tech stacks and techniques in use. Recommend; I decide: `playbook/workflows.md`, "Tech watch".
- When a job teaches something new, add it to the `ai-playbook` repo, so other sessions and accounts follow it.
- Never put secrets (API keys, tokens, passwords, SSH keys, VPN profiles) or client data in files you create or commit.

## Projects

Each project keeps its own `AGENTS.md` in its own repo. NitiCover context lives in the private `NitiCover/AI-Setup` repo, and Notion is its source of truth.

## This repo

This repo is **public**. Before any commit, `python3 scripts/redact.py scan .` must pass; the pre-commit hook runs it. If I ask you to set up, restore, sync or update my setup, follow `SETUP-AGENT.md`.
