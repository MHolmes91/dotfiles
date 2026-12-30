-- Personal app hotkeys restored from Omarchy; no Omarchy scripts needed.
local function launch(key, description, command)
    hl.bind(key, hl.dsp.exec_cmd(command), { description = description })
end

local function webapp(key, description, id)
    launch(key, description, "uwsm app -- mark-webapp-" .. id .. ".desktop")
end

-- Keep these chords useful while the optional packages are being installed.
local function optional_app(key, description, binary, command)
    launch(key, description, 'PATH="$PATH:$HOME/.local/bin"; if command -v ' .. binary ..
        ' >/dev/null 2>&1; then exec ' .. command .. '; else exec notify-send "App not installed" "' .. description .. '"; fi')
end

local terminal = "uwsm app -- ghostty --gtk-single-instance=false"
launch("SUPER + RETURN", "Terminal", terminal)
launch("SUPER + SHIFT + F", "File manager (Thunar)", "uwsm app -- thunar")
launch("SUPER + SHIFT + B", "Brave", "uwsm app -- /usr/bin/brave")
launch("SUPER + SHIFT + ALT + B", "Brave (private)", "uwsm app -- /usr/bin/brave --incognito")
launch("SUPER + SHIFT + E", "Editor (Neovim)", terminal .. " -e nvim")
launch("SUPER + SHIFT + N", "Obsidian", "uwsm app -- obsidian")
launch("SUPER + SHIFT + ALT + T", "Activity (btop)", [[bash "${XDG_CONFIG_HOME:-$HOME/.config}/waybar/arch-actions.sh" cpu]])
launch("SUPER + slash", "Passwords (1Password)", "uwsm app -- com.onepassword.OnePassword.desktop")

webapp("SUPER + SHIFT + A", "ChatGPT", "chatgpt")
webapp("SUPER + SHIFT + C", "Google Calendar", "google-calendar")
webapp("SUPER + SHIFT + ALT + C", "Google Contacts", "google-contacts")
webapp("SUPER + SHIFT + D", "Discord", "discord")
webapp("SUPER + SHIFT + G", "Gmail", "gmail")
webapp("SUPER + SHIFT + ALT + M", "Google Messages", "google-messages")
webapp("SUPER + SHIFT + P", "Google Photos", "google-photos")
webapp("SUPER + SHIFT + S", "Slack", "slack")
webapp("SUPER + SHIFT + T", "YouTube TV", "youtube-tv")
webapp("SUPER + SHIFT + Y", "YouTube", "youtube")

optional_app("SUPER + SHIFT + M", "Spotify", "spotify-launcher", "uwsm app -- spotify-launcher")
optional_app("SUPER + SHIFT + ALT + S", "Steam", "steam", "uwsm app -- steam")
optional_app("SUPER + SHIFT + ALT + D", "Docker dashboard (lazydocker)", "lazydocker", terminal .. " -e lazydocker")

optional_app("XF86Calculator", "Calculator (Numbat)", "numbat", terminal .. " -e numbat")

-- Unused old chord (not registered):
-- SUPER + SHIFT + I  Instagram: intentionally not migrated.
