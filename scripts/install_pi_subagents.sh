#!/usr/bin/env bash
set -euo pipefail

# Install the official example from the active Pi distribution, not a third-party package.
node - "$(command -v pi)" "${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}" <<'JS'
const fs = require('node:fs');
const path = require('node:path');
const [pi, agentDir] = process.argv.slice(2);
function bundledExample(dir) {
  const candidate = path.join(dir, 'examples/extensions/subagent');
  if (['index.ts', 'agents.ts'].every(name => fs.existsSync(path.join(candidate, name)))) return candidate;
}
let dir = path.dirname(fs.realpathSync(pi));
let example;
while (!(example = bundledExample(dir))) {
  const parent = path.dirname(dir);
  if (parent === dir) break;
  dir = parent;
}
if (!example) {
  // Runtime managers can expose pi through a shim rather than an npm symlink.
  try {
    const npmRoot = require('node:child_process').execFileSync('npm', ['root', '-g'], { encoding: 'utf8' }).trim();
    example = bundledExample(path.join(npmRoot, '@earendil-works/pi-coding-agent'));
  } catch {}
}
if (!example) {
  console.error('The active Pi install does not include the subagent example. Install @earendil-works/pi-coding-agent via npm.');
  process.exit(1);
}

// Leave existing files (including broken symlinks) and customized roles alone.
function addFile(relative, create) {
  const target = path.join(agentDir, relative);
  fs.mkdirSync(path.dirname(target), { recursive: true });
  try {
    create(target);
  } catch (error) {
    if (error.code !== 'EEXIST') throw error;
  }
}
for (const name of ['index.ts', 'agents.ts']) {
  addFile(`extensions/subagent/${name}`, target => fs.symlinkSync(path.join(example, name), target));
}
for (const folder of ['agents', 'prompts']) {
  for (const name of fs.readdirSync(path.join(example, folder)).filter(name => name.endsWith('.md'))) {
    const source = path.join(example, folder, name);
    addFile(`${folder}/${name}`, target => {
      if (folder === 'prompts') {
        fs.copyFileSync(source, target, fs.constants.COPYFILE_EXCL);
      } else {
        // Inherit the active Pi model instead of requiring the example's Claude models.
        const role = fs.readFileSync(source, 'utf8').replace(/^---\r?\n[\s\S]*?\r?\n---(?=\r?\n|$)/, header =>
          header.replace(/^model:[^\r\n]*\r?\n/m, ''));
        fs.writeFileSync(target, role, { flag: 'wx' });
      }
    });
  }
}
JS

echo 'Pi subagent extension and sample workflows configured. Run /reload in existing Pi sessions.'
