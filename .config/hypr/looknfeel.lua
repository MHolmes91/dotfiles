-- Appearance settings for the standalone Hyprland session.
hl.config({
	general = { gaps_in = 4, gaps_out = 8 },
	decoration = { rounding = 4 },
	group = { auto_group = false },
	-- Match the solid black wallpaper without a separate wallpaper process.
	misc = { disable_hyprland_logo = true, disable_splash_rendering = true, background_color = "rgb(000000)" },
})
