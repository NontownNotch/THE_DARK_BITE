"""Owned stdin/stdout trigger bridge. Python 3.11 stdlib only; never reads camera.

Encoding reference: https://gist.github.com/Nielk1/6d54cc2c00d2201ccb8c2720ad7538db
Protocol fields independently encoded; no external implementation imported.
"""
import json
import math
import queue
import sys
import threading
import time

from dualsense_usb import USBTriggers

OFF = bytes([0x05] + [0] * 10)
LEASE_SECONDS = 0.7
MAX_PULSE_SECONDS = 0.5


def integer(command, key, low, high):
    value = command[key]
    if isinstance(value, bool) or not isinstance(value, int) or not low <= value <= high:
        raise ValueError("Invalid " + key)
    return value


def encode(command):
    """Whitelist bounded official effect modes; raw HID data cannot arrive via IPC."""
    mode = command.get("mode")
    if mode == "off":
        return OFF
    effect = bytearray(11)
    if mode == "weapon":
        start = integer(command, "start", 2, 7)
        end = integer(command, "end", start + 1, 8)
        force = integer(command, "force", 1, 8)
        effect[0] = 0x25
        effect[1:3] = ((1 << start) | (1 << end)).to_bytes(2, "little")
        effect[3] = force - 1
    elif mode in ("feedback", "vibration"):
        start = integer(command, "start", 0, 9)
        force = integer(command, "force", 1, 8)
        frequency = integer(command, "hz", 1, 40) if mode == "vibration" else 0
        effect[0] = 0x26 if mode == "vibration" else 0x21
        effect[1:3] = sum(1 << zone for zone in range(start, 10)).to_bytes(2, "little")
        effect[3:7] = sum((force - 1) << (3 * zone) for zone in range(start, 10)).to_bytes(4, "little")
        effect[9] = frequency
    else:
        raise ValueError("Unsupported mode")
    return bytes(effect)


class TriggerSession:
    """Single writer; pulse deadline is independent of heartbeat/continued holding."""
    def __init__(self, output):
        self.output = output
        self.lease = self.pulse_until = 0.0
        self.base = self.current = OFF

    def _write(self, effect):
        if effect != self.current:
            self.output.write(effect)
            self.current = effect

    def accept(self, command, now):
        if not isinstance(command, dict):
            raise ValueError("Object required")
        mode = command.get("mode")
        if mode == "quit":
            self.stop()
            return False
        if mode == "heartbeat":
            self.lease = now + LEASE_SECONDS
            return True
        effect = encode(command)  # Validate everything before mutating session/output.
        seconds = command.get("seconds", 0.0)
        if mode == "vibration" and (isinstance(seconds, bool) or not isinstance(seconds, (int, float))
                                    or not math.isfinite(seconds) or not 0 < seconds <= MAX_PULSE_SECONDS):
            raise ValueError("Invalid pulse duration")
        self.lease = now + LEASE_SECONDS
        if mode == "vibration":
            self.pulse_until = now + seconds
        else:
            self.pulse_until = 0.0
            self.base = effect
        self._write(effect)
        return True

    def tick(self, now):
        if now >= self.lease:
            self.stop()
            return False  # Broken/stalled parent cannot leave an orphan bridge.
        if self.pulse_until and now >= self.pulse_until:
            self.pulse_until = 0.0
            self._write(self.base)
        return True

    def stop(self):
        self.base = OFF
        self.pulse_until = 0.0
        # Always clear on shutdown, including a partially failed preceding write.
        self.output.write(OFF)
        self.current = OFF


def read_commands(commands, maximum=1024):
    try:
        # A daemon blocked on BufferedReader holds its lock during interpreter exit.
        # Read the raw pipe so watchdog shutdown cannot deadlock flushing stdin.
        stream = getattr(sys.stdin.buffer, "raw", sys.stdin.buffer)
        while True:
            line = stream.readline(maximum + 1)
            if not line or len(line) > maximum or not line.endswith(b"\n"):
                break
            commands.put(json.loads(line), timeout=0.1)
    except (ValueError, OSError, queue.Full):
        pass
    finally:
        # No unbounded queue or silent dropped stop commands.
        try:
            commands.put(None, timeout=0.1)
        except queue.Full:
            pass


def main():
    output = None
    session = None
    try:
        output = USBTriggers()
        session = TriggerSession(output)
        session.stop()
        print("USB trigger output ready; physical effect UNVERIFIED", flush=True)
        session.lease = time.monotonic() + LEASE_SECONDS
        commands = queue.Queue(maxsize=16)
        threading.Thread(target=read_commands, args=(commands,), daemon=True).start()
        while True:
            try:
                command = commands.get(timeout=0.02)
                if command is None or not session.accept(command, time.monotonic()):
                    break
            except queue.Empty:
                pass
            if not session.tick(time.monotonic()):
                break
        return 0
    except (OSError, ValueError, KeyError, OverflowError) as error:
        print("Trigger unavailable: " + str(error), flush=True)
        return 1
    finally:
        if session is not None:
            try:
                session.stop()
            except OSError:
                pass
        if output is not None:
            output.close()


if __name__ == "__main__":
    sys.exit(main())
