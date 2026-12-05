# BCCX.OVY: the spec for ../../../tools/genloop.py. 17 modules of 12 segments (one file is too
# big for TASM); traced from the routines found by matching bcc's functions (bccx_entries.json),
# with their names; the overlay block as below.
import os, re
PROG, ENTRY_FILE = 'BCCX', 'bccx_entries.json'
exec(open(os.path.join(SPEC_DIR, 'ovy_common.py')).read())
_names = [s[0] for s in SEGS]
MODULES = [('M%02d.ASM' % (k // 12), _names[k:k + 12]) for k in range(0, len(_names), 12)]
# less bcc's data: the names its symbol list puts in a data segment (flags 0 or 4 in its
# segment table), and __OVRGROUP
import csv as _csv
_rows = sorted(((int(r['segment'], 16), r['flags']) for r in _csv.DictReader(open(os.path.join(R, '..', 'bcc', 'original-exeinfo.csv')))))
def _isdata(p):
    f = None
    for s_, fl in _rows:
        if s_ <= p: f = fl
    return f in ('0', '4')
_dnames = {'__OVRGROUP'}
for _l in open(os.path.join(R, '..', 'bcc', 'symbols.tsv')):
    _p = _l.rstrip('\n').split('\t')
    if len(_p) >= 2 and re.match(r'[0-9A-F]{4}:[0-9A-F]{4}$', _p[1]) and _isdata(int(_p[1][:4], 16)):
        _dnames.add(_p[0])
# and the tables bcc's assembler sources keep among their code (`NAME label byte`, `NAME db ...`)
import glob as _gl
for _f in _gl.glob(os.path.join(R, '..', 'bcc', 'src', '**', '*.ASM'), recursive=True):
    _dnames |= set(re.findall(r'^([A-Za-z_?$@][\w?$@]*)\s+(?:label\s+(?:byte|word|dword)|d[bwd])\b',
                              open(_f, encoding='latin1').read(), re.M | re.I))
_e = {a: n for a, n in _e.items() if n not in _dnames}
ENTRIES = sorted(_e)
NAMES = {}
_seen = set()
for _a, _n in sorted(_e.items()):
    if _n.isidentifier() and _n not in _seen and len(_n) <= 32:
        NAMES[_a] = _n; _seen.add(_n)
TAIL = '\tend'

# The overlay block is BCC.EXE's, rebound (same size, same layout): its overlays come from bcc's
# target tables, one code segment each, traced from bcc's overlay functions with their names.
# Overlay 095 (C71MSG, the compiler's messages) holds no code. Between overlays: data.
import glob
_FB = 0x18CE0                     # BCC.EXE's overlay block starts here in its file
_ov = {}; _oe = {}
for _f in sorted(glob.glob(os.path.join(R, '..', 'bcc', 'targets', 'ovr*.tsv'))):
    _L = open(_f).read().split('\n')
    _m = re.search(r'segment (\S+) base (0x[0-9A-Fa-f]+) size (0x[0-9A-Fa-f]+)', _L[0])
    _k = re.match(r'ovr(\d{3})', _m.group(1)).group(1)
    _s = _isz + int(_m.group(2), 16) - _FB; _e2 = _s + int(_m.group(3), 16)
    _a, _b = _ov.get(_k, (_s, _e2)); _ov[_k] = (min(_a, _s), max(_b, _e2))
    for _l in _L[1:]:
        _p = _l.split('\t')
        if len(_p) >= 4:
            _oe[_s + int(_p[2], 16)] = (_p[0], _k)
_end = max(s[2] for s in SEGS)
SEGS = [s for s in SEGS if s[1] < _isz]
_p = _isz
for _k, (_a, _b) in sorted(_ov.items(), key=lambda x: x[1]):
    if _a > _p:
        SEGS.append(('G%05X' % _p, _p, _a, 'data', "segment byte public 'CODE'", _p >> 4))
    _code = any(k == _k for n, k in _oe.values())
    SEGS.append(('O%s' % _k, _a, _b, 'code' if _code else 'data', "segment para public 'CODE'", _a >> 4))
    _p = _b
if _p < _end:
    SEGS.append(('G%05X' % _p, _p, _end, 'data', "segment byte public 'CODE'", _p >> 4))
SEGS = [(n, lo, hi, k, d.replace("'OVRDATA'", "'CODE'"), f) for n, lo, hi, k, d, f in SEGS]
# the resident code's pieces start at paragraphs, but bcc's modules are byte-aligned: each piece's
# real start (past the instruction the module before ends with) comes from the generator
# (BYTE_MODULES), and each piece is a byte-aligned segment alone in a group, which runs with CS at
# its paragraph as the extender's descriptor does
BYTE_MODULES = os.path.join(R, 'build', 'gen', 'bccx_ovy_starts.json')
_bmj = json.load(open(BYTE_MODULES)) if os.path.exists(BYTE_MODULES) else {}
_st = {int(k, 16): int(v, 16) for k, v in _bmj.items() if k != 'merge'}
SEGGROUP = {}
_y = [k for k, x in enumerate(SEGS) if x[0].startswith('Y') and x[3] == 'code']
for _k in _y:
    n, lo, hi, kd, d, f = SEGS[_k]
    lo2 = _st.get(f * 16, lo)
    hi2 = _st.get(hi, hi) if _k + 1 in _y else hi
    SEGS[_k] = (n, lo2, hi2, kd, "segment byte public 'CODE'", f)
    SEGGROUP[n] = 'C' + n[1:]
# pieces a near jump or call crosses between run with the first one's CS: one segment (with all
# the pieces between them)
_rng = sorted((a, b) for a, b in _bmj.get('merge', []))
_spans = []
for _a, _b in _rng:
    if _spans and _a <= _spans[-1][1]: _spans[-1][1] = max(_spans[-1][1], _b)
    else: _spans.append([_a, _b])
for _a, _b in _spans:
    _ks = [k for k in _y if SEGS[k] is not None and _a <= SEGS[k][5] * 16 <= _b and SEGS[k][0] in SEGGROUP]
    if len(_ks) < 2: continue
    _f = SEGS[_ks[0]]
    SEGS[_ks[0]] = (_f[0], _f[1], SEGS[_ks[-1]][2]) + tuple(_f[3:])
    for _k in _ks[1:]: SEGGROUP.pop(SEGS[_k][0]); SEGS[_k] = None
SEGS = [x for x in SEGS if x is not None]
SEGNAME = {s[5]: s[0] for s in SEGS}
_names = [s[0] for s in SEGS]
MODULES = [('M%02d.ASM' % (k // 12), _names[k:k + 12]) for k in range(0, len(_names), 12)]
ENTRIES += sorted(_oe)
for _a, (_n, _k) in sorted(_oe.items()):
    if _n.isidentifier() and len(_n) <= 32:
        if _n in _seen: _n = '%s_O%s' % (_n, _k)       # the same name in another overlay
        if _n not in _seen:
            NAMES[_a] = _n; _seen.add(_n)

# follow BCC's switch tables (../../../tools/exegen.py: SWITCHES)
SWITCHES = True

# and the prologues (push bp; mov bp, sp) found in the raw stretches an earlier draft left:
# functions reached only through pointers (from ../../../tools/rawstarts.py and a byte search).
# A few near A328h and B3B9h are left out: exegen counts a segment start as a local-label
# scope, TASM does not, and their @@ labels would clash.
ENTRIES += json.load(open(os.path.join(SPEC_DIR, 'bccx_raw.json')))

# the overlay stubs: `int 3Fh`, then for the overlay manager the routine's offset in its overlay
# (a word) and a zero byte: data, not instructions
INT_DATA = {0x3F: (2, 1)}

# Y0E290 to G181A0 is bcc's DGROUP (its strings, variables and BSS): data. And no routine starts
# on zeros (such a match lies in zero-filled data).
CODEDATA = [(0xE290, 0x181A0)]
_zimg = libscan.load_image(EXE)
ENTRIES = [a for a in ENTRIES if not 0xE290 <= a < 0x181A0 and _zimg[a:a + 4] != b'\0\0\0\0']
for _a in [a for a in NAMES if 0xE290 <= a < 0x181A0 or _zimg[a:a + 4] == b'\0\0\0\0']:
    del NAMES[_a]

# and bcc's names (its symbol list) by the shape of their code, for the functions not matched
import matchstarts as _ms
_bnames = {}
for _l in open(os.path.join(R, '..', 'bcc', 'symbols.tsv')):
    _p = _l.rstrip('\n').split('\t')
    if len(_p) >= 2 and re.match(r'[0-9A-F]{4}:[0-9A-F]{4}$', _p[1]) and _p[0].isidentifier() and len(_p[0]) <= 32 \
            and not _isdata(int(_p[1][:4], 16)) and _p[0] not in _dnames:
        _bnames[int(_p[1][:4], 16) * 16 + int(_p[1][5:], 16)] = _p[0]
# (every function of bcc's resident code, statics too, from its targets: file offsets past the
# 1000h-byte header)
for _f in sorted(glob.glob(os.path.join(R, '..', 'bcc', 'targets', 'CODE_*.tsv'))):
    _L = open(_f).read().split('\n')
    _m = re.search(r'base (0x[0-9A-Fa-f]+)', _L[0])
    for _l in _L[1:]:
        _p = _l.split('\t')
        if len(_p) >= 4 and _p[0].isidentifier() and len(_p[0]) <= 32 and _p[0] not in _dnames:
            _bnames.setdefault(int(_m.group(1), 16) - 0x1000 + int(_p[2], 16), _p[0])
_bimg = libscan.load_image(EXE)
for _a, (_nm, _c) in _ms.carry_names_by_shape(_bnames, os.path.join(TC, 'BC20', 'BIN', 'BCC.EXE'), _bimg[:_isz],
                                               os.path.join(R, 'build', 'gen', 'bccx_shapes.json')).items():
    if 0xE290 <= _a < 0x181A0: continue
    ENTRIES.append(_a)
    if _a not in NAMES and _nm not in set(NAMES.values()):
        NAMES[_a] = _nm

# and the heap library's names from tlink's link map (tlink links the same heap sources, statics
# made public), by shape
_tmap = os.path.join(R, '..', 'tlink', 'build', 'link', 'out', 'TLINK.MAP')
if os.path.exists(_tmap):
    _txt = open(_tmap).read()
    _tn = {int(a, 16) * 16 + int(b, 16): n for a, b, n in
           re.findall(r'^\s*([0-9A-F]{4}):([0-9A-F]{4})\s+(\S+)', _txt[_txt.index('Publics by Value'):], re.M)
           if n.isidentifier() and len(n) <= 32}
    for _a, (_nm, _c) in _ms.carry_names_by_shape(_tn, os.path.join(TC, 'BC20', 'BIN', 'TLINK.EXE'), _bimg[:_isz],
                                                   os.path.join(R, 'build', 'gen', 'bccx_tlink_shapes.json')).items():
        if 0xE290 <= _a < 0x181A0: continue
        ENTRIES.append(_a)
        if _a not in NAMES and _nm not in set(NAMES.values()):
            NAMES[_a] = _nm

COMMENTS = dict(globals().get('COMMENTS', {}))
# and the protected-mode runtime and heap it shares with TLINKX.OVY: that draft's names, by shape
_tx = os.path.join(R, 'build', 'gen', 'tlinkx_ovy.exe')
if os.path.exists(_tx):
    for _a, (_nm, _cm) in _ms.carry_by_shape([os.path.join(R, 'src', 'ovy', 'tlinkx', 'TLINKX.ASM')], _tx, _bimg[:_isz],
                                             os.path.join(R, 'build', 'gen', 'bccx_tlinkx_shapes.json')).items():
        if 0xE290 <= _a < 0x181A0 or re.match(r'(PM_|start)', _nm): continue
        ENTRIES.append(_a)
        if _a not in NAMES and _nm not in set(NAMES.values()):
            NAMES[_a] = _nm
            if _cm: COMMENTS[_a] = _cm

# (the heap's cs: words, whose CS base is not known, land inside other routines: written as
# numbers when they land on an instruction or outside the segment)
CS_CODE_NUMBERS = True
# and the routines no match finds, chosen by hand (bccx_ovy_names.tsv)
for _l in open(os.path.join(SPEC_DIR, 'bccx_ovy_names.tsv')):
    _p = _l.rstrip('\n').split('\t')
    if len(_p) < 2 or _p[0].startswith('#'): continue
    _a = int(_p[0], 16)
    for _k in [k for k, v in NAMES.items() if v == _p[1] and k != _a]: del NAMES[_k]
    if _p[2:3] == ['data']: CODEDATA.append((_a, int(_p[3], 16)))   # (data, with its end)
    else: ENTRIES.append(_a)
    NAMES[_a] = _p[1]
ENTRIES = [a for a in ENTRIES if not any(lo <= a < hi for lo, hi in CODEDATA)]

# address labels inside named routines are named after them (exegen DERIVED_NAMES)
DERIVED_NAMES = True
