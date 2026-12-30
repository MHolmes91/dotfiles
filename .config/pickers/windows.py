"""Focus a selected Hyprland window without executing search text."""

import json
import re
import subprocess


def main():
    try:
        clients = json.loads(subprocess.check_output(["hyprctl", "-j", "clients"]))
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        raise SystemExit(f"Could not list Hyprland windows: {error}") from error
    clients = [
        client for client in clients
        if client.get("mapped") and not client.get("hidden")
        and re.fullmatch(r"0x[0-9a-fA-F]+", client.get("address", ""))
    ]
    if not clients:
        return

    def label(client):
        workspace = client["workspace"]["name"]
        text = f"[{workspace}]  {client['class']}  —  {client['title']}"
        return "".join(char if char.isprintable() else " " for char in text)

    result = subprocess.run(
        ["rofi", "-theme", "tokyonight-long.rasi", "-dmenu", "-i", "-no-custom",
         "-format", "i", "-p", "Windows"],
        input="\n".join(map(label, clients)), text=True, stdout=subprocess.PIPE,
        check=False,
    )
    if result.returncode != 0:
        return
    try:
        row = int(result.stdout)
    except ValueError:
        return
    if 0 <= row < len(clients):
        address = clients[row]["address"]
        subprocess.run(
            ["hyprctl", "dispatch", f'hl.dsp.focus({{ window = "address:{address}" }})'],
            check=True,
        )


if __name__ == "__main__":
    main()
