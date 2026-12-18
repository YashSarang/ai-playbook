# install.ps1: set up a Windows machine from this repo (PowerShell 5.1+ or 7).
#
#   powershell -ExecutionPolicy Bypass -File scripts\install.ps1         asks before each step
#   powershell -ExecutionPolicy Bypass -File scripts\install.ps1 -Yes    runs every step
#
# Every step is skipped if it's already done. Sign-ins are printed as a checklist at the end.
param([switch]$Yes)
$ErrorActionPreference = 'Continue'
$Repo = Split-Path -Parent $PSScriptRoot

function Have($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }
function Step($t) { Write-Host "`n== $t" }
function Ask { if ($Yes) { return $true }; $a = Read-Host '   Do this? [Y/n]'; return ($a -eq '' -or $a -match '^[yY]') }
function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User') + ";$HOME\.local\bin;$HOME\.bun\bin" }

Step 'winget packages: Git (with LFS), GitHub CLI, Node LTS, GitHub Desktop'
if ((Have winget) -and (Ask)) {
  foreach ($id in 'Git.Git','GitHub.cli','OpenJS.NodeJS.LTS','GitHub.GitHubDesktop') {
    winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
  }
  Refresh-Path
}

Step 'Git (LFS, global ignore, identity)'
if (Ask) {
  if (-not (Test-Path "$HOME\.gitconfig")) { Copy-Item "$Repo\machine\dotfiles\gitconfig" "$HOME\.gitconfig" }
  New-Item -ItemType Directory -Force "$HOME\.config\git" | Out-Null
  if (-not (Test-Path "$HOME\.config\git\ignore")) { Copy-Item "$Repo\machine\dotfiles\gitignore_global" "$HOME\.config\git\ignore" }
  if (Have git-lfs) { git lfs install | Out-Null }
  if (-not (git config --global user.email) -and -not $Yes) {
    $n = Read-Host '   Git name'; $e = Read-Host '   Git email'
    if ($n) { git config --global user.name $n }; if ($e) { git config --global user.email $e }
  }
}

Step 'Claude Code (native installer)'
if (Have claude) { Write-Host "   already installed: $(claude --version)" }
elseif (Ask) { Invoke-RestMethod https://claude.ai/install.ps1 | Invoke-Expression; Refresh-Path }

Step 'uv (Python) and bun'
if (-not (Have uv) -and (Ask)) { Invoke-RestMethod https://astral.sh/uv/install.ps1 | Invoke-Expression; Refresh-Path }
if (Have uv) { uv python install 3.13 | Out-Null }
if (-not (Have bun) -and (Ask)) { Invoke-RestMethod https://bun.sh/install.ps1 | Invoke-Expression; Refresh-Path }

Step 'rtk (condenses command output for agents)'
if (Have rtk) { if (Ask) { rtk init -g --agent claude } }
else { Write-Host '   Install rtk from https://github.com/rtk-ai/rtk (Windows build or WSL), then run: rtk init -g --agent claude' }

Step 'Claude Code plugins (user scope)'
if ((Have claude) -and (Ask)) {
  claude plugin marketplace add anthropics/claude-plugins-official
  claude plugin marketplace add JuliusBrussee/caveman
  claude plugin marketplace add DietrichGebert/ponytail
  claude plugin marketplace add $Repo
  foreach ($p in 'caveman@caveman','ponytail@ponytail','knowledge-graph@ai-playbook',
                 'context7@claude-plugins-official','frontend-design@claude-plugins-official',
                 'skill-creator@claude-plugins-official','claude-md-management@claude-plugins-official',
                 'code-review@claude-plugins-official','code-simplifier@claude-plugins-official') {
    claude plugin install $p --scope user
  }
}

Step 'Claude Code MCP servers (user scope)'
if ((Have claude) -and (Ask)) {
  foreach ($s in @(@('swiggy-dineout','dineout'),@('swiggy-food','food'),@('swiggy-instamart','im'),@('swiggy-scenes','scenes'))) {
    claude mcp add --scope user --transport http $s[0] "https://mcp.swiggy.com/$($s[1])"
  }
  claude mcp add --scope user --transport http firecrawl https://mcp.firecrawl.dev/v2/mcp
  claude mcp add --scope user -e UV_HTTP_TIMEOUT=300 linkedin -- uvx --with "fastmcp<4" mcp-server-linkedin@latest
  Write-Host '   Sign in to each with /mcp inside Claude Code.'
  Write-Host '   codebase-memory-mcp: follow https://github.com/DeusData/codebase-memory-mcp for Windows.'
}

Step 'Third-party skills'
if ((Have git) -and (Ask)) {
  $sk = "$HOME\.claude\skills"; New-Item -ItemType Directory -Force $sk | Out-Null
  if (-not (Test-Path "$sk\prompt-master")) { git clone -q https://github.com/nidhinjs/prompt-master.git "$sk\prompt-master" }
}

Step 'Claude Code settings and CLAUDE.md'
if (Ask) {
  New-Item -ItemType Directory -Force "$HOME\.claude" | Out-Null
  if (-not (Test-Path "$HOME\.claude\CLAUDE.md")) { Copy-Item "$Repo\claude\captured\CLAUDE.md" "$HOME\.claude\CLAUDE.md" }
  if (Have uv) { uv run --python 3.13 python "$Repo\scripts\merge-settings.py" } else { python "$Repo\scripts\merge-settings.py" }
}

git -C $Repo config core.hooksPath scripts/hooks

Write-Host @'

== Done with the automatic part. Now by hand (details in restore/windows.md):
  [ ] Claude account (both accounts): restore/claude-account.md
  [ ] Claude desktop for Windows, Google Antigravity, Wispr Flow: from their sites
  [ ] Goldfish, if a Windows build is available
  [ ] SSH key for this device; secrets from the password manager
  Then restart the terminal and run:  claude plugin list
'@
