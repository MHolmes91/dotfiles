#!/usr/bin/env bash
# Omarchy-style package picker: separate repository and AUR workflows.
set -euo pipefail

if (( EUID == 0 )); then
  printf 'Run the package picker as a regular user.\n' >&2
  exit 1
fi

pick() { FZF_DEFAULT_OPTS= FZF_DEFAULT_OPTS_FILE= fzf "$@"; }
if ! source_name=$(printf '%s\n' 'Repositories' 'AUR' | pick --prompt='Package source > '); then
  exit 0
fi

case "$source_name" in
  Repositories)
    candidates=$(pacman -Sl | awk '{print $1 "/" $2}')
    selection=$(printf '%s\n' "$candidates" | pick --multi --prompt='Repositories > ' \
        --header='Tab: select multiple · Enter: review install' \
        --preview='pacman -Sii -- {}' --preview-window='down:60%:wrap') || exit 0
    mapfile -t packages <<< "$selection"
    for package in "${packages[@]}"; do
      [[ "$package" =~ ^[[:alnum:]_.-]+/[-[:alnum:]@._+:]+$ ]] || exit 1
    done
    exec sudo pacman -S --needed --confirm -- "${packages[@]}"
    ;;
  AUR)
    # Fetch names only; leave PKGBUILD review and installation to Paru.
    candidates=$(curl --proto '=https' -fsS --max-time 12 https://aur.archlinux.org/packages.gz | gzip -dc)
    selection=$(printf '%s\n' "$candidates" | pick --multi --prompt='AUR > ' \
        --header='Tab: select multiple · Enter: review PKGBUILDs in Paru') || exit 0
    mapfile -t packages <<< "$selection"
    for i in "${!packages[@]}"; do
      [[ "${packages[i]}" =~ ^[-[:alnum:]@._+:]+$ ]] || exit 1
      packages[i]="aur/${packages[i]}"
    done
    exec paru -S --needed --confirm --review -- "${packages[@]}"
    ;;
  *) exit 1 ;;
esac
