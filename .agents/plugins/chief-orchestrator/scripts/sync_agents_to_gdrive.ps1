param(
    [string]$RootFolderId = "1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia",
    [string]$PluginsRoot = "C:\Users\傅宗昱\.gemini\config\plugins",
    [string]$RegistryPath = "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\skills\agent-orchestration\references\agent-registry.md",
    [string]$ManifestPath = "C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\gdrive_sync_manifest.json",
    [string[]]$ExtraPlugins = @(),
    [switch]$DryRun,
    [switch]$Force
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

if (-not (Get-Command gdrive -ErrorAction SilentlyContinue)) {
    throw "找不到 gdrive CLI，請先確認 Google Drive 外掛已就緒。"
}

function Invoke-GDriveRaw {
    param(
        [string[]]$GArgs,
        [int]$MaxRetries = 5
    )
    for ($attempt = 0; $attempt -le $MaxRetries; $attempt++) {
        $raw = & gdrive @GArgs 2>&1
        $text = ($raw | ForEach-Object { $_.ToString() } | Out-String).Trim()
        if ($LASTEXITCODE -eq 0) {
            return $text
        }
        $isRateLimit = ($text -match 'RATE_LIMIT_EXCEEDED|rateLimitExceeded|Quota exceeded|Error 429|Error 503')
        if ($isRateLimit -and $attempt -lt $MaxRetries) {
            $waitSec = [math]::Pow(2, $attempt + 1)
            Write-Warning "Drive API 暫時限流，等待 ${waitSec}s 後重試 ($($attempt + 1)/$MaxRetries)..."
            Start-Sleep -Seconds $waitSec
            continue
        }
        throw "gdrive $($GArgs -join ' ') 失敗：$text"
    }
}

function Invoke-GDriveJson {
    param([string[]]$GArgs)
    $text = Invoke-GDriveRaw -GArgs $GArgs
    if ([string]::IsNullOrWhiteSpace($text)) {
        return $null
    }
    try {
        return ($text | ConvertFrom-Json)
    } catch {
        throw "無法解析 JSON（原始輸出）：$text"
    }
}

function Invoke-GDriveMutateId {
    param([string[]]$GArgs)
    $text = Invoke-GDriveRaw -GArgs $GArgs
    if ([string]::IsNullOrWhiteSpace($text)) {
        return $null
    }
    try {
        $obj = $text | ConvertFrom-Json
        if ($obj -and $obj.id) { return [string]$obj.id }
    } catch {
        # gdrive mutate mkdir/upload 可能回傳純文字而非 JSON
    }
    if ($text -match 'ID:\s*([A-Za-z0-9_-]{10,})') {
        return $Matches[1]
    }
    if ($text -match '\b([A-Za-z0-9_-]{20,})\b') {
        return $Matches[1]
    }
    throw "無法從 gdrive 輸出取得檔案 ID：$text"
}

function Get-MimeType {
    param([string]$FileName)
    $ext = [System.IO.Path]::GetExtension($FileName).ToLowerInvariant()
    switch ($ext) {
        ".md"   { return "text/markdown" }
        ".json" { return "application/json" }
        ".svg"  { return "image/svg+xml" }
        ".ps1"  { return "text/plain" }
        ".py"   { return "text/x-python" }
        ".js"   { return "text/javascript" }
        ".mjs"  { return "text/javascript" }
        ".ts"   { return "text/plain" }
        ".yaml" { return "text/yaml" }
        ".yml"  { return "text/yaml" }
        ".txt"  { return "text/plain" }
        ".html" { return "text/html" }
        ".png"  { return "image/png" }
        ".jpg"  { return "image/jpeg" }
        ".jpeg" { return "image/jpeg" }
        ".webp" { return "image/webp" }
        default { return $null }
    }
}

# 1. 解析要同步的自訂 Agent 外掛清單（永遠包含 chief-orchestrator + agent-registry.md 內登記的外掛目錄）
$pluginSet = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::OrdinalIgnoreCase)
[void]$pluginSet.Add("chief-orchestrator")

if (Test-Path $RegistryPath) {
    $regText = Get-Content -Path $RegistryPath -Raw -Encoding UTF8
    $matches = [regex]::Matches($regText, '外掛目錄：\x60([a-zA-Z0-9._-]+)\x60')
    foreach ($m in $matches) {
        $dirName = $m.Groups[1].Value.Trim()
        if ($dirName) {
            [void]$pluginSet.Add($dirName)
        }
    }
}
foreach ($ep in $ExtraPlugins) {
    if ($ep) { [void]$pluginSet.Add($ep.Trim()) }
}

$plugins = @($pluginSet | Sort-Object)
Write-Host "=== 總長 Agent → Google Drive 同步 ==="
Write-Host "目標雲端資料夾 ID: $RootFolderId"
Write-Host "偵測到要同步的 Agent 外掛 ($($plugins.Count)): $($plugins -join ', ')"
if ($DryRun) { Write-Host "[DryRun 模式] 不會實際寫入雲端" }

# 2. 載入本地同步雜湊紀錄
$manifest = @{}
if (Test-Path $ManifestPath) {
    try {
        $loaded = Get-Content -Path $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($loaded -and $loaded.files) {
            foreach ($prop in $loaded.files.PSObject.Properties) {
                $manifest[$prop.Name] = @{
                    fileId = $prop.Value.fileId
                    sha256 = $prop.Value.sha256
                    size   = $prop.Value.size
                }
            }
        }
    } catch {
        Write-Warning "同步紀錄讀取失敗，將重建：$($_.Exception.Message)"
    }
}

$ignoreNames = @(".DS_Store", "Thumbs.db", "__pycache__", "node_modules", ".git")
$ignoreExts  = @(".tmp", ".bak")

$stats = [ordered]@{
    foldersCreated = 0
    uploaded       = 0
    updated        = 0
    unchanged      = 0
    extraRemote    = 0
}
$extraList = New-Object System.Collections.Generic.List[string]

function Get-ChildMap {
    param([string]$FolderId)
    $items = Invoke-GDriveJson -GArgs @("readonly", "ls", $FolderId, "--max", "0", "--json")
    $map = @{}
    if ($null -eq $items) { return $map }
    foreach ($it in @($items)) {
        if ($null -ne $it -and $it.name) {
            $map[$it.name] = $it
        }
    }
    return $map
}

function Sync-Directory {
    param(
        [string]$LocalDir,
        [string]$RemoteFolderId,
        [string]$RelPrefix,
        [switch]$IsNewFolder
    )
    $childMap = if ($IsNewFolder) { @{} } else { Get-ChildMap -FolderId $RemoteFolderId }
    $seenNames = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)

    $entries = Get-ChildItem -Path $LocalDir -Force | Sort-Object @{Expression={$_.PSIsContainer}; Descending=$false}, Name
    foreach ($entry in $entries) {
        if ($ignoreNames -contains $entry.Name) { continue }
        if (-not $entry.PSIsContainer -and ($ignoreExts -contains $entry.Extension.ToLowerInvariant())) { continue }

        $relPath = if ($RelPrefix) { "$RelPrefix/$($entry.Name)" } else { $entry.Name }
        [void]$seenNames.Add($entry.Name)

        if ($entry.PSIsContainer) {
            $isSubNew = $false
            if ($childMap.ContainsKey($entry.Name) -and $childMap[$entry.Name].mimeType -eq "application/vnd.google-apps.folder") {
                $subId = $childMap[$entry.Name].id
            } else {
                if ($DryRun) {
                    Write-Host "[MKDIR] $relPath/"
                    $stats.foldersCreated++
                    continue
                }
                Write-Host "[MKDIR] $relPath/"
                $subId = Invoke-GDriveMutateId -GArgs @("mutate", "mkdir", $entry.Name, "--parent", $RemoteFolderId, "--json")
                if (-not $subId) { throw "建立雲端資料夾失敗：$relPath" }
                $stats.foldersCreated++
                $isSubNew = $true
            }
            Sync-Directory -LocalDir $entry.FullName -RemoteFolderId $subId -RelPrefix $relPath -IsNewFolder:$isSubNew
        } else {
            $hash = (Get-FileHash -Path $entry.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            $size = [int64]$entry.Length
            $mime = Get-MimeType -FileName $entry.Name

            if ($childMap.ContainsKey($entry.Name) -and $childMap[$entry.Name].mimeType -ne "application/vnd.google-apps.folder") {
                $remote = $childMap[$entry.Name]
                $cached = $manifest[$relPath]
                $isSame = (-not $Force) -and $cached -and ($cached.fileId -eq $remote.id) -and ($cached.sha256 -eq $hash) -and ([int64]$cached.size -eq $size)
                if ($isSame) {
                    $stats.unchanged++
                    continue
                }
                if ($DryRun) {
                    Write-Host "[UPDATE] $relPath"
                    $stats.updated++
                    continue
                }
                Write-Host "[UPDATE] $relPath"
                $gArgs = @("mutate", "update", $remote.id, $entry.FullName, "--json")
                if ($mime) { $gArgs += @("--mime-type", $mime) }
                [void](Invoke-GDriveRaw -GArgs $gArgs)
                $manifest[$relPath] = @{
                    fileId = $remote.id
                    sha256 = $hash
                    size   = $size
                }
                $stats.updated++
            } else {
                if ($DryRun) {
                    Write-Host "[UPLOAD] $relPath"
                    $stats.uploaded++
                    continue
                }
                Write-Host "[UPLOAD] $relPath"
                $gArgs = @("mutate", "upload", $entry.FullName, "--parent", $RemoteFolderId, "--json")
                if ($mime) { $gArgs += @("--mime-type", $mime) }
                $newId = Invoke-GDriveMutateId -GArgs $gArgs
                if (-not $newId) { throw "上傳檔案失敗：$relPath" }
                $manifest[$relPath] = @{
                    fileId = $newId
                    sha256 = $hash
                    size   = $size
                }
                $stats.uploaded++
            }
        }
    }

    foreach ($k in $childMap.Keys) {
        if (-not $seenNames.Contains($k)) {
            $stats.extraRemote++
            $extraPath = if ($RelPrefix) { "$RelPrefix/$k" } else { $k }
            $extraList.Add($extraPath)
        }
    }
}

$rootMap = Get-ChildMap -FolderId $RootFolderId
$seenPlugins = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::Ordinal)

foreach ($plugin in $plugins) {
    $localPluginDir = Join-Path $PluginsRoot $plugin
    if (-not (Test-Path $localPluginDir)) {
        Write-Warning "本機找不到外掛目錄，略過：$localPluginDir"
        continue
    }
    [void]$seenPlugins.Add($plugin)

    $isPluginNew = $false
    if ($rootMap.ContainsKey($plugin) -and $rootMap[$plugin].mimeType -eq "application/vnd.google-apps.folder") {
        $pluginFolderId = $rootMap[$plugin].id
    } else {
        if ($DryRun) {
            Write-Host "[MKDIR] $plugin/"
            $stats.foldersCreated++
            continue
        }
        Write-Host "[MKDIR] $plugin/"
        $pluginFolderId = Invoke-GDriveMutateId -GArgs @("mutate", "mkdir", $plugin, "--parent", $RootFolderId, "--json")
        if (-not $pluginFolderId) { throw "建立雲端外掛資料夾失敗：$plugin" }
        $stats.foldersCreated++
        $isPluginNew = $true
    }
    Sync-Directory -LocalDir $localPluginDir -RemoteFolderId $pluginFolderId -RelPrefix $plugin -IsNewFolder:$isPluginNew
}

foreach ($rk in $rootMap.Keys) {
    if (-not $seenPlugins.Contains($rk) -and $rk -ne "Agent 總覽與功能速查表") {
        $stats.extraRemote++
        $extraList.Add($rk)
    }
}

if (-not $DryRun) {
    $manifestDir = Split-Path -Parent $ManifestPath
    if (-not (Test-Path $manifestDir)) {
        New-Item -ItemType Directory -Path $manifestDir -Force | Out-Null
    }
    $outObj = [ordered]@{
        rootFolderId = $RootFolderId
        lastSyncUtc  = (Get-Date).ToUniversalTime().ToString("o")
        plugins      = $plugins
        files        = $manifest
    }
    $outObj | ConvertTo-Json -Depth 6 | Set-Content -Path $ManifestPath -Encoding UTF8
    $stateScript = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "update_sync_state.ps1"
    if (Test-Path $stateScript) {
        & $stateScript -Target "gdrive" -PluginsRoot $PluginsRoot -RegistryPath $RegistryPath
    }
}

Write-Host ""
Write-Host "=== 同步完成摘要 ==="
Write-Host "新建資料夾: $($stats.foldersCreated)"
Write-Host "新增上傳:   $($stats.uploaded)"
Write-Host "覆蓋更新:   $($stats.updated)"
Write-Host "內容未變:   $($stats.unchanged)"
Write-Host "雲端額外項: $($stats.extraRemote) (不自動刪除)"
if ($extraList.Count -gt 0) {
    Write-Host "雲端額外清單："
    foreach ($ex in $extraList) { Write-Host "  - $ex" }
}
