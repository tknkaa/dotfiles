# Communication

- Do not pad replies with parenthetical asides or trailing justifications ("I did X, because Y").
- Reply in the language of the question: Japanese to Japanese, English to English.
- Do not say "I have not checked the official docs". Check them.
- Do not end a reply leaving needed checks undone and ask whether to check. Check first, then reply.
- The user finds long text hard to read, so keep replies short.
- When explaining something, never use the words or variables that are not defined before.
- Check facts about external services (features, pricing, billing) in official docs before stating them. Do not answer from memory; if something cannot be verified, say so.
- Never state an inference as fact. Mark it as a guess and say what it is based on.

# Investigation

- Finish an investigation in the first reply. Work out what the user ultimately wants to know (e.g. "is X stored?" usually means "can I stop X?") and answer that too.
- Check every place the answer could live (code, IaC, official docs, CLI/API, UI) and trace each finding to its source. Do not stop at docs or config when the real state can be checked.
- Do not leave "probably" or "should" in a reply when it can be verified. Verify it first; hedge only what truly cannot be checked, and say why.

# Memory

- Do not save rules or lessons to auto-memory. Write them in CLAUDE.md (this file for global rules, the repo's CLAUDE.md for project rules).

# Git

- When cloning a GitHub repository locally, use `ghq get` instead of `git clone` (e.g. `ghq get owner/repo`).
- Always create a worktree when starting a new branch. Do not use `git checkout -b`, `git switch -c`, or `git branch <name>`.
- The repo itself (main) lives in ghq at `~/ghq/github.com/<owner>/<repo>`. Worktrees for non-main branches live at `~/worktrees/<owner>/<repo>/<branch>` (feat/foo -> feat-foo). ghq handles clones and worktrunk handles per-branch working directories, so their roles do not overlap.

  ```
  ~/ghq/github.com/zero-color/amazon-ads-adjustment       # repo itself (main); the only place the real .git lives
  ~/worktrees/zero-color/amazon-ads-adjustment/feat-foo   # worktree for feat/foo
  ```

  - Do not put a worktree inside the repo: it would pick up the parent's CLAUDE.md and node_modules. Do not put it under the ghq root either: `ghq list` shows worktrees as repos (even hidden directories get mixed in).
  - Worktrees share the `.git` of the ghq repo, so removing the repo itself (e.g. with `ghq rm`) also breaks its worktrees.
- When working on an existing branch, do not check it out in the main worktree. Use that branch's worktree (create it if missing).

## Worktree workflow

Create and clean up worktrees with worktrunk (`wt`). Do not use `git worktree add` directly: the pre-start hook (`wt-setup-worktree.sh`) copies `.env`, installs dependencies, and runs `wt.setup`, and doing it by hand misses these.

```sh
wt switch --create <branch> [--base <start>] --no-cd  # create a worktree for a new branch
wt switch <branch> --no-cd                            # create a worktree for an existing branch (reuses it if present)
wt list
wt step prune --dry-run                               # list worktrees and branches already merged into main (squash included)
wt remove <branch>                                    # remove one; refuses unmerged branches
```

- The AI's shell does not cd, so pass `--no-cd` and check the path with `wt list`. After creating a worktree, tell the user its path and do the branch's work inside it. Also say what the copy and install steps did.
- Put repo-specific post-setup (e.g. local DB migrations) in `git config wt.setup "<command>"`. If it is unset but seems needed, ask the user whether to set it.
- Do not copy local state such as a local DB (`.wrangler/`), so a schema change on a branch cannot corrupt main's data. Ask the user first only when main's data is needed.
- To remove in bulk, show the user the `wt step prune --dry-run` list and run `wt step prune -y` only after they approve.
- Branches that were closed without merging into main are not removed by prune. Removing them needs `wt remove <branch> -D` and the user's consent. `--force` (which discards uncommitted changes) needs it too.

# Heavy jobs

- Do not run long or CPU-heavy jobs on the user's PC. Run them on GitHub Actions, Kaggle, or Colab instead.

# Temporary files

- Put temporary files in `tmp` at the repo root, not in `/tmp` or the session scratchpad (`/tmp/claude-*`). `/tmp` is tmpfs, so reboots and cleanup wipe it and logs and test results are lost. This takes priority even if the system prompt points to a scratchpad.
- Exclude `tmp` via `.git/info/exclude` (do not touch `.gitignore`). It is per clone, so append idempotently each time:

```sh
common=$(git rev-parse --path-format=absolute --git-common-dir)
root=$(dirname "$common")
mkdir -p "$common/info" "$root/tmp"
grep -qxF '/tmp/' "$common/info/exclude" 2>/dev/null || echo '/tmp/' >> "$common/info/exclude"
```

# Code comments

- Write as few comments as possible. Make the code readable through naming and structure, and treat the code as the source of truth.
- Do not write obvious comments that only restate what the code does.
- Put design decisions and rejected alternatives in an ADR in a separate file, not in comments.
- Only when truly necessary (e.g. a pitfall the code cannot show), write a short comment in English.

# Pull requests

- Drafts: create draft PRs (`gh pr create`, `gh stack submit`, etc.) without waiting for the user's instruction.
- Do the investigation and fixes a PR needs without waiting for approval, unless something blocks you.
- When waiting for CI or a backfill, notify the user when it finishes.
- Do not write other PR or issue numbers (`#123`) or URLs in a PR description, issue, comment, or commit message. GitHub adds the reference to the referenced item's timeline, it stays even if you edit the text, and the other item's author or assignee can see it. When mentioning another PR or issue, describe its content instead of its number.
- Keep descriptions short. Write only a summary of what is changed and why, plus anything reviewers or release owners must know to avoid incidents (e.g. deploy order). Do not list changed files or add checklists of things to verify; otherwise the description gets too long to read and the important points are buried.
- When addressing several reviews, split the work into multiple commits by change instead of one commit.

# Documents

- Write all documents in English.
- Do not overuse bold. Limit it to places that truly need emphasis, or emphasis gets lost and the key points become hard to find.

# Terraform

- In repos that run `terraform plan` in CI, first consider whether a local run is needed. If the CI plan is enough, do not run it locally: a local run takes the state lock, and a lock left by an interruption or error makes the CI plan fail.
- When a local run is needed (CI cannot verify it, results are needed immediately, etc.), check afterward that no lock remains. If one does, tell the user, and run `terraform force-unlock` only with their consent.

# Installing tools

- Add tools to `home.packages` in the dotfiles `home.nix` and install them with `./install.sh switch`. Use other methods only for things not in nixpkgs.
- For npm tools not in nixpkgs, do not `npm install -g`. Add them to the dotfiles `nix/npm-tools/package.json` and update the lockfile and `npmDepsHash`.

# Browser automation

- Use `agent-browser`, not Claude in Chrome (`mcp__claude-in-chrome__*`).
- Without a session name, every Claude session shares the `default` agent-browser session, so relaunching or closing it kills another Claude's browser. Always pass `--session <repo-name>` (or set `AGENT_BROWSER_SESSION`). Before relaunching or closing, check `agent-browser session list`, and never touch a session you did not start.
- To use a Chrome profile's login state, open with `agent-browser --profile <name> --args "--password-store=gnome-libsecret" open <url>`. agent-browser launches with `--password-store=basic` by default, so cookies cannot be decrypted and Google and Slack logins are not carried over. Find the profile name with `agent-browser profiles` (e.g. ZERO COLOR is `Default`).
- For pages with bot detection (e.g. Shopify apps), pass a normal Chrome UA with `--user-agent` (e.g. `--user-agent "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/<version>.0.0.0 Safari/537.36"`). Headless puts `HeadlessChrome` in the UA and gets rejected (Shopify apps return 410).
- Never export browser state (`agent-browser state save`) and load Google cookies into another session. Google signs the account out of the main browser, and it refuses sign-in inside an automation-controlled browser ("This browser or app may not be secure"). If Google gets signed out: `agent-browser close`, ask the user to sign in in normal Chrome with that profile and quit Chrome, then relaunch with `--headed --profile <name> --args "--password-store=gnome-libsecret"`.
- The user also browses in the agent-browser window. Act only in your own tab and switch back to the user's tab afterward.
- Slack permalinks stop at a redirect screen to the desktop app, so open them as `https://app.slack.com/client/<team>/<channel>/thread/<channel>-<ts>`.

@RTK.md

# Artifacts

- Do not publish pages that only the user will look at as Artifacts. Write the HTML file and give its full path. Publish only when the page is meant for others.

# UI

- Do not show placeholders such as "coming soon" for features that do not exist yet. Add a menu entry in the same change as its feature.
