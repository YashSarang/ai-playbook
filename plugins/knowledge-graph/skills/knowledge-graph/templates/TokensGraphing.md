# Maintaining the knowledge graph

`KnowledgeGraph/` is a persistent context cache. Agents read these small curated files instead of re-reading large source files.

```
KnowledgeGraph/
├── KnowledgeGraph.md      ← protocol, architecture, active state (under 200 lines)
├── TokensInstructions.md  ← how to run efficient sessions
├── TokensGraphing.md      ← how to maintain this folder (this file)
└── graph/*.json           ← structured facts, one file per domain
```

## When to update

| Event | Update |
|---|---|
| New module, script or service | the matching `graph/*.json`, plus the architecture map |
| Job finished or results came back | the domain file, plus Active state |
| Non-obvious bug or trap found | `decisions-and-gotchas.json` |
| Decision made or reversed | `decisions-and-gotchas.json` (one line, with a pointer) |
| Dependency added or removed | `build-and-config.json` |
| Files moved, added or deleted | architecture map, `token-cost-map.json`, root README |
| **Every session end** | Active state in `KnowledgeGraph.md` |

Don't update the graph for work in progress, for details a short source file already shows, or for result numbers (link the results file instead).

## How
Ask in the session, for example: *"Update graph/build-and-config.json: deploy now uses X."* Or edit the files by hand. Check JSON with `python3 -m json.tool graph/<file>.json`.

## Health check (start of each work block)
1. Does the architecture map match the tree?
2. Is Active state current?
3. Has any decision been reversed?
4. Do all paths in `graph/*.json` still exist?
5. Are the token estimates still right (`wc -c file / 4`)?

A stale graph misleads agents, so fix it before starting work.

**Golden rule:** if you had to explain something to the agent that it didn't already know, add it to the graph.
