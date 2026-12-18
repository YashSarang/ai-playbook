# Claude profile preferences

Paste the text below into claude.ai › Settings › Profile ("What personal preferences should Claude consider in responses?") on **both** accounts. It's the same as the "How I like to work" section of `AGENTS.md`: keep the two in sync.

```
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
```
