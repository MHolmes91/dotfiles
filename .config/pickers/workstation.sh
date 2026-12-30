#!/usr/bin/env bash
set -euo pipefail
config=${XDG_CONFIG_HOME:-$HOME/.config}
here=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
choose() {
  local prompt=$1
  shift
  rofi -dmenu -i -no-custom -no-sort -p "$prompt" "$@"
}
action() { exec bash "$config/waybar/arch-actions.sh" "$@"; }
confirm() {
  local selected
  selected=$(printf '%s\n' Cancel "$1" | choose 'Confirm') || return 1
  [[ "$selected" == "$1" ]]
}

case "${1:-root}" in
  root)
    selected=$({
      printf '%s\n' Applications Windows Files 'Notification Actions' \
        'Restore Last Notification' 'Dismiss Notifications' 'Run Command' Capture 'Clipboard History'
      # Match ? at the word boundary, while displaying the parenthesized hint.
      printf 'Keybindings?\0display\x1fKeybindings (?)\n'
      printf '%s\n' Settings SSH System
    } | choose Workstation -matching prefix -sort -sorting-method fzf) || exit 0
    case "$selected" in
      Applications) exec bash "$here/workstation.sh" apps ;;
      Windows) exec python3 "$here/windows.py" ;;
      Files)
        # Recursive Browser appends the selected path as one quoted argument.
        export WORKSTATION_PICKER="$here/workstation.sh"
        file_command="bash -c 'exec bash \"\$WORKSTATION_PICKER\" file-actions \"\$1\"' _"
        exec rofi -show recursivebrowser -modes recursivebrowser -theme tokyonight-long.rasi \
          -display-recursivebrowser 'Search home' \
          -recursivebrowser-directory "$HOME" -recursivebrowser-command "$file_command" \
          -recursivebrowser-filter-regex '(^|/)\.[^/]+(/|$)' \
          -matching fuzzy -sort -sorting-method fzf ;;
      'Notification Actions') exec python3 "$here/notification-actions.py" ;;
      'Restore Last Notification') exec makoctl restore ;;
      'Dismiss Notifications') exec makoctl dismiss --all ;;
      'Run Command') exec rofi -show run -modi run ;;
      Capture) exec bash "$here/capture.sh" ;;
      'Clipboard History') exec bash "$here/clipboard-history.sh" ;;
      'Keybindings?') exec python3 "$here/keybindings.py" ;;
      Settings) exec bash "$here/workstation.sh" settings ;;
      SSH) exec rofi -show ssh -modi ssh ;;
      System) exec bash "$here/workstation.sh" system ;;
    esac ;;
  apps) exec rofi -show drun -theme tokyonight-long.rasi ;;
  file-actions)
    path=${2:-}
    [[ "$path" == /* ]] || exit 2
    # This picker can start before the file search releases Rofi's default pid file.
    selected=$(printf '%s\n' Open 'Copy Path' 'Show in Thunar' | \
      choose 'File action' -pid "${XDG_RUNTIME_DIR:?}/rofi-workstation-file-actions.pid") || exit 0
    case "$selected" in
      Open) exec xdg-open "$path" ;;
      'Copy Path') printf '%s' "$path" | wl-copy ;;
      'Show in Thunar')
        uri=$(python3 -c 'from pathlib import Path; import sys; print(Path(sys.argv[1]).as_uri())' "$path")
        if ! busctl --user --quiet call org.freedesktop.FileManager1 /org/freedesktop/FileManager1 \
          org.freedesktop.FileManager1 ShowItems ass 1 "$uri" '' 2>/dev/null; then
          folder=${path%/*}
          exec thunar -- "${folder:-/}"
        fi ;;
    esac ;;
  settings)
    selected=$(printf '%s\n' Wi-Fi Bluetooth Audio | choose Settings) || exit 0
    case "$selected" in
      Wi-Fi) action wifi ;;
      Bluetooth) action bluetooth ;;
      Audio) action audio ;;
    esac ;;
  system)
    selected=$(printf '%s\n' Lock Suspend 'Log out' Reboot 'Shut down' 'Back to Workstation' | choose System) || exit 0
    case "$selected" in
      Lock) exec loginctl lock-session ;;
      Suspend) confirm Suspend && exec systemctl suspend ;;
      'Log out') confirm 'Log out' && exec uwsm stop ;;
      Reboot) confirm Reboot && exec systemctl reboot ;;
      'Shut down') confirm 'Shut down' && exec systemctl poweroff ;;
      'Back to Workstation') exec bash "$here/workstation.sh" root ;;
    esac ;;
  *) exit 2 ;;
esac
exit 0
