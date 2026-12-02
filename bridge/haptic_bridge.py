"""Owned PCM worker: finite playback, heartbeat/EOF watchdog, USB failure cleanup."""
import argparse
import json
import queue
import struct
import sys
import threading
import time
import wave
from pathlib import Path

from dualsense_usb import USBTriggers
from trigger_bridge import OFF, LEASE_SECONDS, read_commands
from haptic_audio import BLOCK, RATE, QuadAudio
from haptic_pcm import MAX_SECONDS, TextureMixer, convert, number
from haptic_environment import EnvironmentMixer
from haptic_juvenile_heartbeat import JuvenileHeartbeat

ATTACK_WAV = (Path(__file__).resolve().parents[1] / "assets" / "haptics" / "raw"
              / "Footsteps_Water_Jump_Big_02-haptics-stereo.wav")
ATTACK_SOUND = ATTACK_WAV.parents[2] / "audio" / "Footsteps_Water_Jump_Big_02.wav"


def read_attack_wav(path=ATTACK_WAV, channels=2, width=2):
    with wave.open(str(path), "rb") as wav:
        frames = wav.getnframes()
        if ((wav.getnchannels(), wav.getsampwidth(), wav.getframerate()) != (channels, width, RATE)
                or not 0 < frames <= MAX_SECONDS * RATE):
            raise ValueError("Attack WAV format or length does not match the 48 kHz output")
        pcm = wav.readframes(frames)
    if len(pcm) != frames * channels * width:
        raise ValueError("Truncated attack WAV")
    return pcm


def attack_block(stereo, speaker=b"", gain=0.0):
    quad = bytearray(BLOCK * 8)
    # Keep all actuator PCM bytes, with zero padding at EOF.
    for offset in range(4):
        channel_byte = stereo[offset::4]
        quad[4 + offset:len(stereo) * 2:8] = channel_byte
    for offset in range(0, len(speaker), 3):
        sample = int.from_bytes(speaker[offset:offset + 3], "little", signed=True)
        value = min(32767, round(sample * gain / 256))
        struct.pack_into("<h", quad, (offset // 3) * 8 + 2, value)
    return bytes(quad)


def report(state, **fields):
    try:
        print(json.dumps(dict(state=state, physical="UNVERIFIED", **fields)), flush=True)
    except (BrokenPipeError, OSError):
        pass  # Closing the parent pipe must never interrupt hardware cleanup.


def run(probe=False, keep_triggers=False):
    usb = audio = None
    mixer = TextureMixer()
    environment = EnvironmentMixer()
    juvenile_heartbeat = JuvenileHeartbeat()
    attack_pcm = b""
    attack_id = None
    attack_offset = 0
    speaker_pcm = b""
    speaker_gain = 0.0
    speaker_routed = False

    def route_speaker(enabled):
        nonlocal speaker_routed
        if enabled != speaker_routed:
            usb.route_speaker(enabled)
            speaker_routed = enabled

    try:
        usb = USBTriggers()  # Existing strict unique Sony USB gamepad check, no input reads.
        if not keep_triggers:
            usb.write(OFF)
        audio = QuadAudio()
        report("ready", usb=True, pcm_endpoint=True, name=audio.name,
               format="PCM16 / 48000Hz / quad: silence,speaker,haptic-left,haptic-right",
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
                    attack_id = None
                    mixer.stop()
                    environment.stop()
                    juvenile_heartbeat.stop()
                    audio.stop()
                    route_speaker(False)
                    if not keep_triggers:
                        usb.write(OFF)
                    report("stopped")
                elif mode == "attack":
                    requested_gain = number(command, "speaker_gain", 0, 1, 0)
                    try:
                        if not attack_pcm:
                            attack_pcm = read_attack_wav()
                    except (OSError, EOFError, ValueError, wave.Error) as error:
                        report("attack_finished", id=command["id"], reason=str(error))
                    else:
                        mixer.stop()
                        environment.stop()
                        audio.stop()
                        speaker_gain = 0.0
                        speaker_error = ""
                        if requested_gain:
                            try:
                                if not speaker_pcm:
                                    pcm = read_attack_wav(ATTACK_SOUND, channels=1, width=3)
                                    if len(pcm) // 3 != len(attack_pcm) // 4:
                                        raise ValueError("Speaker and haptic WAV lengths must match")
                                    speaker_pcm = pcm
                                route_speaker(True)
                                speaker_gain = requested_gain
                            except (OSError, EOFError, ValueError, wave.Error) as error:
                                speaker_error = str(error)
                        if not speaker_gain:
                            route_speaker(False)
                        attack_id = command["id"]
                        attack_offset = 0
                        report("attack_playing", id=attack_id, speaker=bool(speaker_gain), speaker_error=speaker_error)
                elif mode == "play":
                    environment.stop()
                    if mixer.start(command):
                        report("playing", seconds=command.get("seconds", 3))
                    else:
                        report("busy", reason="crossfade in progress; retry after <=1s")
                elif mode == "environment":
                    if attack_id is None:
                        mixer.stop()
                        was_moving = environment.current == "movement"
                        environment.update(command, now)
                        if "movement_frame" in command and environment.current == "movement":
                            audio.reap()
                            environment.align_movement(command["movement_frame"], audio.padding,
                                                       BLOCK if was_moving else 0)
                elif mode == "juvenile_heartbeat":
                    try:
                        queued_frames = 0
                        if command.get("quality") == "twig" and command.get("active"):
                            audio.reap()
                            queued_frames = audio.padding
                        juvenile_heartbeat.update(command, now, queued_frames)
                    except (OSError, ValueError, EOFError, wave.Error) as error:
                        juvenile_heartbeat.stop()
                        report("juvenile_heartbeat_unavailable", reason=str(error))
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
            juvenile_heartbeat.tick(now)
            audio.reap()
            active = environment if environment.current is not None else mixer
            if attack_id is not None:
                if attack_offset < len(attack_pcm) and len(audio.pending) < 2:
                    end = attack_offset + BLOCK * 4
                    speaker = speaker_pcm[attack_offset // 4 * 3:end // 4 * 3] if speaker_gain else b""
                    base = attack_block(attack_pcm[attack_offset:end], speaker, speaker_gain)
                    if audio.submit(juvenile_heartbeat.mix(base)):
                        attack_offset = end
                elif attack_offset >= len(attack_pcm) and not audio.pending:
                    route_speaker(False)
                    report("attack_finished", id=attack_id)
                    attack_id = None
            elif len(audio.pending) < 2:
                if active.current is not None:
                    audio.submit(juvenile_heartbeat.mix(active.render(BLOCK)))
                elif juvenile_heartbeat.deadline:
                    audio.submit(juvenile_heartbeat.mix())
            time.sleep(.002)
        report("expired", reason="parent heartbeat lost")
        return 0
    except (OSError, ValueError, KeyError, TypeError, OverflowError) as error:
        report("unavailable", reason=str(error))
        return 1
    finally:
        mixer.stop()
        environment.close()
        if audio is not None:
            try:
                audio.close()
            except OSError as error:
                report("cleanup_failed", reason=str(error))
        if usb is not None:
            try:
                route_speaker(False)
            except OSError as error:
                report("cleanup_failed", reason=str(error))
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
