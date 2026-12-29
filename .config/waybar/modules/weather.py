"""Standalone Waybar weather module. Uses wttr.in, with no Omarchy dependency."""

import argparse
import json
import os
from html import escape
from urllib.parse import quote
from urllib.request import urlopen

ICONS = {
    113: "",
    116: "",
    **dict.fromkeys((119, 122), ""),
    **dict.fromkeys((143, 248, 260), ""),
    **dict.fromkeys((179, 227, 230, 323, 326, 329, 332, 335, 338, 368, 371), ""),
    **dict.fromkeys((182, 185, 281, 284, 311, 314, 317, 320, 350, 362, 365, 374, 377), ""),
    **dict.fromkeys((200, 386, 389, 392, 395), ""),
}


def weather(location, units):
    url = f"https://wttr.in/{quote(location, safe='')}?format=j1"
    try:
        with urlopen(url, timeout=5) as response:
            data = json.loads(response.read(1024 * 1024))
        current = data["current_condition"][0]
        temp = f"{int(current[f'temp_{units}'])}°{units}"
        icon = ICONS.get(int(current["weatherCode"]), "")
        description = current["weatherDesc"][0]["value"].strip()
    except (OSError, ValueError, KeyError, IndexError, TypeError, AttributeError):
        return "—", "Weather unavailable", "unavailable"
    return f"{icon} {temp}", f"{description} · {temp}", ""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--location", default=os.environ.get("WAYBAR_WEATHER_LOCATION", ""))
    parser.add_argument("--units", choices=("F", "C"), default="F")
    parser.add_argument("--plain", action="store_true", help="print details for a terminal")
    args = parser.parse_args()
    text, details, css_class = weather(args.location, args.units)

    if args.plain:
        print(details)
    else:
        print(json.dumps({"text": text, "tooltip": escape(details), "class": css_class}))


if __name__ == "__main__":
    main()
