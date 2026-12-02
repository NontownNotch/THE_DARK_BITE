"""Mix spatial guard cues into the two actuator channels."""
import struct
import wave
from pathlib import Path

from haptic_audio import BLOCK, RATE
from haptic_environment import CONTROL_LEASE, RESPONSE
from haptic_pcm import MAX_SECONDS, number

RAW_AUDIO = Path(__file__).resolve().parents[1] / "assets" / "haptics" / "raw"
RECORDINGS = {
    "weak": RAW_AUDIO / "heartbeat_90bpm_dualsense_loop_60s-haptics-stereo.wav",
    "strong": RAW_AUDIO / "heartbeat_risset_accelerando_60s-haptics-stereo.wav",
    "gentle": RAW_AUDIO / "dualsense_soft_cloth_loop_60s.wav",
    "twig": RAW_AUDIO / "twig_snap_kyles_preview-haptics-stereo.wav",
}
SILENCE = bytes(BLOCK * 8)
STEP = 1 / (RATE * RESPONSE)
REUNION_GAIN = 8.0
TWIG_GAIN = 2.0
TWIG_RECORDINGS = (RECORDINGS["twig"],) + tuple(
    RAW_AUDIO / f"Footsteps_WaterV1_Walk_{index:02d}-haptics-stereo.wav" for index in range(1, 5)
)


class JuvenileHeartbeat:
    def __init__(self):
        self.recordings = {}
        self.stop()

    def stop(self):
        self.deadline = 0.0
        self.quality = None
        self.pcm = b""
        self.offset = 0
        self.delay_frames = 0
        self.left = self.right = 0.0
        self.target_left = self.target_right = 0.0

    def update(self, command, now, queued_frames=0):
        quality = command.get("quality")
        if command.get("active") is False:
            if quality in (None, "", self.quality):
                self.stop()
            return
        quality = command.get("quality", "weak")
        if not isinstance(quality, str) or quality not in RECORDINGS:
            raise ValueError("Invalid juvenile heartbeat quality")
        maximum = 2 if quality == "strong" else 1
        left = number(command, "left", 0, maximum, 0)
        right = number(command, "right", 0, maximum, 0)
        if quality != self.quality or quality == "twig":
            path = RECORDINGS[quality]
            if quality == "twig":
                variant = command.get("variant", 0)
                if type(variant) is not int or not 0 <= variant < len(TWIG_RECORDINGS):
                    raise ValueError("Invalid jaguar cue variant")
                path = TWIG_RECORDINGS[variant]
            self.stop()
            if path not in self.recordings:
                self.recordings[path] = None  # Report a bad recording once per worker session.
                self.recordings[path] = self._read_recording(path)
            self.pcm = self.recordings[path] or b""
            if not self.pcm:
                return
            self.quality = quality
        self.target_left = left
        self.target_right = right
        self.deadline = now + CONTROL_LEASE
        if quality == "twig":
            delay = number(command, "audio_delay", 0, MAX_SECONDS, 0)
            self.delay_frames = max(0, round(delay * RATE) - queued_frames)
            self.left, self.right = left, right
            self.deadline += (self.delay_frames + len(self.pcm) // 4) / RATE

    @staticmethod
    def _read_recording(path):
        with wave.open(str(path), "rb") as recording:
            frames = recording.getnframes()
            if (recording.getnchannels(), recording.getsampwidth(), recording.getframerate()) != (2, 2, RATE):
                raise ValueError("Juvenile heartbeat requires stereo PCM16 at 48 kHz")
            pcm = recording.readframes(frames)
            if len(pcm) != frames * 4 or not frames:
                raise ValueError("Empty or truncated juvenile heartbeat recording")
            return pcm

    def mix(self, base=SILENCE):
        if not self.deadline:
            return base
        output = bytearray(base)
        recording_gain = 1.0
        if self.quality == "gentle":
            recording_gain = REUNION_GAIN
        elif self.quality == "twig":
            recording_gain = TWIG_GAIN
        for frame in range(BLOCK):
            if self.delay_frames:
                self.delay_frames -= 1
                continue
            self.left += max(-STEP, min(STEP, self.target_left - self.left))
            self.right += max(-STEP, min(STEP, self.target_right - self.right))
            cue_l, cue_r = struct.unpack_from("<hh", self.pcm, self.offset)
            offset = frame * 8 + 4
            base_l, base_r = struct.unpack_from("<hh", base, offset)
            left = max(-32768, min(32767, base_l + round(cue_l * self.left * recording_gain)))
            right = max(-32768, min(32767, base_r + round(cue_r * self.right * recording_gain)))
            struct.pack_into("<hh", output, offset, left, right)
            self.offset += 4
            if self.offset == len(self.pcm):
                if self.quality == "twig":
                    self.stop()
                    break
                self.offset = 0
        return bytes(output)

    def tick(self, now):
        if self.deadline and now >= self.deadline:
            self.stop()
