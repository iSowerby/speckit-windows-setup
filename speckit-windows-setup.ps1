$ErrorActionPreference = 'Stop'
$initialPath = $env:Path

# Use console colours supported by Windows PowerShell 5.1 and Windows Terminal.
$heading = 'Cyan'
$entry = 'Yellow'
$detail = 'White'
$success = 'Green'
$failure = 'Red'
if ([Console]::BackgroundColor -in 'White','Gray','Yellow','Cyan','Green') {
    $heading = 'DarkCyan'
    $entry = 'DarkBlue'
    $detail = 'Black'
    $success = 'DarkGreen'
    $failure = 'DarkRed'
}

# Windows PowerShell 5.1 reads this file as UTF-8 with BOM.
$warning = if ($entry -eq 'Yellow') { 'Yellow' } else { 'DarkYellow' }
$muted = if ($detail -eq 'White') { 'Gray' } else { 'DarkGray' }

function Get-DisplayWidth {
    $width = $Host.UI.RawUI.WindowSize.Width
    if ($width -lt 1) { return 80 }
    return [Math]::Max(1, $width - 1)
}

function Show-Banner {
    $width = Get-DisplayWidth
    $title = 'SPECKIT-WINDOWS-SETUP'
    $tagline = 'GitHub speckit-windows-setup'
    if ([Console]::IsOutputRedirected) {
        Write-Host $title
        Write-Host $tagline
        return
    }
    # Half blocks give the letters square pixels and two columns of breathing room.
    $logo = @(
        '▄▀▀▀  █▀▀▄  █▀▀▀  ▄▀▀▀  █  ▄▀  █  ▀█▀       █   █  █  █   █  █▀▀▄  ▄▀▀▄  █   █  ▄▀▀▀       ▄▀▀▀  █▀▀▀  ▀█▀  █  █  █▀▀▄'
        '▀▄▄   █▄▄▀  █▄▄   █     █▄▀    █   █   ▄▄▄  █   █  █  █▀▄ █  █  █  █  █  █   █  ▀▄▄   ▄▄▄  ▀▄▄   █▄▄    █   █  █  █▄▄▀'
        '   █  █     █     █     █ ▀▄   █   █        █ █ █  █  █  ▀█  █  █  █  █  █ █ █     █          █  █      █   █  █  █   '
        '▀▀▀   ▀     ▀▀▀▀   ▀▀▀  ▀   ▀  ▀   ▀         ▀ ▀   ▀  ▀   ▀  ▀▀▀    ▀▀    ▀ ▀   ▀▀▀        ▀▀▀   ▀▀▀▀   ▀    ▀▀   ▀   '
    )
    if ($width -lt $logo[0].Length) {
        $logo = @($title)
    }
    $indent = ' ' * [Math]::Max(0.0, [Math]::Floor(($width - $logo[0].Length) / 2))
    $colours = @('Blue','DarkCyan','Cyan','White')
    $rgb = @('95;149;255','79;180;239','110;220;223','232;242;250')
    $esc = [char]27
    Write-Host ''
    for ($i = 0; $i -lt $logo.Count; $i++) {
        $line = $indent + $logo[$i]
        if ($logo.Count -eq 1 -or $detail -eq 'Black') {
            Write-Host -ForegroundColor $heading $line
        } elseif ($Host.UI.SupportsVirtualTerminal) {
            Write-Host "$esc[38;2;$($rgb[$i])m$line$esc[0m"
        } else {
            Write-Host -ForegroundColor $colours[$i] $line
        }
    }
    $padding = [Math]::Max(0.0, [Math]::Floor(($width - $tagline.Length) / 2))
    Write-Host ''
    Write-Host -ForegroundColor $entry ((' ' * $padding) + $tagline)
}

function Show-Panel([string]$title, [string[]]$lines, $colour = $heading, [switch]$Menu) {
    $width = Get-DisplayWidth
    $boxed = $width -ge [Math]::Max(40, $title.Length + 6) -and ![Console]::IsOutputRedirected
    Write-Host ''
    if ($boxed) {
        $space = $width - $title.Length - 4
        $left = [int][Math]::Floor($space / 2)
        Write-Host -ForegroundColor $colour ('╭' + ('─' * $left) + " $title " + ('─' * ($space - $left)) + '╮')
        $limit = $width - 6
    } else {
        Write-Host -ForegroundColor $colour $title
        if (!$Menu) {
            foreach ($line in $lines) { Write-Host $line }
            return
        }
        $limit = [Math]::Max(20, $width)
    }
    foreach ($line in $lines) {
        foreach ($row in ($line -split '\r?\n')) {
            $text = $row.Replace("`t", '    ')
            $prefix = ''
            $ink = $muted
            # Colour menu keys separately and align wrapped text under its label.
            if ($Menu -and $text -match '^(\[[^\]]+\] +| +↳ | +)(.*)$') {
                $prefix = $Matches[1]
                $text = $Matches[2]
                if ($prefix.StartsWith('[')) { $ink = $detail }
            }
            $available = [Math]::Max(1, $limit - $prefix.Length)
            do {
                $cut = [Math]::Min($available, $text.Length)
                if ($cut -lt $text.Length) {
                    $gap = $text.LastIndexOf(' ', $cut)
                    if ($gap -gt 0) { $cut = $gap }
                }
                if ($boxed) { Write-Host -NoNewline -ForegroundColor $colour '│  ' }
                if ($prefix) { Write-Host -NoNewline -ForegroundColor $entry $prefix }
                $part = $text.Substring(0,$cut)
                if ($boxed) {
                    $part = $part.PadRight($available)
                }
                if ($Menu) { Write-Host -NoNewline -ForegroundColor $ink $part }
                else { Write-Host -NoNewline $part }
                if ($boxed) { Write-Host -ForegroundColor $colour '  │' }
                else { Write-Host '' }
                $prefix = ' ' * $prefix.Length
                $text = $text.Substring($cut).TrimStart()
            } while ($text.Length)
        }
    }
    if ($boxed) { Write-Host -ForegroundColor $colour ('╰' + ('─' * ($width - 2)) + '╯') }
    Write-Host ''
}

function Write-Step($name, $status = 'working') {
    $pending = $status -eq 'working'
    $mark = if ($pending) { '○' } else { '●' }
    $colour = if ($pending) { $heading } else { $success }
    Write-Host -NoNewline -ForegroundColor $muted '── '
    Write-Host -NoNewline -ForegroundColor $colour "$mark "
    Write-Host -NoNewline $name
    Write-Host -ForegroundColor $muted " ($status)"
}

function Read-SetupInput($prompt, $keys) {
    # Keep the typed response and choice.exe echo in the prompt colour.
    $previous = [Console]::ForegroundColor
    $interactive = ![Console]::IsOutputRedirected -and [int]$previous -ge 0
    try {
        if ($interactive) { [Console]::ForegroundColor = $entry }
        Write-Host -NoNewline -ForegroundColor $entry "${prompt}: "
        if ($keys) {
            & choice.exe /c $keys /n | Out-Host
            return $LASTEXITCODE
        }
        return Read-Host
    } finally {
        if ($interactive) { [Console]::ForegroundColor = $previous }
    }
}

function Find-Tool($exe) {
    # Re-read installer changes without repeatedly appending to PATH.
    $env:Path = $initialPath + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
    Get-Command $exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
}

function Confirm-Tool($exe, $package, $label, $url) {
    $tool = Find-Tool $exe
    if (!$tool) {
        if (!(Find-Tool 'winget.exe')) { throw "WinGet is unavailable. Install $label from $url and run setup again." }
        Write-Step "Install $label"
        $options = @('install','--id',$package,'--exact','--source','winget')
        if ($package -eq 'Git.Git') { $options += '--accept-package-agreements','--accept-source-agreements' }
        & winget.exe @options
        $code = $LASTEXITCODE
        $tool = Find-Tool $exe
        # Admin By Request can launch the installer after WinGet returns 0x8007029C.
        if (!$tool -and $code -in @(0,-2147024228)) {
            Show-Panel 'Administrator Approval' @(
                'Approve the installation if prompted.'
                'Checking every 5 seconds for up to 120 seconds...'
            ) $warning
            for ($check = 0; !$tool -and $check -lt 24; $check++) {
                Start-Sleep -Seconds 5
                $tool = Find-Tool $exe
            }
        }
        if (!$tool) {
            throw "$label installation could not be confirmed (WinGet exit $code).`n- Check administrator approval and allow installation to finish.`n- If necessary, install $label from $url.`n- Run setup again using the same project name."
        }
    }
    & $tool.Source --version > $null
    if ($LASTEXITCODE -ne 0) { throw "$label failed its version check (exit $LASTEXITCODE). Check the installation at $url." }
    Write-Step $label 'ready'
}

function Read-Settings {
    $readme = Join-Path $PSScriptRoot 'README.md'
    if (!(Test-Path -LiteralPath $readme -PathType Leaf)) {
        throw @"
README.md could not be found. Keep these files together in $PSScriptRoot and run setup again.
- README.md
- speckit-windows-setup.bat
- speckit-windows-setup.ps1
"@
    }
    $settings = [IO.File]::ReadAllText($readme)
    $name = [regex]::Match($settings, '(?m)^Git author name:([^\r\n]*)').Groups[1].Value.Trim()
    $folder = [regex]::Match($settings, '(?m)^Source folder:([^\r\n]*)').Groups[1].Value.Trim()
    if (!$name -or $name -match '\p{Cc}') {
        throw "Git author name is missing or invalid.`n- Open README.md and enter your name after 'Git author name:'.`n- Save the file and run setup again."
    }
    if (!$folder) {
        throw "Source folder is missing.`n- Open README.md and enter a full path after 'Source folder:'.`n- Example: Source folder: C:\Projects`n- Save the file and run setup again."
    }
    try {
        if ($folder -notmatch '^(?:[A-Za-z]:[\\/]|\\\\[^\\]+\\[^\\]+)') { throw 'Use a full Windows path.' }
        $folder = [IO.Directory]::CreateDirectory($folder).FullName
        Set-Location -LiteralPath $folder
    } catch {
        throw "The source folder is invalid or inaccessible: $folder`n- Check the path in README.md and your permission to create files there.`n- Save the file and run setup again."
    }
    return @{ Author = $name; Folder = $folder }
}

function New-ProjectFiles($project, $integration, $gitName) {
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    function Get-Uvx { Get-Command uvx.exe -CommandType Application -ErrorAction SilentlyContinue }
    if (!(Get-Uvx)) {
        $uvBin = $env:UV_UNMANAGED_INSTALL
        if (!$uvBin) { $uvBin = $env:UV_INSTALL_DIR }
        if (!$uvBin) { $uvBin = Join-Path $env:USERPROFILE '.local\bin' }
        $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + $uvBin
        if (!(Get-Uvx)) {
            Write-Step 'Install uv'
            $env:UV_INSTALL_DIR = $uvBin
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command {
                $ErrorActionPreference = 'Stop'
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                Invoke-RestMethod -Uri 'https://astral.sh/uv/install.ps1' -TimeoutSec 60 | Invoke-Expression
            }
            if ($LASTEXITCODE -ne 0 -or !(Get-Uvx)) { throw 'uv setup failed. See the output above for details.' }
        }
    }
    Write-Step 'uv' 'ready'
    Write-Step 'Check latest Spec Kit release'
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/github/spec-kit/releases/latest' -TimeoutSec 30
    if ($release.tag_name -cnotmatch '\Av[0-9]+\.[0-9]+\.[0-9]+\z') { throw 'GitHub returned an unexpected release tag.' }
    Write-Step 'Latest Spec Kit release' $release.tag_name
    Write-Step "Download and initialise Spec Kit for $integration"
    & uvx.exe --from ('git+https://github.com/github/spec-kit.git@' + $release.tag_name) specify init --integration $integration --script ps --ignore-agent-tools $project
    if ($LASTEXITCODE -ne 0) { throw "Spec Kit setup failed (exit $LASTEXITCODE). Check the output above and your internet connection." }
    & git.exe -C $project init -q
    if ($LASTEXITCODE -ne 0) { throw "Git initialization failed (exit $LASTEXITCODE). Check folder permissions." }
    # Windows PowerShell passes spaces as part of the argument. Escape embedded quotes only.
    $gitNameArgument = $gitName -replace '(\\*)"', '$1$1\"'
    & git.exe -C $project config --local user.name $gitNameArgument
    if ($LASTEXITCODE -ne 0) { throw "Could not set the local Git author name (exit $LASTEXITCODE)." }
    Write-Step 'Spec Kit project' 'created'
    Write-Step 'Local Git repository' 'ready'
}

function Show-Remote($path) {
    $remotes = @(git.exe -C $path remote)
    if ($LASTEXITCODE -ne 0) { throw "Could not read the local Git repository (exit $LASTEXITCODE)." }
    if (!$remotes.Count) { return $false }
    Write-Host -ForegroundColor $heading 'This project is already connected to a remote repository.'
    foreach ($remote in $remotes) {
        $url = git.exe -C $path remote get-url $remote
        # Do not print credentials embedded in HTTPS URLs.
        $safeUrl = ($url -replace '^(https?://).*@', '$1') -replace '[?#].*$', ''
        Write-Host -ForegroundColor $detail "Remote repository ($remote): $safeUrl"
    }
    Write-Host 'No changes have been made. Use Git to commit and push further changes.'
    return $true
}

function Publish-Project($project, $path, [ValidateSet('private','public')]$visibility) {
    Confirm-Tool 'gh.exe' 'GitHub.cli' 'GitHub CLI' 'https://cli.github.com/'
    Show-Panel 'GitHub Sign-in' @(
        'If asked, open the GitHub link and enter the verification code below.'
        'Authorise GitHub CLI, then return to this window.'
    )
    Write-Step 'Check GitHub sign-in'
    $env:GH_HOST = 'github.com'
    & gh.exe auth status --hostname github.com
    if ($LASTEXITCODE -ne 0) {
        $env:GH_PROMPT_DISABLED = '1'
        & gh.exe auth login --hostname github.com --git-protocol https --web
        if ($LASTEXITCODE -ne 0) {
            throw "GitHub sign-in was unsuccessful (exit $LASTEXITCODE).`n- Check your internet connection.`n- Run setup again using the same project name and follow the sign-in instructions."
        }
    }
    $accountJson = & gh.exe api user --hostname github.com
    if ($LASTEXITCODE -ne 0) { throw "Could not look up the signed-in GitHub account (exit $LASTEXITCODE)." }
    $account = ($accountJson -join [Environment]::NewLine) | ConvertFrom-Json
    Write-Step 'GitHub account' $account.login
    $repoName = $account.login + '/' + ($project -replace ' +', '-')
    Write-Host -ForegroundColor $heading "Publish to a $visibility GitHub repository"
    Write-Host 'New commits in this project will use your GitHub no-reply email.'
    Write-Host 'Existing commits keep their original author details.'
    # Recheck after sign-in before modifying the repository.
    if (Show-Remote $path) { exit 0 }
    $gitEmail = '{0}+{1}@users.noreply.github.com' -f $account.id, $account.login
    & git.exe -C $path config --local user.email $gitEmail
    if ($LASTEXITCODE -ne 0) { throw 'Could not set the Git author email.' }
    & git.exe -C $path rev-parse --verify --quiet HEAD > $null
    if ($LASTEXITCODE -eq 1) {
        Write-Step 'Create first commit'
        & git.exe -C $path add --all
        if ($LASTEXITCODE -ne 0) { throw 'Could not stage the project files.' }
        & git.exe -C $path commit -m 'Initial Spec Kit setup'
        if ($LASTEXITCODE -ne 0) { throw 'Could not create the initial commit.' }
        Write-Step 'First commit' 'saved'
    } elseif ($LASTEXITCODE -eq 0) {
        Write-Step 'Use existing commits' 'ready'
    } else {
        throw 'Could not check the current commit. Publishing stopped.'
    }
    # Only a successful creation in this run permits the initial push.
    Write-Step "Create $visibility repository $repoName"
    & gh.exe repo create $repoName "--$visibility"
    if ($LASTEXITCODE -ne 0) {
        throw "Could not create the $visibility repository (exit $LASTEXITCODE).`n- Check your connection and whether $repoName already exists on GitHub.`n- Nothing was pushed. Your commits are saved locally."
    }
    $repoUrl = 'https://github.com/' + $repoName
    & git.exe -C $path remote add origin $repoUrl
    if ($LASTEXITCODE -ne 0) { throw "Created $repoUrl but could not connect it. Check git remote -v before adding origin manually." }
    Write-Step "$visibility repository" 'created'
    Write-Step 'Push committed files'
    & git.exe -C $path -c 'credential.helper=' -c 'credential.helper=!gh auth git-credential' push --set-upstream origin HEAD
    if ($LASTEXITCODE -ne 0) {
        throw "Push failed (exit $LASTEXITCODE). Your commits are saved locally.`n- Check your connection and verify origin with git remote -v.`n- If it points to $repoUrl, retry with git push -u origin HEAD."
    }
    Write-Step 'Push committed files' 'complete'
}

function Show-Result($project, $path, $assistant, $visibility) {
    $published = $visibility -ne 'local'
    $title = 'Project created successfully'
    $repository = 'Local Git'
    if ($published) {
        $title = 'Project published successfully'
        $repository = "Local Git + $visibility GitHub"
    }
    $summary = @(
        "Project          $project"
        "Target path      $path"
        if ($assistant) { "Coding assistant $assistant" }
        "Repository       $repository"
    )
    if ($published) {
        $url = git.exe -C $path remote get-url origin
        $summary += "GitHub           $url"
    }
    Show-Panel $title $summary $success
    $next = @('1. Open the project folder in your preferred editor.')
    if ($published) {
        $next += '2. Your committed files are on GitHub. Commit and push future changes with Git.'
    } else {
        $next += '2. Make your first commit when ready.'
        $next += '3. To publish later, rerun setup and enter the same project name.'
    }
    Show-Panel 'Next Steps' $next
}

$localReady = $false
try {
    Show-Banner
    $settings = Read-Settings
    $projectsDir = $settings.Folder
    Show-Panel 'Spec Kit Project Setup' @(
        "Git author       $($settings.Author)"
        "Source folder    $projectsDir"
    )
    Write-Host -ForegroundColor $muted 'Enter a new folder name to create a project or an existing one to publish it.'
    Write-Host -ForegroundColor $muted 'Leave the name blank to cancel.'
    $assistant = $null
    $resume = $false
    while ($true) {
        $project = Read-SetupInput 'Project name'
        if (!$project) { exit 0 }
        if ($project -cnotmatch '\A[A-Za-z0-9_][A-Za-z0-9 _-]*\z' -or $project.EndsWith(' ') -or $project -match '\A(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])\z') {
            Write-Host -ForegroundColor $warning '[WARNING] Start with a letter, number or underscore. Avoid reserved names and trailing spaces. Spaces and hyphens are allowed after the first character.'
            continue
        }
        $projectPath = Join-Path $projectsDir $project
        $existing = Test-Path -LiteralPath $projectPath
        if ($existing -and (!([IO.Directory]::Exists((Join-Path $projectPath '.git'))) -or !([IO.Directory]::Exists((Join-Path $projectPath '.specify'))))) {
            Write-Host -ForegroundColor $warning '[WARNING] This name is already in use outside a recognised Spec Kit project. Please enter a different project name.'
            continue
        }
        Write-Host -ForegroundColor $heading 'Check required tools'
        Write-Host 'Missing tools are installed automatically. Approve installation if prompted.'
        Confirm-Tool 'git.exe' 'Git.Git' 'Git for Windows' 'https://git-scm.com/install/windows'
        if (!$existing) { break }
        Show-Panel 'Existing Local Git Project' @("Project      $project", "Target path  $projectPath")
        if (Show-Remote $projectPath) { exit 0 }
        Show-Panel 'Review Before Publishing' @(
            'No commits yet? The first commit includes all non-ignored files.'
            'Otherwise, only commits are pushed. Uncommitted changes stay local.'
        ) $warning
        $resume = $true
        break
    }

    if (!$resume) {
        Show-Panel 'Choose your coding assistant' -Menu @(
            '[1] Claude Code'
            '[2] Codex'
            '[3] GitHub Copilot'
            ''
            '    Spec Kit adds configuration files for the assistant you choose.'
        )
        $selection = Read-SetupInput 'Enter your choice [1/2/3]' '123'
        if ($selection -eq 0) { exit 0 }
        if ($selection -notin 1,2,3) { throw 'Could not read the assistant choice.' }
        $assistant = @('Claude Code','Codex','GitHub Copilot')[$selection - 1]
        $integration = @('claude','codex','copilot')[$selection - 1]
    }

    # Keep the project name and assistant when returning from public confirmation.
    $menuTitle = if ($resume) { 'Publish this local project?' } else { 'Choose a repository' }
    $options = @(
        if ($resume) {
            '[1] Keep local and cancel'
            '    ↳ Exit without changing your project.'
        } else {
            '[1] Local Git only'
            '    ↳ Keep files on this PC. Rerun setup to publish later.'
        }
        ''
        '[2] Local Git + private GitHub'
        '    ↳ Only people with access can view the repository.'
        ''
        '[3] Local Git + public GitHub'
        '    ↳ Anyone can view the files and commit history.'
        ''
        if ($resume) {
            '    Both GitHub options publish your current branch once.'
        } else {
            '    Both GitHub options create and push the first commit.'
        }
    )

    while ($true) {
        Show-Panel $menuTitle $options -Menu
        $selection = Read-SetupInput 'Enter your choice [1/2/3]' '123'
        if ($selection -eq 0) { exit 0 }
        if ($selection -notin 1,2,3) { throw 'Could not read the repository choice.' }
        $visibility = @('local','private','public')[$selection - 1]
        if ($resume -and $visibility -eq 'local') { exit 0 }
        if ($visibility -ne 'public') { break }

        Show-Panel 'WARNING: Public GitHub Repository' @(
            "Project: $projectPath"
            'Anyone can see files, commit history and author details.'
            'No commits yet? Setup includes all non-ignored files.'
            'Check files and history for secrets, personal data and confidential information.'
            ''
            '[Y]          Publish publicly'
            '[N or Enter] Back to repository options'
        ) $warning -Menu
        do {
            $answer = Read-SetupInput 'Publish publicly? [Y/N]'
        } until ($answer -match '^(y(es)?|no?)?$')
        if ($answer -match '^y') { break }
    }

    if (!$resume) {
        Write-Host -ForegroundColor $heading 'Prepare Spec Kit project'
        Write-Step 'Coding assistant' $assistant
        New-ProjectFiles $project $integration $settings.Author
        if ($integration -eq 'codex') { Write-Host -ForegroundColor $detail "Codex skills: $projectPath\.agents\skills" }
        if ($integration -eq 'copilot') { Write-Host -ForegroundColor $detail "Copilot files: $projectPath\.github" }
    }
    $localReady = $true
    if ($visibility -ne 'local') { Publish-Project $project $projectPath $visibility }
    Show-Result $project $projectPath $assistant $visibility
    exit 0
} catch {
    $message = "[ERROR] " + $_.Exception.Message
    if ([Console]::IsErrorRedirected) {
        [Console]::Error.WriteLine($message)
    } else {
        Show-Panel 'Setup Error' @($message) $failure
    }
    if ($localReady) { Write-Host -ForegroundColor $detail "Your local project has been saved at $projectPath." }
    exit 1
}
