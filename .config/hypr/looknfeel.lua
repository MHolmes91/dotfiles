-- Lua counterpart of looknfeel.conf for the standalone Hyprland session.
hl.config({
    general = { gaps_in = 2, gaps_out = 2 },
    decoration = { rounding = 2 },
    group = { auto_group = false },
    -- Match the solid black wallpaper without a separate wallpaper process.
    misc = { disable_hyprland_logo = true, disable_splash_rendering = true, background_color = "rgb(000000)" },
})
