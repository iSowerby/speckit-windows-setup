# Spec Kit Windows Setup

## 1. Save [Git author name & Source folder path] to README

> [!CAUTION]
> **MANDATORY**
>
> **Enter author and source below then save README**
> Change only the text **after each colon**.
> Keep both labels unchanged.

```text
Git author name:
Source folder: C:\Projects
```

## 2. Setup Requirements

| Symbol | Meaning |
| :---: | --- |
| ✅ | Required for setup |
| ❌ | Not required for setup |

### 2.1. Manual Setup

<table>
  <thead>
    <tr>
      <th scope="col">Software or resource</th>
      <th scope="col">Local Git only</th>
      <th scope="col">Local Git + GitHub</th>
      <th scope="col">Details</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th scope="row"><a href="https://github.com/iSowerby/speckit-windows-setup/archive/refs/heads/main.zip">Spec Kit setup files</a></th>
      <td colspan="2" align="center">✅</td>
      <td>Extract the ZIP and keep <code>README.md</code>, <code>speckit-windows-setup.bat</code>, and <code>speckit-windows-setup.ps1</code> in the same folder.</td>
    </tr>
    <tr>
      <th scope="row"><a href="https://learn.microsoft.com/en-us/powershell/scripting/windows-powershell/overview">Windows PowerShell</a></th>
      <td colspan="2" align="center">✅</td>
      <td>Included with Windows.</td>
    </tr>
    <tr>
      <th scope="row">Internet connection</th>
      <td colspan="2" align="center">✅</td>
      <td>Connect before running setup.</td>
    </tr>
    <tr>
      <th scope="row"><a href="https://github.com/">GitHub account</a></th>
      <td align="center">❌</td>
      <td align="center">✅</td>
      <td>Sign in when prompted.</td>
    </tr>
    <tr>
      <th scope="row"><a href="https://learn.microsoft.com/en-us/windows/package-manager/winget/">WinGet</a></th>
      <td colspan="2" align="center">❌</td>
      <td>Usually included with Windows. Setup uses it to install missing Git for Windows or GitHub CLI. <a href="https://learn.microsoft.com/en-us/windows/msix/app-installer/install-update-app-installer">Manual Installation</a> (App Installer).</td>
    </tr>
    <tr>
      <th scope="row">Coding assistant</th>
      <td colspan="2" align="center">❌</td>
      <td>Install <a href="https://code.claude.com/docs/en/overview">Claude Code</a>, <a href="https://openai.com/codex/">Codex</a> or <a href="https://github.com/features/copilot">GitHub Copilot</a> separately.</td>
    </tr>
  </tbody>
</table>

### 2.2. Automatic Setup (handled by Spec Kit Windows Setup)

<table>
  <thead>
    <tr>
      <th scope="col">Software or resource</th>
      <th scope="col">Local Git only</th>
      <th scope="col">Local Git + GitHub</th>
      <th scope="col">Details</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <th scope="row"><a href="https://git-scm.com/install/windows">Git for Windows</a></th>
      <td colspan="2" align="center">✅</td>
      <td>Setup installs it via WinGet if missing. <a href="https://git-scm.com/install/windows">Manual Installation</a> (Standalone Installer).</td>
    </tr>
    <tr>
      <th scope="row"><a href="https://docs.astral.sh/uv/">uv</a> and <a href="https://docs.astral.sh/uv/guides/tools/">uvx</a></th>
      <td colspan="2" align="center">✅</td>
      <td>New projects only. Installs uv if uvx is missing.</td>
    </tr>
    <tr>
      <th scope="row"><a href="https://github.com/github/spec-kit">Spec Kit</a></th>
      <td colspan="2" align="center">✅</td>
      <td>New projects only. Runs the latest release via uvx.</td>
    </tr>
    <tr>
      <th scope="row"><a href="https://cli.github.com/">GitHub CLI</a></th>
      <td align="center">❌</td>
      <td align="center">✅</td>
      <td>Setup installs it via WinGet if missing. <a href="https://github.com/cli/cli/releases/latest">Manual Installation</a> (Windows MSI under Assets).</td>
    </tr>
  </tbody>
</table>

# 3. Create a project

1. Double-click **`speckit-windows-setup.bat`**
2. Name your new folder
3. Choose
   - **1** — Claude Code
   - **2** — Codex
   - **3** — GitHub Copilot
4. Choose
   - **1** — Local Git
   - **2** — Local Git + private GitHub
   - **3** — Local Git + public GitHub
     - **Y** — Publish publicly.
     - **N** or **Enter** — Back to repository options.
5. If publishing, sign in when prompted. Setup creates the repository and pushes your first commit.

> [!WARNING]
> **Public repositories**
>
> - Files, history and author details become public.
> - Check for secrets, personal data and confidential files first.

# 4. Publish a local project later

1. Double Click **`speckit-windows-setup.bat`**
2. Enter Local Git Project Name (must have same source folder)
3. Review before publishing
   - First commit — all non-ignored files
   - Existing commits — excludes uncommitted changes
4. Choose
   - **1** — Keep local and cancel
   - **2** — New private GitHub repository
   - **3** — New public GitHub repository
     - **Y** — Publish publicly.
     - **N** or **Enter** — Back to repository options.

> [!WARNING]
> **Publishing limits**
>
> - Setup uploads your project only when it creates a new GitHub repository.
> - If your project already has a Git remote, setup stops without making changes.
> - Public repositories stay public. Private repositories stay private.
> - Use Git for future commits and pushes.

# 5. Troubleshooting

| Issue | Solution |
| --- | --- |
| **Setup won't start** | Extract the ZIP and keep `README.md`, `speckit-windows-setup.bat`, and `speckit-windows-setup.ps1` in the same folder. |
| **PowerShell blocked** | Contact IT about script restrictions. |
| **Access denied** | Choose a writable `Source folder` in this README. |
| **WinGet unavailable** | Install any missing tools manually. Use [Git for Windows](https://git-scm.com/install/windows) for all projects and [GitHub CLI](https://github.com/cli/cli/releases/latest) for publishing. Then rerun setup. |
| **Admin approval** | Approve installation. After a two-minute timeout, rerun setup once installation finishes. |
| **Spec Kit download failed** | Check internet and GitHub access. |
| **No publishing prompt** | Requires `.git` and `.specify` folders and no Git remote. |
| **GitHub sign-in failed** | Rerun setup, enter the same project name, choose visibility and sign in. |
| **Push failed** | Check the URL with `git remote -v`. Retry with `git push -u origin HEAD`. |
