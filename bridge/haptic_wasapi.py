"""Small ctypes bindings to Windows inbox COM/WASAPI, no third-party runtime.

Interface layouts: Windows SDK mmdeviceapi.h, audioclient.h, propsys.h.
https://learn.microsoft.com/en-us/windows/win32/coreaudio/wasapi
COM objects must be created, called and released on the same worker thread.
"""
import ctypes as c
import struct
import uuid

P = c.c_void_p
U = c.c_uint32
I = c.c_int32
HNS = c.c_int64
GUID = c.c_ubyte * 16


def guid(value):
    return GUID.from_buffer_copy(uuid.UUID(value).bytes_le)


def check(result, operation):
    if result < 0:
        raise OSError("WASAPI %s HRESULT=0x%08X" % (operation, result & 0xFFFFFFFF))
    return result


def call(pointer, slot, arguments=(), values=(), result=I):
    table = c.cast(pointer, c.POINTER(c.POINTER(P))).contents
    function = c.WINFUNCTYPE(result, P, *arguments)(table[slot])
    return function(pointer, *values)


def release(pointer):
    if pointer:
        call(pointer, 2, result=U)


class PropertyKey(c.Structure):
    _fields_ = [("fmtid", GUID), ("pid", U)]


class VariantValue(c.Union):
    _fields_ = [("text", P), ("storage", c.c_ubyte * 16)]


class PropVariant(c.Structure):
    _fields_ = [("vt", c.c_uint16), ("reserved", c.c_uint16 * 3), ("value", VariantValue)]


class COM:
    def __init__(self):
        self.api = c.WinDLL("ole32")
        self.api.CoInitializeEx.argtypes = [P, U]
        self.api.CoInitializeEx.restype = I
        self.api.CoCreateInstance.argtypes = [P, P, U, P, P]
        self.api.CoCreateInstance.restype = I
        self.api.CoTaskMemFree.argtypes = [P]
        self.api.CoTaskMemFree.restype = None
        self.api.PropVariantClear.argtypes = [P]
        self.api.PropVariantClear.restype = I
        self.api.CoUninitialize.argtypes = []
        self.api.CoUninitialize.restype = None
        check(self.api.CoInitializeEx(None, 0), "CoInitializeEx")

    def create_enumerator(self):
        pointer = P()
        check(self.api.CoCreateInstance(guid("bcde0395-e52f-467c-8e3d-c4579291692e"), None, 23,
                                        guid("a95664d2-9614-4f35-a746-de8db63617e6"), c.byref(pointer)), "enumerator")
        return pointer

    def name(self, device):
        properties, value = P(), PropVariant()
        key = PropertyKey(guid("a45c254e-df1c-4efd-8020-67d146a850e0"), 14)
        try:
            check(call(device, 4, (U, P), (0, c.byref(properties))), "properties")
            check(call(properties, 5, (P, P), (c.byref(key), c.byref(value))), "friendly name")
            return c.wstring_at(value.value.text) if value.vt == 31 else ""
        finally:
            self.api.PropVariantClear(c.byref(value))
            release(properties)

    def close(self):
        self.api.CoUninitialize()


def pcm_format(mask=0x33):
    return c.create_string_buffer(struct.pack("<HHIIHHHHI16s", 0xFFFE, 4, 48000,
                                48000 * 8, 8, 16, 22, 16, mask,
                                uuid.UUID("00000001-0000-0010-8000-00aa00389b71").bytes_le))


def describe_format(pointer):
    tag, channels, rate, byte_rate, align, bits, extra = struct.unpack("<HHIIHHH", c.string_at(pointer, 18))
    subformat = c.string_at(pointer, 40)[24:40] if tag == 0xFFFE and extra >= 22 else b""
    floating = tag == 3 or subformat == uuid.UUID("00000003-0000-0010-8000-00aa00389b71").bytes_le
    pcm = tag == 1 or subformat == uuid.UUID("00000001-0000-0010-8000-00aa00389b71").bytes_le
    return dict(channels=channels, rate=rate, bits=bits, align=align, byte_rate=byte_rate,
                floating=floating, pcm=pcm, tag=tag)
