# How to Push Code from a Directory Not Connected to Git

1. **Initialize git in your directory:**
   ```sh
   git init
   ```

2. **Add all files to staging:**
   ```sh
   git add .
   ```

3. **Commit your changes:**
   ```sh
   git commit -m "Initial commit"
   ```

4. **Create a new repository on GitHub/GitLab/other.**
    - Copy the repository URL (e.g., `https://github.com/yourusername/yourrepo.git`).

5. **Add the remote repository:**
   ```sh
   git remote add origin <repository-url>
   ```

6. **Push your code to the remote repository:**
   ```sh
   git push -u origin master
   ```
    - If your default branch is `main`, use:
      ```sh
      git push -u origin main
      ```

**Note:** Replace `<repository-url>` with your actual repository URL.

