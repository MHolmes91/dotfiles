# Brave stable web apps

`applications/` is the opt-in list. Run `./scripts/link_brave_webapps.sh` from the dotfiles root to link these entries and their icons into `${XDG_DATA_HOME:-$HOME/.local/share}`. This is separate from the general workstation linker. The entries use `/usr/bin/brave` from Arch's `brave-bin` package and show up in Rofi (`Super+Alt+Space`). They launch app windows using the current Brave setup, not an imported profile.

To add an app, create a matching `mark-webapp-<name>.desktop` and `mark-webapp-<name>.png`, then rerun the script. To remove one, delete its two user-data symlinks and remove the pair here if it should stay off the list.

Chrome Remote Desktop opens its access page in app mode; it is not tied to the old browser's app ID and does not install a remote-access host. Slack opens its workspace picker rather than hard-coding a workspace ID.

Signal has no web client. Install the native Arch package with `sudo pacman -S --needed signal-desktop`, then open Signal and link it from the phone app. The package provides its own Rofi entry.
