"""Link TD286.EXE's debugger from ../td/src, src and rtl, and compare it with Borland's, segment by segment.

    ../../.venv/bin/python tools/link.py [--bc30] [--objects] [-v]

1. The sources are compiled as tools/check286.py does it, the assembler modules of src/ as tools/asm286.py, the library as tools/library.py.
   --objects takes the objects of the last run.
2. TLINK 3.0 of Turbo C++ 1.00 links them in the order in which their code stands in the program: that is what the lines `td286:' say.
3. xp_image() makes the protected-mode image from the DOS program and the map, as A.I. Architects' tool did: a pair of descriptors for each
   segment of the map, and a selector in place of each segment value that DOS would relocate.
4. The bytes from the header `XP' on are compared with those of BC20/IDE/TD286.EXE. Exit status 0 when all are equal.

-v shows the segments. --bc30: Borland C++ 3.0's TD286.EXE, of the lines `td286 bc30:'; its own TLINK links it."""
import os, re, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TOP = os.path.abspath(os.path.join(R, '..', '..'))
arguments, sys.argv = sys.argv[1:], sys.argv[:1]
sys.path[:0] = [os.path.join(R, 'tools'), os.path.join(R, '..', 'td', 'tools'), os.path.join(TOP, 'exhume', 'tools')]
BC30 = '--bc30' in arguments
if BC30: arguments.remove('--bc30'); sys.argv.append('--bc30')
import asm286, check286, image, library
from build import build

B = os.path.join(check286.HOME, 'build', 'program')
OBJ, OUT = os.path.join(B, 'obj'), os.path.join(B, 'out')
# where a source stood in the list, when its code does not say it: behind which segment. The data say it, which TLINK puts in the order of the list.
# ERRTEXT, MSGTEXT and TEXTS have no code; SWITCH's is in HANDLERS' segment
STOOD = {'ERRTEXT': 5.1, 'MSGTEXT': 5.2, 'TEXTS': 70.1, 'SWITCH': 99.5}
if BC30: STOOD.update(TEXTS=74.1, SWITCH=103.5)
NO_CODE = ['ERRTEXT', 'MSGTEXT', 'TEXTS']
HEAPLEN, LIBRARY_DATA = ['HEAPLEN'], ['CTYPE', 'FILES', 'FILES2']   # its modules without code: they stood in front of ATEXIT and behind it
LINKER = 'BC30' if BC30 else 'TC100'
LIBRARY = library.Protected30() if BC30 else library.Protected
WORD = check286.WORD
VERSION = 6 if BC30 else 5                                      # of the image's tool, it seems: in the header and in the first two descriptors
PSP = 0x100                                                     # the image begins behind it


def place(f):
    """where a source's code stands: (segment, offset in it)"""
    stem = os.path.splitext(os.path.basename(f))[0].upper()
    if stem in STOOD: return STOOD[stem], 0
    text = open(f, encoding='latin1').read(4000)
    s = check286.segments_of(f)[0]; m = re.search(WORD + r' part: *([0-9A-Fa-f]+)-', text)
    return int(s[3:6]), int(m[1], 16) if m else 0


def order(files):
    """all modules as TLINK gets them. Those of the start-up segment but the first came from the library: SPAWN's data stand behind SEARCHP's"""
    names = [(place(f)[0], os.path.splitext(os.path.basename(f))[0].upper()) for f in files]
    lib = LIBRARY.names[:2] + HEAPLEN + LIBRARY.names[2:3] + LIBRARY_DATA + LIBRARY.names[3:]; k = lib.index('SEARCHP') + 1; lib = ['L_' + n for n in lib]
    start = [n for s, n in names if s == 1]
    return start[:1] + [n for s, n in names if s != 1] + lib[:k] + start[1:] + lib[k:]


def sources():
    td = os.path.join(R, '..', 'td', 'src')
    f = [f for d in [td] + check286.PLACES for f in image.sources_in(d) if check286.segments_of(f)] + check286.SHARED
    f += [image.find_source(n + '.C', td) for n in NO_CODE]
    return sorted(set(f), key=place)


def compile_all(files):
    """{NAME: object}"""
    own = [f for f in files if f.endswith('.ASM') and check286.own(f)]; shared = [f for f in files if f.endswith('.ASM') and f not in own]
    shutil.rmtree(OBJ, ignore_errors=True); os.makedirs(OBJ)
    check286.compile([f for f in files if f.endswith('.C')], os.path.join(R, '..', 'td', 'src'), os.path.join(B, 'c'))
    for f in files:
        n = os.path.splitext(os.path.basename(f))[0].upper(); o = os.path.join(B, 'c', n + '.OBJ')
        if f in own: o, said = asm286.assemble(f, os.path.join(B, 'asm'))
        elif f in shared:
            c = check286.PROGRAM.config(); said = '\n'.join(build(c, [f])[n][1]); o = c.obj(n)
        else: said = ''
        if not o or not os.path.exists(o): sys.exit(n + ' does not compile\n' + said + (open(o[:-4] + '.LOG', encoding='latin1').read() if not said else ''))
        shutil.copy(o, os.path.join(OBJ, n + '.OBJ'))
    library.compile(LIBRARY.names + HEAPLEN + LIBRARY_DATA, os.path.join(B, 'rtl'))
    for n in LIBRARY.names + HEAPLEN + LIBRARY_DATA: shutil.copy(os.path.join(B, 'rtl', 'box', n + '.OBJ'), os.path.join(OBJ, 'L_' + n + '.OBJ'))


def tlink(order):
    """the DOS program and the map"""
    shutil.rmtree(OUT, ignore_errors=True); os.makedirs(OUT)
    c = ['node', os.path.join(TOP, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(OUT, 'box'), '-t', '300', '--stage', os.path.join(TOP, 'toolchains', LINKER, 'BIN', 'TLINK.EXE')]
    short = {}
    for i, n in enumerate(order):
        short[n] = 'O%03d' % i; c += ['-f', '%s=%s.OBJ' % (os.path.join(OBJ, n + '.OBJ'), short[n])]
    rsp = os.path.join(OUT, 'LINK.RSP')
    open(rsp, 'w', newline='').write('/m /s /c /n ' + ' +\r\n'.join(short[n] for n in order) + '\r\nTD286\r\nTD286\r\n\r\n')
    c += ['-f', rsp + '=LINK.RSP', '-c', 'TLINK @LINK.RSP > LINK.LOG', '-O', 'LINK.LOG', '-O', 'TD286.EXE', '-O', 'TD286.MAP']
    if LINKER == 'BC30': return tlink30(order, short, rsp)
    p = subprocess.run(c, capture_output=True, text=True); box = os.path.join(OUT, 'box')
    log = open(os.path.join(box, 'LINK.LOG'), encoding='latin1').read() if os.path.exists(os.path.join(box, 'LINK.LOG')) else p.stdout + p.stderr
    for i, n in enumerate(order): log = re.sub(r'(?i)\bO%03d\b' % i, n, log)
    if not os.path.exists(os.path.join(box, 'TD286.EXE')): sys.exit(log[-3000:])
    print('\n'.join(l for l in log.splitlines() if re.search('Undefined|Error|Fatal|duplicate', l)))
    return open(os.path.join(box, 'TD286.EXE'), 'rb').read(), open(os.path.join(box, 'TD286.MAP'), encoding='latin1').read()


def tlink30(order, short, rsp):
    """the same with Borland C++ 3.0's TLINK, which runs in protected mode and makes far calls inside a segment near"""
    sys.path.insert(1, os.path.join(R, '..', 'tools'))
    import bc30build, padlib
    put = [(os.path.join(OBJ, n + '.OBJ'), short[n] + '.OBJ') for n in order] + [(rsp, 'LINK.RSP')]; box = os.path.join(OUT, 'box')
    padlib.dosrun(box, put, ['TLINK @LINK.RSP > LINK.LOG'], ['LINK.LOG', 'TD286.EXE', 'TD286.MAP'],
                  stage=[os.path.join(TOP, 'toolchains', 'BC30', 'BIN', n) for n in bc30build.NEW if n != 'BCC.EXE'])
    log = open(os.path.join(box, 'LINK.LOG'), encoding='latin1').read() if os.path.exists(os.path.join(box, 'LINK.LOG')) else 'TLINK did not run'
    for i, n in enumerate(order): log = re.sub(r'(?i)\bO%03d\b' % i, n, log)
    if not os.path.exists(os.path.join(box, 'TD286.EXE')): sys.exit(log[-3000:])
    print('\n'.join(l for l in log.splitlines() if re.search('Undefined|Error|Fatal|duplicate', l)))
    return open(os.path.join(box, 'TD286.EXE'), 'rb').read(), open(os.path.join(box, 'TD286.MAP'), encoding='latin1').read()


def segments(text):
    """[(start, length, name, class)] of the map"""
    return [(int(m[1], 16), int(m[2], 16), m[3], m[4]) for m in re.finditer(r'(?m)^ ([0-9A-F]+)H [0-9A-F]+H ([0-9A-F]+)H (\S+) +(\S+)', text)]


def xp_image(exe, text):
    """what the kernel loads, from the header `XP' on: 68h bytes of header, the descriptors, the image.
    The descriptors: two for the PSP; two for each segment of the map with code, one for data and one for code; two for the stack; one for
    each segment of DGROUP. Empty segments have none. The base is the paragraph where the segment begins. Where several segments begin in
    one paragraph, a segment value of the DOS program becomes the selector of the last one"""
    word = lambda b, at: struct.unpack_from('<H', b, at)[0]
    head, relocations, table = word(exe, 8) * 16, word(exe, 6), word(exe, 0x18)
    body = bytearray(exe[head:word(exe, 4) * 512 - (-word(exe, 2) % 512)])
    segs = [s for s in segments(text) if s[1]]
    segs.sort(key=lambda s: (s[3] != 'CODE', s[3] != 'STACK'))      # else in the order of the map
    size = next(s[0] for s in segs if s[2] == '_DATA') + 0x10000    # DGROUP has all its 64 KB
    body += bytes(size - len(body))
    table2, selector = [], {}
    def descriptor(base, limit, access, mark):                       # MARK: in the bytes that a 286 does not use
        table2.append(struct.pack('<HHBBH', limit, (base + PSP) & 0xFFFF, base + PSP >> 16, access, mark)); return len(table2) * 8 - 1
    DATA, CODE = 0xF2, 0xFA
    data, code = (descriptor(0, size - 1 & 0xFFFF, access, mark) for access, mark in ((DATA, VERSION), (CODE, 0x10 + VERSION)))
    for start, length, name, kind in segs:
        base = start & ~15; limit = min(0xFFFF, size - base - 1)
        selector[base >> 4] = descriptor(base, limit, DATA, 0x20)
        if kind == 'STACK': descriptor(base, limit, CODE, 0x20)
        if kind == 'CODE': selector[base >> 4] = descriptor(base, limit, CODE, 0x20)
    for k in range(relocations):
        at = word(exe, table + 4 * k) + word(exe, table + 4 * k + 2) * 16
        if word(body, at) not in selector: sys.exit('relocation at %05X: no segment begins at paragraph %04X' % (at, word(body, at)))
        struct.pack_into('<H', body, at, selector[word(body, at)])
    header = [0] * 26
    header[0] = struct.unpack('<I', b'XP\1\0')[0]
    header[1:5] = len(header) * 4, len(table2), len(header) * 4 + len(table2) * 8, size
    header[12:16] = data, selector[word(exe, 0x0E)], selector[word(exe, 0x16)], data        # DS, SS, CS, ES
    header[19] = word(exe, 0x10)                                     # SP
    header[20] = VERSION                                             # what for is not known
    header[22] = size & 0xFFFF                                       # inferred: it has the same value
    header[24] = 0x3242                                              # the flags: interrupts are on, IOPL is 3 (inferred)
    if word(exe, 0x14): sys.exit('the program does not begin at CS:0')
    return struct.pack('<26I', *header) + b''.join(table2) + bytes(body)


def compare(im, made):
    """{part of the program: the places that differ}"""
    begin = im.d.index(b'XP\1\0h\0', im.hdr - 0x4000); want = im.d[begin:]; image_at = im.hdr + PSP - begin; where = {}
    for i in range(max(len(made), len(want))):
        if i < len(made) and i < len(want) and made[i] == want[i]: continue
        at = begin + i; s = next((s for s in im.segs[1:] if s.base <= at < s.base + len(s.code)), None) if i >= image_at else None
        n, place = (im.name(s.index), at - s.base + s.start) if s else ('header' if i < 0x68 else 'descriptors' if i < image_at else 'image', i)
        where.setdefault(n, []).append(place)
    return where


def main():
    a = list(arguments); flag = lambda x: x in a and (a.remove(x) or True)
    keep, verbose = flag('--objects'), flag('-v')
    files = sources()
    if not keep: compile_all(files)
    exe, text = tlink(order(files))
    if verbose:
        for s in segments(text): print('%06X %05X %s %s' % s)
    im = image.Image(check286.PROGRAM); made = xp_image(exe, text); where = compare(im, made)
    open(os.path.join(OUT, 'TD286.XP'), 'wb').write(made)
    for n, l in where.items(): print('%s: %d bytes differ, the first at %04X' % (n, len(l), l[0]))
    # controls: one more address in the DOS program that is wrong, and one changed byte, must be found
    k = struct.unpack_from('<H', exe, 0x18)[0]; o, s = struct.unpack_from('<2H', exe, k); at = struct.unpack_from('<H', exe, 8)[0] * 16 + s * 16 + o
    other = bytearray(exe); v = struct.unpack_from('<H', other, at)[0]
    struct.pack_into('<H', other, at, next(q[0] >> 4 for q in segments(text) if q[1] and q[0] >> 4 != v))
    byte = bytearray(made); byte[0x30000] ^= 1
    found = [sum(map(len, compare(im, x).values())) - sum(map(len, where.values())) for x in (xp_image(bytes(other), text), bytes(byte))]
    right = all(found)
    print('controls: %s' % ('right' if right else 'WRONG, a deliberate mistake was not found'))
    print('%s: %d bytes from the header XP to the end of the file' % ('EQUAL' if not where else 'DIFFERENT', len(made)))
    return bool(where) or not right


if __name__ == '__main__':
    sys.exit(main())
