import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { fileURLToPath } from 'node:url';

const IGNORE_NAMES = new Set(['.DS_Store', 'Thumbs.db', '__pycache__', 'node_modules', '.git']);
const IGNORE_EXTS = new Set(['.tmp', '.bak']);

const args = new Set(process.argv.slice(2));
const isForce = args.has('--force');
const isDryRun = args.has('--dry-run');
const isJson = args.has('--json');

function getLocalDateStr(d = new Date()) {
  const y = d.getFullYear();
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

function getLocalDateTimeStr(d = new Date()) {
  const hh = String(d.getHours()).padStart(2, '0');
  const mm = String(d.getMinutes()).padStart(2, '0');
  return `${getLocalDateStr(d)} ${hh}:${mm}`;
}

function resolvePaths() {
  const scriptDir = path.dirname(fileURLToPath(import.meta.url));
  const chiefRoot = process.env.PLUGIN_ROOT && fs.existsSync(path.join(process.env.PLUGIN_ROOT, 'plugin.json'))
    ? process.env.PLUGIN_ROOT
    : path.resolve(scriptDir, '..');
  const pluginsRoot = path.resolve(chiefRoot, '..');
  const home = os.homedir();
  const pluginDataDir = process.env.PLUGIN_DATA && process.env.PLUGIN_DATA.trim()
    ? process.env.PLUGIN_DATA
    : path.join(home, '.gemini', 'antigravity', 'plugin_data', 'chief-orchestrator');
  return {
    chiefRoot,
    pluginsRoot,
    pluginDataDir,
    registryPath: path.join(chiefRoot, 'skills', 'agent-orchestration', 'references', 'agent-registry.md'),
    htmlPath: path.join(pluginDataDir, 'Agent_總覽與功能速查表.html'),
    dailyStatePath: path.join(pluginDataDir, 'daily_check_state.json'),
    syncStatePath: path.join(pluginDataDir, 'last_sync_state.json'),
  };
}

function readJsonSafe(filePath) {
  try {
    if (!fs.existsSync(filePath)) return null;
    const raw = fs.readFileSync(filePath, 'utf8').replace(/^\uFEFF/, '');
    return JSON.parse(raw);
  } catch {
    return null;
  }
}

function getMaxMtime(dirPath) {
  let maxMs = 0;
  let maxFile = '';
  function walk(curr) {
    let entries;
    try {
      entries = fs.readdirSync(curr, { withFileTypes: true });
    } catch {
      return;
    }
    for (const ent of entries) {
      if (IGNORE_NAMES.has(ent.name)) continue;
      const full = path.join(curr, ent.name);
      if (ent.isDirectory()) {
        walk(full);
      } else {
        const ext = path.extname(ent.name).toLowerCase();
        if (IGNORE_EXTS.has(ext)) continue;
        try {
          const st = fs.statSync(full);
          if (st.mtimeMs > maxMs) {
            maxMs = st.mtimeMs;
            maxFile = full;
          }
        } catch {
          // ignore transient errors
        }
      }
    }
  }
  walk(dirPath);
  return { maxMs, maxFile };
}

function parseRegistry(registryPath) {
  const agents = [];
  if (!fs.existsSync(registryPath)) {
    return { ok: false, error: `找不到名冊：${registryPath}`, agents };
  }
  const text = fs.readFileSync(registryPath, 'utf8').replace(/^\uFEFF/, '');
  const lines = text.split(/\r?\n/);

  let chiefVer = '';
  const chiefMatch = text.match(/`chief-orchestrator`\s*v?([0-9]+\.[0-9]+\.[0-9]+)/);
  if (chiefMatch) chiefVer = chiefMatch[1];

  agents.push({
    name: '總長',
    id: 'chief-orchestrator',
    plugin: 'chief-orchestrator',
    version: chiefVer,
    skills: ['agent-orchestration'],
  });

  let cur = null;
  let inDept = false;
  const flush = () => {
    if (cur) {
      agents.push(cur);
      cur = null;
    }
  };

  for (const line of lines) {
    if (/^##\s+.*【[^】]+】/.test(line)) {
      flush();
      inDept = true;
    } else if (/^##\s+/.test(line)) {
      flush();
      inDept = false;
    } else if (inDept) {
      const m = line.match(/^###\s+\d+\.\s+([^（(]+)[（(]`([^`]+)`\s*[｜|]\s*外掛目錄：`([^`]+)`\s*([^）)]*)[）)]/);
      if (m) {
        flush();
        const verRaw = m[4].trim().replace(/^v/i, '');
        cur = {
          name: m[1].trim(),
          id: m[2].trim(),
          plugin: m[3].trim(),
          version: verRaw,
          skills: [],
        };
      } else if (cur) {
        const sm = line.match(/^-\s+\*\*配套技能\*\*：\s*(.+)$/);
        if (sm) {
          const matches = [...sm[1].matchAll(/`([^`]+)`/g)].map((x) => x[1].trim());
          cur.skills = matches.filter((t) => /^[a-z0-9][a-z0-9_-]*$/i.test(t));
        }
      }
    }
  }
  flush();

  return { ok: true, agents };
}

function runCheck() {
  const paths = resolvePaths();
  const today = getLocalDateStr();
  const nowStr = getLocalDateTimeStr();

  const dailyState = readJsonSafe(paths.dailyStatePath);
  if (!isForce && !isDryRun && !isJson && dailyState && dailyState.lastCheckDate === today) {
    return { skipped: true, today };
  }

  const syncState = readJsonSafe(paths.syncStatePath) || {};
  const reg = parseRegistry(paths.registryPath);
  const issues = [];
  const warnings = [];
  const agentResults = [];
  let maxLocalMs = 0;
  let maxLocalFile = '';

  if (!reg.ok) {
    issues.push(reg.error);
  } else {
    for (const a of reg.agents) {
      const pluginDir = path.join(paths.pluginsRoot, a.plugin);
      const manifestPath = path.join(pluginDir, 'plugin.json');
      const aIssues = [];

      if (!fs.existsSync(pluginDir)) {
        aIssues.push(`缺少外掛目錄 ${a.plugin}`);
      } else {
        const { maxMs, maxFile } = getMaxMtime(pluginDir);
        if (maxMs > maxLocalMs) {
          maxLocalMs = maxMs;
          maxLocalFile = path.relative(paths.pluginsRoot, maxFile).replace(/\\/g, '/');
        }

        const manifest = readJsonSafe(manifestPath);
        if (!manifest) {
          aIssues.push('plugin.json 缺失或 JSON 格式錯誤');
        } else {
          const diskVer = String(manifest.version || '').trim().replace(/^v/i, '');
          if (a.version && diskVer && diskVer !== a.version) {
            aIssues.push(`版本不一致（名冊 v${a.version} vs manifest v${diskVer}）`);
          }
          a.diskVersion = diskVer;
        }

        const agentsDir = path.join(pluginDir, 'agents');
        const hasAgentMd = fs.existsSync(agentsDir) && fs.readdirSync(agentsDir).some((f) => f.endsWith('.md'));
        if (!hasAgentMd) {
          aIssues.push('缺少 agents/*.md');
        }

        const skillsDir = path.join(pluginDir, 'skills');
        const diskSkills = fs.existsSync(skillsDir)
          ? fs.readdirSync(skillsDir, { withFileTypes: true })
              .filter((e) => e.isDirectory() && fs.existsSync(path.join(skillsDir, e.name, 'SKILL.md')))
              .map((e) => e.name)
          : [];
        for (const s of a.skills) {
          if (!diskSkills.includes(s)) {
            aIssues.push(`名冊登記技能缺少 SKILL.md：${s}`);
          }
        }
        for (const ds of diskSkills) {
          if (!a.skills.includes(ds)) {
            warnings.push(`${a.name}(${a.plugin}) 有未列入名冊的技能：${ds}`);
          }
        }
      }

      if (aIssues.length > 0) {
        issues.push(`${a.name}（${a.plugin}）：${aIssues.join('、')}`);
      }
      agentResults.push({
        name: a.name,
        id: a.id,
        plugin: a.plugin,
        version: a.diskVersion || a.version || '?',
        ok: aIssues.length === 0,
        issues: aIssues,
      });
    }
  }

  // HTML freshness check
  const regStat = fs.existsSync(paths.registryPath) ? fs.statSync(paths.registryPath) : null;
  const htmlStat = fs.existsSync(paths.htmlPath) ? fs.statSync(paths.htmlPath) : null;
  if (!htmlStat) {
    warnings.push('找不到本機離線速查表 Agent_總覽與功能速查表.html');
  } else if (regStat && htmlStat.mtimeMs + 5000 < regStat.mtimeMs) {
    warnings.push('本機 Agent_總覽與功能速查表.html 舊於 agent-registry.md');
  }

  // Drift vs last recorded sync state
  const pendingTargets = [];
  const checkTarget = (label, entry) => {
    if (!entry || !entry.syncedAt) {
      pendingTargets.push(`${label}（尚無同步紀錄）`);
      return;
    }
    const refMs = Number(entry.maxPluginMtimeMs || Date.parse(entry.syncedAt) || 0);
    if (maxLocalMs > refMs + 5000) {
      pendingTargets.push(`${label}（本機有較新異動：${maxLocalFile}）`);
    }
  };
  checkTarget('試算表', syncState.sheet);
  checkTarget('GitHub', syncState.github);
  checkTarget('Google Drive', syncState.gdrive);

  const lastGhCommit = syncState.github?.commit || '';
  const summary = {
    date: today,
    checkedAt: nowStr,
    agentCount: agentResults.length,
    allLocalOk: issues.length === 0 && warnings.length === 0,
    issues,
    warnings,
    pendingTargets,
    latestLocalFile: maxLocalFile,
    latestLocalMtime: maxLocalMs ? getLocalDateTimeStr(new Date(maxLocalMs)) : '',
    lastSync: {
      sheetAt: syncState.sheet?.syncedAt || '',
      githubAt: syncState.github?.syncedAt || '',
      githubCommit: lastGhCommit,
      gdriveAt: syncState.gdrive?.syncedAt || '',
    },
    agents: agentResults,
  };

  if (!isDryRun) {
    try {
      fs.mkdirSync(paths.pluginDataDir, { recursive: true });
      fs.writeFileSync(
        paths.dailyStatePath,
        JSON.stringify({ lastCheckDate: today, checkedAt: nowStr, agentCount: summary.agentCount, allLocalOk: summary.allLocalOk }, null, 2),
        'utf8'
      );
    } catch {
      // ignore state write errors so startup never fails
    }
  }

  return { skipped: false, summary };
}

function buildHookMessage(s) {
  const agentList = s.agents.map((a) => `${a.name} v${a.version}${a.ok ? '✓' : '✗'}`).join('、');
  const lines = [
    `[總長每日首診 | ${s.date} 今日第一次對話]`,
    `已完成本機 ${s.agentCount} 位 Agent 狀態快檢（最新異動檔：${s.latestLocalFile || '無'} @ ${s.latestLocalMtime || 'N/A'}）：${agentList}`,
  ];
  if (s.issues.length > 0) {
    lines.push(`- 異常項：${s.issues.join('；')}`);
  }
  if (s.warnings.length > 0) {
    lines.push(`- 警告項：${s.warnings.join('；')}`);
  }
  if (s.pendingTargets.length > 0) {
    lines.push(`- 同步檢查提醒：${s.pendingTargets.join('；')}`);
  } else {
    lines.push(`- 四端同步紀錄：本機自上次同步後無較新異動（GitHub commit: ${s.lastSync.githubCommit ? s.lastSync.githubCommit.slice(0, 8) : '未記錄'}｜試算表: ${s.lastSync.sheetAt || '未記錄'}｜Drive: ${s.lastSync.gdriveAt || '未記錄'}）。`);
  }
  lines.push(
    '【執行要求】請在本回合回覆開頭，先用精簡表格或 3–5 行呈現「今日 Agent 狀態健檢」結果（不可阻斷使用者原本任務）；若目前環境可呼叫 `gh`，請先跑一次輕量唯讀比對 `gh api repos/sky1357953/-Agent/git/ref/heads/main` 確認遠端 commit 是否與紀錄一致（若不一致或有本機未同步異動，主動提示使用者是否執行 `sync_agents_all.ps1`，切勿擅自覆蓋遠端或本機）。'
  );
  return lines.join('\n');
}

try {
  const res = runCheck();
  if (isJson) {
    process.stdout.write(JSON.stringify(res, null, 2));
  } else if (res.skipped) {
    process.stdout.write('{}');
  } else {
    const out = {
      injectSteps: [
        {
          systemMessage: {
            systemMessage: buildHookMessage(res.summary),
          },
        },
      ],
    };
    process.stdout.write(JSON.stringify(out));
  }
} catch {
  process.stdout.write('{}');
}
