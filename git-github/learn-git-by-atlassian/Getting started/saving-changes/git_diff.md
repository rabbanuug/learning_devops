# Git Diff

`git diff` is a multi-use command that shows changes between commits, branches, files, and more.

## Reading Diff Outputs

### Example Setup

```bash
mkdir diff_test_repo
cd diff_test_repo
touch diff_test.txt
echo "this is a git diff test example" > diff_test.txt
git init .
git add diff_test.txt
git commit -m "add diff test file"
```

### Making a Change

```bash
echo "this is a diff example" > diff_test.txt
git diff
```

### Output Breakdown

```diff
diff --git a/diff_test.txt b/diff_test.txt
index 6b0c6cf..b37e70a 100644
--- a/diff_test.txt
+++ b/diff_test.txt
@@ -1 +1 @@
-this is a git diff test example
+this is a diff example
```

#### 1. Comparison Input

```
diff --git a/diff_test.txt b/diff_test.txt
```

Shows which files are being compared (a = original, b = new).

#### 2. Metadata

```
index 6b0c6cf..b37e70a 100644
```

Internal Git metadata: blob hashes and file mode.

#### 3. Markers for Changes

```
--- a/diff_test.txt
+++ b/diff_test.txt
```

Legend: `---` marks the original file, `+++` marks the new version.

#### 4. Diff Chunks

```
@@ -1 +1 @@
```

Shows line numbers affected: `-1` (line 1 in original), `+1` (line 1 in new).

---

## Highlighting Changes

### 1. Color Words

```bash
git diff --color-words
```

Shows word-level changes instead of line-level.

### 2. Diff Highlight

```bash
git diff | /path/to/git-core/contrib/diff-highlight/diff-highlight
```

---

## Common Use Cases

### Compare Working Directory to Staging Area

```bash
git diff
```

### Compare Staging Area to Last Commit

```bash
git diff --cached
# or
git diff --staged
```

### Compare Specific File

```bash
git diff HEAD ./path/to/file
git diff ./path/to/file
git diff --cached ./path/to/file
```

### Compare Two Commits

```bash
git diff <commit1> <commit2>
```

Get commit IDs with:

```bash
git log --oneline
git log --pretty=oneline
```

---

## Comparing Branches

### Two Branches

```bash
git diff branch1 branch2
git diff branch1..branch2
```

### Specific File Between Branches

```bash
git diff main new_branch ./path/to/file
```

---

## Summary

| Command                        | Description                       |
| ------------------------------ | --------------------------------- |
| `git diff`                     | Working directory vs staging area |
| `git diff --cached`            | Staging area vs last commit       |
| `git diff HEAD`                | Working directory vs last commit  |
| `git diff <commit1> <commit2>` | Between two commits               |
| `git diff branch1 branch2`     | Between two branches              |
