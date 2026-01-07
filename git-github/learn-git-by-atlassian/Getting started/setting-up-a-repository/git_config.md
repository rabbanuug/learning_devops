# Git Config

Configure Git settings at local, global, or system level.

## Overview

- Configuration scopes and precedence
- User identity setup
- Editor and merge tool configuration
- Color customization
- Whitespace handling

## Basic Usage

```bash
git config [--local|--global|--system] <key> <value>
git config --list
```

## Configuration Scopes

| Scope  | Flag       | Location         | Priority |
| ------ | ---------- | ---------------- | -------- |
| Local  | `--local`  | `.git/config`    | Highest  |
| Global | `--global` | `~/.gitconfig`   | Medium   |
| System | `--system` | `/etc/gitconfig` | Lowest   |

> **Note:** Local settings override global, which override system settings.

## Common Options

| Option          | Description           |
| --------------- | --------------------- |
| `--list`        | List all settings     |
| `--get <key>`   | Get value of a key    |
| `--unset <key>` | Remove a key          |
| `--edit`        | Open config in editor |

## Essential Configuration

### Set user identity

```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### Set default editor

```bash
git config --global core.editor "vim"
git config --global core.editor "code --wait"  # VS Code
```

### Set default branch name

```bash
git config --global init.defaultBranch main
```

### View all settings

```bash
git config --list
git config --list --show-origin  # Shows file locations
```

## Merge Tools

```bash
# Set merge tool
git config --global merge.tool vimdiff

# Popular merge tools
git config --global merge.tool kdiff3
git config --global merge.tool meld
git config --global merge.tool vscode
```

## Color Configuration

### Enable/disable colors

```bash
git config --global color.ui auto   # Recommended
git config --global color.ui true   # Always
git config --global color.ui false  # Never
```

### Available colors

`normal`, `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`

### Color settings by command

| Setting          | Slots                                               |
| ---------------- | --------------------------------------------------- |
| `color.branch`   | current, local, remote, upstream, plain             |
| `color.diff`     | context, meta, frag, old, new, func, commit         |
| `color.status`   | header, added, changed, untracked, branch, unmerged |
| `color.decorate` | branch, remoteBranch, tag, stash, HEAD              |

## Whitespace Settings

### Enabled by default

| Setting            | Description                   |
| ------------------ | ----------------------------- |
| `blank-at-eol`     | Highlight trailing whitespace |
| `space-before-tab` | Space before tab in indent    |
| `blank-at-eof`     | Blank lines at end of file    |

### Disabled by default

| Setting               | Description                        |
| --------------------- | ---------------------------------- |
| `indent-with-non-tab` | Spaces used instead of tabs        |
| `tab-in-indent`       | Tab in indentation                 |
| `trailing-space`      | Both blank-at-eol and blank-at-eof |

```bash
# Example: show trailing whitespace as errors
git config --global core.whitespace trailing-space
```

## Useful Settings

```bash
# Auto-correct typos
git config --global help.autocorrect 10

# Enable rerere (reuse recorded resolution)
git config --global rerere.enabled true

# Set pull strategy
git config --global pull.rebase true

# Prune on fetch
git config --global fetch.prune true
```

## Related Commands

- [git alias](./git_alias.md) - Create command shortcuts
- [git init](./git_init.md) - Initialize repository

## References

- [Atlassian Git Config](https://www.atlassian.com/git/tutorials/setting-up-a-repository/git-config)
- [Git Merge Conflicts](https://developer.atlassian.com/blog/2015/12/tips-tools-to-solve-git-conflicts/)
