#!/usr/bin/env bash
# Click handlers for standalone Arch; no Omarchy runtime required.
set -euo pipefail
# UWSM-launched Waybar does not inherit the interactive shell's PATH additions.
export PATH="$PATH:$HOME/.local/bin"
warn() { notify-send 'Waybar' "$1"; }
terminal() { exec uwsm app -- ghostty --gtk-single-instance=false "$@"; }
choose() { rofi -dmenu -i -p "$1"; }

case "${1:-}" in
  menu) exec bash "${XDG_CONFIG_HOME:-$HOME/.config}/pickers/workstation.sh" apps ;;
  terminal) terminal ;;
  updates) terminal --wait-after-command=true -e bash -c '
    if command -v checkupdates >/dev/null; then
      checkupdates; status=$?; if [[ $status == 2 ]]; then echo "No updates found."; fi
    else
      echo "Pending updates from the locally cached pacman databases:"
      pacman -Qu; status=$?; if [[ $status == 1 ]]; then echo "None found in the local cache."; fi
      echo "Install pacman-contrib for a fresh check without changing the system databases."
    fi' ;;
  packages)
    terminal --wait-after-command=true -e bash "${XDG_CONFIG_HOME:-$HOME/.config}/waybar/arch-packages.sh" ;;
  cpu)
    if btop_path=$(command -v btop); then terminal -e "$btop_path"; else terminal -e top; fi ;;
  timezone)
    zone=$(timedatectl list-timezones | choose 'Time zone') || exit 0
    [[ -n "$zone" ]] || exit 0
    if ! timedatectl set-timezone "$zone"; then warn 'Could not change time zone. Try sudo timedatectl set-timezone from a terminal.'; fi ;;
  wifi)
    # Impala is an iwd client; don't bypass NetworkManager's connection ownership.
    if ! systemctl is-active --quiet NetworkManager.service &&
        systemctl is-active --quiet iwd.service && wifi_tui=$(command -v impala); then
      terminal -e "$wifi_tui"
    fi
    terminal -e nmtui ;;
  power)
    case "$(printf '%s\n' 'Lock' 'Suspend' | choose 'Power')" in
      Lock) exec loginctl lock-session ;;
      Suspend) exec systemctl suspend ;;
    esac ;;
  battery)
    device=$(upower -e | awk '/\/battery_/ && !found++ { print }')
    if [[ -n "$device" ]]; then
      status=$(upower -i "$device" | awk '/state:|percentage:|time to/ { sub(/^ +/, ""); print }')
      notify-send 'Battery' "$status"
    else
      warn 'No battery detected.'
    fi ;;
  bluetooth)
    if ! systemctl is-active --quiet bluetooth.service; then
      warn 'Bluetooth service is not running. Install bluez and enable bluetooth.service.'
    elif bluetooth_tui=$(command -v bluetui); then
      terminal -e "$bluetooth_tui"
    elif command -v blueman-manager >/dev/null; then
      exec uwsm app -- blueman-manager
    elif command -v bluetoothctl >/dev/null; then
      terminal -e bluetoothctl
    else
      warn 'Install bluetui, blueman, or bluez-utils for Bluetooth controls.'
    fi ;;
  audio)
    if audio_tui=$(command -v wiremix); then terminal -e "$audio_tui"; fi
    if command -v pavucontrol >/dev/null; then exec uwsm app -- pavucontrol; fi
    choice=$(printf '%s\n' 'Volume up' 'Volume down' 'Toggle mute' | choose 'Audio') || exit 0
    case "$choice" in
      'Volume up') exec wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+ ;;
      'Volume down') exec wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%- ;;
      'Toggle mute') exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
    esac ;;
  mute) exec wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle ;;
  spotify)
    if command -v spotify >/dev/null; then exec uwsm app -- spotify; fi
    exec xdg-open https://open.spotify.com/ ;;
  *) printf 'Unknown Waybar action: %s\n' "${1:-}" >&2; exit 2 ;;
esac
