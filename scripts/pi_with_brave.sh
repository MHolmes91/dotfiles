#!/usr/bin/env bash
set -euo pipefail

: "${BRAVE_OP_REF:?Set BRAVE_OP_REF to the op:// reference for the Brave Search API key.}"
if ! BRAVE_API_KEY=$(op read "$BRAVE_OP_REF"); then
  echo 'Could not load the Brave Search key. Check the reference and your 1Password session.' >&2
  exit 1
fi
: "${BRAVE_API_KEY:?1Password returned an empty Brave Search API key.}"
export BRAVE_API_KEY

exec pi "$@"
