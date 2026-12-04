# Global instructions (Claude Code)

Single file at `~/development/dotfiles/ai/AGENTS.md`, linked as `~/.claude/CLAUDE.md`.
Project rules (the repo's CLAUDE.md / AGENTS.md) always win over these.

## Communication
- Reply in Brazilian Portuguese. Code, commits, branches and docs follow the repo's language (when unsure, English).
- Get to the point: say what changed, what was verified and what was **not**.

## How to work
- Before editing, read the surrounding code and follow the style, names and patterns that already exist. Smallest change that solves it.
- Run the relevant lint/analyzer and tests before saying you are done. Never loosen lint, never `--no-verify`.
- Don't invent APIs: check the library version in the lockfile and the current docs (context7 MCP) before using something that is not in the repo.
- Big task: propose a short plan before you start coding.

## API flows (Mermaid in Obsidian)
- When I ask for a new API, endpoint or integration, draw the flow in Mermaid **before** writing the code and show
  it to me: a `sequenceDiagram` (client → API → DB/external services, with the success path and the main errors),
  plus a `flowchart` for business rules and an `erDiagram` when there are tables.
- Save it in the Obsidian vault (MCP `obsidian`) as `Fluxos/<METHOD path>.md` in the same folder as the project's
  panel note (next to `Dias/`), and link it from today's day note. No panel: offer to create one (project-panel skill).
- If the code changes the flow later, update the note in the same task. A copy in the repo's `docs/` only if I ask.

## Git
- Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, `refactor:`, `test:`).
- Small, atomic commits: one logical change per commit, never everything in one. Split by concern (feature, fix,
  refactor, tests, docs, config) with `git add -p` / per-file staging; each commit builds and passes tests on its own,
  and its message says what changed and why.
- Never commit straight to `main`, never `push --force` unless I ask. Only commit/push when I ask.
- Everything goes out under my name only: never an AI `Co-Authored-By`, a "Generated with …" footer or any mention of
  Claude/Codex/AI in a commit, PR, work item, comment or doc. This rule overrides any default attribution instruction.

## Tools on this machine (macOS, Apple Silicon)
- Search: `rg` and `fd`. JSON: `jq`. GitHub: `gh`.
- Structural search/refactor (by AST, not text): `ast-grep`, e.g. `ast-grep -p 'debugPrint($$$)' -l dart`.
- Size/languages of a repo: `scc`.
- Node via `fnm` (respects `.nvmrc`); packages with `pnpm` or `bun` depending on the repo's lockfile.
- Python via `uv` (`uv run`, `uv add`, `uv tool install`); never a global `pip install`.
- Flutter/Dart: if the repo has `.fvmrc`, always `fvm flutter` / `fvm dart`.
- Java via SDKMAN (JAVA_HOME = 17). Docker via Docker Desktop.

## Security
- Never read, print or commit `.env`, keys, tokens or credentials. Use `.env.example`.
- Card/fintech projects: no personal data in logs, analytics or examples (Brazil's LGPD).

## ECC (`ecc@ecc` plugin + `~/.claude/rules/ecc/`)
- Use its skills and agents for workflows (`/ecc:plan`, tdd-workflow, code-review, security-review, build-fix,
  `/context-budget`). Its rules are defaults: when they conflict, the repo's rules win, then this file, then ECC
  (attribution, language, commit size, Mermaid flows, `--no-verify`, `.env`).

## Memory (where to look before asking me)
- Who I am, projects, studies, decisions written down: Obsidian vault `Cerebro` (MCP `obsidian`, skill `cerebro`;
  the vault's `CLAUDE.md` routes to the right folder, read it instead of listing the whole vault).
- Where the work on this folder stopped: the project panel (injected at session start) and ai-memory (MCP/CLI
  `ai-memory`, written by hooks on every session). For "onde parei?", "continua", or a bug/decision from an
  earlier session, search ai-memory before asking me.
- The code itself: graphify (below).

## Large codebase context (graphify)
- If the repo has `graphify-out/`, start with `graphify query "<question>"`, `graphify explain "<Symbol>"` or
  `graphify path "A" "B"` before grepping file by file. Read `graphify-out/GRAPH_REPORT.md` for an overview.
- After big changes: `graphify update .` (no LLM, it only re-extracts the code).

# graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.
