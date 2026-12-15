# Redware ABAP Development

Skill com os padrões de desenvolvimento ABAP da Redware para SAP S/4HANA. Com ela instalada, o Claude e o Codex seguem as nossas regras ao criar, revisar e refatorar código ABAP. Entre elas:

- nomenclatura do ambiente do cliente e prefixos de produto;
- camadas de CDS da Next4S (`ZNX4SB_`, `ZNX4SI_`, `ZNX4SC_`…) nos pacotes `ZNEXT4S*`;
- workbook do cliente (Cimed, O Boticário, John Deere, Klabin);
- formato do SELECT;
- classes de ação, mensagens e LUW;
- CDS, OData/SEGW, ALV e RF.

O repositório é público e funciona como um **marketplace** de plugins chamado `redware`, com o plugin `redware-abap`. Esse plugin contém a skill `redware-abap-development`.

Plugins de cliente ficam no mesmo marketplace e complementam o `redware-abap`. Instale o do cliente junto com ele (o processo é o mesmo, só muda o nome do plugin):

| Plugin | Skill | Cliente |
|---|---|---|
| `redware-klabin` | `klabin-abap-development` | Klabin S.A. (Workbook ABAP/WF v5.0) |

| Onde você usa | Seção |
|---|---|
| Claude Desktop (app) | [1. Claude Desktop](#1-claude-desktop) |
| Claude Code no terminal | [2. Claude Code (terminal)](#2-claude-code-terminal) |
| ChatGPT / Codex Desktop (app) | [3. Codex Desktop](#3-codex-desktop-chatgpt) |
| Codex no terminal | [4. Codex CLI (terminal)](#4-codex-cli-terminal) |

---

## Pré-requisitos

Não é preciso conta, acesso ou token: o repositório é público. Para instalar pelo terminal (Claude Code ou Codex CLI), basta ter o **Git** instalado:

- **macOS:** `brew install git` (ou as Xcode Command Line Tools)
- **Windows:** [Git for Windows](https://git-scm.com/download/win)

---

## 1. Claude Desktop

1. Abra **Configurações → Plugins** (1). Clique em **Adicionar** (2) e escolha **Adicionar marketplace**.

   ![Plugins → Adicionar marketplace](docs/images/claude-desktop-01-plugins-adicionar-marketplace.png)

2. Em **URL**, informe `gitredware/redware-abap-development` e clique em **Sincronizar**.

   ![URL do marketplace](docs/images/claude-desktop-02-url-marketplace.png)

3. Na aba **Descobrir**, clique em **Adicionar** no plugin **Redware ABAP Development**.

   ![Descobrir → Adicionar](docs/images/claude-desktop-03-descobrir-adicionar.png)

4. Confira em **Configurações → Skills**. A skill `redware-abap-development` aparece em *Dos marketplaces que você adicionou*.

   ![Skill instalada](docs/images/claude-desktop-04-skill-instalada.png)

5. Teste numa conversa: digite `/redware-abap:redware-abap-development` e pergunte se a skill está funcionando.

   ![Teste no Claude Desktop](docs/images/claude-desktop-05-teste.png)

---

## 2. Claude Code (terminal)

Os comandos são os mesmos no macOS e no Windows:

```bash
claude plugin marketplace add gitredware/redware-abap-development
claude plugin install redware-abap@redware
```

Para instalar também um plugin de cliente, por exemplo o da Klabin:

```bash
claude plugin install redware-klabin@redware
```

Para conferir:

```bash
claude plugin details redware-abap      # deve mostrar: Skills (1) redware-abap-development
```

Também dá para fazer de dentro de uma sessão do Claude Code:

```text
/plugin marketplace add gitredware/redware-abap-development
/plugin install redware-abap@redware
```

> Se a máquina **não tem chave SSH do GitHub** e a instalação falhar tentando usar SSH, defina `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` e tente de novo.
> - macOS: inclua `export CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` no `~/.zshrc`.
> - Windows: rode `setx CLAUDE_CODE_PLUGIN_PREFER_HTTPS 1` e abra um terminal novo.

---

## 3. Codex Desktop (ChatGPT)

1. Abra **Settings → Plugins** (1). Clique em **Add** (2) e escolha **Add a marketplace** (3).

   ![Settings → Plugins → Add a marketplace](docs/images/codex-desktop-01-add-marketplace.png)

2. Preencha os campos e clique em **Add marketplace**:
   - **Source:** `gitredware/redware-abap-development`
   - **Git ref:** `main`
   - **Sparse paths:** deixe **vazio**. O texto cinza que aparece no campo é só um exemplo.

   ![Add plugin marketplace](docs/images/codex-desktop-02-source.png)

3. Vá em **Customize → Plugins** (1) e abra a aba **Personal** (2). No grupo **redware**, clique em **+** ao lado de `redware-abap` (3).

   ![Personal → redware → instalar](docs/images/codex-desktop-03-personal-instalar.png)

4. O plugin **Redware Abap** passa a aparecer em *Installed*, com a skill **Redware Abap Development** ativada. Clique em **Try now**.

   ![Plugin instalado](docs/images/codex-desktop-04-plugin-instalado.png)

5. Teste numa conversa: mencione o plugin **redware-abap** e pergunte se ele está vendo a skill.

   ![Teste no Codex Desktop](docs/images/codex-desktop-05-teste.png)

---

## 4. Codex CLI (terminal)

Os comandos são os mesmos no macOS e no Windows:

```bash
codex plugin marketplace add gitredware/redware-abap-development
codex plugin add redware-abap@redware
codex plugin add redware-klabin@redware   # opcional: plugin de cliente
```

Para conferir:

```bash
codex plugin list                        # redware-abap@redware deve aparecer como instalado
```

---

## Como usar

A skill é carregada automaticamente quando você pede algo de ABAP, como "crie uma classe…", "revise esse método…" ou "faça um ALV…". Também dá para chamá-la diretamente:

| Ferramenta | Como chamar |
|---|---|
| Claude Desktop / Claude Code | `/redware-abap:redware-abap-development` |
| Codex Desktop / Codex CLI | mencione o plugin `redware-abap` (ou `$redware-abap-development`) |

Antes de escrever código, a skill:
- pergunta se o cliente tem workbook;
- confirma a release do SAP;
- verifica o padrão de nomes do pacote.

Responda essas perguntas ou peça para ela consultar o sistema pelo MCP do SAP.

---

## Atualizar para uma nova versão

| Ferramenta | Como atualizar |
|---|---|
| Claude Code | `claude plugin marketplace update redware` e depois `claude plugin update redware-abap@redware` |
| Claude Code (dentro da sessão) | `/plugin` → **Marketplaces** → `redware` → atualizar. Ou ative **Enable auto-update** nessa mesma tela |
| Claude Desktop | **Configurações → Plugins → Adicionar → Gerenciar marketplaces** → sincronizar o `redware` |
| Codex CLI | `codex plugin marketplace upgrade` e depois `codex plugin add redware-abap@redware` |
| Codex Desktop | Na tela **Plugins**, use o botão de atualizar (↻) e reinstale o plugin se a versão mudar |

A versão atual aparece no detalhe do plugin (por exemplo, `0.4.1`). As mudanças de cada versão estão em [docs/changelog.md](docs/changelog.md).

---

## Problemas comuns

| Sintoma | Causa provável e solução |
|---|---|
| "repository not found" ao adicionar o marketplace | Confira o endereço: `gitredware/redware-abap-development` |
| Claude Code trava ou falha tentando usar SSH | Defina `CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1` (seção 2) |
| Codex Desktop não mostra o plugin depois de adicionar o marketplace | Confira se **Sparse paths** ficou vazio e se **Git ref** é `main`. Depois veja a aba **Personal** |
| Plugin `redware-abap@redware` não encontrado | O nome do marketplace é `redware`, não o nome do repositório |
| A skill não é usada | Chame a skill diretamente (tabela em *Como usar*) e confira se o plugin está ativado |

Outras opções de instalação (clone com link simbólico, `npx skills` para outros agentes) e detalhes técnicos estão em [docs/installation.md](docs/installation.md).

---

## Para quem mantém a skill

| Caminho | Conteúdo |
|---|---|
| `plugins/redware-abap/skills/redware-abap-development/` | A skill: `SKILL.md`, `references/` (regras por tema) e `assets/templates/` (templates validados no SAP) |
| `plugins/redware-abap/.claude-plugin/plugin.json`, `.codex-plugin/plugin.json` | Manifestos do plugin (Claude Code e Codex) |
| `.claude-plugin/marketplace.json`, `.agents/plugins/marketplace.json` | Marketplaces `redware` (Claude Code e Codex) |
| `docs/decisions.md` | Registro de decisões: a fonte de todas as regras (IDs `RW-*`) |
| `docs/analysis.md` | Evidências tiradas do código SAP analisado |
| `docs/changelog.md` | Histórico de mudanças |
| `tests/` | Cenários de validação, execuções e resultados |

**Para mudar uma regra:**
1. Registre a evidência em `docs/analysis.md`.
2. Combine a regra com a equipe e registre em `docs/decisions.md`.
3. Atualize o arquivo correspondente em `references/`, e o `SKILL.md` se for uma regra central.
4. Registre a mudança em `docs/changelog.md` e rode de novo os cenários de `tests/`.
5. Aumente a `version` nos **dois** `plugin.json`, com o mesmo valor.
6. Rode `claude plugin validate . --strict` e faça o push na `main`.

Nunca altere uma regra aprovada sem registrar o que mudou, por quê, a evidência e o impacto.

---

## Contribuições

Este repositório documenta os padrões internos da Redware e evolui por decisão da equipe. Issues com dúvidas ou sugestões são bem-vindas; mudanças de regra seguem o processo descrito em *Para quem mantém a skill*.

---

## Licença

Uso livre, inclusive no trabalho e em projetos pagos para clientes. Não é permitido vender ou redistribuir o material como produto ou serviço pago sem autorização da Redware. Texto completo em [LICENSE](LICENSE).
