"""Compare the code of BCINST's units with the original, one unit at a time.

    ../../.venv/bin/python tools/check.py [-v] [tc101 | tc100] [UNIT ...]

tc101 and tc100 compare with TCINST.EXE of Turbo C++ 1.01 and 1.00 instead of Borland C++ 2.0's BCINST.EXE.

Links the units named (all of UNITS without a name) into a small program that takes the address of every
routine in their interfaces, because Turbo Pascal leaves out what nothing uses. Each unit's code segment is
then compared with the original's instruction by instruction:
- everything but addresses must be the same;
- each address of a variable, constant or routine must stand for one address of the original, always the same.
tools/build.py compares the whole program, addresses and data included."""
import difflib, os, re, struct, sys

HERE = os.path.dirname(os.path.abspath(__file__))
R = os.path.dirname(HERE)
sys.path[:0] = [HERE, os.path.join(R, '..', 'tdmem', 'tools')]
import tpbuild
from tpbuild import padlib, TOOLCHAINS
from iced_x86 import Decoder, Formatter, FormatterSyntax, FlowControl, OpKind, Register

NAMES = ('COLORMNU', 'MODEMENU', 'EDITCMDS', 'CONFIG', 'KEYTABLE', 'MENUS', 'INPUT', 'MENUWIN', 'CONSOLE', 'VIDEO',
         'FASTWR')
# the original, what is defined, and the segment of each unit
VERSIONS = {
    'bc20': (('BC20', 'IDE', 'BCINST.EXE'), '',
             (0x4C1, 0x543, 0x58D, 0x7F6, 0x9BF, 0xB31, 0xD02, 0xD4C, 0xDF5, 0xED0, 0xEFF)),
    'tc101': (('TC101', 'BIN', 'TCINST.EXE'), '/DTC101',
              (0x458, 0x4DA, 0x524, 0x76B, 0x907, 0xA74, 0xC5C, 0xCA6, 0xD4F, 0xE2A, 0xE59)),
    'tc100': (('TC100', 'BIN', 'TCINST.EXE'), '/DTC101 /DTC100',
              (0x458, 0x4DA, 0x524, 0x779, 0x915, 0xA82, 0xC6A, 0xCB4, 0xD5D, 0xE38, 0xE67)),
}
FMT = Formatter(FormatterSyntax.MASM)


class Exe:
    def __init__(self, path):
        e = open(path, 'rb').read()
        h = struct.unpack_from('<14H', e)
        self.image, self.relocs = e[h[4] * 16:], set()
        for i in range(h[3]):
            o, s = struct.unpack_from('<HH', e, h[12] + 4 * i)
            self.relocs.add(s * 16 + o)
        self.segments = sorted({self.word(a) for a in self.relocs} | {0})
        self.data = self.segments[-1]

    def word(self, a):
        return self.image[a] | self.image[a + 1] << 8

    def code(self, seg, end):
        """[(offset, text with addresses taken out, [addresses])] of one segment"""
        base, size = seg * 16, (end - seg) * 16
        starts = [self.word(a - 2) for a in self.relocs if self.image[a - 3] == 0x9A and self.word(a) == seg]
        starts += [m.start() for m in re.finditer(rb'\x55\x89\xe5|\x55\x8b\xec', self.image[base:base + size])]
        starts += [self.word(a - 2) for a in self.relocs if a >= self.data * 16 and self.word(a) == seg]
        seen, todo = {}, starts
        while todo:
            p = todo.pop()
            while p not in seen and p < size:
                i = Decoder(16, self.image[base + p:base + p + 16], ip=p).decode()
                if i.is_invalid:
                    break
                seen[p] = i
                f = i.flow_control
                if i.op_count and i.op0_kind == OpKind.NEAR_BRANCH16:
                    todo.append(i.near_branch16)
                if f in (FlowControl.UNCONDITIONAL_BRANCH, FlowControl.RETURN, FlowControl.INDIRECT_BRANCH):
                    break
                p += i.len
        out, p = [], 0
        while p < size:
            if p not in seen:
                q = p + 1
                while q < size and q not in seen:
                    q += 1
                raw = self.image[base + p:base + q]
                if raw.strip(b'\0'):
                    out.append((p, 'data ' + raw.hex(), []))
                p = q
                continue
            i, refs = seen[p], []
            raw = bytearray(self.image[base + p:base + p + i.len])
            text = FMT.format(i)
            rel = [a for a in range(base + p, base + p + i.len) if a in self.relocs]
            nxt = self.image[base + p + i.len:base + p + i.len + 7]
            if i.op_count and i.op0_kind == OpKind.FAR_BRANCH16:
                refs, text = [('code', i.far_branch_selector, i.far_branch16)], 'call far'
            elif rel:
                refs, text = [('segment', self.word(rel[0]))], re.sub(r'\w+$', 'SEG', text)
            elif i.op_count and i.op0_kind == OpKind.NEAR_BRANCH16:
                text = text.split()[0] + ' %+d' % (i.near_branch16 - p)
            else:
                mem = [k for k in range(i.op_count) if i.op_kind(k) == OpKind.MEMORY]
                if mem and i.memory_segment == Register.DS and i.memory_displ_size == 2 and \
                        i.memory_base not in (Register.BP, Register.BX):
                    refs.append(('data', i.memory_displacement))
                    text = re.sub(r'\[(\w\w(?=[+-]))?[^\]]*\]', lambda m: '[%s DATA]' % (m[1] or ''), text)
                # mov di,x / push ds, mov ax,x / mov dx,ds and add di,x / push ds or mov dx,ds
                # and the table of an object, for New: mov ax,x / push ax / xor ax,ax / push ax / push ax
                elif len(raw) >= 3 and (nxt[:1] == b'\x1e' or nxt[:2] in (b'\x8c\xda', b'\x8c\xd8') or
                                        nxt[:2] == b'\x89\x7e' and nxt[3:5] == b'\x8c\x5e' or
                                        nxt[:5] == b'\x50\x31\xc0\x50\x50') and \
                        raw[0] in (0xB8, 0xBF, 0x05, 0x81):
                    # the last pattern is also that of a plain number before a nil: see main
                    refs.append(('object' if nxt[:1] == b'\x50' else 'data', i.immediate(1) & 0xFFFF))
                    text = re.sub(r',\s*\S+$', ',DATA', text)
            out.append((p, text, refs))
            p += i.len
        return out


def chosen(text, defines):
    """the source without the lines that {$IFDEF} and {$IFNDEF} leave out"""
    out, keep = [], [True]
    for part in re.split(r'(\{\$(?:IFN?DEF \w+|ELSE|ENDIF)\})', text):
        m = re.match(r'\{\$(IFN?DEF|ELSE|ENDIF) ?(\w*)\}', part)
        if not m:
            if all(keep):
                out.append(part)
        elif m[1] == 'ELSE':
            keep[-1] = not keep[-1]
        elif m[1] == 'ENDIF':
            keep.pop()
        else:
            keep.append(('/D' + m[2] in defines.split()) == (m[1] == 'IFDEF'))
    return ''.join(out)


def dos_files(names, defines):
    files = [(p, '') for p in tpbuild.compiler('TP55')] + [(os.path.join(TOOLCHAINS, 'BC20', 'BIN', 'TASM.EXE'), '')]
    b = os.path.join(R, 'build', 'check')
    os.makedirs(b, exist_ok=True)
    for f in sorted(os.listdir(os.path.join(R, 'src'))):
        p = os.path.join(b, f)
        open(p, 'wb').write(re.sub(rb'\r?\n', b'\r\n', open(os.path.join(R, 'src', f), 'rb').read()))
        files.append((p, ''))
    lines = ['program CHK;', '{$F+}', 'uses Dos, Crt, ' + ', '.join(names) + ';', 'var P : Pointer;', 'begin']
    for n in names:
        text = chosen(open(os.path.join(R, 'src', n + '.PAS')).read(), defines)
        head = re.sub(r'\{.*?\}', '', text, flags=re.S).split('interface', 1)[1].split('implementation', 1)[0]
        objects = re.findall(r'(\w+)\s*=\s*object', head)
        head = re.sub(r'=\s*object.*?\bend;', '', head, flags=re.S)
        lines += ['  P := TypeOf(%s);' % o for o in objects]
        lines += ['  P := @%s.%s;' % (n, f) for f in re.findall(r'^\s*(?:procedure|function)\s+(\w+)', head, re.M | re.I)]
    p = os.path.join(b, 'CHK.PAS')
    open(p, 'wb').write('\r\n'.join(lines + ['end.', '']).encode())
    return files + [(p, '')]


def main(argv):
    verbose = '-v' in argv
    version = ([a.lower() for a in argv if a.lower() in VERSIONS] or ['bc20'])[0]
    original, defines, segments = VERSIONS[version]
    UNITS = dict(zip(NAMES, segments))
    names = [a.upper() for a in argv if a != '-v' and a.lower() != version] or list(reversed(NAMES))
    out = os.path.join(R, 'build', 'check', 'out')
    os.makedirs(out, exist_ok=True)
    for f in ('CHK.EXE', 'CHK.MAP'):
        if os.path.exists(os.path.join(out, f)):
            os.remove(os.path.join(out, f))
    asm = [f[:-4] for f in os.listdir(os.path.join(R, 'src')) if f.endswith('.ASM')]
    padlib.dosrun(out, dos_files(names, defines), ['TASM %s %s' % (defines, a) for a in asm] +
                  ['TPC /M /GS %s CHK' % defines], ['CHK.EXE', 'CHK.MAP'])
    if not os.path.exists(os.path.join(out, 'CHK.EXE')):
        log = open(os.path.join(out, 'RUN.LOG'), encoding='latin1').read()
        print(re.sub(r'(\w+\.PAS\(\d+\)\s*)+(?=\w+\.PAS\(\d+\))', '', log)[-700:])
        return 2
    ours, orig = Exe(os.path.join(out, 'CHK.EXE')), Exe(os.path.join(TOOLCHAINS, *original))
    where = {m[2].upper(): (int(m[0][:4], 16), int(m[1], 16)) for m in
             re.findall(r'^\s*([0-9A-F]{5})H [0-9A-F]{5}H ([0-9A-F]{5})H (\w+)',
                        open(os.path.join(out, 'CHK.MAP')).read(), re.M)}
    bad, total, pairs = 0, 0, {}
    for n in names:
        seg, size = where[n]
        oseg = UNITS[n]
        oend = orig.segments[orig.segments.index(oseg) + 1]
        a, b = orig.code(oseg, oend), ours.code(seg, seg + (size + 15) // 16)
        same = [t for _, t, _ in a] == [t for _, t, _ in b]
        note = ''
        if same:
            total += (oend - oseg) * 16
            back = {v[0]: k for k, v in where.items()}
            forth = {v: k for k, v in UNITS.items()}
            for (oa, _, ra), (ob, _, rb) in zip(a, b):
                for x, y in zip(ra, rb):
                    if x == y and x[0] == 'object':
                        continue
                    # a routine of a unit that is checked too must be at the same place in it
                    if x[0] == 'code' and back.get(y[1]) in UNITS and \
                            (forth.get(x[1]) != back[y[1]] or x[2] != y[2]):
                        note += '\n    %04X: calls %X:%04X, ours %s:%04X' % (oa, x[1], x[2], back[y[1]], y[2])
                    old = pairs.setdefault(('o',) + x, (y, n, oa))
                    new = pairs.setdefault(('n',) + y, (x, n, oa))
                    if old[0] != y or new[0] != x:
                        note += '\n    %04X: address %s, ours %s; before (%s %04X) %s, ours %s' % (
                            (oa, x, y) + ((old[1], old[2], x, old[0]) if old[0] != y else (new[1], new[2], new[0], y)))
            print('%-9s %04X %6d bytes  %s%s' % (n, oseg, (oend - oseg) * 16, 'ADDRESSES DIFFER' if note else 'equal', note[:1500]))
            bad += bool(note)
        else:
            bad += 1
            short = lambda rows: [re.sub(r'^(j\w+|loop\w*|call) [+-]\d+$', r'\1', t) for _, t, _ in rows]
            sm = difflib.SequenceMatcher(None, short(a), short(b), autojunk=False)
            print('%-9s %04X DIFFERS: %.2f%% of the instructions the same' % (n, oseg, 100 * sm.ratio()))
            shown = 0
            for tag, i, j, k, l in sm.get_opcodes():
                if tag == 'equal' or shown > (400 if verbose else 40):
                    continue
                print('   %s' % tag)
                for sign, rows in (('-', a[max(0, i - 2):j + 1]), ('+', b[max(0, k - 2):l + 1])):
                    for o, t, r in rows[:14]:
                        print('   %s %04X %s %s' % (sign, o, t[:150], r or ''))
                        shown += 1
    print('%d of %d units equal, %d bytes' % (len(names) - bad, len(names), total))
    return bad != 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
