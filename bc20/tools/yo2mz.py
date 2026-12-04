"""yo2mz.py OVY OUT.EXE: the image of a YO file (a protected-mode image of the A.I. Architects
extender, TKERNEL) as a DOS program with no relocations, for the generator and genloop.py.

The DOS program holds the image and then the overlay block. OUT.EXE.json records its
segments: the image cut at every distinct descriptor base, then the overlay block in 32 KB
pieces. As a module: convert(ovy, out) writes both and returns the json's dict."""
import json, struct, sys


def convert(ovy, out):
    d = open(ovy, 'rb').read()
    dt, nd, io, isz, msz = struct.unpack_from('<IIIII', d, 4)
    img = d[io:io + isz]
    D = [struct.unpack_from('<HHBBH', d, dt + 8 * k) for k in range(nd)]
    bases = sorted({bl | bh << 16 for lim, bl, bh, a, z in D if (bl | bh << 16) < isz})
    segs = [(b, (bases[i + 1] if i + 1 < len(bases) else isz)) for i, b in enumerate(bases)]
    tail = d[io + isz:]
    for k in range(0, len(tail), 0x8000):
        segs.append((isz + k, isz + min(len(tail), k + 0x8000)))
    hdr = 512
    exe = bytearray(hdr) + img + tail
    n = len(exe)
    struct.pack_into('<2sHHHHHHHHHHHHH', exe, 0, b'MZ', n % 512, (n + 511) // 512, 0, hdr // 16, 0, 0xFFFF,
                     0, 0, 0, 0, 0, 0x1C, 0)
    open(out, 'wb').write(exe)
    info = dict(segs=segs, desc=D, hdr=d[:dt].hex(), tail=len(d) - io - isz, isz=isz)
    json.dump(info, open(out + '.json', 'w'))
    return info


if __name__ == '__main__':
    info = convert(sys.argv[1], sys.argv[2])
    print(len(info['segs']), 'segments', [hex(a) for a, b in info['segs']])
