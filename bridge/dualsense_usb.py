"""Windows inbox HID transport; no third-party library, input reads or drivers.

USB output layout reference (protocol facts, independently implemented):
https://github.com/libsdl-org/SDL/blob/main/src/joystick/hidapi/SDL_hidapi_ps5.c
Only standard DualSense 054c:0ce6, gamepad usage, 48-byte USB output accepted.
"""
import ctypes as c
from ctypes import wintypes as w
import sys


class Interface(c.Structure):
    _fields_ = [("size", w.DWORD), ("guid", c.c_byte * 16),
                ("flags", w.DWORD), ("reserved", c.c_size_t)]


class Attributes(c.Structure):
    _fields_ = [("size", w.DWORD), ("vendor", w.USHORT),
                ("product", w.USHORT), ("version", w.USHORT)]


class Overlapped(c.Structure):
    _fields_ = [("internal", c.c_size_t), ("high", c.c_size_t),
                ("offset", w.DWORD), ("offset_high", w.DWORD), ("event", w.HANDLE)]


class USBTriggers:
    def __init__(self):
        if sys.platform != "win32":
            raise OSError("Windows USB HID only")
        self.handle = None
        self.k = c.WinDLL("kernel32", use_last_error=True)
        self.hid = c.WinDLL("hid", use_last_error=True)
        self.setup = c.WinDLL("setupapi", use_last_error=True)
        # Explicit pointer signatures are required on 64-bit Windows.
        signatures = [
            (self.hid.HidD_GetHidGuid, [c.c_void_p], None),
            (self.hid.HidD_GetAttributes, [w.HANDLE, c.c_void_p], w.BOOLEAN),
            (self.hid.HidD_GetPreparsedData, [w.HANDLE, c.c_void_p], w.BOOLEAN),
            (self.hid.HidD_FreePreparsedData, [c.c_void_p], w.BOOLEAN),
            (self.hid.HidP_GetCaps, [c.c_void_p, c.c_void_p], w.LONG),
            (self.setup.SetupDiGetClassDevsW, [c.c_void_p, w.LPCWSTR, w.HWND, w.DWORD], w.HANDLE),
            (self.setup.SetupDiEnumDeviceInterfaces,
             [w.HANDLE, c.c_void_p, c.c_void_p, w.DWORD, c.c_void_p], w.BOOL),
            (self.setup.SetupDiGetDeviceInterfaceDetailW,
             [w.HANDLE, c.c_void_p, c.c_void_p, w.DWORD, c.c_void_p, c.c_void_p], w.BOOL),
            (self.setup.SetupDiDestroyDeviceInfoList, [w.HANDLE], w.BOOL),
            (self.k.CreateFileW,
             [w.LPCWSTR, w.DWORD, w.DWORD, c.c_void_p, w.DWORD, w.DWORD, w.HANDLE], w.HANDLE),
            (self.k.CreateEventW, [c.c_void_p, w.BOOL, w.BOOL, w.LPCWSTR], w.HANDLE),
            (self.k.WriteFile, [w.HANDLE, c.c_void_p, w.DWORD, c.c_void_p, c.c_void_p], w.BOOL),
            (self.k.GetOverlappedResult, [w.HANDLE, c.c_void_p, c.c_void_p, w.BOOL], w.BOOL),
            (self.k.WaitForSingleObject, [w.HANDLE, w.DWORD], w.DWORD),
            (self.k.CancelIoEx, [w.HANDLE, c.c_void_p], w.BOOL),
            (self.k.CloseHandle, [w.HANDLE], w.BOOL),
        ]
        for function, args, result in signatures:
            function.argtypes, function.restype = args, result
        candidates = []
        try:
            for path in self._paths():
                handle = self.k.CreateFileW(path, 0xC0000000, 3, None, 3, 0x40000000, None)
                if handle == c.c_void_p(-1).value:
                    continue
                if self._supported(handle):
                    candidates.append(handle)
                else:
                    self.k.CloseHandle(handle)
            if len(candidates) != 1:
                raise OSError("Need exactly one writable USB DualSense (054c:0ce6); found %d" % len(candidates))
            self.handle = candidates.pop()
        finally:
            for handle in candidates:
                self.k.CloseHandle(handle)

    def _paths(self):
        guid = (c.c_byte * 16)()
        self.hid.HidD_GetHidGuid(guid)
        devices = self.setup.SetupDiGetClassDevsW(guid, None, None, 0x12)
        if devices == c.c_void_p(-1).value:
            raise c.WinError(c.get_last_error())
        try:
            for index in range(256):
                interface = Interface()
                interface.size = c.sizeof(interface)
                if not self.setup.SetupDiEnumDeviceInterfaces(devices, None, guid, index, c.byref(interface)):
                    if c.get_last_error() == 259:  # ERROR_NO_MORE_ITEMS
                        break
                    raise c.WinError(c.get_last_error())
                size = w.DWORD()
                self.setup.SetupDiGetDeviceInterfaceDetailW(devices, c.byref(interface), None, 0, c.byref(size), None)
                if not 6 <= size.value <= 65536:
                    continue
                detail = c.create_string_buffer(size.value)
                c.cast(detail, c.POINTER(w.DWORD))[0] = 8 if c.sizeof(c.c_void_p) == 8 else 6
                if self.setup.SetupDiGetDeviceInterfaceDetailW(devices, c.byref(interface), detail, size, None, None):
                    path = c.wstring_at(c.addressof(detail) + 4)
                    if "vid_054c&pid_0ce6" in path.lower():
                        yield path
        finally:
            self.setup.SetupDiDestroyDeviceInfoList(devices)

    def _supported(self, handle):
        attributes = Attributes()
        attributes.size = c.sizeof(attributes)
        if not self.hid.HidD_GetAttributes(handle, c.byref(attributes)):
            return False
        if (attributes.vendor, attributes.product) != (0x054C, 0x0CE6):
            return False
        preparsed = c.c_void_p()
        if not self.hid.HidD_GetPreparsedData(handle, c.byref(preparsed)):
            return False
        try:
            caps = (w.USHORT * 32)()  # HIDP_CAPS: Usage, UsagePage, input/output lengths...
            return (self.hid.HidP_GetCaps(preparsed, caps) >= 0
                    and (caps[0], caps[1], caps[3]) == (5, 1, 48))
        finally:
            self.hid.HidD_FreePreparsedData(preparsed)

    def connected(self):
        """Read-only cable check; shared PCM output must not clear another trigger owner."""
        attributes = Attributes()
        attributes.size = c.sizeof(attributes)
        return bool(self.handle is not None and self.hid.HidD_GetAttributes(self.handle, c.byref(attributes)))

    def write(self, effect):
        if len(effect) != 11 or effect[0] not in (0x05, 0x21, 0x25, 0x26):
            raise ValueError("Only off/feedback/weapon/vibration effects allowed")
        report = bytearray(48)
        report[0], report[1] = 0x02, 0x0C  # Trigger flags only; leave rumble/LED/audio untouched.
        report[11:22] = report[22:33] = effect
        self._write_report(report)

    def route_speaker(self, enabled):
        # USB audio fields only. Output path 3 routes front-right to the mono speaker.
        report = bytearray(48)
        report[0], report[1] = 0x02, 0x80
        if enabled:
            report[1] |= 0x20  # Speaker volume valid.
            report[2] = 0x80  # Speaker preamp valid.
            report[6], report[8], report[38] = 0x64, 0x30, 0x02
        self._write_report(report)

    def _write_report(self, report):
        data = c.create_string_buffer(bytes(report), len(report))
        operation = Overlapped()
        operation.event = self.k.CreateEventW(None, True, False, None)
        if not operation.event:
            raise c.WinError(c.get_last_error())
        try:
            completed = self.k.WriteFile(self.handle, data, len(report), None, c.byref(operation))
            if not completed:
                if c.get_last_error() != 997:  # ERROR_IO_PENDING
                    raise c.WinError(c.get_last_error())
                if self.k.WaitForSingleObject(operation.event, 100) != 0:
                    self.k.CancelIoEx(self.handle, c.byref(operation))
                    count = w.DWORD()
                    self.k.GetOverlappedResult(self.handle, c.byref(operation), c.byref(count), True)
                    raise OSError("USB output write timed out")
            count = w.DWORD()
            if not self.k.GetOverlappedResult(self.handle, c.byref(operation), c.byref(count), False) or count.value != len(report):
                raise OSError("USB output write failed/short")
        finally:
            self.k.CloseHandle(operation.event)

    def close(self):
        if self.handle is not None:
            self.k.CloseHandle(self.handle)
            self.handle = None
