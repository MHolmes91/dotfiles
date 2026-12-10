#!/usr/bin/env bash
set -euo pipefail

config_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../ai/pi" && pwd)
agent_dir=${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}
agent_dir=${agent_dir/#\~\//$HOME/}

for tool in pi node npm; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "Required to install Pi extensions: $tool" >&2
    exit 1
  fi
done

# pi-memory uses qmd for keyword, semantic, and hybrid search.
if ! command -v qmd >/dev/null 2>&1; then
  npm install -g @tobilu/qmd
fi
if ! command -v qmd >/dev/null 2>&1; then
  echo "Add $(npm prefix -g)/bin to PATH so Pi can find qmd." >&2
  exit 1
fi

# Keep the reviewed versions reproducible across hosts. Install sequentially:
# Pi's npm installs and package declarations share one profile.
for package in \
  pi-lens@4.5.3 \
  pi-memory@0.4.2 \
  pi-context-view@0.9.1 \
  pi-goal-x@0.35.6 \
  pi-rewind@0.5.0 \
  pi-cues@0.2.0 \
  pi-background-tasks@2.6.10 \
  @luxass/pi-btw@0.3.1; do
  PI_CODING_AGENT_DIR="$agent_dir" pi install "npm:$package" --no-approve
done

node - "$config_dir" "$agent_dir" <<'JS'
const fs = require('node:fs');
const path = require('node:path');
const [configDir, agentDir] = process.argv.slice(2);

function seed(source, target) {
  fs.mkdirSync(path.dirname(target), { recursive: true });
  try {
    fs.copyFileSync(path.join(configDir, source), target, fs.constants.COPYFILE_EXCL);
    console.log(`Created ${target}`);
  } catch (error) {
    if (error.code !== 'EEXIST') throw error;
    console.log(`Kept existing ${target}`);
  }
}

const runtime = './dotfiles-pi-runtime.ts';
for (const file of [runtime, 'extensions/pi-context-view.json', 'extensions/pi-cues/config.toml', 'pi-goal-x-settings.json']) {
  seed(file, path.join(agentDir, file));
}
const lensLegacy = path.join(process.env.HOME, '.pi-lens', 'config.json');
const lensProfile = path.join(agentDir, 'extensions', 'pi-lens.json');
const lensTarget = process.env.PI_LENS_CONFIG_PATH ||
  (fs.existsSync(lensLegacy) || !process.env.PI_CODING_AGENT_DIR ? lensLegacy : lensProfile);
// A template named pi-lens.json would also be discovered as legacy project config.
seed('lens-defaults.json', lensTarget);

const settingsPath = path.join(agentDir, 'settings.json');
const original = fs.readFileSync(settingsPath, 'utf8');
const settings = JSON.parse(original);

// Load the environment defaults before the npm package factories run.
const packages = settings.packages ?? [];
const runtimeSource = entry => (typeof entry === 'string' ? entry : entry.source) === runtime;
settings.packages = [packages.find(runtimeSource) ?? runtime, ...packages.filter(entry => !runtimeSource(entry))];

// pi-cues 0.2.0 points at unpublished source in its manifest. Load the shipped bundle.
const cuesBundle = './npm/node_modules/pi-cues/dist/index.mjs';
if (!fs.existsSync(path.join(agentDir, cuesBundle))) throw new Error('The pi-cues bundle is missing');
settings.extensions ??= [];
if (!settings.extensions.includes(cuesBundle)) settings.extensions.push(cuesBundle);

// Keep any user-selected model, thinking level, or tool list.
settings.btw ??= {};
settings.btw.tools ??= ['read', 'grep', 'find', 'ls'];

const updated = JSON.stringify(settings, null, 2) + '\n';
if (updated !== original) fs.writeFileSync(settingsPath, updated);
JS

echo 'Pi extensions configured. Restart Pi to load the new packages and defaults.'
