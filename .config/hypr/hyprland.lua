-- Standalone Arch workstation session. Legacy Omarchy uses the .conf fragments.
local dir = (os.getenv("XDG_CONFIG_HOME") or (os.getenv("HOME") .. "/.config")) .. "/hypr/"
-- Use an optional host-local display layout; do not share it in dotfiles.
local monitors = dir .. "monitors.local.lua"
local local_layout = io.open(monitors, "r")
if local_layout then
    local_layout:close()
    dofile(monitors)
else
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
end

for _, name in ipairs({ "looknfeel", "bindings", "app-shortcuts", "navigation", "desktop-keys", "interaction-keys", "autostart" }) do
    dofile(dir .. name .. ".lua")
end
