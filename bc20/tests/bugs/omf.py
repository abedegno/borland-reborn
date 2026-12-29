#!/usr/bin/env python3
"""Object modules in Intel's format, written record by record, for the tests of TLINK that TASM and BCC cannot make."""
import struct


def index(i):
    return bytes([i]) if i < 128 else bytes([0x80 | i >> 8, i & 255])


def name(s):
    return bytes([len(s)]) + s.encode()


class Module:
    def __init__(self, title):
        self.out = b''
        self.names = 0
        self.record(0x80, name(title))

    def record(self, kind, body):
        r = bytes([kind]) + struct.pack('<H', len(body) + 1) + body
        self.out += r + bytes([-sum(r) & 255])

    def lnames(self, *names):
        self.record(0x96, b''.join(name(n) for n in names))

    def segdef(self, length, seg, cls, align=1, combine=0):
        self.record(0x98, bytes([align << 5 | combine << 2]) + struct.pack('<H', length) + index(seg) + index(cls) + index(1))

    def grpdef(self, group, *segments):
        self.record(0x9A, index(group) + b''.join(b'\xff' + index(s) for s in segments))

    def pubdef(self, group, segment, *publics):
        self.record(0x90, index(group) + index(segment)
                    + b''.join(name(n) + struct.pack('<H', o) + b'\0' for n, o in publics))

    def extdef(self, *names):
        self.record(0x8C, b''.join(name(n) + b'\0' for n in names))

    def comdef(self, n, kind, size):
        self.record(0xB0, name(n) + b'\0' + bytes([kind]) + bytes([size]))

    def ledata(self, segment, data, offset=0):
        self.record(0xA0, index(segment) + struct.pack('<H', offset) + data)

    def coment(self, cls, data, attribute=0):
        self.record(0x88, bytes([attribute, cls]) + data)

    def fixupp(self, body):
        self.record(0x9C, body)

    def modend(self, start=None):
        """start: (frame segment index, target segment index, offset)"""
        if start is None:
            self.record(0x8A, b'\0')
        else:
            f, t, o = start
            self.record(0x8A, b'\xC1' + bytes([0x00]) + index(f) + index(t) + struct.pack('<H', o))

    def write(self, path):
        open(path, 'wb').write(self.out)


def offset16(at):
    """locat of a 16-bit offset, segment-relative, at a place in the last data record"""
    return bytes([0xC4 | at >> 8, at & 255])


def base16(at):
    return bytes([0xC8 | at >> 8, at & 255])


def image(path):
    """the load image and the relocations of an EXE"""
    d = open(path, 'rb').read()
    h = struct.unpack('<14H', d[:28])
    size = h[2] * 512 - (512 - h[1] if h[1] else 0)
    rel = [struct.unpack('<HH', d[h[12] + 4 * i:h[12] + 4 * i + 4]) for i in range(h[3])]
    return d[h[4] * 16:size], [(s, o) for o, s in rel]
