#!/usr/bin/env bash
# capture.sh: record everything AI- and dev-related on this Mac or Linux box into this repo.
#
# Run it on your current machine whenever you install or change something:
#   ./scripts/capture.sh
# It only READS your system. It writes inside this repo only, and every config
# is copied through scripts/redact.py so tokens and keys become <redacted>, your home
# folder becomes ~ and email addresses become <email> (this repo is public).
# Review `git diff` before you commit.

set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
# One folder per OS, not per hostname (hostnames are personal)
case "$(uname -s)" in Darwin) OS=mac ;; Linux) OS=linux ;; *) OS=other ;; esac
OUT="$REPO/inventory/captured/$OS"
CL="$REPO/claude/captured"
DOT="$REPO/machine/dotfiles"
RED="python3 $REPO/scripts/redact.py"
mkdir -p "$OUT" "$CL" "$DOT"

have() { command -v "$1" >/dev/null 2>&1; }
note() { printf '  %s\n' "$*"; }
# save FILE CMD...: run a command if it exists, save its output
save() { local f="$1"; shift; if have "$1"; then "$@" >"$OUT/$f" 2>&1 || true; note "$f"; fi; }
# copy_json SRC DST [--mcp-only]
copy_json() { [ -f "$1" ] && $RED json "$1" "$2" ${3:-} && note "$(basename "$2") (redacted)"; }
copy_text() { [ -f "$1" ] && $RED text "$1" "$2" && note "$(basename "$2") (redacted)"; }

have python3 || { echo "python3 is needed (install Xcode Command Line Tools: xcode-select --install)"; exit 1; }

echo "Capturing to inventory/captured/$OS ..."

# --- System ---------------------------------------------------------------
{ sw_vers 2>/dev/null || grep -E '^(NAME|VERSION)=' /etc/os-release 2>/dev/null; echo "arch: $(uname -m)"; echo "captured: $(date '+%Y-%m-%d %H:%M %Z')"; } >"$OUT/system.txt"
note system.txt

# --- Versions of every tool we care about ---------------------------------
{
  for t in claude rtk uv bun node npm python3 git git-lfs gh brew agy gemini copilot codex cursor code \
           colima docker codebase-memory-mcp ollama; do
    if have "$t"; then printf '%-22s %s\n' "$t" "$("$t" --version 2>&1 | head -1)"; fi
  done
} >"$OUT/versions.txt"
note versions.txt

# --- Package managers -----------------------------------------------------
# What's installed now goes to $OUT/Brewfile (a snapshot). machine/Brewfile is the
# curated install list: SETUP-AGENT.md says how to reconcile the two.
if have brew; then
  if ! brew bundle dump --file="$OUT/Brewfile" --force >/dev/null 2>&1; then
    { brew leaves 2>/dev/null | sed 's/.*/brew "&"/'; brew list --cask 2>/dev/null | sed 's/.*/cask "&"/'; } >"$OUT/Brewfile"
  fi
  note "Brewfile (snapshot)"
  save brew-list.txt brew list --versions
fi
if [ "$OS" = mac ]; then
  { ls -1 /Applications 2>/dev/null; echo "--- ~/Applications"; ls -1 "$HOME/Applications" 2>/dev/null; } >"$OUT/apps.txt"; note apps.txt
fi
# These print install paths: run through redact.py so your home folder becomes ~
have npm  && { npm ls -g --depth=0 >"$OUT/npm-global.txt" 2>&1 || true; $RED text "$OUT/npm-global.txt" "$OUT/npm-global.txt"; note npm-global.txt; }
have uv   && { { uv tool list; echo "--- pythons"; uv python list --only-installed; } >"$OUT/uv.txt" 2>&1 || true; $RED text "$OUT/uv.txt" "$OUT/uv.txt"; note uv.txt; }
have bun  && { bun pm ls -g >"$OUT/bun-global.txt" 2>&1 || true; $RED text "$OUT/bun-global.txt" "$OUT/bun-global.txt"; note bun-global.txt; }
save pipx.txt pipx list --short
save cargo.txt cargo install --list
have code   && save vscode-extensions.txt code --list-extensions --show-versions
have cursor && save cursor-extensions.txt cursor --list-extensions --show-versions
[ -f "$HOME/.antigravity-ide/extensions/extensions.json" ] && \
  python3 -c "import json,sys;[print(e['identifier']['id'],e.get('version','')) for e in json.load(open(sys.argv[1]))]" \
  "$HOME/.antigravity-ide/extensions/extensions.json" >"$OUT/antigravity-extensions.txt" 2>/dev/null && note antigravity-extensions.txt

# --- Claude Code ----------------------------------------------------------
if have claude; then
  save claude-plugins.txt claude plugin list
  save claude-marketplaces.txt claude plugin marketplace list
  save claude-mcp.txt claude mcp list
  # These list URLs, and some services put your key in the URL: redact in place
  for f in claude-plugins.txt claude-marketplaces.txt claude-mcp.txt; do
    [ -f "$OUT/$f" ] && $RED text "$OUT/$f" "$OUT/$f"
  done
fi
C="$HOME/.claude"
copy_json "$C/settings.json" "$CL/settings.json"
copy_text "$C/CLAUDE.md" "$CL/CLAUDE.md"
copy_text "$C/RTK.md" "$CL/RTK.md"
copy_json "$HOME/.claude.json" "$CL/claude-json-mcp.json" --mcp-only
copy_json "$HOME/Library/Application Support/Claude/claude_desktop_config.json" "$CL/claude_desktop_config.json" --desktop
# Skills, agents and commands: names only. Most come from other people (Notion,
# Goldfish, codebase-memory...) and this repo is public, so it links to their sources
# in inventory/INVENTORY.md instead of copying them. Your own skills live in plugins/.
for d in skills agents commands; do
  [ -d "$C/$d" ] && { ls -1 "$C/$d" | grep -v '^synced$' >"$CL/$d-list.txt"; note "claude/captured/$d-list.txt (names only)"; }
done
[ -d "$C/hooks" ] && { ls -1 "$C/hooks" >"$CL/hooks-list.txt"; note "hooks-list.txt (names only; rtk and plugins recreate them)"; }

# --- Other agents ---------------------------------------------------------
copy_json "$HOME/.gemini/settings.json" "$OUT/gemini-settings.json"
copy_json "$HOME/.gemini/config/config.json" "$OUT/antigravity-config.json"
copy_text "$HOME/.codex/config.toml" "$OUT/codex-config.toml"
copy_json "$HOME/.cursor/mcp.json" "$OUT/cursor-mcp.json"
copy_json "$HOME/.copilot/config.json" "$OUT/copilot-config.json"
copy_json "$HOME/.copilot/mcp-config.json" "$OUT/copilot-mcp.json"
copy_text "$HOME/.goldfish/config.toml" "$OUT/goldfish-config.toml"
if [ -d "$HOME/.agents/skills" ]; then
  ls -1 "$HOME/.agents/skills" >"$OUT/agents-skills.txt"; note agents-skills.txt
fi

# --- Shell and git --------------------------------------------------------
copy_text "$HOME/.zshrc" "$DOT/zshrc"
copy_text "$HOME/.zprofile" "$DOT/zprofile"

# gitconfig and global ignore are curated by hand in machine/dotfiles (identity is set per machine)
# SSH config is not captured: host names and users are private. Keep them in your password manager.

# --- Safety check ---------------------------------------------------------
echo
echo "Scanning the repo for anything that still looks like a secret..."
if $RED scan "$REPO"; then
  echo "  none found."
else
  echo "  !! Fix or delete the lines above before committing."
fi
echo
echo "Done. Review with:  git -C \"$REPO\" status && git -C \"$REPO\" diff"
echo "Then update inventory/INVENTORY.md if something new showed up, and commit."
