#!/usr/bin/env bash
set -euo pipefail

# Only check the local GUI's public health endpoint. No API key is needed.
url=http://127.0.0.1:8384
case "${1:-}" in
  status)
    if curl --noproxy '*' --fail --silent --max-time 2 "$url/rest/noauth/health" |
        python3 -c 'import json, sys; data = sys.stdin.read(); sys.exit(0 if data and json.loads(data).get("status") == "OK" else 1)' 2>/dev/null; then
      printf '%s\n' '{"text":"󰓦","class":"online","tooltip":"Syncthing is running · Click to open the dashboard"}'
    else
      printf '%s\n' '{"text":"󰓦","class":"offline","tooltip":"Syncthing dashboard unavailable on localhost:8384"}'
    fi
    ;;
  open) exec xdg-open "$url/" ;;
  *) printf 'Usage: %s status|open\n' "$0" >&2; exit 2 ;;
esac
