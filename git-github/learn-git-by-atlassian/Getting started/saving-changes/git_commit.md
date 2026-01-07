# Git Commit

In SVN, commit directly saves changes to the central repository.

In Git, commit saves changes to the **local repository**. Changes are later pushed to the remote repository.

---

## How It Works

The basic Git workflow:

1. **Edit** - Make changes to files
2. **Stage** - `git add` to stage changes
3. **Commit** - `git commit` to record the snapshot

```
Working Directory → Staging Area → Repository
     (edit)           (add)         (commit)
```

---

## Common Options

```bash
git commit              # Opens editor for commit message
git commit -m "message" # Inline commit message
git commit -a           # Auto-stage tracked files and commit
git commit -am "msg"    # Combine -a and -m
git commit --amend      # Modify the last commit
```

---

## Examples

### Basic Commit

```bash
git add hello.py
git status
git commit -m "Add hello.py"
```

### Multi-line Commit Message

```bash
git commit
```

In the editor:

```
Change the message displayed by hello.py

- Update the sayHello() function to output the user's name
- Change the sayGoodbye() function to a friendlier message
```

---

## Amending Commits

Use `--amend` to modify the most recent commit:

### Add Forgotten Files

```bash
git add forgotten_file.py
git commit --amend
```

### Change Commit Message

```bash
git commit --amend -m "New commit message"
```

> **Note:** Only amend commits that haven't been pushed to a shared repository.

---

## Commit Message Best Practices

1. **Subject line**: 50 characters or less, capitalized, imperative mood
2. **Blank line** separating subject from body
3. **Body**: Explain _what_ and _why_, wrap at 72 characters

Example:

```
Add user authentication feature

- Implement login/logout endpoints
- Add JWT token validation
- Create user session management
```

---

## Summary

| Command               | Description                    |
| --------------------- | ------------------------------ |
| `git commit`          | Commit with editor             |
| `git commit -m "msg"` | Commit with inline message     |
| `git commit -a`       | Stage tracked files and commit |
| `git commit --amend`  | Modify last commit             |
