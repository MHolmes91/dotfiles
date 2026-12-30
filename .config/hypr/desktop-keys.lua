-- Omarchy-style Super/Command clipboard shortcuts. Keep terminal Ctrl+C intact.
local dsp = hl.dsp
local terminals = {
    ["com.mitchellh.ghostty"] = true, ghostty = true, kitty = true,
    alacritty = true, foot = true, ["footclient"] = true,
    ["org.gnome.terminal"] = true, ["org.wezfurlong.wezterm"] = true,
}
local function clipboard(key)
    local window = hl.get_active_window()
    local class = ((window and window.class) or ""):lower()
    local mods = terminals[class] and "CTRL SHIFT" or "CTRL"
    -- Send a complete chord to the focused surface without the held Super key.
    hl.dispatch(dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
        hl.dispatch(dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
end
hl.bind("SUPER + C", function() clipboard("C") end)
hl.bind("SUPER + V", function() clipboard("V") end)

-- Match the old Omarchy/Mako notification dismissal shortcuts.
hl.bind("SUPER + comma", dsp.exec_cmd("makoctl dismiss"))
hl.bind("SUPER + SHIFT + comma", dsp.exec_cmd("makoctl dismiss --all"))

local volume_repeat = { locked = true, repeating = true }
local media_key = { locked = true }
hl.bind("XF86AudioRaiseVolume", dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), volume_repeat)
hl.bind("XF86AudioLowerVolume", dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%-"), volume_repeat)
hl.bind("XF86AudioMute", dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), media_key)
hl.bind("XF86AudioMicMute", dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), media_key)
hl.bind("XF86AudioPlay", dsp.exec_cmd("playerctl play-pause"), media_key)
hl.bind("XF86AudioPause", dsp.exec_cmd("playerctl pause"), media_key)
hl.bind("XF86AudioStop", dsp.exec_cmd("playerctl stop"), media_key)
hl.bind("XF86AudioNext", dsp.exec_cmd("playerctl next"), media_key)
hl.bind("XF86AudioPrev", dsp.exec_cmd("playerctl previous"), media_key)

local actions = [[bash "${XDG_CONFIG_HOME:-$HOME/.config}/waybar/arch-actions.sh" ]]
for key, action in pairs({ A = "audio", B = "bluetooth", W = "wifi", T = "cpu" }) do
    hl.bind("SUPER + CTRL + " .. key, dsp.exec_cmd(actions .. action))
end
