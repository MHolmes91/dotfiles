#!/usr/bin/env bash
set -euo pipefail

platform=$(uname -s)

# Use the caller's active Node runtime (mise, asdf, or system Node).
if ! command -v pi >/dev/null 2>&1; then
  if ! command -v npm >/dev/null 2>&1; then
    echo "Node.js/npm required. Activate your preferred runtime first." >&2
    exit 1
  fi
  npm install -g @earendil-works/pi-coding-agent
fi

# Pi merges this personal package declaration into its existing settings;
# credentials, model choices, and other packages remain machine-local.
pi install npm:pi-vim
bash "$(dirname "${BASH_SOURCE[0]}")/install_pi_extensions.sh"
bash "$(dirname "${BASH_SOURCE[0]}")/install_pi_subagents.sh"

# Pi adds or replaces these named user-level MCP entries without touching
# other servers. The pinned npm packages are fetched by npx on first use.
# Playwright uses the machine's installed Google Chrome.
pi mcp add playwright \
  --description 'Automate and inspect web pages in isolated headless Chrome.' \
  -- npx -y @playwright/mcp@0.0.86 --headless --isolated --browser chrome

bash "$(dirname "${BASH_SOURCE[0]}")/install_op.sh"

# The launcher loads the key once before Pi starts, not on MCP connections.
pi mcp add brave-search \
  --description 'Search the public web with Brave Search.' \
  --exposure direct \
  --env 'BRAVE_API_KEY=${BRAVE_API_KEY}' \
  --env BRAVE_MCP_ENABLED_TOOLS=brave_web_search \
  -- npx -y @brave/brave-search-mcp-server@2.2.0 --transport stdio

# The official Environments MCP executable ships with the desktop app.
macos_mcp=/Applications/1Password.app/Contents/MacOS/1password-mcp
if [[ "$platform" == Darwin && -x "$macos_mcp" ]]; then
  onepassword_mcp=$macos_mcp
else
  onepassword_mcp=$(command -v 1password-mcp || true)
fi
if [[ -n "$onepassword_mcp" ]]; then
  pi mcp add 1password \
    --description 'Access 1Password Environments through the desktop app.' \
    -- "$onepassword_mcp"
else
  echo 'Skipping 1Password MCP: install the desktop app and rerun this script.'
fi

echo "Pi packages and MCP servers configured. Run /reload in existing Pi sessions."
echo '1Password Environments MCP requires the desktop app.'
echo 'Playwright requires Google Chrome. For Brave Search, see scripts/pi_with_brave.sh and ai/pi/README.md.'
