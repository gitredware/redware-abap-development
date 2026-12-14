# Installation

The repository `gitredware/redware-abap-development` is **public**. It is at the same time:

- a **Claude Code marketplace** (`.claude-plugin/marketplace.json`) named `redware`;
- a **Codex marketplace** (`.agents/plugins/marketplace.json`) named `redware`;
- a plain skills repository readable by `npx skills`.

All three install the plugin `redware-abap`, which contains the skill `redware-abap-development` (`plugins/redware-abap/skills/`). Customer plugins (e.g. `redware-klabin`) live in the same marketplace## 1. Prerequisites

No GitHub account, token or access request is needed. Command-line installs only need Git (`brew install git` on macOS, [Git for Windows](https://git-scm.com/download/win) on Windows).

If Claude Code fails trying SSH on a machine without a GitHub SSH key, set `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1`:
- macOS: add `export CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` to `~/.zshrc`
- Windows (PowerShell): `setx CLAUDE_CODE_PLUGIN_PREFER_HTTPS 1`

REFER_HTTPS=1` to `~/.zshrc`
- Windows (PowerShell): `setx CLAUDE_CODE_PLUGIN_PREFER_HTTPS 1`

## 2. Claude Code

Same commands on macOS and Windows, in a terminal:

```bash
claude plugin marketplace add gitredware/redware-abap-development
claude plugin install redware-abap@redware
```

Or inside a session: `/plugin marketplace add gitredware/redware-abap-development`, then `/plugin install redware-abap@redware`.

Check: `claude plugin details redware-abap` lists `Skills (1) redware-abap-development`.

**Updates.** The plugin has a `version`; developers receive a new release when it is bumped:
- manual: `claude plugin marketplace update redware`, then `claude plugin update redware-abap@redware` (in a session: `/plugin marketplace update redware`);
- automatic: `/plugin` → Marketplaces → `redware` → Enable auto-update.

## 3. Codex

Same commands on macOS and Windows:

```bash
codex plugin marketplace add gitredware/redware-abap-development
codex plugin add redware-abap@redware
```

Check: `codex plugin list` shows `redware-abap@redware` as installed.

**Updates:** `codex plugin marketplace upgrade`, then `codex plugin add redware-abap@redware` again if the version changed.

## 4. Other agents (`npx skills`, optional)

For agents without a plugin system (Cursor, Windsurf, etc.), the open-source [`skills`](https://github.com/vercel-labs/skills) CLI can install the skill.:

```bash
npx skills add gitredware/redware-abap-development -g     # -g = user scope
npx skills update                                          # later updates
```

Prefer the native plugin install for Claude Code and Codex: it keeps one tracked copy and updates through the marketplace. `npx skills` downloads a third-party npm package at run time; use it only where no native option exists.

## 5. Fallback without a marketplace (git clone + link)

```bash
git clone https://github.com/gitredware/redware-abap-development.git ~/redware-abap-development
# Claude Code
ln -s ~/redware-abap-development/plugins/redware-abap/skills/redware-abap-development ~/.claude/skills/redware-abap-development
# Codex
ln -s ~/redware-abap-development/plugins/redware-abap/skills/redware-abap-development ~/.agents/skills/redware-abap-development
```

Windows (PowerShell as administrator, or with Developer Mode enabled):

```powershell
git clone https://github.com/gitredware/redware-abap-development.git $HOME\redware-abap-development
New-Item -ItemType SymbolicLink -Path $HOME\.claude\skills\redware-abap-development -Target $HOME\redware-abap-development\plugins\redware-abap\skills\redware-abap-development
New-Item -ItemType SymbolicLink -Path $HOME\.agents\skills\redware-abap-development -Target $HOME\redware-abap-development\plugins\redware-abap\skills\redware-abap-development
```

Update with `git pull` in the clone.

## 6. Releasing a new version (maintainers)

1. Change rules/skill following the README ("Evolving the rules") and add a `docs/changelog.md` entry.
2. Bump `version` in **both** `plugins/redware-abap/.claude-plugin/plugin.json` and `plugins/redware-abap/.codex-plugin/plugin.json` (same value).
3. Run `claude plugin validate . --strict` and the validation scenarios (`tests/`).
4. Merge to `main` and push. Users receive it on their next marketplace update.

## Security notes

- The repository is public: never add tokens, passwords, customer data, customer source code or confidential customer documents to it.
- Local files `.mcp.json`, `.codex/`, `prompt_inicial.md` and `samples/` are git-ignored on purpose.
- The plugin contains only Markdown and ABAP templates: no hooks, MCP servers or executables.
