"""Search the running Hyprland session's bindings without dispatching them."""

import json
import re
import subprocess

# Hyprland's modifier bits follow the XKB modifier ordering.
MODIFIERS = (
    (64, "Super"), (4, "Ctrl"), (8, "Alt"), (1, "Shift"),
    (2, "Caps Lock"), (16, "Mod2"), (32, "Mod3"), (128, "Mod5"),
)
KNOWN_MASK = sum(bit for bit, _ in MODIFIERS)


def label(bind):
    mask = bind.get("modmask", 0)
    parts = [name for bit, name in MODIFIERS if mask & bit]
    if extra := mask & ~KNOWN_MASK:
        parts.append(f"Mod({extra:#x})")

    if bind.get("catch_all"):
        key = "Any key"
    elif bind.get("key"):
        key = bind["key"]
    elif bind.get("keycode"):
        key = f"Keycode {bind['keycode']}"
    else:
        key = "Unknown key"
    shortcut = "+".join([*parts, key])

    if submap := bind.get("submap"):
        shortcut = f"[{submap}] {shortcut}"
    if bind.get("release"):
        shortcut += " (release)"
    if bind.get("longPress"):
        shortcut += " (long press)"

    if not (action := bind.get("description", "").strip()):
        dispatcher = bind.get("dispatcher", "")
        arg = bind.get("arg", "")
        lua = re.fullmatch(r"HL\.Dispatcher\((.+)\)", dispatcher)
        if lua:
            dispatcher = lua[1]
            # Lua bindings currently expose callback IDs instead of action arguments.
            if arg.isdecimal():
                arg = ""
        action = " ".join(filter(None, (dispatcher, arg))) or "No description"

    row = f"{shortcut}  —  {action}"
    return "".join(char if char.isprintable() else " " for char in row)


def main():
    try:
        binds = json.loads(subprocess.check_output(["hyprctl", "-j", "binds"]))
        if not isinstance(binds, list) or any(not isinstance(bind, dict) for bind in binds):
            raise ValueError("expected a list of bindings")
        rows = [label(bind) for bind in binds]
    except (OSError, subprocess.CalledProcessError, ValueError, AttributeError, TypeError) as error:
        raise SystemExit(f"Could not list Hyprland bindings: {error}") from error
    if not rows:
        raise SystemExit("Hyprland reported no bindings.")

    # Never read the selected row back or execute any binding or search text.
    try:
        subprocess.run(
            ["rofi", "-no-config", "-theme", "tokyonight-long.rasi", "-dmenu", "-i",
             "-no-custom", "-p", "Keybindings"],
            input="\n".join(rows) + "\n", text=True, stdout=subprocess.DEVNULL, check=False,
        )
    except OSError as error:
        raise SystemExit(f"Could not open Rofi: {error}") from error


if __name__ == "__main__":
    main()
