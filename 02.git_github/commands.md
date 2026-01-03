✅ 1. Fetch all remote branches:
```bash
git fetch origin
```

If you want to clean up old deleted branches too:
```bash
git remote update origin --prune
```

✅ 2. List all remote branches:
```bash
git branch -r
```

✅ 3. To check out a remote branch locally:
For example, to check out imranslab-edu:

```bash
git checkout -b imranslab-edu origin/imranslab-edu
```
```bash
git checkout -b mother-company origin/mother-company
```

The `-b` option in `git checkout -b` means:
**"create a new branch and switch to it"**




### 🔧 Syntax:


```bash
git checkout -b  
```


### ✅ Example:


```bash
git checkout -b imranslab-edu origin/imranslab-edu
```


This does **two things**:


1. Creates a **local branch** called `imranslab-edu`
2. Sets it to **track the remote branch** `origin/imranslab-edu`


### 🧠 Without -b, you'd get an error:


```bash
git checkout origin/imranslab-edu
```


This would just move to a **detached HEAD** (you’re not on any branch).



### 💡 TL;DR


| Command | Meaning |
| ---- | ---- |
| git checkout -b feature-x | Create and switch to a new local branch |
| git checkout -b feature-x origin/feature-x | Create a new branch tracking a remote one |
| git checkout feature-x | Switch to an existing local branch |



git ls-remote --heads origin


git remote set-head origin -a
git remote update origin --prune
git fetch --all

git checkout -t origin/mother-company

# push
git push origin master

# commit
git commit -m "your message"

# add
git add .
git add filename
git add file1 file2 
git add folder_address
