# Kyvos MCP installer for Windows (PowerShell 5.1+).
# Usage: irm https://github.com/walkero-gr/kyvos/releases/latest/download/install.ps1 | iex
$ErrorActionPreference = 'Stop'

$Repo = if ($env:KYVOS_MCP_REPO) { $env:KYVOS_MCP_REPO } else { 'walkero-gr/kyvos' }
$Dest = if ($env:KYVOS_MCP_HOME) { $env:KYVOS_MCP_HOME } else { Join-Path $HOME '.kyvos-mcp' }
$Url  = "https://github.com/$Repo/releases/latest/download/kyvos-mcp.mjs"

if (-not (Get-Command node -ErrorAction SilentlyContinue)) { throw 'Node.js 18+ is required: https://nodejs.org' }
if ([int](node -p 'process.versions.node.split(".")[0]') -lt 18) { throw 'Node.js 18+ is required' }

New-Item -ItemType Directory -Force -Path $Dest | Out-Null
$File = Join-Path $Dest 'kyvos-mcp.mjs'
Write-Host "Downloading $Url"
Invoke-WebRequest -Uri $Url -OutFile $File -UseBasicParsing

node $File --setup

$Json = $File -replace '\\', '/'
Write-Host @"

Installed in $Dest
Add this to your MCP client (Claude Desktop, Claude Code, Cursor, ...):

  "kyvos": { "command": "node", "args": ["$Json"] }

Claude Code: claude mcp add kyvos -- node "$File"
Change settings later: node "$File" --setup
"@
