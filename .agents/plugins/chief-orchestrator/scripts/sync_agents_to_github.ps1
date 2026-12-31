param(
    [string]$Repo = "sky1357953/-Agent",
    [string]$Branch = "main",
    [string]$PluginsRoot = "C:\Users\傅宗昱\.gemini\config\plugins",
    [string]$RegistryPath = "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\skills\agent-orchestration\references\agent-registry.md",
    [string[]]$ExtraPlugins = @(),
    [string]$Message = "chore(agents): sync custom agents and skills from local",
    [string]$StageDir = "C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\github-stage",
    [switch]$StageOnly,
    [switch]$DryRun
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

if (-not (Get-Command gh -ErrorAction SilentlyContinue) -and -not $StageOnly) {
    throw "找不到 gh CLI，請先確認 GitHub 外掛已安裝並登入。"
}

# 1. 解析要同步的自訂 Agent 外掛清單（永遠包含 chief-orchestrator + agent-registry.md 內登記的外掛目錄）
$pluginSet = New-Object System.Collections.Generic.HashSet[string] ([System.StringComparer]::OrdinalIgnoreCase)
[void]$pluginSet.Add("chief-orchestrator")

if (Test-Path $RegistryPath) {
    $regText = Get-Content -Path $RegistryPath -Raw -Encoding UTF8
    $matches = [regex]::Matches($regText, '外掛目錄：\x60([a-zA-Z0-9._-]+)\x60')
    foreach ($m in $matches) {
        $dirName = $m.Groups[1].Value.Trim()
        if ($dirName) { [void]$pluginSet.Add($dirName) }
    }
}
foreach ($ep in $ExtraPlugins) {
    if ($ep) { [void]$pluginSet.Add($ep.Trim()) }
}
$plugins = @($pluginSet | Sort-Object)

Write-Host "=== 總長 Agent → GitHub 同步 ==="
Write-Host "目標 Repo: $Repo ($Branch)"
Write-Host "偵測到 Agent 外掛 ($($plugins.Count)): $($plugins -join ', ')"
if ($DryRun) { Write-Host "[DryRun 模式] 不會建立 commit" }

# 2. 組裝要寫入 Repo 的虛擬檔案表 (repoPath -> byte[])
$ignoreNames = @(".DS_Store", "Thumbs.db", "__pycache__", "node_modules", ".git")
$ignoreExts  = @(".tmp", ".bak")

$desiredFiles = [System.Collections.Generic.SortedDictionary[string, byte[]]]::new([System.StringComparer]::Ordinal)

function Add-DirectoryToDesired {
    param(
        [string]$LocalDir,
        [string]$RepoPrefix
    )
    $entries = Get-ChildItem -Path $LocalDir -Force | Sort-Object Name
    foreach ($entry in $entries) {
        if ($ignoreNames -contains $entry.Name) { continue }
        if (-not $entry.PSIsContainer -and ($ignoreExts -contains $entry.Extension.ToLowerInvariant())) { continue }

        $repoPath = "$RepoPrefix/$($entry.Name)"
        if ($entry.PSIsContainer) {
            Add-DirectoryToDesired -LocalDir $entry.FullName -RepoPrefix $repoPath
        } else {
            $bytes = [System.IO.File]::ReadAllBytes($entry.FullName)
            $desiredFiles[$repoPath] = $bytes
        }
    }
}

$skillNames = New-Object System.Collections.Generic.List[string]
foreach ($plugin in $plugins) {
    $pluginDir = Join-Path $PluginsRoot $plugin
    if (-not (Test-Path $pluginDir)) {
        Write-Warning "本機找不到外掛目錄，略過：$pluginDir"
        continue
    }
    # 完整外掛鏡像 -> .agents/plugins/<plugin>/
    Add-DirectoryToDesired -LocalDir $pluginDir -RepoPrefix ".agents/plugins/$plugin"

    # 技能展開 -> .agents/skills/<skill>/（供 Antigravity 遠端自動載入）
    $skillsDir = Join-Path $pluginDir "skills"
    if (Test-Path $skillsDir) {
        $skillDirs = Get-ChildItem -Path $skillsDir -Directory | Sort-Object Name
        foreach ($sd in $skillDirs) {
            $skillMd = Join-Path $sd.FullName "SKILL.md"
            if (Test-Path $skillMd) {
                Add-DirectoryToDesired -LocalDir $sd.FullName -RepoPrefix ".agents/skills/$($sd.Name)"
                $skillNames.Add("$($sd.Name) ($plugin)")
            }
        }
    }
}

# 產生 Repo 根目錄 README.md 與 AGENTS.md（含動態解析 agent-registry.md 產生的「一句話叫人速查表」）
$quickRows = New-Object System.Collections.Generic.List[string]
$quickRows.Add("| 統籌中樞 | **總長** | ``chief-orchestrator`` | 不確定找誰、要點名、跨組協作、納編新 Agent 或問題歸因 |")
if (Test-Path $RegistryPath) {
    $regLines = Get-Content -Path $RegistryPath -Encoding UTF8
    $curDept = "未分類"
    $curName = ""
    $curId = ""
    $curRole = ""
    function Flush-QuickRow {
        if ($script:curName -and $script:curId -and $script:curRole) {
            $cleanRole = ($script:curRole -replace '\*\*', '' -replace '\|', '／').Trim()
            $script:quickRows.Add("| $script:curDept | **$script:curName** | ``$script:curId`` | $cleanRole |")
        }
        $script:curName = ""; $script:curId = ""; $script:curRole = ""
    }
    foreach ($line in $regLines) {
        if ($line -match '^##\s+.*【([^】]+)】') {
            Flush-QuickRow
            $curDept = $Matches[1].Trim()
        } elseif ($line -match '^##\s+') {
            Flush-QuickRow
            if ($line -match '待觀察|拓撲|雲端同步') { $curDept = "" }
        } elseif ($curDept -and $line -match '^###\s+\d+\.\s+([^（(]+)[（(]\x60([^\x60]+)\x60') {
            Flush-QuickRow
            $curName = $Matches[1].Trim()
            $curId = $Matches[2].Trim()
        } elseif ($curName -and $line -match '^-\s+\*\*核心定位\*\*：\s*(.+)$') {
            $curRole = $Matches[1].Trim()
        }
    }
    Flush-QuickRow
}
$quickTable = (@(
    "| 部門 | 喊法（名稱） | 代號 | 什麼時候找他 |",
    "| :--- | :--- | :--- | :--- |"
) + @($quickRows)) -join "`n"

$pluginBullets = ($plugins | ForEach-Object { "- ``$_``" }) -join "`n"
$skillBullets  = ($skillNames | Sort-Object | ForEach-Object { "- ``$_``" }) -join "`n"
$readmeLines = @(
    "# -Agent",
    "",
    "私人用 Agent 雲端同步倉庫（由本機『總長』``chief-orchestrator`` 自動同步維護）。",
    "",
    "## 一句話叫人速查表（自動由 ``agent-registry.md`` 產生）",
    $quickTable,
    "",
    "> 忘記有誰時，永遠只要喊 **「總長，幫我點名」** 或 **「總長，這個該找誰？」** 即可！",
    "",
    "## 目錄結構",
    "- ``.agents/skills/``：展開自全部 Agent 的技能（共 **$($skillNames.Count)** 項），供 Antigravity 遠端環境自動載入。",
    "- ``.agents/plugins/``：完整 Agent 外掛鏡像（共 **$($plugins.Count)** 個外掛，含 ``agents/*.md``、``plugin.json``、``assets/logo.svg``、``scripts/``）。",
    "- ``AGENTS.md``：遠端工作階段入口規則，總覽『總長』與各部門 Agent 分工。",
    "",
    "## 已納管外掛",
    $pluginBullets,
    "",
    "## 已展開技能（``.agents/skills/``）",
    $skillBullets,
    "",
    "## 同步方式",
    "本機新增 Agent 或增修 SKILL 後執行：",
    "``````powershell",
    'pwsh -ExecutionPolicy Bypass -File "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\scripts\sync_agents_all.ps1"',
    "``````",
    "（同時同步至 GitHub ``$Repo`` 與 Google Drive ``Agent/`` 資料夾）"
)
$readmeContent = ($readmeLines -join "`n") + "`n"
$desiredFiles["README.md"] = [System.Text.Encoding]::UTF8.GetBytes($readmeContent)

$pluginPathBullets = ($plugins | ForEach-Object { "- ``.agents/plugins/$_/``" }) -join "`n"
$agentsLines = @(
    "# 總長與旗下 Agent 遠端入口（AGENTS.md）",
    "",
    "本倉庫存放使用者的自訂 Agent 團隊（預設以**繁體中文為主**輸出）。",
    "",
    "## 一句話叫人速查表（自動由 ``agent-registry.md`` 產生）",
    $quickTable,
    "",
    "## 主動提醒規則",
    "- 若使用者問「點名 / 有哪些 Agent / 速查表 / 該找誰」，請即時讀取 ``.agents/skills/agent-orchestration/references/agent-registry.md`` 並以表格列出最新全員。",
    "- 若使用者的需求明顯對應名冊中某位 Agent 的專長但未點名，請於回覆開頭簡短提示：``💡 這個任務也可以直接喊『<名稱>』（<簡短專長>）``。",
    "",
    "## 快速索引",
    "- **總長（``chief-orchestrator``）**：``.agents/plugins/chief-orchestrator/agents/chief-orchestrator.md``",
    "- **全體名冊與邊界**：``.agents/skills/agent-orchestration/references/agent-registry.md``",
    "- **統一交接協議**：``.agents/skills/agent-orchestration/SKILL.md``",
    "",
    "## 旗下外掛位置",
    $pluginPathBullets,
    "",
    "> 在遠端環境使用時，可直接啟用 ``.agents/skills/`` 內對應技能或直接喊名稱；需要完整角色人設或限制條件時，請一併讀取 ``.agents/plugins/<plugin>/agents/*.md``。"
)
$agentsContent = ($agentsLines -join "`n") + "`n"
$desiredFiles["AGENTS.md"] = [System.Text.Encoding]::UTF8.GetBytes($agentsContent)

$localHtmlPath = "C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\Agent_總覽與功能速查表.html"
if (Test-Path $localHtmlPath) {
    $desiredFiles["Agent_總覽與功能速查表.html"] = [System.IO.File]::ReadAllBytes($localHtmlPath)
}

# 2.5 若指定 StageOnly，將全部檔案輸出至本機暫存鏡像資料夾供外部 gh api / git 推送
if ($StageOnly) {
    if (Test-Path $StageDir) {
        Remove-Item -Path $StageDir -Recurse -Force
    }
    New-Item -ItemType Directory -Path $StageDir -Force | Out-Null
    foreach ($kvp in $desiredFiles.GetEnumerator()) {
        $destPath = Join-Path $StageDir ($kvp.Key -replace '/', '\')
        $destParent = Split-Path -Parent $destPath
        if (-not (Test-Path $destParent)) {
            New-Item -ItemType Directory -Path $destParent -Force | Out-Null
        }
        [System.IO.File]::WriteAllBytes($destPath, $kvp.Value)
    }
    Write-Host "已產生本機鏡像：$StageDir（共 $($desiredFiles.Count) 個檔案）"
    exit 0
}

# 3. 讀取遠端分支 HEAD 與完整檔案樹（用來計算 git blob SHA-1，只上傳有變動的檔案）
$refJson = & gh api "repos/$Repo/git/ref/heads/$Branch" | ConvertFrom-Json
if ($LASTEXITCODE -ne 0 -or -not $refJson.object.sha) {
    throw "無法取得遠端分支 $Branch 的 HEAD commit"
}
$headSha = [string]$refJson.object.sha
$commitJson = & gh api "repos/$Repo/git/commits/$headSha" | ConvertFrom-Json
$baseTreeSha = [string]$commitJson.tree.sha

$remoteTreeJson = & gh api "repos/$Repo/git/trees/${baseTreeSha}?recursive=1" | ConvertFrom-Json
$remoteBlobs = @{}
foreach ($item in $remoteTreeJson.tree) {
    if ($item.type -eq "blob") {
        $remoteBlobs[$item.path] = [string]$item.sha
    }
}

function Get-GitBlobSha1 {
    param([byte[]]$Bytes)
    $header = [System.Text.Encoding]::ASCII.GetBytes("blob $($Bytes.Length)`0")
    $combined = New-Object byte[] ($header.Length + $Bytes.Length)
    [Buffer]::BlockCopy($header, 0, $combined, 0, $header.Length)
    [Buffer]::BlockCopy($Bytes, 0, $combined, $header.Length, $Bytes.Length)
    $sha1 = [System.Security.Cryptography.SHA1]::Create()
    try {
        $hashBytes = $sha1.ComputeHash($combined)
        return (-join ($hashBytes | ForEach-Object { $_.ToString("x2") }))
    } finally {
        $sha1.Dispose()
    }
}

$toUpload = New-Object System.Collections.Generic.List[object]
$unchangedCount = 0

foreach ($kvp in $desiredFiles.GetEnumerator()) {
    $path = $kvp.Key
    $bytes = $kvp.Value
    $localSha = Get-GitBlobSha1 -Bytes $bytes
    if ($remoteBlobs.ContainsKey($path) -and $remoteBlobs[$path] -eq $localSha) {
        $unchangedCount++
    } else {
        $status = if ($remoteBlobs.ContainsKey($path)) { "UPDATE" } else { "ADD" }
        $toUpload.Add([pscustomobject]@{
            path   = $path
            bytes  = $bytes
            status = $status
        })
    }
}

# 檢查遠端是否有不在本機鏡像中的多餘檔案（僅提示，不自動刪除以免誤刪使用者檔案）
$extraRemote = New-Object System.Collections.Generic.List[string]
foreach ($rp in ($remoteBlobs.Keys | Sort-Object)) {
    if (-not $desiredFiles.ContainsKey($rp)) {
        $extraRemote.Add($rp)
    }
}

Write-Host "需要新增/更新: $($toUpload.Count) 個檔案（內容未變: $unchangedCount）"
if ($extraRemote.Count -gt 0) {
    Write-Host "遠端額外檔案（保留不刪除）: $($extraRemote.Count)"
    foreach ($er in $extraRemote) { Write-Host "  - $er" }
}

if ($toUpload.Count -eq 0) {
    Write-Host "GitHub 已是最新狀態，無需建立 commit。"
    $stateScript = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "update_sync_state.ps1"
    if (Test-Path $stateScript) {
        & $stateScript -Target "github" -Commit $headSha -PluginsRoot $PluginsRoot -RegistryPath $RegistryPath
    }
    exit 0
}

if ($DryRun) {
    foreach ($item in $toUpload) { Write-Host "[$($item.status)] $($item.path)" }
    Write-Host "[DryRun 模式] 結束。"
    exit 0
}

# 4. 建立 Git blobs -> tree -> commit -> 更新分支 ref（單一原子 commit）
$treeEntries = New-Object System.Collections.Generic.List[object]
$tempDir = Join-Path ([System.IO.Path]::GetTempPath()) ("gh-sync-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

try {
    foreach ($item in $toUpload) {
        Write-Host "[$($item.status)] $($item.path)"
        $b64 = [Convert]::ToBase64String($item.bytes)
        $payloadObj = @{
            content  = $b64
            encoding = "base64"
        }
        $payloadPath = Join-Path $tempDir "blob.json"
        $payloadObj | ConvertTo-Json -Compress | Set-Content -Path $payloadPath -Encoding UTF8 -NoNewline

        $blobRes = & gh api -X POST "repos/$Repo/git/blobs" --input $payloadPath | ConvertFrom-Json
        if ($LASTEXITCODE -ne 0 -or -not $blobRes.sha) {
            throw "建立 blob 失敗：$($item.path)"
        }
        $treeEntries.Add(@{
            path = $item.path
            mode = "100644"
            type = "blob"
            sha  = [string]$blobRes.sha
        })
    }

    $treePayloadPath = Join-Path $tempDir "tree.json"
    $treePayloadObj = @{
        base_tree = $baseTreeSha
        tree      = $treeEntries.ToArray()
    }
    [System.IO.File]::WriteAllText($treePayloadPath, (ConvertTo-Json -InputObject $treePayloadObj -Depth 5 -Compress), [System.Text.UTF8Encoding]::new($false))

    $newTree = & gh api -X POST "repos/$Repo/git/trees" --input $treePayloadPath | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or -not $newTree.sha) {
        throw "建立 git tree 失敗"
    }

    $commitPayloadPath = Join-Path $tempDir "commit.json"
    $commitPayloadObj = @{
        message = $Message
        tree    = [string]$newTree.sha
        parents = @($headSha)
    }
    [System.IO.File]::WriteAllText($commitPayloadPath, (ConvertTo-Json -InputObject $commitPayloadObj -Depth 4 -Compress), [System.Text.UTF8Encoding]::new($false))

    $newCommit = & gh api -X POST "repos/$Repo/git/commits" --input $commitPayloadPath | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or -not $newCommit.sha) {
        throw "建立 commit 失敗"
    }

    $refPayloadPath = Join-Path $tempDir "ref.json"
    @{
        sha   = [string]$newCommit.sha
        force = $false
    } | ConvertTo-Json -Compress | Set-Content -Path $refPayloadPath -Encoding UTF8 -NoNewline

    & gh api -X PATCH "repos/$Repo/git/refs/heads/$Branch" --input $refPayloadPath | Out-Null
    if ($LASTEXITCODE -ne 0) {
        throw "更新分支 $Branch 失敗"
    }

    Write-Host ""
    Write-Host "=== GitHub 同步完成 ==="
    Write-Host "Commit: $($newCommit.sha)"
    Write-Host "網址:   https://github.com/$Repo/tree/$Branch"
    Write-Host "新增/更新: $($toUpload.Count) | 未變: $unchangedCount"
    $stateScript = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "update_sync_state.ps1"
    if (Test-Path $stateScript) {
        & $stateScript -Target "github" -Commit ([string]$newCommit.sha) -PluginsRoot $PluginsRoot -RegistryPath $RegistryPath
    }
} finally {
    if (Test-Path $tempDir) {
        Remove-Item -Path $tempDir -Recurse -Force -ErrorAction SilentlyContinue
    }
}
