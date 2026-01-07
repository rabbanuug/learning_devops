# Git Alias

Git aliases allow you to create shortcuts for frequently used Git commands, improving your workflow efficiency.

## Overview

- Creating simple aliases
- Creating complex aliases with arguments
- Viewing and managing aliases
- Configuration file locations

## Basic Usage

```bash
git config --global alias.<alias_name> <git_command>
```

## Common Aliases

| Alias | Command    | Description              |
| ----- | ---------- | ------------------------ |
| `co`  | `checkout` | Switch branches          |
| `br`  | `branch`   | List/create branches     |
| `ci`  | `commit`   | Commit changes           |
| `st`  | `status`   | Show working tree status |

## Examples

### Creating basic aliases

```bash
git config --global alias.co checkout
git config --global alias.br branch
git config --global alias.ci commit
git config --global alias.st status
```

### Creating compound aliases

```bash
# Unstage files
git config --global alias.unstage 'reset HEAD --'

# Usage
git unstage fileA
# Equivalent to: git reset HEAD -- fileA
```

### Viewing your aliases

```bash
git config --get-regexp alias
```

## Configuration File

Aliases are stored in the Git configuration files:

| Scope  | Location                       |
| ------ | ------------------------------ |
| Local  | `.git/config` (per repository) |
| Global | `~/.gitconfig` (per user)      |
| System | `/etc/gitconfig` (all users)   |

### Example `~/.gitconfig`

```ini
[user]
    name = Your Name
    email = your.email@example.com
[init]
    defaultBranch = main
[core]
    editor = vim
[alias]
    co = checkout
    br = branch
    ci = commit
    st = status
```

## Useful Aliases Collection

```bash
# Quick status
git config --global alias.s 'status -sb'

# Pretty log
git config --global alias.lg "log --oneline --graph --decorate -10"

# Amend last commit
git config --global alias.amend 'commit --amend --no-edit'

# Undo last commit (keep changes)
git config --global alias.undo 'reset HEAD~1 --mixed'

# List all aliases
git config --global alias.aliases 'config --get-regexp alias'
```

## Related Commands

- [git config](./git_config.md) - Full configuration options

## References

- [Atlassian Git Aliases](https://www.atlassian.com/git/tutorials/git-alias)
