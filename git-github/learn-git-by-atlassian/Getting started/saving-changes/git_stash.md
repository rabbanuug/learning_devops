# Git Stash

`git stash` temporarily shelves (or stashes) changes you've made to your working copy so you can work on something else, then come back and re-apply them later.

---

## When to Use Stash

- Need to switch branches but have uncommitted changes
- Want to pull latest changes without committing current work
- Need to temporarily set aside experimental changes

---

## Basic Usage

### Stash Changes

```bash
git stash
# or with a message
git stash push -m "Work in progress on feature X"
```

### List Stashes

```bash
git stash list
```

Output:

```
stash@{0}: WIP on main: 5002d47 Initial commit
stash@{1}: On main: Work in progress on feature X
```

### Apply Stash

```bash
git stash pop       # Apply and remove from stash list
git stash apply     # Apply but keep in stash list
```

### Apply Specific Stash

```bash
git stash pop stash@{1}
git stash apply stash@{2}
```

---

## Stashing Untracked and Ignored Files

```bash
git stash -u        # Include untracked files
git stash --include-untracked

git stash -a        # Include untracked AND ignored files
git stash --all
```

---

## Viewing Stash Contents

### Summary

```bash
git stash show
```

### Full Diff

```bash
git stash show -p
git stash show -p stash@{1}
```

---

## Partial Stashes

Interactively choose which changes to stash:

```bash
git stash -p
# or
git stash push -p
```

Options at each hunk:

- `y` - stash this hunk
- `n` - skip this hunk
- `s` - split into smaller hunks
- `q` - quit (stash selected hunks)

---

## Creating a Branch from Stash

```bash
git stash branch <branch-name>
git stash branch new-feature stash@{1}
```

This creates a new branch, checks it out, applies the stash, and drops it.

---

## Cleaning Up Stashes

```bash
git stash drop              # Drop most recent stash
git stash drop stash@{2}    # Drop specific stash
git stash clear             # Remove ALL stashes
```

---

## Summary

| Command                   | Description              |
| ------------------------- | ------------------------ |
| `git stash`               | Stash current changes    |
| `git stash list`          | List all stashes         |
| `git stash pop`           | Apply and remove stash   |
| `git stash apply`         | Apply but keep stash     |
| `git stash show -p`       | View stash diff          |
| `git stash drop`          | Remove a stash           |
| `git stash clear`         | Remove all stashes       |
| `git stash branch <name>` | Create branch from stash |
