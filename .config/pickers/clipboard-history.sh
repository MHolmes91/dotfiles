#!/usr/bin/env bash
# Text-only, opt-in clipboard history kept in this session's private runtime directory.
set -euo pipefail
export PATH="$PATH:$HOME/.local/bin"
umask 077

session=${HYPRLAND_INSTANCE_SIGNATURE:-${WAYLAND_DISPLAY:?}}
[[ "$session" =~ ^[A-Za-z0-9_.-]+$ ]] || exit 2
state=${XDG_RUNTIME_DIR:?}/workstation-clipboard-$session
unit=workstation-clipboard-$session.service

if ! cliphist=$(command -v cliphist) || ! watcher=$(command -v wl-paste) || ! command -v wl-copy >/dev/null; then
  notify-send 'Clipboard history unavailable' 'Install cliphist and wl-clipboard.'
  exit 1
fi
mkdir -p -- "$state"
history=("$cliphist" -config-path /dev/null -db-path "$state/db")

if [[ "${1:-}" == store ]]; then
  [[ "${CLIPBOARD_STATE:-}" == data ]] || exit 0
  # Cap individual entries at 64 KiB; don't keep truncated copies.
  entry=$(mktemp --tmpdir="$state" selection.XXXXXXXX)
  trap 'rm -f -- "$entry"' EXIT
  head -c 65537 > "$entry"
  bytes=$(wc -c < "$entry")
  if (( bytes > 0 && bytes <= 65536 )); then
    flock --close "$state/lock" "${history[@]}" -max-items 100 store < "$entry"
  fi
  exit 0
fi

control='Start Clipboard History'
if systemctl --user is-active --quiet "$unit"; then
  control='Pause Clipboard History'
fi
entries=()
if raw=$("${history[@]}" list) && [[ -n "$raw" ]]; then
  mapfile -t entries <<< "$raw"
fi
row=$({
  printf '%s\n' "$control" 'Clear History'
  for entry in "${entries[@]}"; do printf '%s\n' "${entry#*$'\t'}"; done
} | rofi -theme tokyonight-long.rasi -dmenu -i -no-custom -no-sort -format i \
    -p Clipboard -mesg 'Text only, up to 100 entries. Pause before copying secrets.') || exit 0

if [[ "$row" == 0 ]]; then
  if [[ "$control" == 'Pause Clipboard History' ]]; then
    systemctl --user stop "$unit"
  else
    script=$(realpath -- "${BASH_SOURCE[0]}")
    systemd-run --user --quiet --collect --unit="$unit" --service-type=exec \
      --property=PartOf=graphical-session.target --setenv="WAYLAND_DISPLAY=$WAYLAND_DISPLAY" \
      --setenv="HYPRLAND_INSTANCE_SIGNATURE=${HYPRLAND_INSTANCE_SIGNATURE:-}" \
      --setenv="XDG_RUNTIME_DIR=$XDG_RUNTIME_DIR" \
      -- "$watcher" --type text --watch bash "$script" store
  fi
elif [[ "$row" == 1 ]]; then
  selection=$(printf '%s\n' Cancel 'Clear History' | rofi -dmenu -no-custom -p 'Clear clipboard history?') || exit 0
  if [[ "$selection" == 'Clear History' ]]; then
    flock --close "$state/lock" "${history[@]}" wipe
  fi
elif [[ "$row" =~ ^[0-9]{1,3}$ ]] && (( 10#$row >= 2 && 10#$row - 2 < ${#entries[@]} )); then
  printf '%s\n' "${entries[10#$row - 2]}" | "${history[@]}" decode | wl-copy --type 'text/plain;charset=utf-8'
fi
