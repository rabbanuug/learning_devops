# How to Undo a Commit with Unwanted Files in Git

If you have committed unwanted files, here are ways to undo:

## 1. Undo the Last Commit (Keep Changes Staged)
```sh
git reset --soft HEAD~1
```
- This removes the last commit but keeps your changes staged.

## 2. Undo the Last Commit (Unstage Changes, Keep in Working Directory)
```sh
git reset --mixed HEAD~1
```
- This removes the last commit and unstages the files, but keeps your changes in your working directory.

## 3. Undo the Last Commit (Discard All Changes)
```sh
git reset --hard HEAD~1
```
- This removes the last commit and discards all changes. **Warning: You will lose all changes.**

## 4. Remove Specific Files from the Last Commit
If you only want to remove specific files from the last commit:
```sh
git reset HEAD^ -- <file1> <file2>
git restore --staged <file1> <file2>
git commit --amend
```
- This unstages the files and lets you amend the commit.

**Note:** If you have already pushed the commit, you may need to force-push:
```sh
git push --force
```
Use force-push with caution, especially if working with others.

