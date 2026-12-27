#!/usr/bin/env bash
# install.sh: set up a Mac or Linux machine from this repo.
#
#   ./scripts/install.sh            asks before each step
#   ./scripts/install.sh --yes      runs every step without asking
#   ./scripts/install.sh --no-sudo  Linux: user-local installs only (shared servers)
#
# Every step is skipped if it's already done, so it's safe to run again.
# Things that need a browser or a sign-in are printed as a checklist at the end.
# Windows: use scripts/install.ps1.

set -uo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
YES=false; NOSUDO=false
for a in "$@"; do case "$a" in --yes) YES=true ;; --no-sudo) NOSUDO=true ;; esac; done
case "$(uname -s)" in Darwin) OS=mac ;; Linux) OS=linux ;; *) echo "Unsupported OS; on Windows use scripts/install.ps1"; exit 1 ;; esac
if [ "$OS" = linux ] && ! $NOSUDO && ! sudo -n true 2>/dev/null; then
  $YES && NOSUDO=true || { read -r -p "No passwordless sudo. Use sudo anyway (it will ask for your password)? [y/N] " a; [ "$a" = y ] || NOSUDO=true; }
fi
SHELLRC="$HOME/.zshrc"; [ "$OS" = linux ] && [ "${SHELL##*/}" != zsh ] && SHELLRC="$HOME/.bashrc"

have() { command -v "$1" >/dev/null 2>&1; }
step() { printf '\n== %s\n' "$*"; }
ask() { $YES && return 0; read -r -p "   Do this? [Y/n] " a; [ -z "$a" ] || [ "$a" = "y" ] || [ "$a" = "Y" ]; }
path_add() { # make sure ~/.local/bin and ~/.bun/bin are on PATH now and in the shell rc
  export PATH="$HOME/.local/bin:$HOME/.bun/bin:$PATH"
  grep -q '.local/bin' "$SHELLRC" 2>/dev/null || echo 'export PATH="$HOME/.local/bin:$PATH"' >>"$SHELLRC"
}
path_add
echo "Setting up: $OS$([ "$OS" = linux ] && $NOSUDO && echo ' (no sudo: user-local installs only)')"

# --- System packages ------------------------------------------------------
if [ "$OS" = mac ]; then
  step "Xcode Command Line Tools (git, python3)"
  if xcode-select -p >/dev/null 2>&1; then echo "   already installed"
  elif ask; then xcode-select --install; echo "   Finish the installer window, then run this script again."; exit 0; fi

  step "Homebrew"
  if have brew; then echo "   already installed"
  elif ask; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    grep -q 'brew shellenv' "$HOME/.zprofile" 2>/dev/null || echo 'eval "$(/opt/homebrew/bin/brew shellenv zsh)"' >>"$HOME/.zprofile"
    eval "$(/opt/homebrew/bin/brew shellenv)"
  fi

  step "Homebrew packages and apps (machine/Brewfile)"
  if have brew && ask; then brew bundle --file="$REPO/machine/Brewfile"; fi
elif ! $NOSUDO; then
  step "System packages (apt/dnf): git, git-lfs, curl, python3, nodejs, gh"
  if ask; then
    if have apt-get; then sudo apt-get update -qq && sudo apt-get install -y git git-lfs curl python3 nodejs npm gh
    elif have dnf; then sudo dnf install -y git git-lfs curl python3 nodejs gh
    else echo "   !! Unknown package manager: install git, git-lfs, curl, python3, node and gh by hand"; fi
  fi
else
  step "System packages: skipped (no sudo)"
  for t in git curl python3; do have "$t" || echo "   !! $t is missing: ask the server admin"; done
  have node || echo "   Node is missing (ponytail's hooks need it): install it user-local with nvm, see https://github.com/nvm-sh/nvm"
fi

step "Git (LFS, global ignore, identity)"
if ask; then
  [ -f "$HOME/.gitconfig" ] || cp "$REPO/machine/dotfiles/gitconfig" "$HOME/.gitconfig"
  mkdir -p "$HOME/.config/git"
  [ -f "$HOME/.config/git/ignore" ] || cp "$REPO/machine/dotfiles/gitignore_global" "$HOME/.config/git/ignore"
  have git-lfs && git lfs install >/dev/null && echo "   git-lfs ready"
  if [ -z "$(git config --global user.email)" ] && ! $YES; then
    read -r -p "   Git name: " n; read -r -p "   Git email: " e
    [ -n "$n" ] && git config --global user.name "$n"; [ -n "$e" ] && git config --global user.email "$e"
  fi
fi

# --- AI tools -------------------------------------------------------------
step "Claude Code (native installer)"
if have claude; then echo "   already installed: $(claude --version 2>/dev/null | head -1)"
elif ask; then curl -fsSL https://claude.ai/install.sh | bash; path_add; fi

step "uv (Python) and bun"
if ! have uv && ask; then curl -LsSf https://astral.sh/uv/install.sh | sh; path_add; fi
have uv && { uv python install 3.13 >/dev/null 2>&1 && echo "   Python 3.13 via uv"; }
if ! have bun && ask; then curl -fsSL https://bun.sh/install | bash; path_add; fi

step "rtk (condenses command output for agents)"
if ! have rtk; then
  if have brew && ask; then brew install rtk
  else echo "   Install rtk from https://github.com/rtk-ai/rtk (not 'cargo install rtk': that's a different tool)"; fi
fi
if have rtk; then
  rtk gain >/dev/null 2>&1 || echo "   !! 'rtk gain' failed: this may be the wrong rtk. See https://github.com/rtk-ai/rtk"
  ask && rtk init -g --agent claude
fi

step "Claude Code plugins (user scope)"
# Superpowers, Feature Dev, Founder, Operations, Productivity come from the claude.ai
# account and sync once you sign in, so they aren't installed here.
if have claude && ask; then
  claude plugin marketplace update claude-plugins-official >/dev/null 2>&1 || claude plugin marketplace add anthropics/claude-plugins-official
  claude plugin marketplace add JuliusBrussee/caveman
  claude plugin marketplace add DietrichGebert/ponytail
  claude plugin marketplace add "$REPO"
  for p in caveman@caveman ponytail@ponytail knowledge-graph@ai-playbook \
           context7@claude-plugins-official frontend-design@claude-plugins-official \
           skill-creator@claude-plugins-official claude-md-management@claude-plugins-official \
           code-review@claude-plugins-official code-simplifier@claude-plugins-official \
           github@claude-plugins-official playwright@claude-plugins-official; do
    claude plugin install "$p" --scope user || echo "   !! $p failed"
  done
  # Installed but kept off
  claude plugin disable github@claude-plugins-official  >/dev/null 2>&1
  claude plugin disable playwright@claude-plugins-official >/dev/null 2>&1
fi

step "codebase-memory-mcp (code graph MCP server; also adds its hooks, skill and 3 agents)"
if have codebase-memory-mcp; then echo "   already installed"
elif ask; then curl -fsSL https://raw.githubusercontent.com/DeusData/codebase-memory-mcp/main/install.sh | bash; fi

step "Claude Code MCP servers (user scope)"
# goldfish comes back with the Goldfish app (Mac); codebase-memory-mcp with its installer.
if have claude && ask; then
  claude mcp get linkedin >/dev/null 2>&1 || \
    claude mcp add --scope user -e UV_HTTP_TIMEOUT=300 linkedin -- uvx --with "fastmcp<4" mcp-server-linkedin@latest
  for s in dineout:dineout food:food instamart:im scenes:scenes; do
    name="swiggy-${s%%:*}"; path="${s##*:}"
    claude mcp get "$name" >/dev/null 2>&1 || claude mcp add --scope user --transport http "$name" "https://mcp.swiggy.com/$path"
  done
  claude mcp get firecrawl >/dev/null 2>&1 || claude mcp add --scope user --transport http firecrawl https://mcp.firecrawl.dev/v2/mcp
  echo "   Sign in to each with /mcp inside Claude Code (Swiggy, Firecrawl, context7, LinkedIn)."
fi

step "Third-party skills (from their sources; this repo doesn't copy them)"
if ask; then
  mkdir -p "$HOME/.claude/skills"
  [ -d "$HOME/.claude/skills/prompt-master" ] || git clone -q https://github.com/nidhinjs/prompt-master.git "$HOME/.claude/skills/prompt-master" && echo "   prompt-master"
  echo "   Others come from their apps: goldfish (Goldfish app), cardboard (Cardboard app), codebase-memory (its installer),"
  echo "   Notion's skills (knowledge-capture, meeting-intelligence, research-documentation, spec-to-implementation) from Notion."
fi

step "Claude Code settings and CLAUDE.md"
C="$HOME/.claude"; CL="$REPO/claude/captured"
if ask; then
  mkdir -p "$C"
  [ -f "$CL/CLAUDE.md" ] && [ ! -f "$C/CLAUDE.md" ] && cp "$CL/CLAUDE.md" "$C/CLAUDE.md" && echo "   CLAUDE.md restored"
  # rtk init writes its own RTK.md, which calls condensed output complete; mine says when to bypass
  [ -f "$CL/RTK.md" ] && [ -f "$C/RTK.md" ] && cp "$CL/RTK.md" "$C/RTK.md" && echo "   RTK.md set to my wording"
  SL="$HOME/.local/bin/claude-statusline.sh"   # the status line in the saved settings calls this; needs jq
  [ -f "$SL" ] || { mkdir -p "$HOME/.local/bin" && cp "$REPO/claude/statusline.sh" "$SL" && chmod +x "$SL" && echo "   status line script installed"; }
  # Model, permissions, theme, env (subagent model, compact window), status line, plugin options; never hooks or <redacted> values
  python3 "$REPO/scripts/merge-settings.py"
fi

step "Pre-commit secret scan for this repo"
git -C "$REPO" config core.hooksPath scripts/hooks && echo "   on (scripts/hooks/pre-commit runs redact.py scan)"

cat <<EOF

== Done with the automatic part. Now by hand (details in restore/$OS.md):

  Claude account (both accounts): follow restore/claude-account.md
  [ ] Connectors, catalogue plugins (Superpowers, Feature Dev, Productivity, Operations, Founder)
  [ ] Add the YashSarang/ai-playbook marketplace on claude.ai
EOF
if [ "$OS" = mac ]; then cat <<'EOF'
  Apps not in the Brewfile
  [ ] Claude desktop: Cowork folder ~/Claude, browser tools on, preferred browser built-in, scheduled tasks on
  [ ] Goldfish (re-registers its MCP + skill), Wispr Flow, Vorssaint, Claude Duet
  [ ] Google Antigravity (IDE + agy CLI)
EOF
else cat <<'EOF'
  [ ] Desktop Linux only: Antigravity / VS Code / Cursor from their sites (see restore/linux.md)
EOF
fi
cat <<'EOF'
  Secrets (never in this repo; keep them in a password manager)
  [ ] SSH keys: make a new key per device and add it where needed
  [ ] VPN profiles, API keys your MCP servers need (see <redacted> in claude/captured/)

  Then restart Claude Code and run:  rtk gain   and   claude plugin list
EOF
