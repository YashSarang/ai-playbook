# Landing a large build, and keeping documents and skills current

What comes after the build: getting it onto the branch that deploys, then leaving documents and agent files that tell the truth. How the build itself is run is in [orchestration.md](orchestration.md).

## Before the merge that deploys

1. **One agent reads the pipeline end to end** and answers five questions: what does it build, which settings and secrets does the new code need, how does sign-in work there, what happens to the old data, and what does a rollback not roll back (usually the database)?
2. **Turn the answers into a "check it yourself" page:** the address, how to sign in, what to click, what should appear, and what is not live yet. I can then check the release without asking an agent.
3. **Prove the upgrade path** when a migration will meet a database with data. In a throwaway database:
   1. apply the migrations of the main branch;
   2. fill every table with believable rows and edge cases: duplicates, empty values, old states;
   3. apply the new migrations.

   An empty database proves nothing here. A unique index passed on one and failed on duplicate rows; on the host it would have blocked every later deploy too.
4. **Make seed and set-up scripts safe to run twice, and twice at the same moment.** If one is not, its page says so in the first line. An overlapping second run doubled the demo records.
5. **Push every working copy before its pull request is merged,** and compare each local branch with its remote. Commits that sit only in a working copy miss the merge without any error: three commits that recorded decisions were lost this way and had to be brought in later.
6. **Get my yes for the merge.** On a branch that deploys, a merge is a release.

## Merging stacked pull requests

1. **Go bottom-up, one at a time:** mark ready, retarget to main, merge. Each pull request then shows only its own change.
2. **Check that nothing was lost.** If nothing else landed on main meanwhile, its tree equals the top branch's tree. Run in the repo root; it must print `same-tree`:

   ```bash
   git fetch origin && git diff --quiet origin/main origin/<top-branch> && echo same-tree
   ```
3. **With an umbrella repository, bump all service pointers in one merge,** so one deploy runs and no half-updated mix goes live.
4. **Where the plan has no branch protection, use a guard workflow** that checks "pull request plus approval". Read its rule before you merge: an approver's own merge may count as the approval, and a direct push may only file an issue. Such a guard reports; it does not block.
5. **Leftovers become issues,** one per theme, in the repository they touch, plus one checklist of leftovers per repository. Do not fix them in passing: that hides an unreviewed change inside another one.

## Documentation

- **One documentation folder, one entry page.** The entry page sends each reader (new developer, tester, operator, business) to the right page, so I can share one link. The root `README.md` only says what the project is, how to run it, and where that folder is.
- **One living page for the state of the implementation:** built, partly built, not built, never tested. Update it in the same pull request as the code.
- **Mark build records as history.** Contracts, wave plans and test reports get a first line with their date and a link to the living page, or somebody follows an old plan.
- **Each fact in one place.** Other pages link to it: a copy is the first thing to go stale.

## Skills, plugins and agent files

- **Update them in the same piece of work as the build,** to what the code does now, not to the plan. The next session believes them before it reads any code.
- **Delete what is stale, with proof:** the path is gone, nothing calls it, or a newer decision replaced it. If you have no proof, list it for me.
- **Keep files that load into every session short.** Rules and pointers stay; detail moves to a skill or a document that loads on demand.
- **Raise the plugin version** when a skill in it changes, and name the accounts and machines that still need the update.
- **Put general lessons into this playbook,** merged into the page where a reader would look. It is public: general words only, and the scan must pass.
