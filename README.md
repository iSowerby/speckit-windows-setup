# Spec Kit Windows Setup

Create a Spec Kit project for Claude Code, Codex, or GitHub Copilot. You’ll need Git for Windows and an internet connection. The script installs uv if needed.

## Edit this README

1. **Git author name (required)** — Enter the name you want on commits after the colon. You can leave your email out.
2. **Source folder (optional)** — Enter a full Windows path or leave it blank to use `C:\Projects`. The script creates the folder if needed.

```text
Git author name:
Source folder: C:\Projects
```

## Create a project

1. Save `README.md` next to `speckit-windows-setup.bat`, then run the batch file.
2. Enter a new project folder name using letters, numbers, spaces, hyphens, or underscores.
3. Choose your coding assistant.
   - **1 — Claude Code**
   - **2 — Codex**
   - **3 — GitHub Copilot**
4. Choose where to keep the repository.
   - **1 — Local Git** keeps the project on your computer and shows its folder in the terminal. Make your first commit when you’re ready.
   - **2 — Local Git + private GitHub** creates and pushes the first commit using your README author name and GitHub no-reply email.
     1. If GitHub CLI needs to be installed, follow the WinGet prompts.
     2. If asked to sign in, open the GitHub link, enter the code from the terminal, and approve access.
     3. Return to the terminal. It shows the local folder and prints the GitHub link after publishing.
