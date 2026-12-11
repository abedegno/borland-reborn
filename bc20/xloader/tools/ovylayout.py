"""ovylayout.py: a YO file's descriptors and start-up values from TLINK's map, for
tools/tlinkx_ovy.py and tools/bccx_ovy.py (which give the fixed part, their SEGMENTS).

Each SEGMENTS entry is one segment of the YO file, in selector order: a data (F2h) and a code
(FAh) descriptor, so entry k has the selectors k*10h+7 and k*10h+0Fh, the numbers the code
uses. Its base is its frame (the paragraph it starts in, as TLINK frames a segment) plus 100h:
xloader/README's coordinates, image address = base - 100h. An entry is (what, offset, limit):
  what    a segment of the map, or (first, last) for a run of them (the frame from the first,
          the limit to the end of the last); None for the 100h-byte block before the image
          (base 0, the limit as given)
  offset  added to the segment's start, for a selector that starts inside a segment
  limit   a number (kept as the original has it), 'END' (the segment's last byte less the
          frame), ('END', n) (the same, plus n), ('LEN', n) (n bytes from the start: the start
          less the frame, plus n, less 1; 0 for a segment of no bytes), or a name in the
          caller's dict of values (a size the source gives)
The image is the DOS program up to the start of image_end (a segment of the map). The
header's start-up values: DS = ES = 7 (the first entry's data selector); SS the data selector
of entry stack, ESP the length of the map's segment esp (or, with None, that entry's limit
plus 1); CS:EIP the map's entry point (the code selector of the entry that holds it, the
offset from its frame); EFLAGS 3242h as in the originals (the kernel sets 3202h)."""
import re, sys

DATA_SELECTOR = 7
EFLAGS = 0x3242


def read_map(map_path):
    """{name: (start, last byte, length)}, entry point (an address in the program)"""
    segs, entry = {}, None
    for line in open(map_path, encoding='latin1'):
        m = re.match(r'\s*([0-9A-F]{5})H\s+([0-9A-F]{5})H\s+([0-9A-F]{5})H\s+(\S+)\s+(\S+)', line)
        if m:
            start, length, name = int(m[1], 16), int(m[3], 16), m[4]
            if name in segs: sys.exit('ovylayout.py: segment %s twice in %s' % (name, map_path))
            segs[name] = (start, start + length - 1, length)
        m = re.search(r'entry point at\s+([0-9A-F]{4}):([0-9A-F]{4})', line)
        if m: entry = int(m[1], 16) * 16 + int(m[2], 16)
    if entry is None: sys.exit('ovylayout.py: no entry point in %s' % map_path)
    return segs, entry


def layout(segments, map_path, stack, esp, image_end, values={}):
    """IMAGE_SIZE, [(limit, base, access)] (two per segment), the header's bytes 18h..63h (hex)"""
    segs, entry = read_map(map_path)

    def seg(name):
        if name not in segs: sys.exit('ovylayout.py: no segment %s in %s' % (name, map_path))
        return segs[name]
    frames = []     # (frame, limit) per entry, frame None for the block before the image
    descriptors = []
    for what, offset, lim in segments:
        if what is None:
            frames.append((None, lim)); descriptors += [(lim, 0, 0xF2), (lim, 0, 0xFA)]; continue
        first, last = what if isinstance(what, tuple) else (what, what)
        start = seg(first)[0] + offset
        frame = start & ~0xF
        end = seg(last)[1]
        if lim == 'END': limit = end - frame
        elif isinstance(lim, tuple) and lim[0] == 'END': limit = end + lim[1] - frame
        elif isinstance(lim, tuple) and lim[0] == 'LEN': limit = (start - frame + lim[1] - 1) & 0xFFFF
        elif isinstance(lim, str): limit = values[lim]
        else: limit = lim
        if not 0 <= limit <= 0xFFFF: sys.exit('ovylayout.py: %s+%Xh is over 64K' % (first, offset))
        frames.append((frame, limit))
        descriptors += [(limit, frame + 0x100, 0xF2), (limit, frame + 0x100, 0xFA)]
    held = [k for k, (frame, limit) in enumerate(frames) if frame is not None and frame <= entry <= frame + limit]
    if not held: sys.exit('ovylayout.py: the entry point %Xh is in no segment' % entry)
    k = max(held, key=lambda k: frames[k][0])
    cs, eip = k * 16 + 0x0F, entry - frames[k][0]
    ss, sp = stack * 16 + 7, seg(esp)[2] if esp else frames[stack][1] + 1
    regs = {0x2C: DATA_SELECTOR, 0x30: ss, 0x34: cs, 0x38: DATA_SELECTOR, 0x48: sp,
            0x5C: EFLAGS, 0x60: eip}
    tail = bytearray(0x64 - 0x18)     # 18h, 1Ch (YO_EXTRA_DATA) and 20h..2Bh are 0
    for off, v in regs.items(): tail[off - 0x18:off - 0x18 + 4] = v.to_bytes(4, 'little')
    return seg(image_end)[0], descriptors, tail.hex()


def selector_of(segments, name):
    """the code selector of the segment: its entry from its start to its end (not an entry of
    part of it, a ('LEN', n) limit)"""
    for k, s in enumerate(segments):
        if s[0] == name and s[1] == 0 and not isinstance(s[2], tuple): return k * 16 + 0x0F
    raise ValueError('no selector for segment %s' % name)


def write(path, program, image_size, descriptors, tail):
    with open(path, 'w') as f:
        f.write('# %s\'s YO layout, for ../tools/mz2yo.py: written by tools/%s_ovy.py from TLINK\'s map\n'
                % (program.upper() + '.OVY', program))
        f.write('IMAGE_SIZE=0x%X\n' % image_size)
        f.write('DESCRIPTORS=[\n%s]\n' % ''.join('  (0x%04X,0x%05X,0x%02X),\n' % d for d in descriptors))
        f.write('HEADER_TAIL=%r\n' % tail)
