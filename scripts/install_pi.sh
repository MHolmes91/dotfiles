#!/usr/bin/env bash
set -euo pipefail

platform=$(uname -s)

install_op_linux() (
  local version=v2.43.0 arch checksum tmp tool
  local -a as_root=()
  case "$(uname -m)" in
    x86_64)        arch=amd64; checksum=bf8618bc435d44f024459f31c7e6c55f7497dcc4f05caf0168c59edd1facc751 ;;
    aarch64|arm64) arch=arm64; checksum=1c346b87679da8e9457a0a2895501c5a3b9289f00f3bfdfdfdffd485eddf9857 ;;
    armv7l)        arch=arm;   checksum=5387cedbf63671f477bd5a9f1808fee5d108c690aae46d4ba1f8e4dcffed8c54 ;;
    i386|i686)     arch=386;   checksum=9362679a00a1fc2333f4b56dcb367bb6b84242dbcc34800b010e44ad38db0593 ;;
    *) echo "Unsupported Linux architecture for 1Password CLI: $(uname -m)" >&2; exit 1 ;;
  esac

  (( EUID == 0 )) || as_root=(sudo)
  for tool in curl sha256sum unzip "${as_root[@]}"; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "Required to install 1Password CLI on Linux: $tool" >&2
      exit 1
    fi
  done

  tmp=$(mktemp -d)
  trap 'rm -rf -- "$tmp"' EXIT
  curl -fsSL "https://cache.agilebits.com/dist/1P/op2/pkg/$version/op_linux_${arch}_${version}.zip" -o "$tmp/op.zip"
  if ! printf '%s  %s\n' "$checksum" "$tmp/op.zip" | sha256sum -c - >/dev/null; then
    echo '1Password CLI archive checksum verification failed.' >&2
    exit 1
  fi
  unzip -q "$tmp/op.zip" op -d "$tmp"

  # 1Password's Linux desktop integration requires the dedicated group and setgid bit.
  "${as_root[@]}" groupadd -f onepassword-cli
  "${as_root[@]}" mkdir -p /usr/local/bin
  "${as_root[@]}" install -o root -g onepassword-cli -m 2755 "$tmp/op" /usr/local/bin/op
)

ensure_op() {
  if command -v op >/dev/null 2>&1; then
    return
  fi

  case "$platform" in
    Darwin)
      if ! command -v brew >/dev/null 2>&1; then
        echo 'Install Homebrew or 1Password CLI first: https://developer.1password.com/docs/cli/get-started/' >&2
        return 1
      fi
      brew install --cask 1password-cli
      ;;
    Linux) install_op_linux ;;
    *) echo "Unsupported platform for automatic 1Password CLI installation: $platform" >&2; return 1 ;;
  esac

  if ! command -v op >/dev/null 2>&1; then
    echo 'Add the 1Password CLI installation directory to PATH before running Pi.' >&2
  fi
}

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

# Store only the environment reference, never the Brave API key itself.
pi mcp add brave-search \
  --description 'Search the public web with Brave Search.' \
  --exposure direct \
  --env 'BRAVE_API_KEY=${BRAVE_API_KEY}' \
  --env BRAVE_MCP_ENABLED_TOOLS=brave_web_search \
  -- npx -y @brave/brave-search-mcp-server@2.2.0 --transport stdio

ensure_op

# Dokploy's token stays in 1Password. Pi runs this lookup at connection
# time; the item and vault IDs below are references, not credentials.
pi mcp add dokploy \
  --description 'Manage the Dokploy homelab instance.' \
  --env DOKPLOY_URL=https://dokploy.in.mh.run \
  --env 'DOKPLOY_API_KEY=!op item get ivx74mp3cqq5y3qapqjgddntpm --vault 3rohhq36zhjcf4ifvuyiftpdmq --fields label=credential --reveal' \
  -- npx -y @dokploy/mcp@0.30.7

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
echo 'Dokploy requires a signed-in 1Password CLI; 1Password Environments MCP requires the desktop app.'
echo 'Playwright requires Google Chrome. Brave Search requires BRAVE_API_KEY in the Pi environment.'
