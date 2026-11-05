"""Explicit, finite real USB PCM smoke test. No playback without --play."""
import argparse
import json
from pathlib import Path
import queue
import struct
import subprocess
import sys
import threading
import time

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "bridge"))
from dualsense_usb import USBTriggers
from haptic_audio import BLOCK, QuadAudio
from haptic_pcm import TextureMixer
from trigger_bridge import OFF


def play_side(audio, left, right):
    mixer = TextureMixer()
    mixer.start(dict(textures=[dict(kind="Water Flow", gain=.45), dict(kind="Root Friction")],
                     strength=.25, left=left, right=right, mix=0, seconds=.6,
                     fade_in=.1, fade_out=.15))
    frames, peak = 0, [0, 0, 0, 0]
    deadline = time.monotonic() + 2
    while time.monotonic() < deadline:
        audio.reap()
        if mixer.current is not None and len(audio.pending) < 2:
            pcm = mixer.render(BLOCK)
            if not audio.submit(pcm):
                raise OSError("Unexpected full audio buffer")
            frames += BLOCK
            for frame in struct.iter_unpack("<hhhh", pcm):
                peak = [max(peak[ch], abs(frame[ch])) for ch in range(4)]
        elif mixer.current is None and not audio.pending:
            audio.stop()
            if frames != 28800 or peak[:2] != [0, 0] or not peak[2 if left else 3] or peak[3 if left else 2]:
                raise ValueError("Invalid side-only PCM audit")
            return dict(side="left" if left else "right", submitted_frames=frames,
                        drained=True, stopped=True, pcm16_peaks=peak)
        time.sleep(.002)
    raise OSError("PCM drain deadline exceeded")


def main(play):
    usb = audio = None
    try:
        usb = USBTriggers()
        usb.write(OFF)
        audio = QuadAudio()
        results = [play_side(audio, 1, 0), play_side(audio, 0, 1)] if play else []
        print(json.dumps(dict(transport=audio.info, pcm_tests=results, physical="UNVERIFIED")))
        return 0
    except (OSError, ValueError) as error:
        print(json.dumps(dict(error=str(error), physical="UNVERIFIED")))
        return 1
    finally:
        try:
            if audio is not None:
                audio.close()
        finally:
            if usb is not None:
                try:
                    usb.write(OFF)
                finally:
                    usb.close()


def ipc_probe():
    """Actual owned child lifecycle, silent endpoint open then stop/quit/EOF."""
    for ending in ("quit", "eof", "watchdog"):
        child = subprocess.Popen([sys.executable, "-u", str(Path(__file__).resolve().parents[1] / "bridge/haptic_bridge.py")],
                                 stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        received = queue.Queue()

        def read_output():
            for line in child.stdout:
                received.put(json.loads(line))

        reader = threading.Thread(target=read_output, daemon=True)
        reader.start()
        try:
            ready = received.get(timeout=3)
            if ready.get("state") != "ready":
                raise OSError(str(ready))
            child.stdin.write('{"mode":"stop"}\n')
            child.stdin.flush()
            stopped = received.get(timeout=2)
            if stopped.get("state") != "stopped":
                raise OSError(str(stopped))
            if ending == "quit":
                child.stdin.write('{"mode":"quit"}\n')
                child.stdin.flush()
            if ending != "watchdog":
                child.stdin.close()
            result = child.wait(timeout=3)
            reader.join(timeout=1)
            rest = []
            while not received.empty():
                rest.append(received.get_nowait())
            if result or any(m.get("state") == "cleanup_failed" for m in rest):
                raise OSError("IPC cleanup failed: %s" % rest)
            if ending == "watchdog" and not any(m.get("state") == "expired" for m in rest):
                raise OSError("Missing watchdog expiration")
            print(json.dumps(dict(ipc=ending, stop=True, exit=result, pcm_played=False)))
        finally:
            if not child.stdin.closed:
                child.stdin.close()
            child.wait(timeout=3)
            child.stdout.close()
            child.stderr.close()
    return 0


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--play", action="store_true", help="Play low-strength 0.6s left then right PCM")
    parser.add_argument("--ipc", action="store_true", help="Silent real child stop/quit/EOF/watchdog checks")
    args = parser.parse_args()
    sys.exit(ipc_probe() if args.ipc else main(args.play))
