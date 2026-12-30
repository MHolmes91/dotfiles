#!/usr/bin/env bash
# Link the standalone session and the portable Pi defaults; leave local state alone.
set -euo pipefail
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
config=${XDG_CONFIG_HOME:-$HOME/.config}
agent=${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}
agent=${agent/#\~\//$HOME/}
backup_suffix=$(date +%Y%m%d-%H%M%S)

link_config() {
  local source=$repo/$1 target=$2 backup
  [[ -f "$source" ]]
  if [[ -L "$target" && $(readlink -- "$target") == "$source" ]]; then return; fi
  mkdir -p -- "$(dirname -- "$target")"
  if [[ -d "$target" ]]; then
    printf 'Refusing to replace a directory: %s\n' "$target" >&2
    return 1
  fi
  if [[ -e "$target" || -L "$target" ]]; then
    backup="$target.pre-arch-workstation.$backup_suffix"
    mv -nT -- "$target" "$backup"
    [[ ! -e "$target" && ! -L "$target" ]] || return 1
    printf 'Backed up %s to %s\n' "$target" "$backup"
  fi
  ln -s -- "$source" "$target"
}

case "${1:-}" in
  ''|--pickers-only) ;;
  *) printf 'Usage: %s [--pickers-only]\n' "$0" >&2; exit 2 ;;
esac
for file in pickers/workstation.sh pickers/windows.py pickers/capture.sh pickers/notification-actions.py \
  pickers/clipboard-history.sh \
  rofi/config.rasi rofi/tokyonight.rasi rofi/tokyonight-long.rasi mako/config; do
  link_config ".config/$file" "$config/$file"
done
if [[ -f "$repo/.config/pickers/keybindings.py" ]]; then
  link_config .config/pickers/keybindings.py "$config/pickers/keybindings.py"
fi
[[ "${1:-}" != --pickers-only ]] || exit 0

for file in hyprland.lua autostart.lua bindings.lua app-shortcuts.lua navigation.lua desktop-keys.lua interaction-keys.lua looknfeel.lua hypridle.conf hyprlock.conf; do
  link_config ".config/hypr/$file" "$config/hypr/$file"
done
link_config .config/waybar/config-arch.jsonc "$config/waybar/config.jsonc"
for file in style.css arch-actions.sh arch-packages.sh arch-recording.sh arch-syncthing.sh modules/weather.py modules/mediaplayer.py modules/dnd.py; do
  link_config ".config/waybar/$file" "$config/waybar/$file"
done
link_config .config/omarchy/backgrounds/shared/black.png "$config/omarchy/backgrounds/shared/black.png"
link_config .zshrc "${ZDOTDIR:-$HOME}/.zshrc"

for file in dotfiles-pi-runtime.ts extensions/pi-context-view.json extensions/pi-cues/config.toml pi-goal-x-settings.json; do
  link_config "ai/pi/$file" "$agent/$file"
done
lens=${PI_LENS_CONFIG_PATH:-$HOME/.pi-lens/config.json}
if [[ -z ${PI_LENS_CONFIG_PATH:-} && -n ${PI_CODING_AGENT_DIR:-} && ! -e "$lens" ]]; then
  lens=$agent/extensions/pi-lens.json
fi
link_config ai/pi/lens-defaults.json "$lens"
