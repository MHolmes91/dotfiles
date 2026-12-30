#!/usr/bin/env bash
set -euo pipefail

platform=$(uname -s)
with_ssh_agent=false
case "$#:${1:-}" in
  0:) ;;
  1:--with-ssh-agent) with_ssh_agent=true ;;
  1:-h|1:--help)
    printf 'Usage: %s [--with-ssh-agent (Arch Linux)]\n' "${0##*/}"
    exit 0
    ;;
  *) printf 'Usage: %s [--with-ssh-agent (Arch Linux)]\n' "${0##*/}" >&2; exit 2 ;;
esac

ensure_arch_ssh_agent() {
  local helper
  if [[ "$platform" != Linux || ! -f /etc/arch-release ]] || ! command -v pacman >/dev/null 2>&1; then
    echo '--with-ssh-agent currently supports Arch Linux only.' >&2
    return 1
  fi
  if pacman -Qq 1password openssh >/dev/null 2>&1; then
    return
  fi
  for helper in paru yay; do
    if command -v "$helper" >/dev/null 2>&1; then
      "$helper" -S --needed 1password openssh
      return
    fi
  done
  echo 'Install paru or yay, or install 1Password and OpenSSH first: https://support.1password.com/install-linux/#arch-linux' >&2
  return 1
}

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

if "$with_ssh_agent"; then
  ensure_arch_ssh_agent
fi
ensure_op
op --version

if "$with_ssh_agent"; then
  if [[ -S "$HOME/.1password/agent.sock" ]] && SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh-add -l >/dev/null 2>&1; then
    echo '1Password SSH agent is responding and lists at least one key.'
  fi
  printf '%s\n' \
    'The SSH agent is bundled with the 1Password desktop app.' \
    'To enable it, open and sign in to 1Password, then go to Settings > Developer > Use the SSH agent.' \
    'Use the app’s SSH config snippet to configure OpenSSH if needed; this installer leaves ~/.ssh/config unchanged.'
fi
