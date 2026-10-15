# redware-abap-development

Private Agent Skill with Redware's ABAP development standards for SAP S/4HANA, distributed as a plugin for Claude Code and Codex (and installable in other agents through `npx skills`).

> Internal Redware content. Do not publish or copy outside the organisation.

## Install

```bash
# Claude Code
claude plugin marketplace add gitredware/redware-abap-development
claude plugin install redware-abap@redware

# Codex
codex plugin marketplace add gitredware/redware-abap-development
codex plugin add redware-abap@redware
```

Prerequisites (GitHub access, `gh auth login` + `gh auth setup-git`), Windows notes, updates and alternatives: [docs/installation.md](docs/installation.md).

## Layout

| Path | Purpose | Loaded by the agent |
|---|---|---|
| `.claude-plugin/marketplace.json` | Claude Code marketplace `redware` | — |
| `.agents/plugins/marketplace.json` | Codex marketplace `redware` | — |
| `plugins/redware-abap/` | The plugin (manifests for Claude Code and Codex) | — |
| `plugins/redware-abap/skills/redware-abap-development/SKILL.md` | Entry point: start-of-task workflow, priorities, core rules, reference map | Yes |
| `…/references/` | Detailed rules per topic (naming, style, classes, database, CDS, OData, ALV, dynpro/RF) | On demand |
| `…/assets/templates/` | Starting templates (ALV report, action class, DPC_EXT), syntax-checked | On demand |
| `docs/decisions.md` | Decision register — source of truth for every rule (`RW-*` IDs) | No |
| `docs/analysis.md` | Evidence from analysed SAP code | No |
| `docs/changelog.md` | History of rule and skill changes | No |
| `tests/` | Validation scenarios, runs and results | No |

## Evolving the rules

1. Analyse new code or discuss a practice; record evidence in `docs/analysis.md`.
2. Agree the rule with the team; add or change it in `docs/decisions.md` (ID, level, rule, examples, origin, status).
3. Update the matching file in `references/` (and `SKILL.md` if it is a core rule).
4. Add an entry to `docs/changelog.md`, re-run the validation scenarios (`tests/`), bump the plugin version ([release steps](docs/installation.md#6-releasing-a-new-version-maintainers)).

Never change an approved rule silently: record what changed, why, the evidence and the impact.
