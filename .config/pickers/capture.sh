#!/usr/bin/env bash
set -euo pipefail
config=${XDG_CONFIG_HOME:-$HOME/.config}
recorder=$config/waybar/arch-recording.sh

if [[ "${1:-}" == waybar ]] && bash "$recorder" active; then
  exec bash "$recorder" stop
fi

choices=('Screenshot region → clipboard' 'Screenshot display → clipboard')
if bash "$recorder" active; then
  choices+=('Stop recording')
else
  choices+=('Record region → Videos' 'Record screen → Videos')
fi
selected=$(printf '%s\n' "${choices[@]}" | rofi -dmenu -i -no-custom -no-sort -p Capture) || exit 0
case "$selected" in
  'Record region → Videos') exec bash "$recorder" start ;;
  'Record screen → Videos') exec bash "$recorder" start-output ;;
  'Stop recording') exec bash "$recorder" stop ;;
  'Screenshot region → clipboard'|'Screenshot display → clipboard') ;;
  *) exit 0 ;;
esac

for dependency in grim slurp wl-copy; do
  if ! command -v "$dependency" >/dev/null; then
    notify-send 'Screenshot unavailable' "Missing $dependency. Install grim, slurp and wl-clipboard."
    exit 1
  fi
done
if [[ "$selected" == 'Screenshot display → clipboard' ]]; then
  target=$(slurp -o -f '%o') || exit 0
  [[ -n "$target" && "$target" != '<unknown>' ]] || exit 0
  args=(-o "$target")
else
  target=$(slurp) || exit 0
  [[ "$target" =~ ^-?[0-9]+,-?[0-9]+\ [0-9]+x[0-9]+$ ]] || exit 0
  args=(-g "$target")
fi
image=$(mktemp --suffix=.png)
trap 'rm -f -- "$image"' EXIT
if grim "${args[@]}" "$image" && wl-copy --type image/png < "$image"; then
  notify-send 'Screenshot' 'Copied to clipboard.'
else
  notify-send 'Screenshot failed' 'Could not copy the screenshot to the clipboard.'
  exit 1
fi
