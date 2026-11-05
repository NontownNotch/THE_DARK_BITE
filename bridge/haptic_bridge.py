"""Owned PCM worker: finite playback, heartbeat/EOF watchdog, USB failure cleanup."""
import argparse
import json
import queue
import sys
import threading
import time

from dualsense_usb import USBTriggers
from trigger_bridge import OFF, LEASE_SECONDS, read_commands
from haptic_audio import BLOCK, QuadAudio
from haptic_pcm import TextureMixer, convert
from haptic_environment import EnvironmentMixer


def report(state, **fields):
    try:
        print(json.dumps(dict(state=state, physical="UNVERIFIED", **fields)), flush=True)
    except (BrokenPipeError, OSError):
        pass  # Closing the parent pipe must never interrupt hardware cleanup.


def run(probe=False, keep_triggers=False):
    usb = audio = None
    mixer = TextureMixer()
    environment = EnvironmentMixer()
    try:
        usb = USBTriggers()  # Existing strict unique Sony USB gamepad check, no input reads.
        if not keep_triggers:
            usb.write(OFF)
        audio = QuadAudio()
        report("ready", usb=True, pcm_endpoint=True, name=audio.name,
               format="PCM16 / 48000Hz / quad: silence,silence,left,right",
               transport=getattr(audio, "info", {}))
        if probe:
            return 0  # Silent capability probe: no audio buffers or trigger effects enabled.
        commands = queue.Queue(maxsize=16)
        threading.Thread(target=read_commands, args=(commands, 4096), daemon=True).start()
        lease = time.monotonic() + LEASE_SECONDS
        next_usb_check = 0.0
        while time.monotonic() < lease:
            now = time.monotonic()
            for _ in range(8):
                try:
                    command = commands.get_nowait()
                except queue.Empty:
                    break
                if command is None:
                    return 0
                if not isinstance(command, dict):
                    raise ValueError("Object command required")
                mode = command.get("mode")
                if mode == "quit":
                    return 0
                if mode == "stop":
                    mixer.stop()
                    environment.stop()
                    audio.stop()
                    if not keep_triggers:
                        usb.write(OFF)
                    report("stopped")
                elif mode == "play":
                    environment.stop()
                    if mixer.start(command):
                        report("playing", seconds=command.get("seconds", 3))
                    else:
                        report("busy", reason="crossfade in progress; retry after <=1s")
                elif mode == "environment":
                    mixer.stop()
                    environment.update(command, now)
                elif mode != "heartbeat":
                    raise ValueError("Unknown mode")
                lease = now + LEASE_SECONDS
            if now >= next_usb_check:
                if keep_triggers:
                    if not usb.connected():
                        raise OSError("USB controller disconnected")
                else:
                    usb.write(OFF) # Isolated lab owns trigger-off; gameplay never fights trigger bridge.
                next_usb_check = now + .2
            environment.tick(now)
            audio.reap()
            active = environment if environment.current is not None else mixer
            if active.current is not None and len(audio.pending) < 2:
                audio.submit(active.render(BLOCK))
            time.sleep(.002)
        report("expired", reason="parent heartbeat lost")
        return 0
    except (OSError, ValueError, KeyError, TypeError, OverflowError) as error:
        report("unavailable", reason=str(error))
        return 1
    finally:
        mixer.stop()
        environment.stop()
        if audio is not None:
            try:
                audio.close()
            except OSError as error:
                report("cleanup_failed", reason=str(error))
        if usb is not None:
            try:
                if not keep_triggers:
                    usb.write(OFF)
            except OSError:
                pass  # Unplugged hardware cannot acknowledge an off report.
            usb.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--convert", nargs=2, metavar=("SOURCE", "TARGET"))
    parser.add_argument("--rate", type=int, choices=(3000, 48000), default=48000)
    parser.add_argument("--probe", action="store_true", help="Silent USB/quad format probe; no PCM playback")
    parser.add_argument("--keep-triggers", action="store_true", help="Gameplay: trigger effects owned by existing trigger bridge")
    args = parser.parse_args()
    if args.convert:
        convert(*args.convert, rate=args.rate)
        report("converted", rate=args.rate, target=args.convert[1])
    else:
        sys.exit(run(args.probe, args.keep_triggers))
