param(
    [string]$Message = "chore(agents): sync custom agents, skills, sheet and html from local",
    [switch]$DryRun,
    [switch]$SkipSheet,
    [switch]$SkipHtml,
    [switch]$SkipDrive,
    [switch]$SkipGitHub
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. 先同步 Google 試算表與本機 HTML 速查表（讓最新 HTML 一併被雲端 Drive / GitHub 同步帶走）
if (-not ($SkipSheet -and $SkipHtml)) {
    $shArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $scriptDir "sync_agent_sheet.ps1"))
    if ($DryRun -or $SkipSheet) { $shArgs += "-SkipSheet" }
    if ($SkipHtml) { $shArgs += "-SkipHtml" }
    & pwsh @shArgs
    if ($LASTEXITCODE -ne 0) { throw "試算表／本機 HTML 同步失敗" }
}

# 2. 同步至 GitHub Repo (sky1357953/-Agent)
if (-not $SkipGitHub) {
    $ghArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $scriptDir "sync_agents_to_github.ps1"), "-Message", $Message)
    if ($DryRun) { $ghArgs += "-DryRun" }
    & pwsh @ghArgs
    if ($LASTEXITCODE -ne 0) { throw "GitHub 同步失敗" }
}

# 3. 同步至 Google Drive (Agent/)
if (-not $SkipDrive) {
    $gdArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $scriptDir "sync_agents_to_gdrive.ps1"))
    if ($DryRun) { $gdArgs += "-DryRun" }
    & pwsh @gdArgs
    if ($LASTEXITCODE -ne 0) { throw "Google Drive 同步失敗" }
}
