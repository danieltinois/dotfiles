#!/usr/bin/env bash
# Installs ECC (Everything Claude Code) and the three memory layers on top of this dotfiles setup:
#   1. Obsidian vault + MCP (mcpvault)  -> who I am, notes, projects   (already set up; this pins a newer mcpvault)
#   2. graphify                          -> the graph of each repo's code (already set up)
#   3. ai-memory (akitaonrails)          -> what happened in each session, shared across sessions
# Run it yourself in a terminal (not from inside Claude Code): it changes ~/.claude/settings.json, ~/.claude.json,
# ~/.claude/rules and installs a plugin and a LaunchAgent. Safe to run again.
set -euo pipefail

D=$(cd "$(dirname "$0")/../.." && pwd -P)   # dotfiles root
S=~/.claude/settings.json
ECC_REPO=affaan-m/ECC
MCPVAULT=@bitbonsai/mcpvault@0.18.9
VAULT=~/Obsidian/Cerebro

step() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
need() { command -v "$1" >/dev/null || { echo "missing: $1" >&2; exit 1; }; }
need jq; need claude; need brew; need node

step "Backup of $S"
cp "$S" "$S.bak-$(date +%Y%m%d-%H%M%S)"

step "settings.json: drop the afplay Stop sound (ECC has desktop-notify) and turn off ECC's SessionStart context"
# ai-memory injects the session brief, so ECC's own SessionStart injection would duplicate it.
# ECC still saves its session files (SessionEnd/PreCompact); only the injection is off.
tmp=$(mktemp)
jq '
  (.hooks.Stop |= ((. // []) | map(select(all(.hooks[]; (.command // "") | test("afplay") | not))))) |
  (if (.hooks.Stop | length) == 0 then del(.hooks.Stop) else . end) |
  ."env" = ((."env" // {}) + {"ECC_SESSION_START_CONTEXT": "off"})
' "$S" >"$tmp" && mv "$tmp" "$S"

step "ECC plugin (ecc@ecc) from github.com/$ECC_REPO"
claude plugin marketplace add "$ECC_REPO" || true   # already added -> non-zero, fine
claude plugin install ecc@ecc --scope user
# Do NOT also run ECC's install.sh or copy hooks/hooks.json: the plugin already loads its hooks (duplicates otherwise).

step "ECC rules -> ~/.claude/rules/ecc (symlink to $D/ai/rules/ecc, pinned to ECC v2.2.3)"
# common/ is always loaded; typescript/dart/python only load when a matching file is touched (paths: frontmatter).
mkdir -p ~/.claude/rules
ln -sfn "$D/ai/rules/ecc" ~/.claude/rules/ecc

step "Obsidian MCP: mcpvault -> $MCPVAULT (older versions could escape the vault folder)"
claude mcp remove obsidian -s user 2>/dev/null || true
claude mcp add -s user obsidian -- npx -y "$MCPVAULT" "$VAULT"

step "ai-memory (native, LaunchAgent on 127.0.0.1:49374 with a bearer token; no LLM / API key)"
brew install akitaonrails/tap/ai-memory
ai-memory setup --agent claude-code --plan
echo
echo "The plan above is what 'ai-memory setup' will do. It asks before applying (answer y)."
ai-memory setup --agent claude-code
ai-memory status

step "Done"
cat <<'EOF'
Next:
  - Restart Claude Code (new session) so the plugin, rules, MCP and hooks load.
  - In Claude Code:  /plugin list ecc@ecc    /mcp    /context
  - ai-memory web UI: http://127.0.0.1:49374/web
Undo:
  - claude plugin uninstall ecc@ecc ; rm ~/.claude/rules/ecc
  - ai-memory uninstall --apply           (removes only what ai-memory installed)
  - restore ~/.claude/settings.json.bak-<timestamp>
EOF
