# Spec Kit Windows Setup

## Before you start

- Extract the ZIP (Keep all files together)
- Connect to the internet (Install your coding assistant separately)

> **⚠️ MANDATORY**  
> Enter author and source below then save README

```text
Git author name: 
Source folder: C:\Projects
```

## Create a project

1. Double-click **`speckit-windows-setup.bat`**
2. Enter a new folder name
3. Choose
   - **1** Claude Code
   - **2** Codex
   - **3** GitHub Copilot
4. Choose
   - **1** Local Git
   - **2** Local Git + private GitHub
5. Sign in to GitHub if prompted

## Publish a local project later

1. Rerun setup with the same source folder and project name
2. **Review what gets published**
   - First commit — all non-ignored files
   - Existing commits — committed changes only
3. Press
   - **Y** to publish privately
   - **N** to stay local.

## Troubleshooting

- **Admin approval** — Approve the installation. If setup times out after two minutes, rerun it once installed.
- **No WinGet** — Install [Git](https://git-scm.com/install/windows) and, for publishing, [GitHub CLI](https://cli.github.com/).
- **No publishing prompt** — Check for `.git`, `.specify`, no existing Git remote.
- **Push failed** — Verify the URL with `git remote -v`. Retry with `git push -u origin HEAD`.
