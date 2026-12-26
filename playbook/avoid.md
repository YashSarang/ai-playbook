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
| Automatic testing burned tokens for no good reason. On one small demo, testing and fixing used about 2.8 million subagent tokens | No testing before I say yes. Then one round on the final work and one fix pass ([orchestration.md](orchestration.md)) |
| I asked for a small prototype and got the full multi-agent procedure | Size the process to the deliverable. The full procedure is for work that ships to clients or the public |
| I wanted a clickable demo with hardcoded screens. The agent proposed a real stack, and a trial build had already downloaded 1 GB | Ask first: real or mocked data, which screens, who will see it? When scope shrinks, stop the affected agent and delete what it downloaded |
| Eleven strongest-model agents at once emptied the five-hour usage window in about four hours, three times in one day | At most two strongest-model agents at a time; cheaper models do the rest. Set the model on every subagent call, or it inherits the costly one ([orchestration.md](orchestration.md)) |
| Six waiting loops ran for about 38 hours and could never end: their `pgrep -f` pattern matched the loops themselves | Wait on a process id, or a pattern that cannot match itself, always with a time limit ([workflows.md](workflows.md#2-remote-compute-loop-gpu-cluster--server)) |
| Agents waiting for a job missed its end: the connection dropped or the watcher hung | Note the job number and check the queue yourself. Look for dead loops once a day |
| A background simulation still used 1.4 cores and 2 GB of memory after its case had been replaced and its output deleted | Note the process id of every background job. Stop a case's old run before replacing it |
| Headless-browser tests left more than 1,200 browser profile folders, about 40 GB | Every script that opens a browser deletes its profile on exit. Check the temporary folder after a test round |
| A process that looks dead may belong to another agent | Report it and ask me before turning anything off. Agents stop only what they started ([workflows.md](workflows.md#11-housekeeping-check)) |
| Signed commits showed "Unverified" on GitHub: the SSH key was registered for authentication only | Add the same public key a second time, as a **Signing Key**. `gh api repos/<owner>/<repo>/commits/<sha> --jq .commit.verification.reason` must print `valid` |
| Condensed git output hid merge commits, and condensing can also alter digits | When a result looks wrong, run the raw command (`rtk bypass <cmd>`) |
| A site carried invented testimonials, numbers and team members | Every public claim needs a source I confirm. Unknowns go to a future-scope file, not onto the page ([workflows.md](workflows.md#8-site-redesign)) |
| A sole proprietorship was shown as a private limited company | Check the legal form of a business before printing its name |
| Client documents sat inside a product repository | Keep them in one named folder of a private repo. Before every commit, search the rest for the client's name, phone numbers, emails and prices |
| A new effect was checked on the home page only. It was invisible on two inner pages | After changing a shared layout, open every page type |
| A hero section passed on a desktop browser and looked wrong on a phone | Check at a real phone height (390x664), and say what desktop Chrome cannot show |
| zsh passed an unquoted variable as one argument, and an API call returned 404 | zsh does not split unquoted variables into words. Pass each value separately |
| `--include=*.tsx` failed in zsh with "no matches found" | Quote every glob in an option: `--include='*.tsx'` |
| A price file held no company that had died before 2014, and listed 15 companies twice. Both faults surfaced only after results existed | Write the data check before the first run: coverage, start and end dates, faulty rows, duplicates ([research-rigour.md](research-rigour.md)) |
| A specification was edited to follow the code, and a numerical fault became a rule | A reviewer reads the specification as it stood before and judges each change on its merits ([research-rigour.md](research-rigour.md)) |
| A new unique index passed on an empty database and failed on duplicate rows. Live, it would have blocked every later deploy | Rehearse the upgrade on a throwaway database with believable old data ([landing-and-docs.md](landing-and-docs.md#before-the-merge-that-deploys)) |
| A second run of a seed script overlapped the first and doubled the demo records | Seed scripts are safe to run twice and at the same moment, or their page says never to |
| Two branches merged cleanly, but one still imported a name the other had removed | Static import and name check after every merge ([orchestration.md](orchestration.md#parallel-builders-in-one-repository)) |
| An agent copied a log that held tokens | Search a log for tokens before copying it. Agents report what they did beyond the rules ([orchestration.md](orchestration.md#briefing-an-agent)) |
