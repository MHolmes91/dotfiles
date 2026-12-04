#!/bin/bash
set -euo pipefail

dotfiles_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
mkdir -p "$HOME/.config/rex"
ln -sfn "$dotfiles_dir/.config/rex/init.lua" "$HOME/.config/rex/init.lua"
printf 'Rex configuration symlinked successfully\n'
