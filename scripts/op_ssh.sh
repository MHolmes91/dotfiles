#!/usr/bin/env bash
set -euo pipefail

usage() {
  printf '%s\n' \
    'Usage: opssh' \
    '       opssh <vault/item> [ssh options] <destination> [remote command ...]' \
    'List SSH Key items, or connect using a key selected by vault/item names or IDs.' \
    'A full op:// private-key reference (without query parameters) also works.' \
    "Example: opssh 'Private/GitHub SSH' -T git@github.com"
}

case "${1:-}" in
  '') exec op item list --categories 'SSH Key' --format human-readable ;;
  -h|--help) usage; exit 0 ;;
esac

if (( $# < 2 )); then
  usage >&2
  exit 2
fi

case "$1" in
  op://*/*/*) ref=$1 ;;
  op://*) usage >&2; exit 2 ;;
  ?*/?*) ref="op://$1/private key" ;;
  *) usage >&2; exit 2 ;;
esac
if [[ $ref == *\?* ]]; then
  usage >&2
  exit 2
fi
shift

for tool in ssh ssh-agent ssh-add; do
  if ! command -v "$tool" >/dev/null; then
    printf 'opssh requires OpenSSH (%s not found).\n' "$tool" >&2
    exit 1
  fi
done

# A separate agent keeps the key out of any existing agent and exits with SSH.
exec ssh-agent bash -c '
  set -euo pipefail
  ref=$1
  shift
  if ! op read "${ref}?ssh-format=openssh" | ssh-add -t 15m -; then
    printf "Could not load the SSH key. Check the reference and your 1Password session.\n" >&2
    exit 1
  fi
  exec ssh -o "IdentityAgent=$SSH_AUTH_SOCK" -o IdentitiesOnly=no "$@"
' op-ssh "$ref" "$@"
