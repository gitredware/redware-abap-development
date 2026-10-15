# redware-abap-development

Private Agent Skill with Redware's ABAP development standards for SAP S/4HANA, for use with Claude Code, OpenAI Codex and other agents that support the Agent Skills format.

> Internal Redware content. Do not publish or copy outside the organisation.

## Layout

| Path | Purpose | Loaded by the agent |
|---|---|---|
| `skills/redware-abap-development/SKILL.md` | Entry point: start-of-task workflow, priorities, core rules, reference map | Yes |
| `skills/redware-abap-development/references/` | Detailed rules per topic (naming, style, classes, database, CDS, OData, ALV, dynpro/RF) | On demand |
| `skills/redware-abap-development/assets/templates/` | Starting templates (ALV report, action class, DPC_EXT) | On demand |
| `docs/decisions.md` | Decision register — source of truth for every rule (`RW-*` IDs) | No |
| `docs/analysis.md` | Evidence from analysed SAP code | No |
| `docs/changelog.md` | History of rule and skill changes | No |

## Installation

To be documented in phase 7 (Claude Code private marketplace, Codex). Until then, for local testing:

```bash
# Claude Code (personal skill)
ln -s "$(pwd)/skills/redware-abap-development" ~/.claude/skills/redware-abap-development
```

## Evolving the rules

1. Analyse new code or discuss a practice; record evidence in `docs/analysis.md`.
2. Agree the rule with the team; add or change it in `docs/decisions.md` (ID, level, rule, examples, origin, status).
3. Update the matching file in `references/` (and `SKILL.md` if it is a core rule).
4. Add an entry to `docs/changelog.md` and re-run the validation scenarios (phase 6).

Never change an approved rule silently: record what changed, why, the evidence and the impact.
