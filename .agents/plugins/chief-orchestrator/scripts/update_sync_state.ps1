param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("sheet", "github", "gdrive")]
    [string]$Target,
    [string]$Commit = "",
    [string]$PluginsRoot = "C:\Users\傅宗昱\.gemini\config\plugins",
    [string]$RegistryPath = "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\skills\agent-orchestration\references\agent-registry.md",
    [string]$StatePath = "C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\last_sync_state.json"
)

$ErrorActionPreference = "Stop"
$ignoreNames = @(".DS_Store", "Thumbs.db", "__pycache__", "node_modules", ".git")
$ignoreExts  = @(".tmp", ".bak")

$pluginSet = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::OrdinalIgnoreCase)
[void]$pluginSet.Add("chief-orchestrator")
if (Test-Path $RegistryPath) {
    $regText = Get-Content -Path $RegistryPath -Raw -Encoding UTF8
    foreach ($m in [regex]::Matches($regText, '外掛目錄：\x60([a-zA-Z0-9._-]+)\x60')) {
        $d = $m.Groups[1].Value.Trim()
        if ($d) { [void]$pluginSet.Add($d) }
    }
}

$maxMs = [int64]0
$epoch = [datetime]::new(1970, 1, 1, 0, 0, 0, [DateTimeKind]::Utc)
foreach ($p in $pluginSet) {
    $pDir = Join-Path $PluginsRoot $p
    if (-not (Test-Path $pDir)) { continue }
    Get-ChildItem -Path $pDir -Recurse -File -Force | ForEach-Object {
        $rel = $_.FullName.Substring($pDir.Length)
        $parts = $rel -split '[\\/]'
        if ($parts | Where-Object { $ignoreNames -contains $_ }) { return }
        if ($ignoreExts -contains $_.Extension.ToLowerInvariant()) { return }
        $ms = [int64][math]::Floor(($_.LastWriteTimeUtc - $epoch).TotalMilliseconds)
        if ($ms -gt $maxMs) { $maxMs = $ms }
    }
}

$state = @{}
if (Test-Path $StatePath) {
    try {
        $raw = Get-Content -Path $StatePath -Raw -Encoding UTF8
        $loaded = $raw | ConvertFrom-Json -AsHashtable
        if ($loaded) { $state = $loaded }
    } catch {
        $state = @{}
    }
}

$entry = @{
    syncedAt         = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    maxPluginMtimeMs = $maxMs
}
if ($Commit) { $entry["commit"] = $Commit }
$state[$Target] = $entry

$dir = Split-Path -Parent $StatePath
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
[System.IO.File]::WriteAllText($StatePath, (ConvertTo-Json -InputObject $state -Depth 4), [System.Text.UTF8Encoding]::new($false))
