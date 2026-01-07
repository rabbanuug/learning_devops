# Saving Changes in Git

This section covers Git commands for recording changes to your repository.

> **Source:** [Atlassian Git Tutorials - Saving Changes](https://www.atlassian.com/git/tutorials/saving-changes)

---

## Overview

Git uses a **distributed version control** model (unlike SVN's centralized approach), meaning there's no single point of failure.

### The Save Workflow

```
Working Directory → Staging Area → Local Repository → Remote Repository
      (edit)          (git add)      (git commit)       (git push)
```

---

## Topics

| Topic                         | Description                                           |
| ----------------------------- | ----------------------------------------------------- |
| [git add](./git_add.md)       | Stage changes for the next commit                     |
| [git commit](./git_commit.md) | Record snapshots to local repository                  |
| [git diff](./git_diff.md)     | View differences between commits, branches, and files |
| [git stash](./git_stash.md)   | Temporarily shelve changes                            |
| [.gitignore](./gitignore.md)  | Specify files to exclude from tracking                |

---

## Quick Reference

```bash
# Stage and commit
git add <file>
git commit -m "message"

# View changes
git diff
git status

# Stash changes
git stash
git stash pop

# Push to remote
git push origin main
```
