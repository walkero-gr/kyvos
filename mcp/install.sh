#!/usr/bin/env bash
# Kyvos MCP installer for macOS and Linux.
# Usage: curl -fsSL https://github.com/walkero-gr/kyvos/releases/latest/download/install.sh | bash
set -euo pipefail

REPO="${KYVOS_MCP_REPO:-walkero-gr/kyvos}"
DEST="${KYVOS_MCP_HOME:-$HOME/.kyvos-mcp}"
URL="https://github.com/$REPO/releases/latest/download/kyvos-mcp.mjs"

command -v node >/dev/null || { echo "Node.js 18+ is required: https://nodejs.org" >&2; exit 1; }
[ "$(node -p 'process.versions.node.split(".")[0]')" -ge 18 ] || { echo "Node.js 18+ is required" >&2; exit 1; }

mkdir -p "$DEST"
echo "Downloading $URL"
if command -v curl >/dev/null; then curl -fsSL "$URL" -o "$DEST/kyvos-mcp.mjs"
else wget -q "$URL" -O "$DEST/kyvos-mcp.mjs"; fi

# Setup needs a terminal; when piped from curl, read answers from /dev/tty.
if [ -t 0 ]; then node "$DEST/kyvos-mcp.mjs" --setup
else node "$DEST/kyvos-mcp.mjs" --setup </dev/tty; fi

cat <<MSG

Installed in $DEST
Add this to your MCP client (Claude Desktop, Claude Code, Cursor, ...):

  "kyvos": { "command": "node", "args": ["$DEST/kyvos-mcp.mjs"] }

Claude Code: claude mcp add kyvos -- node "$DEST/kyvos-mcp.mjs"
Change settings later: node "$DEST/kyvos-mcp.mjs" --setup
MSG
