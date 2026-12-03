---
name: check-wt
description: Open a worktree in a new herdr tab. Takes a branch name or worktree path, creates the worktree with `wt switch` if it does not exist, then creates a tab whose cwd is that worktree. Use for "open the worktree in another tab", "open this branch in a new tab", "check-wt", and similar.
---

Open a worktree in a separate herdr tab.

## Steps

1. Decide the target. Use the branch name or path from args if given. Otherwise ask the user.
2. Get the worktree path.
   - Look for an existing worktree with `wt list`.
   - If there is none, create it with `wt switch <branch> --no-cd` (add `--create` for a new branch) and confirm the path with `wt list` (follow the worktree rules in CLAUDE.md). Also tell the user what the copy and install steps did.
3. Create the tab. Use the branch name as the label so tabs are easy to tell apart.

   ```sh
   herdr tab create --cwd "<path>" --label "<branch>" --focus
   ```

   If the user says not to move focus, use `--no-focus`.
4. Only when the user wants to start a command such as Claude, run it in the new tab's pane. Find the pane ID with `herdr pane list` by matching the cwd.

   ```sh
   herdr pane run <pane_id> "claude"
   ```

5. Tell the user the worktree path and the ID of the tab you created.

## Notes

- Do not use `git worktree add` directly. Always use `wt`.
- When running outside herdr (`herdr status` fails), you cannot create a tab, so just tell the user the path.
