-- Workstation shortcuts that can also be loaded into an already-running session.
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
    hl.dispatch(dsp.send_key_state({ mods = mods, key = key, state = "down" }))
    hl.timer(function()
        hl.dispatch(dsp.send_key_state({ mods = mods, key = key, state = "up" }))
    end, { timeout = 50, type = "oneshot" })
end
hl.bind("SUPER + C", function() clipboard("C") end, { description = "Copy" })
hl.bind("SUPER + V", function() clipboard("V") end, { description = "Paste" })
local history = [[bash "${XDG_CONFIG_HOME:-$HOME/.config}/pickers/clipboard-history.sh"]]
hl.bind("SUPER + CTRL + V", dsp.exec_cmd(history), { description = "Clipboard history" })

local retile = {}
hl.on("window.destroy", function(window)
    if window and window.address then retile[window.address] = nil end
end)
hl.bind("SUPER + O", function()
    local window = hl.get_active_window()
    if not window then return end
    local target = "address:" .. window.address
    if window.pinned then
        hl.dispatch(dsp.window.pin({ window = target }))
        if retile[window.address] then
            hl.dispatch(dsp.window.float({ window = target, action = "off" }))
        end
        retile[window.address] = nil
    else
        retile[window.address] = not window.floating or nil
        if retile[window.address] then
            hl.dispatch(dsp.window.float({ window = target, action = "on" }))
        end
        hl.dispatch(dsp.window.pin({ window = target }))
    end
end, { description = "Pop out window (float and pin)" })

local notifications = [[python3 "${XDG_CONFIG_HOME:-$HOME/.config}/pickers/notification-actions.py" --choose-notification]]
hl.bind("SUPER + CTRL + comma", dsp.exec_cmd(notifications), { description = "Keyboard notification controls" })
hl.bind("SUPER + CTRL + ALT + comma", dsp.exec_cmd("makoctl mode -t do-not-disturb"), { description = "Toggle Do Not Disturb" })
