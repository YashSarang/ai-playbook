# Deploy pipeline: push to main, site updates

How my websites get from a push to a running container, what each part needs, and how to debug it when it breaks. Written after a deploy that had been broken for months without anyone noticing ([case study](#case-study-one-site-deploys-the-other-is-refused)).

Checked on 2026-12-24 against the shared workflows at commit `33d9aac` (2025-11-21). If that repo has changed since, reread it before trusting this page: see [Assumptions to review](#assumptions-to-review).

`<org>` on this page is my GitHub organisation. Before a large merge, or one that migrates a database, go through [Before the merge that deploys](landing-and-docs.md#before-the-merge-that-deploys).

## The shape

```mermaid
flowchart LR
  push[Push to main] --> lint[Node.js Tests<br/>lint only]
  lint --> docker[Docker Build Tests<br/>build, start, curl]
  docker --> deploy[Deploy<br/>SSH: pull, build, up]
  deploy --> notify[Notifications<br/>email and Discord]
  deploy -. on failure .-> rollback[Emergency Rollback<br/>never runs today]
```

The pipeline lives in three places, and all three have to agree:

| Place | Holds |
|---|---|
| **Shared workflows repo** (`<org>/action-workflows`, private) | The reusable steps. Any repo in the same organisation can call them |
| **The site's repo** | One workflow file that calls the shared steps, the Docker files, and the secrets |
| **The server** | A clone of the site's repo, Docker, and the reverse proxy that routes the domain to the container |

There is no image registry. CI builds an image only to test it; the server builds its own from the code it pulls.

## The shared workflows

| File | Runs on | What it does |
|---|---|---|
| `test-node.yml` | GitHub runner | `npm ci`, then `npm run lint`, on Node 18. No build and no tests |
| `test-docker.yml` | GitHub runner | Builds and starts `docker-compose.dev.yml`, waits 10 seconds, then requests `localhost:<PORT>/api/health` and, if that fails, `localhost:<PORT>` |
| `deploy-vps-docker.yml` | Server, over SSH | The production deploy, using `docker-compose.prod.yml` |
| `deploy-vps-docker-stage.yml` | Server, over SSH | The same deploy using `docker-compose.staging.yml`. The file name is the only difference |
| `rollback-docker.yml` | Server, over SSH | Meant to restore the previous version. Always uses `docker-compose.prod.yml` |
| `notify-deploy.yml`, `notify-rollback.yml` | GitHub runner | One email over SMTP and one Discord message |
| `caller-example.yml` | Not callable | The template a site's repo copies. It sits in `.github/workflows/` with a push trigger, so a push to the shared repo itself should start it there and fail (no `package.json`, no secrets) |

### What a deploy does

On the runner:

1. Loads `SSH_PRIVATE_KEY` into an SSH agent.
2. Runs `ssh-keyscan` on `REMOTE_HOST` and trusts whatever answers.
3. Logs in as `REMOTE_USER` and prints `SSH connection established successfully`. A wrong key, user or host stops here.

On the server, as one script sent over SSH:

1. Goes to `DEPLOYMENT_PATH` and stops if the compose file is not there. It never clones.
2. `git stash`, then `git pull origin <branch>`. The stash is never restored, so an edit made on the server vanishes from the working tree at the next deploy. It stays in `git stash list`.
3. Saves the running containers and images as JSON under `logs/`.
4. `sudo docker compose -f <file> build`, then `up -d --force-recreate --remove-orphans`.
5. Waits 20 seconds and stops if any container has exited.
6. Requests `DEPLOY_URL/api/health`, then `DEPLOY_URL`, up to 12 times. A failure here only prints a warning.
7. Removes dangling images and stopped containers, and deletes logs older than 30 days.

The build comes before `up`, so a failure in the pull or the build leaves the old site running.

## What the site's repo must have

- It belongs to the same GitHub organisation as the shared workflows repo.
- A workflow file made from `caller-example.yml` ([how](#add-a-new-site)).
- At the repo root, with these exact names, because the shared steps hard-code them:

  | File | Used by |
  |---|---|
  | `package.json` with a `lint` script, and `package-lock.json` | `test-node.yml` |
  | `Dockerfile` | Every build |
  | `docker-compose.dev.yml`, publishing the app on the port passed as `PORT` | `test-docker.yml` |
  | `docker-compose.prod.yml` | Production deploy and every rollback |
  | `docker-compose.staging.yml`, only if the repo has a staging workflow | Staging deploy |

  Put a "do not delete" comment at the top of the compose files. A cleanup commit that removed them broke a pipeline on the next push.
- These repository secrets:

  | Secret | Holds | Where the value comes from |
  |---|---|---|
  | `SSH_PRIVATE_KEY` | The deploy key's private half, with no passphrase | Wherever you keep the key file. If it is lost, make a new key ([Key changed](#when-the-server-moves-or-the-key-changes)) |
  | `REMOTE_HOST` | The server's address | The server provider's console, or `dig +short <domain of a site on that server>` while that DNS record is not proxied |
  | `REMOTE_USER` | The login name on the server | The name you use to SSH into the server |
  | `SMTP_SERVER`, `SMTP_PORT`, `SMTP_USERNAME`, `SMTP_PASSWORD`, `SMTP_FROM_EMAIL`, `NOTIFICATION_EMAIL` | Email notifications | The mail provider's SMTP settings |
  | `DISCORD_WEBHOOK` | Discord notifications | The Discord channel's settings, under Integrations |

  GitHub never shows a stored secret, so a value cannot be copied from another repo. The names on the right of each `secrets:` line in the workflow file are free, so a repo can keep `REMOTE_HOST_STAGE` and pass it as `REMOTE_HOST`.

  **Secrets are stored per repo.** Every site keeps its own copy of the server's address and the key. Change the server and each copy has to be changed by hand. This is the trap in the case study.

Recommended, not needed for the pipeline to run:

- A `.dockerignore` listing `.git`, `node_modules`, `.next`, `logs` and `.env*`. The deploy writes `logs/` inside the clone, and the compose file's variables sit in `.env` there. Without the ignore file both enter the build, and Next's standalone output copies `.env` into the final image. Leave `.env*` out only if the build itself needs values from it.
- A route at `/api/health` that returns 200. Without it every probe gets a 404 first and then falls back to the home page.

## What the server must have

- SSH on port 22, reachable from GitHub's runners. The workflows have no port setting.
- The deploy key's public half in `~/.ssh/authorized_keys` of the deploy user.
- A deploy user with bash as its shell and `sudo docker` without a password prompt.
- Docker Engine with the Compose plugin (`docker compose`, not `docker-compose`), git and curl.
- The site's repo already cloned at `DEPLOYMENT_PATH`, on the branch that gets deployed, with a remote named `origin` and a stored credential that can pull without asking. The repos are private.
- Everything the compose file refers to: the reverse proxy's external network, any logging driver plugin, and values for its variables in an untracked `.env` next to the compose file.
- Enough memory and disk to build the image. If the server's CPU differs from the runner's (mine is ARM, and the images are Alpine), the lockfile needs that platform's builds of native packages (`linux-arm64-musl`).
- One folder per environment. Two compose files in one folder share a project name, so a production deploy and a staging deploy there replace each other's containers.

## Add a new site

1. In the repo, add the Docker files listed above and push them with no workflow file yet, so nothing deploys. If you start from another site's files, change every name that must be unique on the server: `container_name`, and the proxy labels' router name, service name and host rule.
2. On the server, logged in as the deploy user, in the folder that holds the other sites. Use the same kind of clone address as an existing site (`git -C <existing site> remote -v`):

   ```bash
   git clone <repo-url> <name> && cd <name> && pwd       # the path printed is DEPLOYMENT_PATH
   sudo docker compose -f docker-compose.prod.yml config > /dev/null && echo compose-ok
   sudo docker network ls | grep -w <external network in the compose file> && echo network-ok
   GIT_TERMINAL_PROMPT=0 git fetch origin main && echo pull-ok
   ```

   All three words must print, with no "variable is not set" warning.
3. In the repo, fetch the template. Run from the repo root:

   ```bash
   mkdir -p .github/workflows
   gh api repos/<org>/action-workflows/contents/.github/workflows/caller-example.yml \
     -H "Accept: application/vnd.github.raw" > .github/workflows/prod.yml
   grep -nE "DEPLOYMENT_PATH:|DEPLOY_URL:| PORT:" .github/workflows/prod.yml      # prints the five lines to edit
   ```

   Set `DEPLOYMENT_PATH` twice (the path from step 2), `DEPLOY_URL` twice (the public address, no trailing slash) and `PORT` once (the port `docker-compose.dev.yml` publishes). Each of the first two appears in the deploy job and in the rollback job. Do not push yet.
4. Add the ten secrets. Run from the repo root and type each value at its prompt, so it stays out of your shell history:

   ```bash
   for s in REMOTE_HOST REMOTE_USER SMTP_SERVER SMTP_PORT SMTP_USERNAME SMTP_PASSWORD SMTP_FROM_EMAIL NOTIFICATION_EMAIL DISCORD_WEBHOOK; do gh secret set "$s"; done
   gh secret set SSH_PRIVATE_KEY < path/to/private_key      # many lines, so from the file
   gh secret list | wc -l                                    # prints 10
   ```

5. Push the workflow file, then watch the run and check the real site. Run from the repo root:

   ```bash
   gh run watch "$(gh run list --limit 1 --json databaseId --jq '.[0].databaseId')" --exit-status && echo pipeline-green
   curl -s <DEPLOY_URL> | grep -c "<a phrase that only the new version has>"
   ```

   `pipeline-green` must print and the second command must print 1 or more. A green pipeline alone does not prove the site changed ([known limits](#known-limits)).

## When the server moves, or the key changes

The address and the key are copied into every repo, so list every copy first. Run from anywhere:

```bash
ORG=<org>
for r in $(gh repo list "$ORG" --limit 200 --json name --jq '.[].name'); do
  s=$(gh secret list -R "$ORG/$r" 2>&1) || { echo "$r CANNOT READ SECRETS"; continue; }
  echo "$s" | awk -v r="$r" '/REMOTE_HOST|REMOTE_USER|SSH_PRIVATE_KEY/ {print r, $1, $2}'
done
```

It prints each repo, secret name and the time it was last set. A time before the move marks a copy nobody updated. It is stale only if it pointed at the server that moved: one repo can hold several hosts (`REMOTE_HOST_PROD`, `REMOTE_HOST_STAGE`), and they may be different machines. Check any repo marked `CANNOT READ SECRETS` in the browser.

**Server moved**

1. If it is a new machine and not just a new address, first make it meet [What the server must have](#what-the-server-must-have) and clone every site there (step 2 of [Add a new site](#add-a-new-site)).
2. For each stale line, set the secret under the name the list shows: `gh secret set <NAME> -R <org>/<repo>`, typing the new address at the prompt.
3. Start each repo's pipeline again. GitHub refuses to rerun a run older than 30 days, and the stale repos are the ones that have not run for months:
   - Last run under 30 days old: `gh run rerun <id> --failed -R <org>/<repo>`
   - Older: push a commit, or `gh workflow run <workflow file> --ref <deploy branch> -R <org>/<repo>`
4. Check each one: `gh run view <id> --log -R <org>/<repo> | grep "SSH connection established"` prints a line.

**Key changed**

Run from a folder outside every repo:

```bash
ssh-keygen -t ed25519 -N "" -f ./deploy_key                 # no passphrase: the pipeline cannot enter one
ssh-copy-id -i ./deploy_key.pub <user>@<host>               # adds the public half, using your own access
ssh -i ./deploy_key -o IdentitiesOnly=yes <user>@<host> 'echo key-ok'      # prints key-ok
ssh-keygen -lf ./deploy_key.pub                             # the new fingerprint
```

Then, for every repo in the list: `gh secret set SSH_PRIVATE_KEY -R <org>/<repo> < ./deploy_key`, deploy once, and confirm the run loaded the new fingerprint ([how](#which-key-did-a-run-use)). Remove the old public key from the server's `authorized_keys` only after every repo shows the new one. Removing it earlier locks out every repo not yet switched.

Never paste a private key into a chat, an issue or a file in a repo.

## Troubleshooting

Run from the site's repo:

```bash
gh run list --limit 5                                    # pick the failed run's id
gh run view <id> --json jobs --jq '.jobs[] | select(.conclusion=="failure") | "\(.name) > " + ([.steps[] | select(.conclusion=="failure") | .name] | join(", "))'
gh run view <id> --log-failed | grep -iE "error|denied|not found"
```

The second command prints each failed job and its failed step. The third prints the message to look up below. The log labels every line `UNKNOWN STEP`, so search it by message. GitHub deletes run logs after about 90 days; the server keeps each deploy's full output in `<DEPLOYMENT_PATH>/logs/deployment_<time>.log` for 30 days. `Error stopping the SSH agent` is noise.

| What you see | What it means | What to do |
|---|---|---|
| `Permission denied (publickey)` in "Validate server connectivity", exit code 255 | A machine answered, and it does not accept this key for this user | Do not replace the key yet. Compare with a repo that deployed to the same server recently ([how](#which-key-did-a-run-use)). Same fingerprint and same masked login name: this repo's host secret is wrong ([fix](#when-the-server-moves-or-the-key-changes)). Different fingerprint or login name: that secret is the wrong one |
| "Validate server connectivity" fails with exit code 1 and no `Permission denied` line | `ssh-keyscan` got no host key: nothing answered at the address, or the name does not resolve | The address is dead. Set the current one ([fix](#when-the-server-moves-or-the-key-changes)) |
| `docker-compose.prod.yml not found in ...` | The repo is not cloned at `DEPLOYMENT_PATH`, or the path is wrong. The script has already created that folder with a `logs/` folder inside | `git clone` refuses a non-empty folder, so first check `ls -A <DEPLOYMENT_PATH>` prints only `logs` and remove the folder. Then clone there, or fix the path on both `DEPLOYMENT_PATH` lines of the workflow file |
| `Failed to pull latest changes` | The server's git credential cannot read the repo, the clone has local commits, or an untracked file is in the way | On the server: `git pull --ff-only origin <branch>` and read the error. `git log origin/<branch>..HEAD` lists local commits |
| `ERROR: Docker build failed` in "Execute deployment workflow" | The build on the server failed. The old site is still running | Read the lines above the message |
| `ERROR: Container deployment failed` or `ERROR: Some containers failed to start` | `up` ran and replaced the old containers. The site may be down | [Roll back by hand](#roll-back-by-hand), then read the container logs printed under the message |
| `docker-compose.dev.yml: no such file or directory` in "Docker Build Tests" | The file was deleted or renamed | Restore it |
| `Cannot find native binding` during the build | The Dockerfile's Node version is older than a dependency needs, or the lockfile lacks that platform's package | Raise the Node version in the Dockerfile. If that is not it, delete `node_modules` and `package-lock.json`, run `npm install`, and check the lockfile lists the `linux-arm64-musl` packages |
| `Invalid login: 535` in "Send Notifications" | The mail server rejects the stored login | Set new `SMTP_USERNAME` and `SMTP_PASSWORD`. Until then failed runs show a second red job and success emails are silently dropped. Discord messages still arrive |
| An alert says "Production Deployment Failed" but the deploy job was skipped | Lint or the Docker test failed. The notifier reports every upstream failure this way, says "Production" for staging too, and mentions a rollback that did not happen | Read the first failed job, not the alert |
| Everything is green but the site did not change | A failed health check cannot fail the deploy, or there was nothing new to pull | `gh run view <id> --log \| grep -E "Updated to commit\|No new changes\|health check failed"`. `Updated to commit` must show the pushed hash. `health check failed` means the new container never answered: on the server, `sudo docker compose -f <compose file> ps`, then `sudo docker logs <container name from ps> --tail 100` |
| "Emergency Rollback" is skipped after a failed deploy | Expected today ([known limits](#known-limits)). Whether the site changed depends on how far the deploy got | No `Deploying containers` line in the log: the old site is still running, so fix the cause and push again. With that line: [roll back by hand](#roll-back-by-hand) |

### Which key did a run use?

Each deploy logs the fingerprint and the public half of the key it loaded, and the commit of the shared workflows it ran. Run from anywhere:

```bash
gh run view <id> --log -R <org>/<repo> | grep -E "SHA256:|Uses: "
```

Two repos that print the same fingerprint use the same key. To see whether a server accepts it, search the deploy user's `~/.ssh/authorized_keys` for the public key the log prints after `Comment for (public) key`.

Log masking helps too: GitHub replaces every secret value with `***`, so if the workflow file says `/home/deploy/...` and the log shows `/home/***/...`, one of the secrets is exactly `deploy`.

A deploy that gets in also prints the server's login banner (system version, disk and memory use) into the log. Everyone who can read the repo's Actions can read it.

### Roll back by hand

Needed only if the new version started, which the `Deploying containers` line in the run log shows. Without that line the old site is still running.

1. Find the commit the server had before the bad deploy. Run from the site's repo:

   ```bash
   gh run view <bad-run-id> --log | grep -m1 "Current commit:"
   ```

2. If the pipeline works, undo the bad commits on the deploy branch and let it deploy. Run from the site's repo, on that branch:

   ```bash
   git revert --no-edit <that commit>..HEAD && git push
   gh run watch "$(gh run list --limit 1 --json databaseId --jq '.[0].databaseId')" --exit-status && echo rolled-back
   ```

3. If the pipeline is broken too, do it on the server, in the site's folder:

   ```bash
   git reset --hard <that commit>
   sudo docker compose -f <compose file> up -d --build
   curl -s -o /dev/null -w "%{http_code}\n" <DEPLOY_URL>      # prints 200
   ```

   Then still do step 2's revert. Until the bad commits are reverted on the branch, the next push pulls them back onto the server.

## Case study: one site deploys, the other is refused

December 2026. One site deployed on every push. Another, on the same server, failed with `Permission denied (publickey)`, which reads like a bad key.

What the logs showed, without access to any secret value:

1. Both runs loaded a key with the same fingerprint, and that key had logged in for the working site hours earlier. The key was fine.
2. Both logs masked the same word in the deploy path, the login name. The user was the same.
3. Both ran the shared workflows at the same commit, and the SSH lines are identical.
4. The secret listing showed the working site's host secret was last set in September 2026, the day that site had failed at this same step. A third site's host secret was set the next day. The broken site's host secret dated from December 2025, and it had not attempted a deploy since May.

The only input left that could differ was the host. The server's address had changed in September; the sites that deployed that week got the new address, and the ones that stayed quiet did not. The broken pipeline was offering a good key to the wrong machine.

Confirmed on 2026-12-24: with only the host secret changed, the next run logged in and deployed.

The diagnosis is now the first row of [Troubleshooting](#troubleshooting). The rule it produced: a repo that has not deployed for months has an untested pipeline. After any infrastructure change, run the [secret listing](#when-the-server-moves-or-the-key-changes) and redeploy every repo it names, or add a scheduled check of each live site.

## Known limits

Found by reading the shared workflows. None of these stops a normal deploy; they decide what happens when one goes wrong.

1. **Rollback never runs.** GitHub runs each step with `bash -e`, so when the SSH command fails the step ends before the line that would record `deployment_status=false`. The site's workflow starts the rollback only on that value, so it is always skipped.
2. **Rollback would do damage if it ran.** It stops the running containers first, even when the old version is still serving. It goes back to `HEAD~1`, which is wrong after a push of several commits or a failure before the pull. It always uses `docker-compose.prod.yml`, including when a staging deploy called it. Its "fast rollback from backup images" cannot happen, because nothing creates those images. Fix this together with item 1, never item 1 alone.
3. **The rollback notification cannot run.** It reads the output of a job it does not depend on.
4. **A failed health check does not fail the deploy.** After 12 failed requests the script prints a warning and reports success. A container that keeps crashing and restarting is not "exited", so that check misses it too.
5. **It deploys the branch's newest commit, not the commit that was tested.** Rerunning an old run deploys whatever is on the branch now. A manual run started from another branch merges that branch into the server's clone and deploys it, so start manual runs from the deploy branch only.
6. **"Node.js Tests" runs no tests.** It lints, on Node 18, which is older than the Node the images use. A build failure is caught only by the Docker test.
7. **The Docker test starts `docker-compose.dev.yml`, not the file that gets deployed.** Mistakes in the production compose file first show up on the server.
8. **The server's identity is never checked.** `ssh-keyscan` trusts whichever machine answers, so a wrong address shows up as a key error rather than a host error. The private key is not exposed by this: a login attempt only proves the runner holds it.
9. **Every site follows the shared repo's `main` branch,** and the actions that receive the key and the mail password are pinned by tag, not by commit. One push there changes every site's deploy.
10. **Cleanup is server-wide.** `docker container prune -f` removes stopped containers of every project on the server.
11. **No queue and no time limit.** Two pushes close together run two deploys in the same folder at once, and a hung build can hold a job for hours.
12. **The manual "rollback to commit" box does nothing today, and is unsafe once rollback works.** Because of item 1 the rollback job is skipped, so a manual run with a commit in the box is a normal deploy of the branch's newest commit. Once item 1 is fixed, the text in the box is pasted unquoted into the script that runs on the server, so anyone with write access to a site's repo could run commands there.

### Fixes, in the order I would make them

1. Keep the server's address in one place: a DNS name that every repo stores as `REMOTE_HOST`, so a move is one DNS change. An organisation-level secret also works, but on GitHub's Free plan private repos cannot read one.
2. Merge the two deploy files into one with a `COMPOSE_FILE` input, and give the rollback the same input.
3. Record the outcome with `if ssh ...; then ... else ... fi`, write the previous commit to `logs/deployment_backup_latest.txt` before pulling, and make the rollback reset to that commit and rebuild without stopping the site first. In the same change, accept only a commit hash in the rollback box.
4. Make a failed health check exit with an error, and add `/api/health` to each site.
5. Deploy the tested commit: pass `github.sha` and use `git fetch` plus `git reset --hard <sha>`.
6. In `test-node.yml`, take the Node version as an input and run `npm test --if-present`.
7. Store the server's host key as a secret and write it to `known_hosts`.
8. Pin the third-party actions by commit, and add `concurrency` and `timeout-minutes` to the deploy job. Branch protection on a private repo needs a paid plan, so have each site call the shared workflows at a commit hash, not `@main`.

## Commands worth keeping

Run from the site's repo.

```bash
gh secret list                             # names and when each was set, never values
gh run rerun <id> --failed                 # retry only what failed; keeps the shared workflows as they were on the first attempt
gh run rerun <id>                          # retry everything; picks up changes to the shared workflows
dig +short <domain>                        # where the site points
```

Neither rerun works on a run older than 30 days.

## Assumptions to review

| Assumption | How to check |
|---|---|
| The shared workflows are still at commit `33d9aac` | `gh api repos/<org>/action-workflows/commits/main --jq .sha`. If it differs, reread every file under `.github/workflows/` there |
| The server requirements above are complete | They come from the workflow files and the sites' compose files, not from looking at the server. Check on the server: `sudo -n docker compose version`, `git -C <DEPLOYMENT_PATH> remote -v`, `sudo docker network ls` |
| The refused site's host secret is the only stale copy | On 2026-12-24 the listing also showed two host secrets set before the September move. Not checked whether they pointed at the server that moved. Rerun the listing and test each one's deploy |
| The rollback behaves as described in items 1 to 3 | Read from the code and reproduced with a small `bash -e` test. No real run has ever reached the rollback |
| The manual trigger (`gh workflow run`) works | It has never been used on my repos. Watch the first run |
| A push to the shared repo starts `caller-example.yml` there | Read from the file; that repo has no run history to confirm it |
| Every site sits on one ARM server | The sites' domains resolve to one address, and one deploy log shows an ARM kernel. Not checked on the server |
| Where the deploy key file and the mail password are kept | Not written down anywhere I could find. Record the location (not the values) in a private note |
