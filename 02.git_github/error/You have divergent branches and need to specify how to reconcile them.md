➜  ansible git:(master) ✗ git pull
remote: Enumerating objects: 114, done.
remote: Counting objects: 100% (114/114), done.
remote: Compressing objects: 100% (104/104), done.
remote: Total 113 (delta 5), reused 113 (delta 5), pack-reused 0 (from 0)
Receiving objects: 100% (113/113), 6.92 MiB | 921.00 KiB/s, done.
Resolving deltas: 100% (5/5), completed with 1 local object.
From github.com:xx
   66e5b3a..04c04bd  master     -> origin/master
hint: You have divergent branches and need to specify how to reconcile them.
hint: You can do so by running one of the following commands sometime before
hint: your next pull:
hint: 
hint:   git config pull.rebase false  # merge (the default strategy)
hint:   git config pull.rebase true   # rebase
hint:   git config pull.ff only       # fast-forward only
hint: 
hint: You can replace "git config" with "git config --global" to set a default
hint: preference for all repositories. You can also pass --rebase, --no-rebase,
hint: or --ff-only on the command line to override the configured default per
hint: invocation.
fatal: Need to specify how to reconcile divergent branches.



This error message is giving you a great hint\! It means you have made commits on your local branch, and the remote branch you are trying to pull from has also received new commits. Your histories have **diverged**.

Git needs to know how to combine these two sets of changes.

Here is a breakdown of the three suggested solutions, including when to use each one:

-----

## 🛠️ The Solution: Running `git pull`

The `git pull` command is actually a two-step process: `git fetch` followed by either `git merge` or `git rebase`. You need to specify which one to use.

Since you are running into this error, you can simply run the pull command with an option, which will also set the configuration for the future:

1.  **Option 1 (Default/Safe):** `git pull --no-rebase` (This will perform a **Merge**)
2.  **Option 2 (Clean History):** `git pull --rebase` (This will perform a **Rebase**)

The `git config` commands the hint provided are for **permanently setting your default strategy** so you don't have to type the option every time.

-----

## 💡 Explaining the Options

| Strategy | Command to Set as Default | How it Works | When to Use |
| :--- | :--- | :--- | :--- |
| **Merge** | `git config pull.rebase false` | Creates a **new "merge commit"** that has two parents (your last local commit and the latest remote commit). This preserves the history exactly as it happened.  | **Recommended Default.** Use this when you need to preserve the historical sequence and context of your commits. **Always use this on public, shared branches.** |
| **Rebase** | `git config pull.rebase true` | Takes your local commits, temporarily removes them, updates your branch to the latest remote commit, and then **re-applies** your local commits on top. This creates a **linear history** by rewriting the history of your local branch. | Use this when you want a **clean, linear, and easy-to-read history**. **Only use this on your own feature branches** that haven't been pushed or shared yet. **Never rebase public history.** |
| **Fast-Forward** | `git config pull.ff only` | Only allows the pull if the remote branch is an **ancestor** of your local branch (meaning your local branch has *no* unique commits). If the histories have diverged, the pull will be **prevented** (it will fail with the error you saw). | Use this when you want to enforce a policy that you **never make local commits** on this branch and only want to update it. |

### Visualizing the Difference

  * **Before:**

      * **Remote:** A - B - C (Latest commit on origin)
      * **Local:** A - B - D (Latest commit on your machine)
      * *The histories diverge at commit B.*

  * **After using Merge (`--no-rebase`):**

    ```
    A - B - C --- M
            \   /
             -- D
    ```

    *(M is the new merge commit)*

  * **After using Rebase (`--rebase`):**

    ```
    A - B - C - D'
    ```

    *(D' is your commit re-applied on top of C, making history linear. The original commit D is gone.)*

-----

## 📝 Suggested Solution Steps

Given this is your first time encountering the error, you likely want the safe and standard approach: **Merge**.

**Step 1: Run the Merge Command**

This tells Git to pull the changes from the remote and combine them with your local changes using a merge commit.

```bash
git pull origin master --no-rebase
```

**(Note: Change `master` to your current branch name if it's different.)**

**Step 2 (Optional but Recommended): Set a Default Preference**

If you prefer to always merge when pulling (the safest default), you can set that preference globally:

```bash
git config --global pull.rebase false
```

After running the `git pull` command from Step 1, the operation will complete, and your local branch will be updated and synchronized with the remote.
