# Remote Guidance for 『總長』 & Custom Agent Team

On **headless remote Linux sessions** (where the local Windows `C:\` filesystem and local custom plugins are unavailable), follow these rules whenever the user mentions 『總長』, multi-agent coordination, copywriting, art, 2D VFX, or FVTT assembly/troubleshooting:

- **Do NOT try to read Windows `C:\` paths.** All custom agents and skills are mirrored in the cloud.
- **Preferred source — GitHub Repo `sky1357953/-Agent`** (when attached/cloned in the workspace):
  - Entry index: `AGENTS.md`
  - Auto-discovered skills: `.agents/skills/*/SKILL.md`
  - Live roster (always read this for the latest team, including newly added agents): `.agents/skills/agent-orchestration/references/agent-registry.md`
  - Full agent personas & boundaries: `.agents/plugins/<plugin>/agents/*.md`
- **Fallback / Drive source — Google Drive `Agent/` folder** (ID: `1Jvhi83Tk1l1MWuoMqXPssWSJ3wE9hjia`, via connected `gdrive` CLI):
  - Chief Orchestrator persona: `chief-orchestrator/agents/chief-orchestrator.md`
  - Unified handoff protocol: `chief-orchestrator/skills/agent-orchestration/SKILL.md`
  - Live roster (always read this for the latest team, including newly added agents): `chief-orchestrator/skills/agent-orchestration/references/agent-registry.md`
  - For any other agent listed in the roster, read its matching `<plugin>/agents/*.md` and `<plugin>/skills/*/SKILL.md` from `Agent/`.
- **Default language**: Traditional Chinese (繁體中文為主).

## Proactive Agent-Name Reminder (Local & Remote)
- If the user asks to roll call (`點名`, `有哪些 Agent`, `速查表`, `這個該找誰`), read the latest `agent-registry.md` and return a concise table: `部門 | 喊法（名稱） | 一句話職責`.
- When the user's request clearly matches a specialist in `agent-registry.md` and the user did not name them, add one short line at the start of the reply:
  `💡 這個任務也可以直接喊『<名稱>』（<簡短專長>）` (include close alternatives when relevant).

On **local Windows desktop sessions** where `chief-orchestrator` and the team plugins are installed directly, ignore the remote fallback loading instructions above and use the locally installed plugins as usual (keep the proactive reminder active).
