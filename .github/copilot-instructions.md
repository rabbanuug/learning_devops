<!--
Purpose: Short, actionable instructions to help AI coding agents work productively
with this repository of Linux shell learning notes.
-->
# Copilot / AI agent instructions

This repository is a collection of short, plain-text learning notes about Linux shell topics (top-level files like `1. command path.txt`, `4. redirects.txt`, `6. bash parameter expansion.txt`). There is no build system, tests, or runtime application. Treat content as user-authored study notes — prefer minimal, reversible edits and ask before reorganizing files.

Key points
- Purpose: It's a notes repository — additions should be new notes or small clarifying edits (fix typos, formatting, code blocks), never large refactors.
- File pattern: Files live in `linux/` subfolders and are titled with a numeric prefix (e.g., `1. command path.txt`) to indicate ordering. Preserve these names unless instructed.
- Formats: Files are plain `.txt` containing shell examples. Keep code examples in fenced blocks or plain shells as the author did.

Repository layout (important files)
- Top-level study folder: `linux/` (e.g., `linux/shell and other basics/`). Use these paths when referencing examples.
- Representative files to reference when writing or editing examples: `4. redirects.txt`, `6. bash parameter expansion.txt`, `3. command help.txt`.

Editing conventions for AI
- Small edits only: limit changes to correcting typos, improving phrasing, or clarifying command examples.
- Preserve examples: do not change the shell commands' behavior — if you propose an alternate command, include both original and modified forms and explain why.
- Preserve numbering: maintain the leading numeric prefixes and filename punctuation unless the user asks to rename or reorder files.
- Shell dialect: examples target POSIX/Bash shell. When suggesting alternatives, explicitly label them (e.g., `bash`, `sh`, `pwsh` if Windows PowerShell example is added).

Examples from this repo (how to reference)
- Use `4. redirects.txt` when illustrating I/O redirection idioms (e.g., `>`, `>>`, `2>`, `2>&1`).
- Use `6. bash parameter expansion.txt` for examples about `${VAR//:/...}` or splitting PATH.

Workflows & environment
- There is no automated build or test commands in this repo. Use local editing and request the user run any manual checks.
- The user's environment (noted in workspace) is Windows with `pwsh.exe` as the default shell; however, the notes themselves are Linux-centric. When adding runnable snippets, mark platform assumptions and provide both Bash and PowerShell variants only if appropriate.

What to avoid
- Do not restructure the repository, rename many files, or convert many `.txt` notes to other formats without explicit permission.
- Do not invent undocumented workflows or external integrations (CI, packaging) — only document discoverable facts.

When in doubt
- Ask a short clarifying question before making large changes (e.g., "Should I rename and convert these notes to Markdown?").
- If adding content, follow existing style: brief explanation + code block + short example output.

Please review these instructions and tell me which sections need more detail or if you'd like a stricter edit policy (e.g., allow formatting to Markdown, add a `README.md`, or add CI checks).
