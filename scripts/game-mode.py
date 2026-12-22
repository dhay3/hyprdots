"""One transient watcher per Hyprland session. A second invocation stops it."""
import errno
import json
import os
from pathlib import Path
import select
import signal
import socket
import subprocess
import sys
import time
from contextlib import ExitStack

# Remove a key to leave that effect untouched.
EFFECTS = {
    "decoration:blur:enabled": False,
    "decoration:shadow:enabled": False,
    "animations:enabled": False,
    "decoration:rounding": 0,
}
DND_DELAY = 2.0  # Let Noctalia display the entry toast before hiding notifications.
INSTANCE = os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
EVENTS = Path(os.environ["XDG_RUNTIME_DIR"]) / "hypr" / INSTANCE / ".socket2.sock"


def run(*args):
    return subprocess.check_output(args, text=True, timeout=3).strip()


def notify(message):
    try:
        run("noctalia", "msg", "notification-show", "Hyprland", message)
    except (OSError, subprocess.SubprocessError) as error:
        print(f"Game mode notification failed: {error}", file=sys.stderr)


def evaluate(code):
    result = run("hyprctl", "eval", code)
    if result != "ok":
        raise RuntimeError(result)


def apply(values):
    tree = {}
    for key, value in values.items():
        *parents, leaf = key.split(":")
        node = tree
        for name in parents:
            node = node.setdefault(name, {})
        node[leaf] = json.dumps(value)

    def lua(node):
        if isinstance(node, str):
            return node
        return "{" + ",".join(k + "=" + lua(v) for k, v in node.items()) + "}"

    evaluate("hl.config(" + lua(tree) + ")")


def tag(window, sign):
    evaluate(f'local w=hl.get_window("address:{window["address"]}"); '
             f'if w and w.stable_id=="{window["stableId"]}" then '
             f'hl.dispatch(hl.dsp.window.tag({{window=w,tag="{sign}hypr-game-mode"}})) end')


def watch(control, events, window, restore, dnd):
    deadline = time.monotonic() + DND_DELAY if dnd == "off" else None
    close = b"closewindow>>" + window["address"][2:].encode()
    pending = b""
    while True:
        timeout = None if deadline is None else max(0, deadline - time.monotonic())
        ready, _, _ = select.select([control, events], [], [], timeout)
        if control in ready:
            return
        if events in ready:
            data = events.recv(65536)
            if not data:
                return
            *lines, pending = (pending + data).split(b"\n")
            if close in lines:
                return
            if b"configreloaded>>" in lines:
                apply(EFFECTS)
                tag(window, "+")
        if deadline is not None and time.monotonic() >= deadline:
            deadline = None
            if run("noctalia", "msg", "notification-dnd-status") == "off":
                restore.callback(run, "noctalia", "msg", "notification-dnd-set", "off")
                run("noctalia", "msg", "notification-dnd-set", "on")


def toggle(stable_id):
    with socket.socket(socket.AF_UNIX) as control, socket.socket(socket.AF_UNIX) as events:
        # Abstract sockets disappear automatically when the watcher exits.
        name = f"\0hypr-game-{os.getuid()}-{INSTANCE}"
        try:
            control.bind(name)
        except OSError as exc:
            if exc.errno != errno.EADDRINUSE:
                raise
            control.connect(name)
            return
        control.listen(1)
        events.connect(str(EVENTS))
        clients = json.loads(run("hyprctl", "-j", "clients"))
        window = next((w for w in clients if w["stableId"] == stable_id), None)
        if not window:
            raise RuntimeError("Focus a game window first")
        saved = {}
        for key, value in EFFECTS.items():
            option = json.loads(run("hyprctl", "-j", "getoption", key))
            saved[key] = option[type(value).__name__]
        dnd = run("noctalia", "msg", "notification-dnd-status")
        if dnd not in ("on", "off"):
            raise RuntimeError("Cannot read Noctalia DND")
        with ExitStack() as restore:
            restore.callback(apply, saved)
            apply(EFFECTS)
            restore.callback(tag, window, "-")
            tag(window, "+")
            notify("Game mode on")
            watch(control, events, window, restore, dnd)
        notify("Game mode off")


def stop(*_):
    raise SystemExit


if __name__ == "__main__":
    for sig in (signal.SIGTERM, signal.SIGHUP):
        signal.signal(sig, stop)
    try:
        toggle(sys.argv[1])
    except Exception as error:
        notify(f"Game mode: {error}")
        raise
