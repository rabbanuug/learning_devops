# Git Add

The `git add` command adds changes in the working directory to the staging area. It tells Git that you want to include updates to a file in the next commit.

> **Note:** `git add` doesn't affect the repository until you run `git commit`.

---

## How It Works

### The Basic Workflow

```
Edit → Stage → Commit
```

1. **Edit** files in your working directory
2. **Stage** changes with `git add`
3. **Commit** the snapshot with `git commit`

### The Staging Area

The staging area (or "index") is a buffer between the working directory and the repository. It lets you group related changes into focused commits.

```
Working Directory → Staging Area → Repository
                     (git add)     (git commit)
```

---

## Git Add vs SVN Add

| Git                                    | SVN                           |
| -------------------------------------- | ----------------------------- |
| `git add` every time you change a file | `svn add` only once per file  |
| Stages changes, not files              | Adds files to version control |

---

## Common Options

```bash
git add <file>          # Stage specific file
git add <directory>     # Stage all changes in directory
git add .               # Stage all changes in current directory
git add -A              # Stage all changes (adds, modifies, deletes)
git add -p              # Interactive staging (choose hunks)
```

### Interactive Mode (`-p`)

Prompts for each "hunk" of changes:

- `y` - stage this hunk
- `n` - skip this hunk
- `s` - split into smaller hunks
- `e` - manually edit the hunk
- `q` - quit

---

## Examples

### Initial Commit

```bash
git add .
git commit -m "Initial commit"
```

### Add Specific File

```bash
git add hello.py
git commit -m "Add hello.py"
```

### Stage Part of a File

```bash
git add -p
```

---

## Related Commands

| Command             | Description                      |
| ------------------- | -------------------------------- |
| `git status`        | View staged and unstaged changes |
| `git reset <file>`  | Unstage a file                   |
| `git diff`          | View unstaged changes            |
| `git diff --cached` | View staged changes              |
