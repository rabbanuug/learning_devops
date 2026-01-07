# Gitignore

The `.gitignore` file tells Git which files and directories to ignore in a project.

---

## Why Use .gitignore?

- Exclude build artifacts and compiled code
- Ignore dependency directories (`node_modules/`, `vendor/`)
- Keep sensitive files out of version control (API keys, credentials)
- Skip OS-generated files (`.DS_Store`, `Thumbs.db`)
- Ignore editor/IDE settings

---

## Creating .gitignore

Create a file named `.gitignore` in your repository root:

```bash
touch .gitignore
```

---

## Pattern Syntax

### Basic Patterns

```gitignore
# Ignore specific file
secret.txt

# Ignore all files with extension
*.log
*.tmp

# Ignore directory
node_modules/
build/
dist/

# Ignore files in any directory
**/debug.log

# Ignore files only in root
/config.local.json
```

### Negation

```gitignore
# Ignore all .log files
*.log

# But track important.log
!important.log
```

### Wildcards

| Pattern | Meaning                             |
| ------- | ----------------------------------- |
| `*`     | Matches any characters (except `/`) |
| `**`    | Matches directories recursively     |
| `?`     | Matches single character            |
| `[abc]` | Matches any character in brackets   |

---

## Common .gitignore Patterns

### Node.js

```gitignore
node_modules/
npm-debug.log
.env
```

### Python

```gitignore
__pycache__/
*.py[cod]
.env
venv/
.venv/
```

### General

```gitignore
# OS files
.DS_Store
Thumbs.db

# IDE
.idea/
.vscode/
*.swp

# Environment
.env
.env.local

# Logs
*.log
logs/

# Build
build/
dist/
```

---

## Global .gitignore

Set a global gitignore for all repositories:

```bash
git config --global core.excludesFile ~/.gitignore_global
```

Good candidates for global ignore:

- OS files (`.DS_Store`, `Thumbs.db`)
- Editor files (`.idea/`, `.vscode/`)

---

## Ignoring Already Tracked Files

If a file is already tracked, adding it to `.gitignore` won't untrack it:

```bash
# Remove from tracking (keep file locally)
git rm --cached <file>

# For directories
git rm -r --cached <directory>/
```

---

## Debugging .gitignore

Check why a file is ignored:

```bash
git check-ignore -v <file>
```

List all ignored files:

```bash
git status --ignored
```

---

## Summary

| Pattern    | Example          | Matches                  |
| ---------- | ---------------- | ------------------------ |
| `file.txt` | `file.txt`       | Specific file            |
| `*.log`    | `*.log`          | All .log files           |
| `dir/`     | `node_modules/`  | Directory                |
| `**/file`  | `**/debug.log`   | File in any directory    |
| `/file`    | `/config.json`   | File in root only        |
| `!file`    | `!important.log` | Don't ignore (exception) |
