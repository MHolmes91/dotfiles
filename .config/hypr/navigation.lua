-- Omarchy's directional focus, window swapping, and dwindle shortcuts.
local dsp = hl.dsp
local keys = { H = "left", J = "down", K = "up", L = "right",
    Left = "left", Down = "down", Up = "up", Right = "right" }
for key, direction in pairs(keys) do
    hl.bind("SUPER + " .. key, dsp.focus({ direction = direction }), { description = "Focus " .. direction })
    hl.bind("SUPER + SHIFT + " .. key, dsp.window.swap({ direction = direction }), { description = "Swap window " .. direction })
end
hl.bind("SUPER + semicolon", dsp.layout("togglesplit"), { description = "Toggle split" })
hl.bind("SUPER + SHIFT + semicolon", dsp.layout("swapsplit"), { description = "Swap split" })

hl.bind("SUPER + TAB", dsp.focus({ workspace = "e+1" }), { description = "Next workspace" })
hl.bind("SUPER + SHIFT + TAB", dsp.focus({ workspace = "e-1" }), { description = "Previous workspace" })
hl.bind("SUPER + CTRL + TAB", dsp.focus({ workspace = "previous" }), { description = "Last visited workspace" })
