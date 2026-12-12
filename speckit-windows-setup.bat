@echo off
setlocal EnableExtensions DisableDelayedExpansion
set "SPECKIT_README=%~dp0README.md"

where git.exe >nul 2>&1
if errorlevel 1 (
    echo Git for Windows is required to download Spec Kit and initialize the repository.
    echo https://git-scm.com/install/windows
    goto failed
)

set "SPECKIT_SETUP_BATCH=%~f0"
powershell.exe -NoProfile -Command "$parts = [IO.File]::ReadAllText($env:SPECKIT_SETUP_BATCH) -split '(?m)^:setup\r?$', 2; & ([scriptblock]::Create($parts[1]))"
set "SPECKIT_EXIT_CODE=%errorlevel%"
pause
exit /b %SPECKIT_EXIT_CODE%

:failed
pause
exit /b 1

:setup
$ErrorActionPreference = 'Stop'
$readme = $env:SPECKIT_README
if (!(Test-Path -LiteralPath $readme -PathType Leaf)) { throw ('Could not find ' + $readme) }
$settings = [IO.File]::ReadAllText($readme)
$projectsDir = [regex]::Match($settings, '(?m)^Source folder:([^\r\n]*)').Groups[1].Value.Trim()
if (!$projectsDir) { $projectsDir = 'C:\Projects' }
if ($projectsDir -notmatch '^(?:[A-Za-z]:[\\/]|\\\\)') { throw ('Enter a full Windows path after Source folder: in ' + $readme) }
$projectsDir = [IO.Directory]::CreateDirectory($projectsDir).FullName
Set-Location -LiteralPath $projectsDir

$resume = $false
while ($true) {
    $project = Read-Host 'Project folder name (blank to cancel)'
    if (!$project) { exit 0 }
    if ($project -cnotmatch '\A[A-Za-z0-9_][A-Za-z0-9 _-]*\z' -or $project.EndsWith(' ') -or $project -match '\A(CON|PRN|AUX|NUL|COM[1-9]|LPT[1-9])\z') {
        Write-Host 'Use letters, numbers, spaces, underscores or hyphens, with no leading hyphen or trailing space.'; continue
    }
    $projectPath = Join-Path $projectsDir $project
    if (Test-Path -LiteralPath $projectPath) {
        if ([IO.Directory]::Exists((Join-Path $projectPath '.git')) -and [IO.Directory]::Exists((Join-Path $projectPath '.specify'))) {
            if ((Read-Host 'Publish this existing project to private GitHub? [y/N]') -match '^y(?:es)?$') {
                $resume = $true
                $publishToGitHub = $true
                break
            }
        }
        Write-Host ('That name is already in use in ' + $projectsDir + '. Choose a different name.'); continue
    }
    break
}

if (!$resume) {
    Write-Host ''; Write-Host '  1. Claude Code'; Write-Host '  2. Codex'; Write-Host '  3. GitHub Copilot'
    $integrations = @('claude', 'codex', 'copilot')
    & choice.exe /c 123 /n /m 'Choose an integration [1/2/3]: '
    if ($LASTEXITCODE -eq 0) { exit 0 }
    if ($LASTEXITCODE -gt $integrations.Count) { throw 'Could not read the integration choice.' }
    $integration = $integrations[$LASTEXITCODE - 1]

    Write-Host ''; Write-Host '  1. Local Git repository'; Write-Host '  2. Local Git repository + private GitHub repository'
    & choice.exe /c 12 /n /m 'Choose a repository option [1/2]: '
    if ($LASTEXITCODE -eq 0) { exit 0 }
    if ($LASTEXITCODE -gt 2) { throw 'Could not read the repository choice.' }
    $publishToGitHub = $LASTEXITCODE -eq 2

    $gitName = [regex]::Match($settings, '(?m)^Git author name:([^\r\n]*)').Groups[1].Value.Trim()
    if (!$gitName -or $gitName -match '\p{Cc}') { throw ('Enter your name after Git author name: in ' + $readme) }
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
    function Get-Uvx { Get-Command uvx.exe -CommandType Application -ErrorAction SilentlyContinue }
    if (!(Get-Uvx)) {
        $uvBin = $env:UV_UNMANAGED_INSTALL
        if (!$uvBin) { $uvBin = $env:UV_INSTALL_DIR }
        if (!$uvBin) { $uvBin = Join-Path $env:USERPROFILE '.local\bin' }
        $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + $uvBin
        if (!(Get-Uvx)) {
            Write-Host 'Installing uv...'
            $env:UV_INSTALL_DIR = $uvBin
            & powershell.exe -NoProfile -ExecutionPolicy Bypass -Command {
                $ErrorActionPreference = 'Stop'
                [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
                Invoke-RestMethod -Uri 'https://astral.sh/uv/install.ps1' -TimeoutSec 60 | Invoke-Expression
            }
            if ($LASTEXITCODE -ne 0 -or !(Get-Uvx)) { throw 'uv setup failed. See the output above for details.' }
        }
    }

    Write-Host 'Checking GitHub for the latest Spec Kit release...'
    $release = Invoke-RestMethod -Uri 'https://api.github.com/repos/github/spec-kit/releases/latest' -TimeoutSec 30
    if ($release.tag_name -cnotmatch '\Av[0-9]+\.[0-9]+\.[0-9]+\z') { throw 'GitHub returned an unexpected release tag.' }
    Write-Host ('Setting up Spec Kit ' + $release.tag_name + ' with ' + $integration + '...')
    & uvx.exe --from ('git+https://github.com/github/spec-kit.git@' + $release.tag_name) specify init --integration $integration --script ps --ignore-agent-tools $project
    if ($LASTEXITCODE -ne 0) { throw 'Spec Kit setup failed. See the output above for details.' }
    & git.exe -C $project init -q
    if ($LASTEXITCODE -ne 0) { throw 'Git repository initialization failed. See the output above for details.' }

    # Preserve quotes and trailing backslashes in Git's name argument.
    $quote = [string][char]34
    $gitNameArgument = $quote + ($gitName -replace ('(\\*)' + $quote), ('$1$1\' + $quote) -replace '(\\+)$', '$1$1') + $quote
    & git.exe -C $project config --local user.name $gitNameArgument
    if ($LASTEXITCODE -ne 0) { throw 'Could not set the Git author name for this repository.' }
    Write-Host ''; Write-Host ('Project created at ' + $projectPath + '.')
}

if (!$publishToGitHub) { exit 0 }
$remotes = & git.exe -C $projectPath remote
if ($LASTEXITCODE -ne 0) { throw 'Could not read the local Git repository.' }
if ($remotes) { throw 'This project already has a Git remote.' }

$env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
if (!(Get-Command gh.exe -CommandType Application -ErrorAction SilentlyContinue)) {
    if (!(Get-Command winget.exe -CommandType Application -ErrorAction SilentlyContinue)) { throw 'GitHub CLI is required to publish. Install it from https://cli.github.com/.' }
    Write-Host 'Installing GitHub CLI...'
    & winget.exe install --id GitHub.cli --exact --source winget
    if ($LASTEXITCODE -ne 0) { throw 'GitHub CLI installation failed. The local project is ready.' }
    $env:Path += ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + [Environment]::GetEnvironmentVariable('Path', 'Machine')
    if (!(Get-Command gh.exe -CommandType Application -ErrorAction SilentlyContinue)) { throw 'GitHub CLI is not on PATH. Open a new terminal to use it with the local project.' }
}

$env:GH_HOST = 'github.com'
& gh.exe auth status --hostname github.com
if ($LASTEXITCODE -ne 0) {
    # Print the device URL and start polling without waiting for terminal input.
    $env:GH_PROMPT_DISABLED = '1'
    & gh.exe auth login --hostname github.com --git-protocol https --web
    if ($LASTEXITCODE -ne 0) { throw 'GitHub sign-in failed. The local project is ready.' }
}
$accountJson = & gh.exe api user --hostname github.com
if ($LASTEXITCODE -ne 0) { throw 'Could not look up the signed-in GitHub account.' }
$account = ($accountJson -join [Environment]::NewLine) | ConvertFrom-Json

$gitEmail = '{0}+{1}@users.noreply.github.com' -f $account.id, $account.login
& git.exe -C $projectPath config --local user.email $gitEmail
if ($LASTEXITCODE -ne 0) { throw 'Could not set the Git author email.' }
& git.exe -C $projectPath rev-parse --verify --quiet HEAD > $null
if ($LASTEXITCODE -ne 0) {
    & git.exe -C $projectPath add --all
    if ($LASTEXITCODE -ne 0) { throw 'Could not stage the project files.' }
    & git.exe -C $projectPath commit -m 'Initial Spec Kit setup'
    if ($LASTEXITCODE -ne 0) { throw 'Could not create the initial commit.' }
}

$repoName = $account.login + '/' + ($project -replace ' +', '-')
& gh.exe repo create $repoName --private
if ($LASTEXITCODE -ne 0) { throw 'GitHub repository creation failed. The initial commit is saved locally.' }
$repoUrl = 'https://github.com/' + $repoName
& git.exe -C $projectPath remote add origin $repoUrl
if ($LASTEXITCODE -ne 0) { throw ('Could not connect the local repository to ' + $repoUrl) }
& git.exe -C $projectPath -c 'credential.helper=' -c 'credential.helper=!gh auth git-credential' push --set-upstream origin HEAD
if ($LASTEXITCODE -ne 0) { throw ('Push failed. The initial commit is saved locally and the private repository is at ' + $repoUrl) }
Write-Host ('Published to ' + $repoUrl)
