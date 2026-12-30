"""Choose an app action or dismiss the first live Mako notification."""

import html
import json
import subprocess
import sys


def choose(labels, prompt, message=None):
    command = ["rofi", "-dmenu", "-i", "-no-custom", "-no-sort", "-p", prompt, "-format", "i"]
    if message:
        command.extend(["-mesg", html.escape(message)])
    rows = [" ".join(label.split()) or "(untitled)" for label in labels]
    result = subprocess.run(
        command, input="\n".join(rows), text=True, stdout=subprocess.PIPE, check=False,
    )
    if result.returncode != 0:
        return None
    try:
        index = int(result.stdout)
    except ValueError:
        return None
    return index if 0 <= index < len(rows) else None


def main():
    try:
        notifications = json.loads(subprocess.check_output(["makoctl", "list", "-j"]))
    except (OSError, subprocess.CalledProcessError, ValueError) as error:
        raise SystemExit(f"Could not list notifications: {error}") from error
    if not notifications:
        return

    target = 0
    if "--choose-notification" in sys.argv[1:]:
        target = choose([
            f"{note.get('app_name') or 'Notification'} — {note.get('summary') or '(untitled)'}"
            for note in notifications
        ], "Notifications")
        if target is None:
            return

    notification = notifications[target]
    notification_id = str(notification["id"])
    actions = list(notification.get("actions", {}).items())
    labels = [label for _, label in actions] + ["Dismiss this notification"]
    index = choose(labels, "Actions", notification.get("summary") or "Notification")
    if index is None:
        return
    if index == len(actions):
        subprocess.run(["makoctl", "dismiss", "-n", notification_id], check=True)
    else:
        subprocess.run(
            ["makoctl", "invoke", "-n", notification_id, "--", actions[index][0]],
            check=True,
        )


if __name__ == "__main__":
    main()
