#!/usr/bin/env python3

import os
import socket
import subprocess
import sys
import time


def socket_path():
    runtime_dir = os.environ.get("XDG_RUNTIME_DIR", f"/run/user/{os.getuid()}")
    instance = os.environ.get("HYPRLAND_INSTANCE_SIGNATURE")
    socket_dir = os.path.join(runtime_dir, "hypr", instance) if instance else os.path.join(runtime_dir, "hypr")
    return os.path.join(socket_dir, ".hyprsunset.sock")


def send_command(path, command):
    with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as connection:
        connection.settimeout(1)
        connection.connect(path)
        connection.sendall(command.encode("utf-8"))
        response = connection.recv(1024).decode("utf-8").strip()
    if not response:
        raise RuntimeError("hyprsunset returned an empty response")
    return response


def start_filter(path, command):
    try:
        process = subprocess.Popen(
            ["hyprsunset", "-i"],
            stdin=subprocess.DEVNULL,
            stdout=subprocess.DEVNULL,
            start_new_session=True,
        )
    except FileNotFoundError as error:
        raise RuntimeError("hyprsunset is not installed") from error

    for _ in range(50):
        try:
            return send_command(path, command)
        except (FileNotFoundError, ConnectionRefusedError):
            if process.poll() is not None:
                raise RuntimeError(
                    f"hyprsunset exited before its control socket was ready (status {process.returncode})"
                )
            time.sleep(0.1)

    raise RuntimeError("timed out waiting for the hyprsunset control socket")


def main():
    if len(sys.argv) != 2 or sys.argv[1] not in {"status", "on", "off"}:
        print("Usage: hyprsunset-ctl.py status|on|off", file=sys.stderr)
        return 2

    operation = sys.argv[1]
    path = socket_path()

    if operation == "status":
        try:
            response = send_command(path, "identity get")
        except (FileNotFoundError, ConnectionRefusedError):
            print("off")
            return 0
        if response not in {"true", "false"}:
            raise RuntimeError(f"unexpected status response: {response}")
        print("off" if response == "true" else "on")
        return 0

    request = "temperature 4500" if operation == "on" else "identity true"
    try:
        response = send_command(path, request)
    except (FileNotFoundError, ConnectionRefusedError):
        response = start_filter(path, request)
    if response != "ok":
        raise RuntimeError(f"hyprsunset rejected the request: {response}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except (OSError, RuntimeError) as error:
        print(f"hyprsunset: {error}", file=sys.stderr)
        sys.exit(1)
