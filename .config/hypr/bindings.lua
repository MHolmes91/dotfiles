-- Standalone counterparts of the portable bindings in bindings.conf.
local dsp = hl.dsp
local function launch(key, command)
    hl.bind(key, dsp.exec_cmd(command))
end

launch("SUPER + SPACE", "/usr/local/libexec/arch-workstation-menu")
launch("SUPER + ALT + SPACE", "rofi -show drun")
launch("SUPER + RETURN", "uwsm app -- ghostty --gtk-single-instance=false")
launch("SUPER + SHIFT + F", "uwsm app -- thunar")
launch("SUPER + SHIFT + B", "uwsm app -- xdg-open https://www.google.com/")
launch("SUPER + SHIFT + E", "uwsm app -- ghostty --gtk-single-instance=false -e nvim")
launch("SUPER + SHIFT + N", "uwsm app -- obsidian")
launch("SUPER + SHIFT + ALT + D", "uwsm app -- ghostty -e lazydocker")
launch("SUPER + SHIFT + ALT + T", "uwsm app -- ghostty -e btop")
hl.bind("SUPER + W", dsp.window.close())
hl.bind("SUPER + F", dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + ALT + F", dsp.window.fullscreen({ mode = "maximized" }))
for i = 1, 9 do
    hl.bind("SUPER + " .. i, dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, dsp.window.move({ workspace = i }))
end
