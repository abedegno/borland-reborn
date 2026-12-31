"""Assemble an assembler source that only TD286.EXE has (src/ here), put its code where the program has it, apply every
fixup as the link and the binder of the protected-mode image did, and compare every byte with TD286.EXE.

    ../../.venv/bin/python tools/asm286.py [-n] src/FILE.ASM ...

A source names its segment in its first lines, `; td286: segNNN`, and may name switches for the assembler in a line
`; td286 opts: ...` (/ml when there is none). Its one code segment is the whole segment of the program, or the part of it
that a line `; td286 part: XXXX-YYYY` names (a module of the library's segment). The image has no relocations: a far
address holds a selector, k * 16 + 15 for the code of segment k, and DGROUP's for near data. A source with data says where
in DGROUP each of its segments lies, in a line `; td286 data: _DATA=0000 _BSS~85A6`: with `=` the bytes are compared too,
with `~` the place is only used for the addresses (a COMMON segment that another module fills, or one without bytes).
A segment of DGROUP that an instruction loads by itself has a selector of its own, named in `; td286 selectors:
_CRTSEG=0CFF`. A name of another module is looked up in symbols.tsv; one that is not there is read from the program where
it is first used, every other use must agree, and it is listed as `taken from the program`: one use proves nothing about
it. -n prints the public names with their addresses as lines for symbols.tsv; the tables are not written. At the end it
says how much of each segment the sources that were named cover. Turbo Assembler 1.01 assembles, the one of Turbo C 2.01's time, in one DOS box; a line
`; td286 assembler: 2.51` takes Borland C++ 2.0's instead.
Exit status 0 when all agree."""
import difflib, os, re, shutil, struct, subprocess, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TD = os.path.join(R, '..', 'td')
TOP = os.path.abspath(os.path.join(R, '..', '..'))
sys.path[:0] = [os.path.join(TD, 'tools'), os.path.join(TOP, 'exhume', 'tools')]
import image
from fixups import fixups, target_name
from iced_x86 import Decoder, Formatter, FormatterSyntax

OPTIONS = '/ml'
# real286.py sets these three for the part of the file that runs in real mode: the word of a source's lines, the pattern of a
# segment's name, and the table of names
WORD, TARGET, TABLE = 'td286', r'seg\d{3}', 'symbols.tsv'
NEAR = False                                    # the linker of Borland C++ 3.0, which check() then does as well
HOME = R                                        # where that table is; check286.py --bc30 has its own
ASSEMBLERS = {'1.01': os.path.join(TOP, 'toolchains', 'TASM101', 'BIN', 'TASM.EXE'),
              '2.51': os.path.join(TOP, 'toolchains', 'BC20', 'BIN', 'TASM.EXE')}


def directive(path, word, default=None):
    """what a line `; WORD: ...' in the head of a source says"""
    m = re.search(r'^(?:; |/\* )%s: *(.*?) *(?:\*/)?\r?$' % re.escape(word), open(path, encoding='latin1').read(4000), re.M)
    if not m and re.search(' bc30 (opts|assembler)$', word): return directive(path, word.replace(' bc30', ''), default)     # as for 2.0
    return m[1] if m else default


def assemble(path, out):
    """OUT/NAME.OBJ of a source, and what the assembler said"""
    stem = os.path.basename(path)[:-4].upper()
    shutil.rmtree(out, ignore_errors=True)
    os.makedirs(os.path.join(out, 'in'))
    # the tools of DOS want lines that end with CR and LF
    copy = os.path.join(out, 'in', stem + '.ASM')
    open(copy, 'wb').write(open(path, 'rb').read().replace(b'\r', b'').replace(b'\n', b'\r\n'))
    c = ['node', os.path.join(TOP, 'exhume', 'tools', 'dosrun.mjs'), os.path.join(out, 'box'), '-t', '300',
         '--stage', ASSEMBLERS[directive(path, WORD + ' assembler', '1.01')],
         '-f', '%s=%s.ASM' % (copy, stem), '-c', 'TASM %s %s.ASM > %s.LOG' % (directive(path, WORD + ' opts', OPTIONS), stem, stem),
         '-O', stem + '.OBJ', '-O', stem + '.LOG']
    r = subprocess.run(c, capture_output=True, text=True)
    log = os.path.join(out, 'box', stem + '.LOG')
    said = open(log, encoding='latin1').read() if os.path.exists(log) else r.stdout + r.stderr
    made = os.path.join(out, 'box', stem + '.OBJ')
    return (made if os.path.exists(made) else None), said


def text(code, ip):
    """[(address, instruction)]; a jump or call without its target, which the bytes around it decide"""
    F, out, p = Formatter(FormatterSyntax.MASM), [], 0
    while p < len(code):
        i = Decoder(16, bytes(code[p:p + 16]), ip=ip + p).decode()
        t = F.format(i); out.append((ip + p, t.split()[0] if t[0] == 'j' or t[:4] in ('call', 'loop') else t)); p += max(i.len, 1)
    return out


def known_names():
    """{name: (selector, offset)} of symbols.tsv"""
    out = {}
    for l in open(os.path.join(HOME, TABLE)).read().splitlines():
        if l and l[0] != '#':
            n, a = l.split('\t')[:2]
            out[n] = a
    return out


def pairs(path, word, sign='=~'):
    """{name: (number, sign)} of a line `; WORD: NAME=XXXX NAME~XXXX'"""
    return {m[1]: (int(m[3], 16), m[2]) for m in re.finditer(r'(\S+?)([%s])([0-9A-Fa-f]+)' % sign, directive(path, word, ''))}


def check(path, im, show_names=False, out=None):
    """0 when every byte of the source's code, and of the data that it says it has, is the program's"""
    target = directive(path, WORD)
    if not target or not re.fullmatch(TARGET, target):
        print('PROBLEM %s has no line `; td286: segNNN`' % path)
        return 1
    seg = im.segs[im.index(target)]
    part = directive(path, WORD + ' part')
    first, last = (int(x, 16) for x in part.split('-')) if part else (seg.start, seg.start + len(seg.code))
    places, selectors = pairs(path, WORD + ' data'), pairs(path, WORD + ' selectors', '=')
    made, said = assemble(path, out or os.path.join(HOME, 'build', 'asm286', os.path.basename(path)[:-4].upper()))
    problems = [l for l in said.splitlines() if re.search(r'\*\*?(Error|Warning|Fatal)', l)]
    if not made or problems:
        print('PROBLEM %s: not assembled\n%s' % (path, said))
        return 1
    o = fixups(open(made, 'rb').read())
    code = [i for i, s in enumerate(o['segs']) if s and s[2] and s[1].upper().endswith('CODE')]
    other = [s[0] for i, s in enumerate(o['segs']) if s and s[2] and i not in code and s[0] not in places
             and s[1] != 'STACK']                                  # it is only in the header, which link.py compares
    if len(code) != 1 or other:
        print('PROBLEM %s: one code segment, and data only where a line `td286 data` places it; it has %s' % (path, [o['segs'][i][0] for i in code] + other))
        return 1
    own, DS, known, bad, taken, sites = code[0], im.dgroup.para, known_names(), 0, {}, set()
    data = {i: bytearray(d) for i, d in o['data'].items()}
    name = lambda i: o['segs'][i][0]
    # where a segment's first byte is: (selector, offset)
    start = lambda i: (seg.para, first) if i == own else (DS, places[name(i)][0]) if name(i) in places else None
    # the program's bytes where a segment lies
    theirs = lambda i: seg.code[first - seg.start:last - seg.start] if i == own else im.dgroup.code[places[name(i)][0]:places[name(i)][0] + len(data[i])]

    def place(f):
        """(selector, offset) of what a fixup names"""
        m, i = f['target']
        if m == 0:
            return start(i)
        if m == 1:
            return (DS, 0) if o['groups'][i][0] == 'DGROUP' else None
        n = o['ext'][i]
        if n in o['pubs'] and o['pubs'][n][0]:
            t = start(o['pubs'][n][0])
            return t and (t[0], t[1] + o['pubs'][n][1])
        if n in known:
            p, q = known[n].split(':')[:2]
            return DS if p == 'DS' else int(p, 16), int(q, 16)
        if n not in taken:                                      # from the program, where it is first used
            their, at = theirs(f['seg']), f['off']
            if NEAR and f['loc'] == 3 and f['seg'] == own and at and bytes(their[at - 1:at + 2]) in (b'\x90\x0E\xE8', b'\x90\x90\xE9'):
                q, p = (struct.unpack_from('<H', their, at + 2)[0] + first + at + 4) & 0xFFFF, seg.para
            elif f['loc'] == 3:
                q, p = struct.unpack_from('<2H', their, at)
            elif f['loc'] in (1, 5) and f['rel']:
                q, p = struct.unpack_from('<H', their, at)[0], DS
            else:
                return None
            taken[n] = (p, (q - f['disp'] - struct.unpack_from('<H', data[f['seg']], at)[0]) & 0xFFFF)
        return taken[n]

    def frame(f):
        """what an offset is counted from: 0, but in a data segment that is addressed by itself the paragraph where it begins"""
        m, i = f['frame']
        if m == 5:
            m, i = f['target']
        return places[name(i)][0] & ~15 if m == 0 and i != own and name(i) in places else 0

    for f in o['fixups']:
        b, at, t = data[f['seg']], f['off'], place(f)
        if t is None or start(f['seg']) is None:
            print('no address for', target_name(o, f['target'])); bad += 1; continue
        if f['loc'] in (1, 3, 5):                               # an offset
            v = struct.unpack_from('<H', b, at)[0] + f['disp'] + t[1] - frame(f)
            if not f['rel']:                                    # relative to the instruction: the same segment only
                if t[0] != start(f['seg'])[0]:
                    print('a near call out of the segment at %04X' % (start(f['seg'])[1] + at)); bad += 1
                v -= start(f['seg'])[1] + at + 2
            struct.pack_into('<H', b, at, v & 0xFFFF)
        if f['loc'] == 3 and NEAR and f['seg'] == own and t[0] == seg.para and at and b[at - 1] in (0x9A, 0xEA):
            # TLINK of Borland C++ 3.0 makes a far call or jump inside a segment near
            b[at - 1:at + 2] = b'\x90\x0E\xE8' if b[at - 1] == 0x9A else b'\x90\x90\xE9'
            struct.pack_into('<H', b, at + 2, (t[1] + struct.unpack_from('<H', o['data'][own], at)[0] + f['disp'] - first - at - 4) & 0xFFFF)
            continue
        if f['loc'] in (2, 3):                                  # a segment: its selector
            p = at + (2 if f['loc'] == 3 else 0)
            m, i = f['target']
            selector = selectors[name(i)][0] if m == 0 and name(i) in selectors else t[0]
            struct.pack_into('<H', b, p, (struct.unpack_from('<H', b, p)[0] + selector) & 0xFFFF)
            if f['seg'] == own: sites.add(first + p)
        elif f['loc'] not in (1, 5):
            print('fixup kind', f['loc']); bad += 1
    for i in [own] + [i for i in data if i != own and o['segs'][i] and len(data[i]) and places.get(name(i), (0, '~'))[1] == '=']:
        want, got, at = bytes(theirs(i)), bytes(data[i]), start(i)
        n = sum(x != y for x, y in zip(want, got)) + abs(len(want) - len(got))
        print('%-12s %-8s %04X:%04X %5d bytes (the program: %d)  %s' % (os.path.basename(path), target if i == own else name(i), at[0], at[1], len(got),
                                                                        len(want), 'equal' if not n else '%d bytes DIFFER' % n))
        if not n:
            continue
        bad += 1
        if i != own:
            print('   ', ['%04X: %02X, not %02X' % (at[1] + k, want[k], got[k]) for k in range(min(len(want), len(got))) if want[k] != got[k]][:16])
            continue
        x, y = text(want, at[1]), text(got, at[1])
        sm = difflib.SequenceMatcher(None, [t for _, t in x], [t for _, t in y], autojunk=False)
        for tag, i1, i2, j1, j2 in sm.get_opcodes():
            if tag != 'equal':
                print('\n'.join(['    - %04X %s' % z for z in x[i1:i2][:12]] + ['    + %04X %s' % z for z in y[j1:j2][:12]]))
        if x == y:                                              # the same instructions: data, or a number in one
            print('   ', ['%04X: %02X, not %02X' % (at[1] + k, want[k], got[k]) for k in range(min(len(want), len(got))) if want[k] != got[k]][:16])
    if hasattr(im, 'relocations'):                              # a real-mode program: the places that DOS changes when it loads it
        want = im.relocations(seg, first, last)
        if want != sites:
            print('PROBLEM relocations: the program has %s, the source %s' % (sorted('%04X' % x for x in want - sites), sorted('%04X' % x for x in sites - want))); bad += 1
    spot = lambda t: 'DS:%04X' % t[1] if t[0] == DS else '%04X:%04X' % t
    names = {n: spot((start(s)[0], start(s)[1] + off)) for n, (s, off) in o['pubs'].items() if s and start(s)}
    for n, a in sorted(names.items()):
        if n in known and known[n] != a:
            print('PROBLEM %s: symbols.tsv has %s, this file gives %s' % (n, known[n], a)); bad += 1
    for n, t in sorted(taken.items()):
        print('taken from the program: %s\t%s' % (n, spot(t)))
    if show_names:
        for n, a in sorted(names.items(), key=lambda x: x[1]):
            print('%s\t%s\tprovisional' % (n, a))
    return int(bool(bad))


def code_size(path, im):
    """bytes of code that the source answers for"""
    part = directive(path, WORD + ' part')
    if part:
        return int(part.split('-')[1], 16) - int(part.split('-')[0], 16)
    return len(im.segs[im.index(directive(path, WORD))].code)


def cover(paths, im):
    """says, for each segment that the sources name, how much of it their parts cover; 1 when two parts overlap"""
    parts, bad = {}, 0
    for p in paths:
        seg = im.segs[im.index(directive(p, WORD))]
        part = directive(p, WORD + ' part')
        first, last = (int(x, 16) for x in part.split('-')) if part else (seg.start, seg.start + len(seg.code))
        parts.setdefault(seg.index, []).append((first, last, os.path.basename(p)))
    for k, some in sorted(parts.items()):
        seg, at, gaps = im.segs[k], im.segs[k].start, []
        for first, last, name in sorted(some):
            if first < at:
                print('PROBLEM %s begins at %04X, inside the part before it' % (name, first)); bad = 1
            if first > at:
                gaps.append('%04X-%04X' % (at, first))
            at = max(at, last)
        if at < seg.start + len(seg.code):
            gaps.append('%04X-%04X' % (at, seg.start + len(seg.code)))
        print('seg%03d: %d sources, %d of %d bytes%s' % (k, len(some), sum(l - f for f, l, _ in some), len(seg.code),
                                                       '; not covered: ' + ' '.join(gaps) if gaps else ', the whole segment'))
    return bad


if __name__ == '__main__':
    a = sys.argv[1:]
    show = '-n' in a
    im = image.Image(image.PROGRAMS['td286'])
    paths = [os.path.abspath(p) for p in a if p != '-n']
    sys.exit(max([check(p, im, show) for p in paths] + [cover(paths, im)] if paths else [1]))
