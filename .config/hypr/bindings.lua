-- Standalone pickers and core window/workspace bindings.
local dsp = hl.dsp
local function launch(key, command)
    hl.bind(key, dsp.exec_cmd(command))
end

local pickers = [["${XDG_CONFIG_HOME:-$HOME/.config}/pickers/workstation.sh"]]
launch("SUPER + SPACE", 'if [ -r ' .. pickers .. ' ]; then exec bash ' .. pickers .. ' root; else exec /usr/local/libexec/arch-workstation-menu; fi')
launch("SUPER + ESCAPE", 'bash ' .. pickers .. ' system')
launch("SUPER + ALT + SPACE", 'if [ -r ' .. pickers .. ' ]; then exec bash ' .. pickers .. ' apps; else exec rofi -show drun; fi')
local viewer = [["${XDG_CONFIG_HOME:-$HOME/.config}/pickers/keybindings.py"]]
hl.bind("SUPER + SHIFT + slash", dsp.exec_cmd('if [ -r ' .. viewer .. ' ]; then exec python3 ' .. viewer .. '; else exec notify-send "Keybindings viewer" "Not installed yet"; fi'), { description = "Show key bindings" })
hl.bind("SUPER + W", dsp.window.close())
hl.bind("SUPER + T", dsp.window.float({ action = "toggle" }), { description = "Toggle floating / tiled" })
hl.bind("SUPER + F", dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + ALT + F", dsp.window.fullscreen({ mode = "maximized" }))
for i = 1, 10 do
    local key = i % 10
    hl.bind("SUPER + " .. key, dsp.focus({ workspace = i }), { description = "Switch to workspace " .. i })
    hl.bind("SUPER + SHIFT + " .. key, dsp.window.move({ workspace = i }), { description = "Move window to workspace " .. i })
end
