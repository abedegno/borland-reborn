# TLINKX.OVY: the spec for ../../../tools/genloop.py. One module; traced from the entry (282h)
# and from the routines found by matching tlink's core (ovy_entries.json), with their names.
import os, re
PROG, ENTRY_FILE = 'TLINKX', 'ovy_entries.json'
exec(open(os.path.join(SPEC_DIR, 'ovy_common.py')).read())
# less the names tlink's source gives to data (the list was made before that source was named)
_data = set(re.findall(r'^([A-Za-z_?$][\w?$]*):?\s+d[bwd]\s', open(os.path.join(R, '..', 'tlink', 'src', 'core',
                       'TLINK.ASM'), encoding='latin1').read(), re.M | re.I))
_e = {a: n for a, n in _e.items() if n not in _data}
ENTRIES = [0x282] + sorted(_e)
NAMES = {0x282: 'start'}
_seen = set(NAMES.values())
for _a, _n in sorted(_e.items()):
    if not re.match(r'L[0-9A-F]{5}$', _n) and _n not in _seen and _a not in NAMES:
        NAMES[_a] = _n; _seen.add(_n)
TAIL = '\tend\tstart'
SRC = os.path.join(SRC, 'TLINKX.ASM')

# and every instruction start of tlink's core whose bytes occur exactly once here, with the
# core's names
import matchstarts
_m = matchstarts.starts([os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM')],
                        os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'),
                        libscan.load_image(EXE)[:_isz], names=True)
ENTRIES += sorted(_m)
for _a, _n in sorted(_m.items()):
    if _n and _n not in _seen and _a not in NAMES:
        NAMES[_a] = _n; _seen.add(_n)

# and tlink's functions past the core (the demangler, the heap, the library routines), from its
# link map, where their bytes occur exactly once here (needs tlink built: make -C ../tlink check)
_map = os.path.join(R, '..', 'tlink', 'build', 'link', 'out', 'TLINK.MAP')
if os.path.exists(_map):
    _img, _rel = matchstarts.image_and_relocs(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'))
    _t = libscan.load_image(EXE)[:_isz]
    _txt = open(_map).read()
    for _s, _o, _n in re.findall(r'^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)', _txt[_txt.index('Publics by Value'):], re.M):
        _a = int(_s, 16) * 16 + int(_o, 16)
        if _a < 0xBF90:
            continue
        _pat = b''.join(b'.' if _a + k in _rel else re.escape(_img[_a + k:_a + k + 1]) for k in range(14))
        _h = [x.start() for x in re.finditer(_pat, _t, re.S)]
        if len(_h) == 1:
            ENTRIES.append(_h[0])
            if _n not in _seen and _h[0] not in NAMES and _n.isidentifier():
                NAMES[_h[0]] = _n; _seen.add(_n)

# and the start of each raw run an earlier draft left in the code (../../../tools/rawstarts.py),
# less those that tlink's source shows as data and those that look like switch tables
ENTRIES += json.load(open(os.path.join(SPEC_DIR, 'tlinkx_raw.json')))   # (less those inside code traced without them)

# never decode what tlink's source shows as data: each run of its data lines, found here by its
# bytes (where they occur exactly once), becomes a range the tracer leaves alone
def _tlink_data():
    lines = open(os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM'), encoding='latin1').read().split('\n')
    marks = []
    for l in lines:
        m = re.search(r';@([0-9A-F]{5})\s*$', l)
        if m: marks.append((int(m.group(1), 16), bool(re.match(r'^\S*\s+d[bwd]\s', l, re.I))))
    img, rel = matchstarts.image_and_relocs(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'))
    t = libscan.load_image(EXE)[:_isz]
    out = []; k = 0
    while k < len(marks):
        if not marks[k][1]: k += 1; continue
        j = k
        while j < len(marks) and marks[j][1]: j += 1
        if j == len(marks): break
        lo, hi = marks[k][0], marks[j][0]; k = j
        if hi - lo < 4: continue
        # the block's place here: a piece of it (up to 16 bytes, not all zeros) found exactly
        # once, and the block much the same there
        for a in range(lo, max(lo + 1, hi - 15), 4):
            n = min(16, hi - a)
            if not img[a:a + n].strip(b'\0'): continue
            pat = b''.join(b'.' if a + x in rel else re.escape(img[a + x:a + x + 1]) for x in range(n))
            h = [x.start() for x in re.finditer(pat, t, re.S)]
            if len(h) != 1: continue
            d = h[0] - a
            # (its words that point elsewhere may differ: most of it must agree)
            if 0 <= lo + d and hi + d <= len(t) and \
                    sum(lo + x in rel or t[lo + d + x] == img[lo + x] for x in range(hi - lo)) >= 0.75 * (hi - lo):
                out.append((lo + d, hi + d))
            break
    return out
CODEDATA = _tlink_data()
_cd = lambda a: any(lo <= a < hi for lo, hi in CODEDATA)
ENTRIES = [a for a in ENTRIES if not _cd(a)]
for _a in [a for a in NAMES if _cd(a)]:
    del NAMES[_a]

# and tlink's data segments (TLDATA, the FAR_DATA ones, _DATA), which TLINKX.OVY carries among
# its code: where 16-byte pieces of one are found here exactly once, at one offset, the whole
# stretch around them whose bytes agree at that offset is data too (needs tlink's link map)
if os.path.exists(_map):
    import collections as _co
    _segs = re.findall(r'^\s*([0-9A-F]{5})H\s+([0-9A-F]{5})H\s+[0-9A-F]{5}H\s+(\S+)\s+(TLDATA|FAR_DATA|DATA)\s*$',
                       open(_map).read(), re.M)
    _t = libscan.load_image(EXE)[:_isz]
    _img, _rel = matchstarts.image_and_relocs(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'))
    _same = lambda a, d: a in _rel or (0 <= a + d < len(_t) and _img[a] == _t[a + d])
    _more = []
    for _lo, _hi, _nm, _cl in _segs:
        _lo, _hi = int(_lo, 16), int(_hi, 16) + 1
        _deltas = _co.Counter()
        for _a in range(_lo, _hi - 15, 16):
            if not _img[_a:_a + 16].strip(b'\0'): continue          # zeros match anywhere
            _pat = b''.join(b'.' if _a + k in _rel else re.escape(_img[_a + k:_a + k + 1]) for k in range(16))
            _h = [x.start() for x in re.finditer(_pat, _t, re.S)]
            if len(_h) == 1: _deltas[_h[0] - _a] += 1
        for _d, _c in _deltas.items():
            if _c < 2: continue
            _a = _lo
            while _a < _hi:
                if not _same(_a, _d): _a += 1; continue
                _b = _a
                while _b < _hi and _same(_b, _d): _b += 1
                if _b - _a >= 16: _more.append((_a + _d, _b + _d))
                _a = _b
    _more.sort(); _merged = []
    for _r in _more:
        if _merged and _r[0] <= _merged[-1][1]: _merged[-1] = (_merged[-1][0], max(_merged[-1][1], _r[1]))
        else: _merged.append(_r)
    CODEDATA += _merged
    ENTRIES = [a for a in ENTRIES if not _cd(a)]
    for _a in [a for a in NAMES if _cd(a)]:
        del NAMES[_a]

# and tlink's tables of code addresses (`call/jmp word ptr cs:T[bx]`): the matching instruction
# here gives the table's place; its length is tlink's; each entry is traced, with tlink's name
def _tlink_tables():
    src = open(os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM'), encoding='latin1').read().split('\n')
    lab = {}; marks = []
    for l in src:
        m = re.search(r';@([0-9A-F]{5})\s*$', l)
        if m: marks.append((int(m.group(1), 16), l))
        n = re.match(r'^([A-Za-z_?$][\w?$]*):?\s', l)
        if n and m: lab[n.group(1)] = int(m.group(1), 16)
    img, rel = matchstarts.image_and_relocs(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'))
    t = libscan.load_image(EXE)[:_isz]
    out = []
    for k, (a, l) in enumerate(marks):
        m = re.search(r'\b(?:call|jmp)\s+word ptr cs:(\w+)\[bx\]', l)
        if not m or m.group(1) not in lab or img[a:a + 3] not in (b'\x2e\xff\x97', b'\x2e\xff\xa7'): continue
        tb = lab[m.group(1)]
        tk = [j for j, (b, _) in enumerate(marks) if b == tb][0]
        te = next(b for b, x in marks[tk + 1:] if not re.match(r'^\S*\s+dw\s', x))
        names = []
        for b, x in marks[tk:]:
            if b >= te: break
        for x in src[[i for i, y in enumerate(src) if y.endswith(';@%05X' % tb)][0]:]:
            if not re.match(r'^\S*\s+dw\s', x) and names: break
            if re.match(r'^\S*\s+dw\s', x):
                names += [w.strip() for w in re.sub(r';.*', '', x.split('dw', 1)[1]).split(',')]
        h = []
        for lo_, hi_ in ((-6, 8), (-4, 8), (-6, 5), (-3, 5), (-8, 5), (0, 10), (0, 14)):   # the first window found once
            pat = b''.join(b'.' if (a + x in rel or 3 <= x < 5) else re.escape(img[a + x:a + x + 1]) for x in range(lo_, hi_))
            h = [y.start() - lo_ for y in re.finditer(pat, t, re.S)]
            if len(h) == 1: break
        if len(h) != 1: continue
        tx = tb + struct.unpack_from('<H', t, h[0] + 3)[0] - struct.unpack_from('<H', img, a + 3)[0]
        out.append((tx, tx + 2 * len(names), names))
    return out
import struct
for _lo, _hi, _nm in _tlink_tables():
    if any(lo <= _lo < hi for lo, hi in CODEDATA): continue
    CODEDATA.append((_lo, _hi))
    _tg = [struct.unpack_from('<H', libscan.load_image(EXE), _lo + 2 * k)[0] for k in range(len(_nm))]
    ENTRIES += _tg
    for _a, _n in zip(_tg, _nm):
        if _a not in NAMES and _n not in set(NAMES.values()) and not re.match(r'L[0-9A-F]{5}$', _n):
            NAMES[_a] = _n
ENTRIES = [a for a in ENTRIES if not _cd(a)]
# (and no routine starts on zeros: such a match lies in the image's zero-filled tail)
_zimg = libscan.load_image(EXE)
ENTRIES = [a for a in ENTRIES if _zimg[a:a + 4] != b'\0\0\0\0']
for _a in [a for a in NAMES if _zimg[a:a + 4] == b'\0\0\0\0' and a < _isz]:
    del NAMES[_a]
# the segments from Y0FCF0 on hold tlink's data (TLDATA, the stack, the FAR_DATA segments, _DATA,
# the BSS): all data; and __OVRGROUP, from tlink's map, names no routine
CODEDATA.append((0xFCF0, _isz))
ENTRIES = [a for a in ENTRIES if not _cd(a)]
for _a in [a for a, n in NAMES.items() if _cd(a) or n == '__OVRGROUP']:
    del NAMES[_a]
ENTRIES = [a for a in ENTRIES if a != 0xF68D or NAMES.get(a)]
# tlink's PUT_INLINE writes the counted string that follows the call
INLINE = [a for a, n in NAMES.items() if n == 'PUT_INLINE']

# and every other data block of tlink's core whose neighbours place it: the ten bytes of code
# just before it and just after it found here exactly once, the same distance apart
def _tlink_between():
    src = open(os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM'), encoding='latin1').read().split('\n')
    marks = []
    for l in src:
        m = re.search(r';@([0-9A-F]{5})\s*$', l)
        if m: marks.append((int(m.group(1), 16), bool(re.match(r'^\S*\s+d[bwd]\s', l, re.I))))
    img, rel = matchstarts.image_and_relocs(os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'))
    t = libscan.load_image(EXE)[:_isz]
    def place(a, n=10):
        pat = b''.join(b'.' if a + x in rel else re.escape(img[a + x:a + x + 1]) for x in range(n))
        h = [y.start() for y in re.finditer(pat, t, re.S)]
        return h[0] if len(h) == 1 else None
    out = []; k = 0
    while k < len(marks):
        if not marks[k][1] or k == 0: k += 1; continue
        j = k
        while j < len(marks) and marks[j][1]: j += 1
        if j == len(marks): break
        lo, hi = marks[k][0], marks[j][0]; k = j
        pp, qq = place(lo - 10), place(hi)        # the ten bytes before it, and after it
        if pp is not None and qq is not None and qq - pp == hi - lo + 10:
            out.append((pp + 10, qq))
    return out
for _r in _tlink_between():
    if not any(lo <= _r[0] < hi for lo, hi in CODEDATA): CODEDATA.append(_r)
ENTRIES = [a for a in ENTRIES if not _cd(a)]
for _a in [a for a in NAMES if _cd(a)]:
    del NAMES[_a]
# tlink's named labels and their comments, between matched starts at the same distance or by the
# shape of their code (numbers masked)
_tsrc = [os.path.join(R, '..', 'tlink', 'src', 'core', 'TLINK.ASM')]
_texe = os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE')
_timg = libscan.load_image(EXE)[:_isz]
_cy = matchstarts.carry(_tsrc, _texe, _timg)
for _a, _v in matchstarts.carry_by_shape(_tsrc, _texe, _timg, os.path.join(R, 'build', 'gen', 'tlinkx_shapes.json')).items():
    _cy.setdefault(_a, _v)
COMMENTS = dict(globals().get('COMMENTS', {}))
for _a, (_nm, _cm) in sorted(_cy.items()):
    if _cd(_a): continue
    ENTRIES.append(_a)
    if _a not in NAMES and _nm not in set(NAMES.values()):
        NAMES[_a] = _nm
    if _cm and NAMES.get(_a) == _nm:
        COMMENTS.setdefault(_a, _cm)

# its C parts (the demangler, the library) have BCC's switch tables
SWITCHES = True

# and every function of tlink's C parts (the heap, the library, statics too), from its targets
# (org: the image address), by the shape of their code
import glob as _glob
_tn = {}
for _f in sorted(_glob.glob(os.path.join(R, '..', 'tlink', 'targets', '*.tsv'))):
    _L = open(_f).read().split('\n')
    _m = re.search(r'org (0x[0-9A-Fa-f]+)', _L[0])
    for _l in _L[1:]:
        _p = _l.split('\t')
        if _m and len(_p) >= 4 and _p[0].isidentifier() and len(_p[0]) <= 32:
            _tn.setdefault(int(_m.group(1), 16) + int(_p[2], 16), _p[0])
for _a, (_nm, _c) in matchstarts.carry_names_by_shape(_tn, os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'),
                                                      libscan.load_image(EXE)[:_isz],
                                                      os.path.join(R, 'build', 'gen', 'tlinkx_targets_shapes.json')).items():
    if _cd(_a): continue
    ENTRIES.append(_a)
    if _nm not in set(NAMES.values()):
        NAMES[_a] = _nm

# (and, for those not matched, shorter shapes of 6 instructions)
for _a, (_nm, _c) in matchstarts.carry_names_by_shape(_tn, os.path.join(R, '..', '..', 'toolchains', 'BC20', 'BIN', 'TLINK.EXE'),
                                                      libscan.load_image(EXE)[:_isz],
                                                      os.path.join(R, 'build', 'gen', 'tlinkx_targets_shapes6.json'), n=6).items():
    if _cd(_a) or _a in NAMES or _nm in set(NAMES.values()): continue
    ENTRIES.append(_a); NAMES[_a] = _nm

for _l in open(os.path.join(SPEC_DIR, 'tlinkx_ovy_names.tsv')):
    _p = _l.rstrip('\n').split('\t')
    if len(_p) < 2 or _p[0].startswith('#'): continue
    _a = int(_p[0], 16)
    if _p[2:3] != ['data']: ENTRIES.append(_a)
    elif len(_p) > 3: CODEDATA.append((_a, int(_p[3], 16)))   # (data with its end)
    for _k in [k for k, v in NAMES.items() if v == _p[1] and k != _a]: del NAMES[_k]
    NAMES[_a] = _p[1]
ENTRIES = [a for a in ENTRIES if not _cd(a)]

# tlink's core (the header and the code to 0BDA0h) runs with CS at the image's start: its cs:
# tables and variables are at their image addresses (the option table at 8DFh, DATA_SEGMENT at
# 10h). The C parts after it, to 0FCF0h, are cut into pieces whose near jumps cross from one to
# the next, so they share a CS too: all of it is one group. (The C parts' CS base is not known:
# their descriptors overlap and the heap's cs: words fit none of them, so their cs: words are
# written as numbers.)
# The pieces from 0BDA0h are byte-aligned modules whose descriptors start at the paragraph below
# (instructions run across their starts): one segment here.
_m = [x for x in SEGS if x[3] == 'code' and 0xBDA0 <= x[1] and x[2] <= 0xFCF0]
SEGS = [x for x in SEGS if x not in _m[1:]]
SEGS[SEGS.index(_m[0])] = (_m[0][0], 0xBDA0, 0xFCF0) + tuple(_m[0][3:])
# (and the header's piece is one with the core's: a call runs across 100h)
_h = [x for x in SEGS if x[0] in ('Y00000', 'Y00100')]
SEGS = [x for x in SEGS if x[0] != 'Y00100']
SEGS[SEGS.index(_h[0])] = (_h[0][0], _h[0][1], _h[1][2]) + tuple(_h[0][3:])
CSGROUP = ('CGROUP', ['Y00000', 'Y0BDA0'])
CS_UNKNOWN = ['Y0BDA0']
HEAD += '\nCGROUP\tgroup\t' + ', '.join(CSGROUP[1])

# address labels inside named routines are named after them (exegen DERIVED_NAMES)
DERIVED_NAMES = True

# near branches into the next segment: grouped, or written relative to $ (exegen BRANCH_GROUPS)
BRANCH_GROUPS = True
