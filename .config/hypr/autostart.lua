-- Standalone session startup; keep the old Omarchy autostart.conf separate.
hl.on("hyprland.start", function()
    hl.exec_cmd("uwsm finalize")
    hl.exec_cmd("uwsm app -- waybar")
    hl.exec_cmd([[uwsm app -- sh -c 'if [ -r "${XDG_CONFIG_HOME:-$HOME/.config}/mako/config" ]; then exec mako; else exec mako -c /etc/arch-workstation/mako; fi']])
    hl.exec_cmd("if command -v syncthing >/dev/null; then systemctl --user start syncthing.service; fi")
end)
