# Git Clone

Create a copy of an existing Git repository.

## Overview

- Cloning local and remote repositories
- SSH vs HTTPS protocols
- Shallow cloning for large repositories
- Bare and mirror clones

## Basic Usage

```bash
git clone <repository_url>
git clone <repository_url> <directory>
```

## Common Options

| Option                 | Description                               |
| ---------------------- | ----------------------------------------- |
| `--branch <name>`      | Clone specific branch or tag              |
| `--depth <n>`          | Create shallow clone with limited history |
| `--bare`               | Clone as bare repository                  |
| `--mirror`             | Create mirror clone (all refs)            |
| `--single-branch`      | Clone only one branch                     |
| `--recurse-submodules` | Initialize submodules                     |

## URL Protocols

| Protocol | Format                             | Use Case                        |
| -------- | ---------------------------------- | ------------------------------- |
| HTTPS    | `https://github.com/user/repo.git` | Public repos, firewall-friendly |
| SSH      | `git@github.com:user/repo.git`     | Private repos, key-based auth   |
| Local    | `/path/to/repo.git`                | Local filesystem                |

## Examples

### Clone via HTTPS

```bash
git clone https://github.com/username/repository.git
cd repository
```

### Clone via SSH

```bash
git clone git@github.com:username/repository.git
cd repository
```

### Clone to specific directory

```bash
git clone https://github.com/user/repo.git my-project
```

### Clone specific branch

```bash
git clone --branch develop https://github.com/user/repo.git
```

### Clone specific tag

```bash
git clone --branch v1.0.0 https://github.com/user/repo.git
```

### Shallow clone (latest commit only)

```bash
git clone --depth=1 https://github.com/user/repo.git
```

> **Tip:** Use shallow clones for CI/CD pipelines or when you don't need full history.

### Clone with submodules

```bash
git clone --recurse-submodules https://github.com/user/repo.git
```

## Bare vs Mirror Clone

| Type    | Command                    | Use Case        |
| ------- | -------------------------- | --------------- |
| Regular | `git clone <url>`          | Working copy    |
| Bare    | `git clone --bare <url>`   | Central server  |
| Mirror  | `git clone --mirror <url>` | Complete backup |

```bash
# Bare clone (no working directory)
git clone --bare https://github.com/user/repo.git

# Mirror clone (includes all refs)
git clone --mirror https://github.com/user/repo.git
```

## Related Commands

- [git init](./git_init.md) - Initialize new repository
- [git config](./git_config.md) - Configure repository

## References

- [Atlassian Git Clone](https://www.atlassian.com/git/tutorials/setting-up-a-repository/git-clone)
