-- Media keys and direct desktop actions.
local dsp = hl.dsp

-- Match the old Omarchy/Mako notification dismissal shortcuts.
hl.bind("SUPER + comma", dsp.exec_cmd("makoctl dismiss"), { description = "Dismiss latest notification" })
hl.bind("SUPER + SHIFT + comma", dsp.exec_cmd("makoctl dismiss --all"), { description = "Dismiss all notifications" })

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
