param(
    [string]$SpreadsheetId = "14OfHq-VsKiqzNdm4FdmEXyhCIBuWIMFfGCiQZDN4D3A",
    [string]$SheetTitle = "Agent 名冊",
    [string]$RegistryPath = "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\skills\agent-orchestration\references\agent-registry.md",
    [string]$ChiefPluginJson = "C:\Users\傅宗昱\.gemini\config\plugins\chief-orchestrator\plugin.json",
    [string]$HtmlPath = "C:\Users\傅宗昱\.gemini\antigravity\plugin_data\chief-orchestrator\Agent_總覽與功能速查表.html",
    [string]$DriveFolderUrl = "https://drive.google.com/drive/folders/1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia",
    [string]$GitHubRepoUrl = "https://github.com/sky1357953/-Agent",
    [switch]$HtmlOnly,
    [switch]$SkipSheet,
    [switch]$SkipHtml
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

function HtmlEncode([string]$s) {
    if ($null -eq $s) { return "" }
    return [System.Net.WebUtility]::HtmlEncode($s)
}

function CleanMd([string]$s) {
    if ($null -eq $s) { return "" }
    return ($s -replace '\*\*', '' -replace '\x60', '').Trim()
}

# 1. 解析 agent-registry.md 產生結構化 Agent 清單
if (-not (Test-Path $RegistryPath)) {
    throw "找不到 agent-registry.md：$RegistryPath"
}
$regLines = Get-Content -Path $RegistryPath -Encoding UTF8

$chiefVer = "v1.3.0"
if (Test-Path $ChiefPluginJson) {
    try {
        $pj = Get-Content -Path $ChiefPluginJson -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($pj.version) { $chiefVer = "v$($pj.version)" }
    } catch {}
}

$agents = New-Object System.Collections.Generic.List[object]
$agents.Add([pscustomobject]@{
    dept       = "統籌中樞"
    name       = "總長"
    id         = "chief-orchestrator"
    plugin     = "chief-orchestrator"
    version    = $chiefVer
    skills     = "agent-orchestration"
    core       = "統籌兩大部門、統一 task_handoff 交接協議治理、問題歸因、主動提醒、新 Agent 納編與四端同步（不確定找誰直接喊總長）"
    boundary   = "協調、檢核與路由為主，不取代專責 Agent 直接產出專業成品"
    handoff    = "統管【文案與美術組】與【工程組】；接收 escalate_to_chief 並歸因轉派"
})

$gaps = New-Object System.Collections.Generic.List[string]
$curDept = ""
$inGaps = $false
$cur = $null

function Flush-Agent {
    if ($null -ne $script:cur) {
        if (-not $script:cur.boundary) { $script:cur.boundary = "—" }
        if (-not $script:cur.handoff)  { $script:cur.handoff  = "—" }
        if (-not $script:cur.skills)   { $script:cur.skills   = "—" }
        $script:agents.Add([pscustomobject]$script:cur)
        $script:cur = $null
    }
}

foreach ($line in $regLines) {
    if ($line -match '^##\s+.*【([^】]+)】') {
        Flush-Agent
        $inGaps = $false
        $curDept = $Matches[1].Trim()
    } elseif ($line -match '^##\s+.*待觀察') {
        Flush-Agent
        $curDept = ""
        $inGaps = $true
    } elseif ($line -match '^##\s+') {
        Flush-Agent
        $curDept = ""
        $inGaps = $false
    } elseif ($inGaps -and $line -match '^\d+\.\s+\*\*([^*]+)\*\*：\s*(.+)$') {
        $gaps.Add("$($Matches[1].Trim())：$(CleanMd $Matches[2])")
    } elseif ($curDept -and $line -match '^###\s+\d+\.\s+([^（(]+)[（(]\x60([^\x60]+)\x60\s*[｜|]\s*外掛目錄：\x60([^\x60]+)\x60\s*([^）)]*)[）)]') {
        Flush-Agent
        $cur = [ordered]@{
            dept     = $curDept
            name     = $Matches[1].Trim()
            id       = $Matches[2].Trim()
            plugin   = $Matches[3].Trim()
            version  = $Matches[4].Trim()
            skills   = ""
            core     = ""
            boundary = ""
            handoff  = ""
        }
    } elseif ($null -ne $cur) {
        if ($line -match '^-\s+\*\*配套技能\*\*：\s*(.+)$') {
            $cur.skills = CleanMd $Matches[1]
        } elseif ($line -match '^-\s+\*\*核心定位\*\*：\s*(.+)$') {
            $cur.core = CleanMd $Matches[1]
        } elseif ($line -match '^-\s+\*\*嚴格邊界\*\*：\s*(.+)$') {
            $cur.boundary = CleanMd $Matches[1]
        } elseif ($line -match '^-\s+\*\*(上游\s*/\s*下游|下游|上游|同組協作|跨組上報|獨立性)\*\*：\s*(.+)$') {
            $part = "$($Matches[1].Trim())：$(CleanMd $Matches[2])"
            if ($cur.handoff) { $cur.handoff += "；$part" } else { $cur.handoff = $part }
        }
    }
}
Flush-Agent

$nowLocal = (Get-Date).ToString("yyyy-MM-dd HH:mm")
$gapText = if ($gaps.Count -gt 0) {
    $idx = 0
    ($gaps | ForEach-Object { $idx++; "($idx) $_" }) -join "  ｜  "
} else { "目前無待觀察缺口" }

$sheetUrl = "https://docs.google.com/spreadsheets/d/$SpreadsheetId/edit"
Write-Host "=== 總長 Agent 名冊 → Google 試算表 & 本機 HTML 同步 ==="
Write-Host "解析到 Agent 數量: $($agents.Count)"

# 2. 產生本機獨立 .html 檔（無需 Excel，瀏覽器雙擊即開，含即時搜尋與部門篩選）
if (-not $SkipHtml) {
    $deptColors = @{
        "統籌中樞"   = @{ bg = "#FEF3C7"; badge = "#D97706"; darkBg = "rgba(217,119,6,0.18)"; darkFg = "#FCD34D" }
        "文案與美術組" = @{ bg = "#EEF2FF"; badge = "#4F46E5"; darkBg = "rgba(79,70,229,0.20)"; darkFg = "#A5B4FC" }
        "工程組"     = @{ bg = "#ECFDF5"; badge = "#059669"; darkBg = "rgba(5,150,105,0.20)"; darkFg = "#6EE7B7" }
        "獨立編制"   = @{ bg = "#F1F5F9"; badge = "#475569"; darkBg = "rgba(100,116,139,0.22)"; darkFg = "#CBD5E1" }
    }
    $depts = @($agents | Select-Object -ExpandProperty dept -Unique)
    $filterBtns = New-Object System.Collections.Generic.List[string]
    $filterBtns.Add('<button class="chip active" data-dept="ALL">全部 (' + $agents.Count + ')</button>')
    foreach ($d in $depts) {
        $cnt = @($agents | Where-Object { $_.dept -eq $d }).Count
        $filterBtns.Add('<button class="chip" data-dept="' + (HtmlEncode $d) + '">' + (HtmlEncode $d) + ' (' + $cnt + ')</button>')
    }

    $rowsHtml = New-Object System.Collections.Generic.List[string]
    foreach ($a in $agents) {
        $c = if ($deptColors.ContainsKey($a.dept)) { $deptColors[$a.dept] } else { @{ badge = "#475569"; darkBg = "rgba(100,116,139,0.2)"; darkFg = "#CBD5E1" } }
        $searchBlob = ("$($a.dept) $($a.name) $($a.id) $($a.plugin) $($a.skills) $($a.core) $($a.boundary) $($a.handoff)").ToLowerInvariant()
        $rowsHtml.Add(@"
      <tr data-dept="$(HtmlEncode $a.dept)" data-search="$(HtmlEncode $searchBlob)">
        <td><span class="dept-badge" style="--b-bg:$($c.darkBg);--b-fg:$($c.darkFg);--b-dot:$($c.badge)">$(HtmlEncode $a.dept)</span></td>
        <td class="name-cell">
          <div class="agent-name">$(HtmlEncode $a.name)</div>
          <button class="copy-btn" data-copy="請$(HtmlEncode $a.name)協助：" title="複製呼叫詞">複製呼叫</button>
        </td>
        <td><code>$(HtmlEncode $a.id)</code></td>
        <td><code>$(HtmlEncode $a.plugin)</code></td>
        <td class="ver-cell">$(HtmlEncode $a.version)</td>
        <td class="skills-cell">$(HtmlEncode $a.skills)</td>
        <td>$(HtmlEncode $a.core)</td>
        <td class="muted-cell">$(HtmlEncode $a.boundary)</td>
        <td class="muted-cell">$(HtmlEncode $a.handoff)</td>
      </tr>
"@)
    }

    $html = @"
<!DOCTYPE html>
<html lang="zh-Hant">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Agent 總覽與功能速查表</title>
  <style>
    :root {
      --bg: #0f172a;
      --surface: #1e293b;
      --surface-2: #0b1220;
      --border: #334155;
      --text: #f1f5f9;
      --muted: #94a3b8;
      --accent: #38bdf8;
      --header-bg: #0b1220;
      --row-hover: rgba(56, 189, 248, 0.08);
    }
    @media (prefers-color-scheme: light) {
      :root {
        --bg: #f8fafc;
        --surface: #ffffff;
        --surface-2: #f1f5f9;
        --border: #cbd5e1;
        --text: #0f172a;
        --muted: #475569;
        --accent: #0284c7;
        --header-bg: #1e293b;
        --row-hover: rgba(2, 132, 199, 0.06);
      }
      .dept-badge { color: var(--b-dot) !important; background: color-mix(in srgb, var(--b-dot) 12%, white) !important; }
      thead th { color: #f8fafc !important; }
    }
    * { box-sizing: border-box; }
    body {
      margin: 0;
      padding: 24px;
      font-family: "Microsoft JhengHei", "Noto Sans TC", system-ui, -apple-system, sans-serif;
      background: var(--bg);
      color: var(--text);
      line-height: 1.55;
    }
    .container { max-width: 1520px; margin: 0 auto; }
    header {
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      align-items: flex-end;
      gap: 16px;
      margin-bottom: 18px;
    }
    h1 { margin: 0; font-size: 1.65rem; letter-spacing: 0.02em; }
    .subtitle { margin: 4px 0 0; color: var(--muted); font-size: 0.92rem; }
    .links { display: flex; flex-wrap: wrap; gap: 8px; }
    .links a {
      text-decoration: none;
      color: var(--accent);
      background: var(--surface);
      border: 1px solid var(--border);
      padding: 6px 12px;
      border-radius: 8px;
      font-size: 0.85rem;
      font-weight: 600;
    }
    .links a:hover { border-color: var(--accent); }
    .toolbar {
      display: flex;
      flex-wrap: wrap;
      gap: 10px;
      align-items: center;
      margin-bottom: 14px;
      background: var(--surface);
      border: 1px solid var(--border);
      padding: 12px;
      border-radius: 12px;
    }
    .search-box {
      flex: 1 1 260px;
      padding: 8px 12px;
      border-radius: 8px;
      border: 1px solid var(--border);
      background: var(--surface-2);
      color: var(--text);
      font-size: 0.92rem;
    }
    .chips { display: flex; flex-wrap: wrap; gap: 6px; }
    .chip {
      border: 1px solid var(--border);
      background: var(--surface-2);
      color: var(--text);
      padding: 6px 12px;
      border-radius: 999px;
      cursor: pointer;
      font-size: 0.84rem;
    }
    .chip.active {
      background: var(--accent);
      border-color: var(--accent);
      color: #fff;
      font-weight: 600;
    }
    .table-wrap {
      overflow-x: auto;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      box-shadow: 0 8px 24px rgba(0,0,0,0.16);
    }
    table { width: 100%; border-collapse: collapse; min-width: 1120px; }
    thead th {
      position: sticky;
      top: 0;
      background: var(--header-bg);
      color: var(--text);
      font-size: 0.85rem;
      font-weight: 700;
      padding: 12px 10px;
      text-align: left;
      border-bottom: 2px solid var(--border);
      white-space: nowrap;
    }
    tbody td {
      padding: 11px 10px;
      border-bottom: 1px solid var(--border);
      vertical-align: top;
      font-size: 0.88rem;
    }
    tbody tr:hover { background: var(--row-hover); }
    .dept-badge {
      display: inline-flex;
      align-items: center;
      gap: 6px;
      padding: 3px 10px;
      border-radius: 999px;
      background: var(--b-bg);
      color: var(--b-fg);
      font-weight: 600;
      font-size: 0.8rem;
      white-space: nowrap;
    }
    .dept-badge::before {
      content: "";
      width: 7px; height: 7px;
      border-radius: 50%;
      background: var(--b-dot);
    }
    .name-cell { white-space: nowrap; }
    .agent-name { font-weight: 700; font-size: 0.96rem; margin-bottom: 4px; }
    .copy-btn {
      font-size: 0.72rem;
      padding: 2px 8px;
      border-radius: 6px;
      border: 1px solid var(--border);
      background: var(--surface-2);
      color: var(--muted);
      cursor: pointer;
    }
    .copy-btn:hover { color: var(--accent); border-color: var(--accent); }
    code {
      background: var(--surface-2);
      border: 1px solid var(--border);
      padding: 1px 5px;
      border-radius: 5px;
      font-size: 0.8rem;
      font-family: ui-monospace, SFMono-Regular, Consolas, monospace;
      white-space: nowrap;
    }
    .ver-cell { white-space: nowrap; color: var(--muted); text-align: center; }
    .skills-cell { min-width: 170px; }
    .muted-cell { color: var(--muted); font-size: 0.84rem; }
    .notes {
      margin-top: 16px;
      background: var(--surface);
      border: 1px solid var(--border);
      border-radius: 12px;
      padding: 14px 16px;
      font-size: 0.88rem;
    }
    .notes strong { color: var(--accent); }
    .empty { text-align: center; color: var(--muted); padding: 28px; display: none; }
    @media print {
      .toolbar, .copy-btn { display: none !important; }
      body { padding: 0; background: #fff; color: #000; }
      .table-wrap { box-shadow: none; }
    }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <div>
        <h1>Agent 總覽與功能速查表</h1>
        <p class="subtitle">最後同步時間：$(HtmlEncode $nowLocal)（共 $($agents.Count) 位 Agent｜忘記找誰時，永遠直接喊「總長，幫我點名」）</p>
      </div>
      <nav class="links">
        <a href="$(HtmlEncode $sheetUrl)" target="_blank" rel="noopener">開啟 Google 試算表</a>
        <a href="$(HtmlEncode $DriveFolderUrl)" target="_blank" rel="noopener">開啟 Google Drive Agent/</a>
        <a href="$(HtmlEncode $GitHubRepoUrl)" target="_blank" rel="noopener">開啟 GitHub -Agent</a>
      </nav>
    </header>

    <div class="toolbar">
      <input id="search" class="search-box" type="search" placeholder="搜尋名稱、技能、功能、FVTT、立繪、咒語...">
      <div class="chips">
        $($filterBtns -join "`n        ")
      </div>
    </div>

    <div class="table-wrap">
      <table>
        <thead>
          <tr>
            <th>部門</th>
            <th>喊法（名稱）</th>
            <th>英文代號</th>
            <th>外掛目錄</th>
            <th>版本</th>
            <th>配套技能（SKILL）</th>
            <th>核心功能（什麼時候找他）</th>
            <th>嚴格邊界（不做什麼）</th>
            <th>上下游對接</th>
          </tr>
        </thead>
        <tbody id="rows">
$($rowsHtml -join "`n")
        </tbody>
      </table>
      <div id="empty" class="empty">找不到符合條件的 Agent，試試其他關鍵字或切回「全部」。</div>
    </div>

    <section class="notes">
      <div><strong>待觀察選配缺口：</strong>$(HtmlEncode $gapText)</div>
      <div style="margin-top:6px;color:var(--muted)">資料來源：<code>chief-orchestrator/skills/agent-orchestration/references/agent-registry.md</code>（本機 HTML 與 Google 試算表、GitHub、Google Drive 由 <code>sync_agents_all.ps1</code> 同步產生）</div>
    </section>
  </div>

  <script>
    const search = document.getElementById('search');
    const chips = [...document.querySelectorAll('.chip')];
    const rows = [...document.querySelectorAll('#rows tr')];
    const empty = document.getElementById('empty');
    let activeDept = 'ALL';

    function applyFilter() {
      const q = search.value.trim().toLowerCase();
      let shown = 0;
      for (const tr of rows) {
        const deptOk = (activeDept === 'ALL') || (tr.dataset.dept === activeDept);
        const queryOk = !q || tr.dataset.search.includes(q);
        const vis = deptOk && queryOk;
        tr.style.display = vis ? '' : 'none';
        if (vis) shown++;
      }
      empty.style.display = shown === 0 ? 'block' : 'none';
    }

    search.addEventListener('input', applyFilter);
    for (const c of chips) {
      c.addEventListener('click', () => {
        chips.forEach(x => x.classList.remove('active'));
        c.classList.add('active');
        activeDept = c.dataset.dept;
        applyFilter();
      });
    }
    for (const btn of document.querySelectorAll('.copy-btn')) {
      btn.addEventListener('click', async () => {
        const txt = btn.dataset.copy;
        try {
          await navigator.clipboard.writeText(txt);
          const old = btn.textContent;
          btn.textContent = '已複製!';
          setTimeout(() => btn.textContent = old, 1200);
        } catch {
          prompt('請手動複製呼叫詞：', txt);
        }
      });
    }
  </script>
</body>
</html>
"@
    $htmlParent = Split-Path -Parent $HtmlPath
    if (-not (Test-Path $htmlParent)) { New-Item -ItemType Directory -Path $htmlParent -Force | Out-Null }
    Set-Content -Path $HtmlPath -Value $html -Encoding UTF8
    Write-Host "[HTML] 已更新本機檔案：$HtmlPath"
}

if ($HtmlOnly -or $SkipSheet) {
    exit 0
}

# 3. 同步更新 Google 試算表（含 429 限流自動退避重試）
if (-not (Get-Command gsheets -ErrorAction SilentlyContinue)) {
    throw "找不到 gsheets CLI，請先確認 Google Sheets 外掛已就緒。"
}

function Invoke-GSheetsRetry {
    param([string[]]$GArgs, [int]$MaxRetries = 5)
    for ($attempt = 0; $attempt -le $MaxRetries; $attempt++) {
        $raw = & gsheets @GArgs 2>&1
        $text = ($raw | ForEach-Object { $_.ToString() } | Out-String).Trim()
        if ($LASTEXITCODE -eq 0) { return $text }
        if (($text -match 'RATE_LIMIT_EXCEEDED|rateLimitExceeded|Error 429|quota|Error 503') -and $attempt -lt $MaxRetries) {
            $waitSec = [math]::Pow(2, $attempt + 2)
            Write-Warning "Sheets API 暫時限流，等待 ${waitSec}s 後重試 ($($attempt + 1)/$MaxRetries)..."
            Start-Sleep -Seconds $waitSec
            continue
        }
        throw "gsheets $($GArgs -join ' ') 失敗：$text"
    }
}

$dataRows = New-Object System.Collections.Generic.List[object]
$null = $dataRows.Add(@("部門", "喊法（名稱）", "英文代號", "外掛目錄", "版本", "配套技能（SKILL）", "核心功能（什麼時候找他）", "嚴格邊界（不做什麼）", "上下游對接"))
foreach ($a in $agents) {
    $null = $dataRows.Add(@($a.dept, $a.name, $a.id, $a.plugin, $a.version, $a.skills, $a.core, $a.boundary, $a.handoff))
}
$agentEndRow = $agents.Count + 1
$null = $dataRows.Add(@("", "", "", "", "", "", "", "", ""))
$null = $dataRows.Add(@("備註項目", "內容說明", "", "", "", "", "", "", ""))
$null = $dataRows.Add(@("待觀察選配缺口", $gapText, "", "", "", "", "", "", ""))
$null = $dataRows.Add(@("雙雲端同步來源", "GitHub：$GitHubRepoUrl ｜Google Drive Agent/：$DriveFolderUrl ｜最新維護基準：agent-registry.md（最後同步：$nowLocal）", "", "", "", "", "", "", ""))
$totalRows = $dataRows.Count

$tmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("gsheet-sync-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null
try {
    $batchFile = Join-Path $tmpDir "batch.json"
    $payload = @(
        @{
            op    = "write"
            range = "'$SheetTitle'!A1:I$totalRows"
            data  = $dataRows.ToArray()
        }
    )
    # 先解除底部備註區既有合併，避免新增 Agent 後列數變動時重複合併報錯
    $unmergeEnd = [Math]::Max($totalRows + 5, 25)
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "unmerge", $SpreadsheetId, "--sheet-id", "0", "--start-row", "7", "--end-row", "$unmergeEnd", "--start-col", "1", "--end-col", "9"))
    $payload | ConvertTo-Json -Depth 6 -AsArray | Set-Content -Path $batchFile -Encoding UTF8
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "batch", $SpreadsheetId, "-f", $batchFile))
    Write-Host "[SHEET] 已寫入 '$SheetTitle'!A1:I$totalRows（共 $($agents.Count) 位 Agent）"

    # 若 Agent 數量變動，重新套用標題/部門底色/框線與底部備註合併（先 unmerge 避免重複合併報錯）
    $noteHeaderRow = $agentEndRow + 1 # 0-indexed header row after blank row
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "format", $SpreadsheetId, "--sheet-id", "0", "--start-row", "0", "--end-row", "1", "--start-col", "0", "--end-col", "9", "--bold", "--align", "CENTER", "--bg-color", "#1E293B", "--fg-color", "#FFFFFF", "--wrap"))
    for ($i = 0; $i -lt $agents.Count; $i++) {
        $r0 = $i + 1
        $r1 = $r0 + 1
        $bg = switch ($agents[$i].dept) {
            "統籌中樞"   { "#FEF3C7" }
            "文案與美術組" { "#EEF2FF" }
            "工程組"     { "#ECFDF5" }
            "獨立編制"   { "#F1F5F9" }
            default      { "#F8FAFC" }
        }
        [void](Invoke-GSheetsRetry -GArgs @("mutate", "format", $SpreadsheetId, "--sheet-id", "0", "--start-row", "$r0", "--end-row", "$r1", "--start-col", "0", "--end-col", "9", "--bg-color", $bg, "--wrap"))
    }
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "format", $SpreadsheetId, "--sheet-id", "0", "--start-row", "1", "--end-row", "$agentEndRow", "--start-col", "1", "--end-col", "2", "--bold", "--align", "CENTER", "--wrap"))
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "format", $SpreadsheetId, "--sheet-id", "0", "--start-row", "1", "--end-row", "$agentEndRow", "--start-col", "4", "--end-col", "5", "--align", "CENTER", "--wrap"))
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "format", $SpreadsheetId, "--sheet-id", "0", "--start-row", "$noteHeaderRow", "--end-row", "$($noteHeaderRow + 1)", "--start-col", "0", "--end-col", "9", "--bold", "--bg-color", "#334155", "--fg-color", "#FFFFFF", "--wrap"))
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "format", $SpreadsheetId, "--sheet-id", "0", "--start-row", "$($noteHeaderRow + 1)", "--end-row", "$totalRows", "--start-col", "0", "--end-col", "9", "--bg-color", "#F8FAFC", "--wrap"))
    for ($mr = $noteHeaderRow; $mr -lt $totalRows; $mr++) {
        [void](Invoke-GSheetsRetry -GArgs @("mutate", "merge", $SpreadsheetId, "--sheet-id", "0", "--start-row", "$mr", "--end-row", "$($mr + 1)", "--start-col", "1", "--end-col", "9"))
    }
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "borders", $SpreadsheetId, "--sheet-id", "0", "--start-row", "0", "--end-row", "$agentEndRow", "--start-col", "0", "--end-col", "9", "--style", "SOLID", "--color", "#CBD5E1"))
    [void](Invoke-GSheetsRetry -GArgs @("mutate", "borders", $SpreadsheetId, "--sheet-id", "0", "--start-row", "$noteHeaderRow", "--end-row", "$totalRows", "--start-col", "0", "--end-col", "9", "--style", "SOLID", "--color", "#CBD5E1"))
    Write-Host "[SHEET] 已完成格式與框線同步：$sheetUrl"
    $stateScript = Join-Path (Split-Path -Parent $MyInvocation.MyCommand.Path) "update_sync_state.ps1"
    if (Test-Path $stateScript) {
        & $stateScript -Target "sheet" -RegistryPath $RegistryPath
    }
} finally {
    Remove-Item -Path $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
}
