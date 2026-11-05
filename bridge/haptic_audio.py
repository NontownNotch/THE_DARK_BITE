"""Explicit USB quad output via Windows inbox WASAPI; no stereo/default fallback."""
import ctypes as c
import struct
import sys

from haptic_wasapi import COM, HNS, I, P, U, call, check, describe_format, guid, pcm_format, release

RATE = 48000
BLOCK = 480
CLIENT_IID = "1cb9ad4c-dbfa-4c32-b178-c2f568a703b2"
RENDER_IID = "f294acfc-3146-4483-a7bf-addca7c260e2"


class QuadAudio:
    def __init__(self):
        if sys.platform != "win32":
            raise OSError("Windows USB audio only")
        self.device, self.client, self.render = P(), P(), P()
        self.initialized = self.started = False
        self.pending = []
        self.com = COM()
        try:
            self.device = self._device()
            check(call(self.device, 3, (P, U, P, P),
                       (guid(CLIENT_IID), 23, None, c.byref(self.client))), "Activate")
            self._initialize()
        except BaseException:
            self.close()
            raise

    def _device(self):
        enumerator, devices = self.com.create_enumerator(), P()
        matches = []
        try:
            check(call(enumerator, 3, (I, U, P), (0, 1, c.byref(devices))), "EnumAudioEndpoints")
            count = U()
            check(call(devices, 3, (P,), (c.byref(count),)), "GetCount")
            for index in range(count.value):
                device = P()
                check(call(devices, 4, (U, P), (index, c.byref(device))), "Item")
                try:
                    name = self.com.name(device)
                    if "dualsense" in name.lower() or "wireless controller" in name.lower():
                        matches.append((device, name))
                        device = P()
                finally:
                    release(device)
            if len(matches) != 1:
                raise OSError("Need exactly one active controller audio endpoint; found %d" % len(matches))
            device, self.name = matches.pop()
            return device
        finally:
            for device, _name in matches:
                release(device)
            release(devices)
            release(enumerator)

    def _initialize(self):
        mix = P()
        try:
            check(call(self.client, 8, (P,), (c.byref(mix),)), "GetMixFormat")
            self.mix = describe_format(mix)
            usable = (self.mix["channels"] == 4 and self.mix["rate"] == RATE
                      and ((self.mix["floating"] and self.mix["bits"] == 32)
                           or (self.mix["pcm"] and self.mix["bits"] == 16)))
            if usable:
                extra = struct.unpack("<H", c.string_at(mix, 18)[16:18])[0]
                fmt, mode = c.create_string_buffer(c.string_at(mix, 18 + extra)), 0
            else:
                mode, fmt, results = 1, None, []
                # Shared stereo is never used: ask the actual hardware for exact quad PCM.
                for mask in (0x33, 0):
                    candidate = pcm_format(mask)
                    result = call(self.client, 7, (I, P, P), (1, candidate, None))
                    results.append("0x%08X" % (result & 0xFFFFFFFF))
                    if result == 0:
                        fmt = candidate
                        break
                if fmt is None:
                    raise OSError("No exact quad PCM48k format: mix=%s; exclusive=%s" % (self.mix, results))
            self.format = describe_format(fmt)
            period = HNS()
            check(call(self.client, 9, (P, P), (None, c.byref(period))), "GetDevicePeriod")
            period_hns = max(100000, period.value) if mode else 0
            check(call(self.client, 3, (I, U, HNS, HNS, P, P),
                       (mode, 0, max(400000, period_hns * 4), period_hns, fmt, None)), "Initialize")
            self.initialized = True
            self.buffer_frames = U()
            check(call(self.client, 4, (P,), (c.byref(self.buffer_frames),)), "GetBufferSize")
            if self.buffer_frames.value < BLOCK:
                raise OSError("WASAPI buffer too small for 10ms PCM blocks")
            check(call(self.client, 14, (P, P), (guid(RENDER_IID), c.byref(self.render))), "GetService")
            self.info = dict(backend="WASAPI", mode="exclusive" if mode else "shared",
                             mix=self.mix, output=self.format, buffer_frames=self.buffer_frames.value)
        finally:
            self.com.api.CoTaskMemFree(mix)

    def reap(self):
        padding = U()
        check(call(self.client, 6, (P,), (c.byref(padding),)), "GetCurrentPadding")
        self.padding = padding.value
        self.pending = [None] * ((self.padding + BLOCK - 1) // BLOCK)

    def submit(self, pcm):
        if len(pcm) != BLOCK * 8:
            raise ValueError("Expected 480 quad PCM16 frames")
        self.reap()
        if len(self.pending) >= 2 or self.buffer_frames.value - self.padding < BLOCK:
            return False
        data = P()
        check(call(self.render, 3, (U, P), (BLOCK, c.byref(data))), "GetBuffer")
        try:
            if self.format["floating"]:
                samples = struct.unpack("<" + "h" * (BLOCK * 4), pcm)
                payload = struct.pack("<" + "f" * len(samples), *(v / 32768 for v in samples))
            else:
                payload = pcm
            c.memmove(data, payload, len(payload))
        except BaseException:
            call(self.render, 4, (U, U), (BLOCK, 2))  # Release silent on copy failure.
            raise
        check(call(self.render, 4, (U, U), (BLOCK, 0)), "ReleaseBuffer")
        if not self.started:
            check(call(self.client, 10), "Start")
            self.started = True
        return True

    def stop(self):
        if self.initialized:
            if self.started:
                check(call(self.client, 11), "Stop")
                self.started = False
            check(call(self.client, 12), "Reset")
            self.pending.clear()

    def close(self):
        try:
            self.stop()
        finally:
            for key in ("render", "client", "device"):
                release(getattr(self, key))
                setattr(self, key, P())
            self.initialized = False
            if self.com is not None:
                self.com.close()
                self.com = None
