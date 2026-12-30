"""Report Mako's notification mode to Waybar as it changes on D-Bus."""

import json

# PyGObject loads these namespaces dynamically from system typelibs.
from gi.repository import Gio, GLib  # pyright: ignore[reportAttributeAccessIssue]


def main():
    proxy = Gio.DBusProxy.new_for_bus_sync(
        Gio.BusType.SESSION,
        Gio.DBusProxyFlags.DO_NOT_AUTO_START | Gio.DBusProxyFlags.GET_INVALIDATED_PROPERTIES,
        None,
        "org.freedesktop.Notifications",
        "/fr/emersion/Mako",
        "fr.emersion.Mako",
        None,
    )
    previous = None

    def report(*_args):
        nonlocal previous
        modes = proxy.get_cached_property("Modes") if proxy.get_name_owner() else None
        if modes is None:
            status = {"text": "󰂛", "class": "unavailable", "tooltip": "Notification status unavailable"}
        elif "do-not-disturb" in modes.unpack():
            status = {"text": "󰂛", "class": "on", "tooltip": "Do Not Disturb on · Click to allow notifications"}
        else:
            status = {"text": "󰂚", "class": "off", "tooltip": "Do Not Disturb off · Click to silence notifications"}
        if status != previous:
            print(json.dumps(status, ensure_ascii=False), flush=True)
            previous = status

    proxy.connect("g-properties-changed", report)
    proxy.connect("notify::g-name-owner", report)
    report()
    GLib.MainLoop().run()


if __name__ == "__main__":
    main()
