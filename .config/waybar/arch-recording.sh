#!/usr/bin/env bash
# Record a selected Wayland region or output and expose its state to Waybar.
set -euo pipefail
export PATH="$PATH:$HOME/.local/bin"
unit=ohmarky-screen-recording.service

case "${1:-}" in
  status)
    if systemctl --user is-active --quiet "$unit"; then
      printf '%s\n' '{"text":"󰻂","class":"active","tooltip":"Recording · Click to stop"}'
    elif command -v wf-recorder >/dev/null && command -v slurp >/dev/null; then
      printf '%s\n' '{"text":"󰕨","class":"idle","tooltip":"Capture · Click for screenshots and recording"}'
    else
      printf '%s\n' '{"text":"󰕨","class":"unavailable","tooltip":"Capture · Recording requires wf-recorder and slurp"}'
    fi
    ;;
  active) exec systemctl --user is-active --quiet "$unit" ;;
  start|start-output|stop|toggle)
    # Prevent multiple selections or start/stop races from rapid clicks.
    exec 9>"${XDG_RUNTIME_DIR:?}/ohmarky-screen-recording.lock"
    flock -n 9 || exit 0
    if systemctl --user is-active --quiet "$unit"; then
      if [[ "$1" == stop || "$1" == toggle ]]; then
        systemctl --user stop "$unit"
        notify-send 'Screen recording' 'Recording stopped. The clip is in your Videos directory.'
      fi
      exit 0
    fi
    [[ "$1" != stop ]] || exit 0
    if ! recorder=$(command -v wf-recorder) || ! command -v slurp >/dev/null; then
      notify-send 'Screen recording unavailable' 'Install wf-recorder and slurp.'
      exit 1
    fi
    if [[ "$1" == start-output ]]; then
      output=$(slurp -o -r -f '%o') || exit 0
      [[ -n "$output" && "$output" != '<unknown>' ]] || exit 0
      capture_args=(-o "$output")
    else
      region=$(slurp) || exit 0
      [[ "$region" =~ ^-?[0-9]+,-?[0-9]+\ [0-9]+x[0-9]+$ ]] || exit 0
      capture_args=(-g "$region")
    fi
    videos=$(xdg-user-dir VIDEOS 2>/dev/null || true)
    videos=${videos:-$HOME/Videos}
    mkdir -p -- "$videos"
    destination=$(mktemp -d -- "$videos/screen-recording-$(date +%Y%m%d-%H%M%S)-XXXXXX")
    if ! systemd-run --user --quiet --collect --unit="$unit" --service-type=exec \
        --property=PartOf=graphical-session.target --property=KillSignal=SIGINT \
        --property=TimeoutStopSec=15s --setenv="WAYLAND_DISPLAY=${WAYLAND_DISPLAY:?}" \
        -- "$recorder" "${capture_args[@]}" -f "$destination/recording.mkv"; then
      rmdir -- "$destination" || true
      notify-send 'Screen recording failed' "See journalctl --user -u $unit for details."
      exit 1
    fi
    ;;
  *) printf 'Usage: %s status|active|start|start-output|stop|toggle\n' "$0" >&2; exit 2 ;;
esac
