#!/usr/bin/env bash
# Link only the curated Brave launchers; do not import a browser profile.
set -euo pipefail
shopt -s nullglob

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
data=${XDG_DATA_HOME:-$HOME/.local/share}
applications=$data/applications
icons=$data/icons/hicolor/512x512/apps
entries=("$repo"/webapps/applications/mark-webapp-*.desktop)

if (( ${#entries[@]} == 0 )); then
  printf 'No Brave web app entries found in %s\n' "$repo/webapps/applications" >&2
  exit 1
fi

sources=()
targets=()
for entry in "${entries[@]}"; do
  name=${entry##*/}
  icon=${name%.desktop}.png
  sources+=("$entry" "$repo/webapps/icons/$icon")
  targets+=("$applications/$name" "$icons/$icon")
done

# Check all entries before installing any; never overwrite unrelated files.
for i in "${!sources[@]}"; do
  source=${sources[i]}
  target=${targets[i]}
  if [[ ! -f $source ]]; then
    printf 'Missing source: %s\n' "$source" >&2
    exit 1
  fi
  if [[ -L $target && $(readlink -- "$target") == "$source" ]]; then
    continue
  fi
  if [[ -e $target || -L $target ]]; then
    printf 'Refusing to replace: %s\n' "$target" >&2
    exit 1
  fi
done

mkdir -p -- "$applications" "$icons"
for i in "${!sources[@]}"; do
  target=${targets[i]}
  [[ -L $target && $(readlink -- "$target") == "${sources[i]}" ]] || ln -sT -- "${sources[i]}" "$target"
done

printf 'Linked %d Brave web apps into %s\n' "${#entries[@]}" "$applications"
