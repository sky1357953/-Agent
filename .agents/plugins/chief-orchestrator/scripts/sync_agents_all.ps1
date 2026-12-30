param(
    [string]$Message = "chore(agents): sync custom agents and skills from local",
    [switch]$DryRun,
    [switch]$SkipDrive,
    [switch]$SkipGitHub
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

if (-not $SkipGitHub) {
    $ghArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $scriptDir "sync_agents_to_github.ps1"), "-Message", $Message)
    if ($DryRun) { $ghArgs += "-DryRun" }
    & pwsh @ghArgs
    if ($LASTEXITCODE -ne 0) { throw "GitHub 同步失敗" }
}

if (-not $SkipDrive) {
    $gdArgs = @("-ExecutionPolicy", "Bypass", "-File", (Join-Path $scriptDir "sync_agents_to_gdrive.ps1"))
    if ($DryRun) { $gdArgs += "-DryRun" }
    & pwsh @gdArgs
    if ($LASTEXITCODE -ne 0) { throw "Google Drive 同步失敗" }
}
