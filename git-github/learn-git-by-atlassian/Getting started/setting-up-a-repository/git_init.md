# Git Init

Initialize a new Git repository or reinitialize an existing one.

## Overview

- git init options and usage
- .git directory structure
- Bare repositories
- Custom templates
- git init vs git clone

## Basic Usage

```bash
git init
git init <directory>
```

## Common Options

| Option                    | Description                                     |
| ------------------------- | ----------------------------------------------- |
| `--bare`                  | Create a bare repository (no working directory) |
| `--template=<dir>`        | Use custom template directory                   |
| `--initial-branch=<name>` | Set initial branch name                         |
| `-q, --quiet`             | Suppress output messages                        |

## Examples

### Initialize in current directory

```bash
cd /path/to/project
git init
```

### Initialize in a new directory

```bash
git init my-new-project
cd my-new-project
```

### Initialize existing code base

```bash
cd /path/to/existing/code
git init
git add .
git commit -m "Initial commit"
```

### Create a bare repository

```bash
git init --bare /path/to/repo.git
```

> **Note:** Bare repositories are used as central repositories (like on GitHub/GitLab). They have no working directory.

### Using custom templates

```bash
git init --template=/path/to/template my-project
```

Default templates location: `/usr/share/git-core/templates`

## The .git Directory

When you run `git init`, it creates a `.git` directory with:

| File/Directory | Purpose                           |
| -------------- | --------------------------------- |
| `HEAD`         | Points to current branch          |
| `config`       | Repository-specific configuration |
| `objects/`     | Git object database               |
| `refs/`        | Branch and tag references         |
| `hooks/`       | Git hook scripts                  |

## git init vs git clone

| Command     | Use Case                         |
| ----------- | -------------------------------- |
| `git init`  | Start a new project from scratch |
| `git clone` | Copy an existing repository      |

## Related Commands

- [git clone](./git_clone.md) - Clone a repository
- [git config](./git_config.md) - Configure Git settings

## References

- [Atlassian Git Init](https://www.atlassian.com/git/tutorials/setting-up-a-repository/git-init)
