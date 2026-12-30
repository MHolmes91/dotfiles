# Pi extensions

From the root of this dotfiles checkout, run:

```sh
bash scripts/install_pi_extensions.sh
```

Use this on a machine with Pi and Node.js/npm already installed (tested with Pi 1.8.0 and Node 26; the extensions require Node 22.19+). `bash scripts/install_pi.sh` runs it as part of the full Pi, subagent, and MCP setup. Restart Pi after installing. `pi list` shows the pinned packages. To use a separate profile, set `PI_CODING_AGENT_DIR` both when installing and when starting Pi.

## Edit a prompt in Neovim

Press `Ctrl+G` in the Pi composer to open your draft in the external editor. In Neovim, save and exit with `:wq`, then press `Enter` in Pi to send. Saving does not submit the prompt.

Pi uses `externalEditor` from the profile's `settings.json`, then `$VISUAL`, then `$EDITOR`. Set `"externalEditor": "nvim"` if you want Pi to use Neovim regardless of your shell defaults. To rebind `Ctrl+G`, change `app.editor.external` in the profile's `keybindings.json` and run `/reload`.

## Brave Search MCP

`bash scripts/install_pi.sh` configures Brave Search to use `BRAVE_API_KEY`. Run `bash scripts/install_op.sh` to set up 1Password CLI on its own; it reuses an installed `op`.

From this checkout, sign in if needed and set the secret reference (copy it from the key field in 1Password):

```sh
eval "$(op signin)"
export BRAVE_OP_REF='op://Your Vault/Brave Search/credential'
bash scripts/pi_with_brave.sh
```

The launcher reads the key once before starting Pi. Searches and MCP reconnects in that Pi process do not contact 1Password, even if the `op` session expires. Sign in again only if a later launch needs it. The key is not saved to disk by the launcher. To check the MCP connection instead of starting an interactive session, run `bash scripts/pi_with_brave.sh mcp list`.

## 1Password SSH agent on Arch

Run `bash scripts/install_op.sh --with-ssh-agent` for the desktop app and OpenSSH in addition to the CLI. The agent comes with the desktop app; the installer reuses installed packages or uses `paru`/`yay` to install them. If the AUR build needs the release signing key, follow [1Password’s Arch installation instructions](https://support.1password.com/install-linux/#arch-linux).

Open 1Password, sign in, and turn on **Settings → Developer → Use the SSH agent**. Import or create an SSH Key item, then use the app’s SSH config snippet if you want OpenSSH to use the agent. The installer does not modify `~/.ssh/config`. To check the agent directly, run `SSH_AUTH_SOCK="$HOME/.1password/agent.sock" ssh-add -l`. To check which agent OpenSSH will use for a specific host, run `ssh -G github.com | grep '^identityagent '`, substituting your host as needed.

## Saved defaults

The installer seeds the files in this directory without overwriting existing copies. It merges the package list, the pi-cues bundle path, and a missing `btw.tools` setting into the profile's `settings.json`; it does not use or copy credentials, model choices, MCP config, or session state. To share future changes, update the corresponding file here and apply the change to machines that already have a copy. On the standalone Arch workstation, `bash scripts/link_arch_workstation.sh` instead links the portable Pi defaults to this checkout (along with the desktop and shell links), backing up files it replaces. Changes to linked defaults are visible on the next Pi start; rerun the linker if an app replaces a symlink when saving. The main Pi `settings.json`, credentials, and session state remain local. For `/btw`, keep the portable tool defaults in the installer rather than checking in your entire `settings.json`.

| Extension             | Default and where to change it                                                                                                                                                                                                                                                                                                                                                                             |
| --------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `pi-lens`             | Diagnostics with quick startup; the widget, LSP footer status, global autoformat, and autofix are off by default. Use `/lens-widget-toggle` to show the compact widget. Edit `~/.pi-lens/config.json`, or `extensions/pi-lens.json` in a custom profile if there is no home config. `PI_LENS_CONFIG_PATH` takes precedence.                                                                                |
| `pi-memory`           | Stores Markdown inside the active profile's `memory/` by default. Automatic exit summaries are off; explicit memory tools still work. Override `PI_MEMORY_DIR` or `PI_MEMORY_EXIT_SUMMARY` before starting Pi. For search, the installer runs `npm install -g @tobilu/qmd` unless `qmd` is already on `PATH`. Use a Node/npm installation with a writable global prefix and its `bin` directory on `PATH`. |
| `pi-context-view`     | `/context` uses a 24×12 map. Edit `extensions/pi-context-view.json` in the profile.                                                                                                                                                                                                                                                                                                                        |
| `pi-goal-x`           | `/goal` does not select an existing goal or continue automatically by default. `/goal-settings` can save changes to the profile's `pi-goal-x-settings.json` or override them per project.                                                                                                                                                                                                                  |
| `pi-rewind`           | `/rewind` uses the upstream defaults for Git-based checkpoints; there is no separate config file.                                                                                                                                                                                                                                                                                                          |
| `pi-cues`             | Keeps the built-in nested `AGENTS.md` cue for trusted projects and disables the local event log. Add cues to `extensions/pi-cues/config.toml` in the profile.                                                                                                                                                                                                                                              |
| `pi-background-tasks` | `/tasks` and `Shift+Down` open the shell task manager. Delegate, Fusion, attested runs, and Anthropic provider hooks are off. Set `PI_BG_FEATURES` or `PI_BG_DOCK_SHORTCUT` before starting Pi to override the defaults.                                                                                                                                                                                   |
| `@luxass/pi-btw`      | `/btw` inherits the active model and thinking level unless overridden, with a read-only tool list in `settings.json` under `btw`.                                                                                                                                                                                                                                                                          |

The installed `dotfiles-pi-runtime.ts` is listed first under `packages` so the memory and task environment defaults load before those extensions. Values already in the environment win.

`pi-cues@0.2.0` declares an entrypoint absent from its npm tarball. The installer adds its published `dist/index.mjs` to the profile's `extensions` list. When removing pi-cues or moving to a release with a fixed manifest, remove that entry and update the installer too.
