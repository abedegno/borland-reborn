"""Build TD.EXE, or TPROF.EXE with --tprof, with padding everywhere, so that everything has another address: a program that still runs
like Borland's has no address left that is written as a number.

    ../../.venv/bin/python tools/pad.py [--tprof] [--corrected] [SEED]

Two kinds of padding, in amounts that SEED chooses:
- In front of each object of the link an object with the same segments, 1 to 40 bytes of code and up to 7 of data. The start-up module and
  the overlay manager keep their places: TLINK and the manager want theirs at the beginning.
- In the sources a function in front of functions, a variable in front of initialised variables (in Turbo Debugger of some), and variables
  with names that the compiler sorts between the uninitialised ones. Not in front of what LAYOUT of link.py keeps together.

The result is in build/padded/out. The layout rules of link.py are checked; the bytes are not compared."""
import os, random, re, shutil, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image, link
sys.path.insert(0, os.path.join(image.R, 'profile'))
import bssorder

KEEP = {'SEGORDER', 'C0M', 'OVRMAN', 'OVRSWAP', 'OVRHALT', 'OVRDATA', 'OVRDAT', 'OVRDETEC'}
TOGETHER = re.compile(r'\b(floatNames|settingTexts)\b')         # what LAYOUT wants directly behind something else


def record(kind, body):
    r = bytes([kind]) + struct.pack('<H', len(body) + 1) + body
    return r + bytes([-sum(r) & 0xFF])


def pad_object(name, segments):
    """an object file: SEGMENTS is [(name, class, bytes or a length)]"""
    names = ['', 'DGROUP']
    for s, c, d in segments:
        names += [n for n in (s, c) if n not in names]
    out = record(0x80, bytes([len(name)]) + name.encode()) + record(0x96, b''.join(bytes([len(n)]) + n.encode() for n in names))
    for s, c, d in segments:
        n = d if isinstance(d, int) else len(d)
        out += record(0x98, struct.pack('<BHBBB', 0x28, n, names.index(s) + 1, names.index(c) + 1, 1))          # byte, public
    group = [i for i, (s, c, d) in enumerate(segments, 1) if s in ('_DATA', '_BSS')]
    if group:
        out += record(0x9A, bytes([2]) + b''.join(bytes([0xFF, i]) for i in group))
    for i, (s, c, d) in enumerate(segments, 1):
        if not isinstance(d, int):
            out += record(0xA0, struct.pack('<BH', i, 0) + d)
    return out + record(0x8A, b'\0')


def segments_of(obj):
    """[(name, class)] of the segments with something in them"""
    from fixups import fixups
    return [s[:2] for s in fixups(open(obj, 'rb').read())['segs'] if s and s[2]]


def names_by_key(rnd, n):
    """N names whose keys lie far apart"""
    out = []
    for i in range(n):
        want = range(1024 * i // n, 1024 * (i + 1) // n)
        while True:
            name = 'pad' + ''.join(rnd.choice('ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz') for _ in range(rnd.randint(3, 12)))
            if bssorder._m.key(name) in want:
                out.append(name); break
    return out


def pad_source(text, rnd, share):
    nl = '\r\n' if '\r\n' in text else '\n'
    lines = re.split(r'\r?\n', text); out = []; depth = number = 0; comment = macro = False; before = ''
    row = False
    for i, line in enumerate(lines):
        row = (row or 'settingsMark[]' in line) and not re.match(r'static ', line)     # TOOLS.C: the settings, which TDINST finds by their places
        start = depth == 0 and not comment and not macro and before[-1:] in ('', ';', '}') and re.match(r'[A-Za-z_]', line)
        if start and not re.match(r'(typedef|extern|struct \w+;|asm)\b', line) and not TOGETHER.search(line) \
                and (not row or 'settingsMark[]' in line):
            if re.match(r'[^;=]*\)\s*(\{|$|/\*)', line) and not line.rstrip().endswith(';'):
                number += 1; out.append('static void near padCode%d(void) {%s }' % (number, ' _AX = %d;' % number if rnd.random() < .5 else ''))
            elif re.match(r'[^(;]*=', line) and not re.search(r'\bfar\s+\w+(\[|\s*=)', line) and rnd.random() < share:
                number += 1; k = rnd.randint(1, 3)
                out.append('static char padData%d[%d] = { %s };' % (number, k, ', '.join(['0xA5'] * k)))
        out.append(line)
        # what the line does to comments and braces
        j = 0; code = ''
        while j < len(line):
            if comment:
                e = line.find('*/', j)
                if e < 0:
                    break
                comment = False; j = e + 2
            elif line.startswith('/*', j):
                comment = True; j += 2
            elif line[j] in '"\'':
                q = line[j]; e = j + 1
                while e < len(line) and line[e] != q:
                    e += 2 if line[e] == '\\' else 1
                code += 'x'; j = e + 1
            else:
                code += line[j]; j += 1
        if macro or code.lstrip().startswith('#'):
            macro = code.rstrip().endswith('\\')
        else:
            depth += code.count('{') - code.count('}')
            before = code.strip() or before
    if number and re.search(r'^\w[^\n;=(]*;', text, re.M):
        out += ['char %s[%d];' % (n, rnd.randint(1, 3)) for n in names_by_key(rnd, 6) if rnd.random() < share]
    return nl.join(out + [''])


def main(a):
    a = list(a); k = link.LINKS[image.choose(a).key]
    seed = next((int(x) for x in a if x.isdigit()), 1); rnd = random.Random(seed)
    share, most = (0.4, 5) if k.program.key == 'td' else (1, 7)       # Turbo Debugger's DGROUP has 2 KB left (room() of link.py)
    if not os.path.isdir(os.path.join(image.R, 'build', 'toolchain')):
        link.setup.main()
    k.build = k.program.path('build', 'padded'); k.obj, k.out = os.path.join(k.build, 'obj'), os.path.join(k.build, 'out')
    shutil.rmtree(k.build, ignore_errors=True); os.makedirs(k.out); os.makedirs(os.path.join(k.build, 'src'))
    copies = []
    for f in k.sources():
        t = open(f, encoding='latin1', newline='').read(); to = os.path.join(k.build, 'src', os.path.basename(f))
        plain = f.endswith('.ASM') or '-zD' in t[:400] or '-zC' in t[:400] or os.path.basename(f) in ('SETARGV.C',)
        open(to, 'w', encoding='latin1', newline='').write(t if plain else pad_source(t, rnd, share)); copies.append(to)
    k.sources = lambda: copies
    objects = link.compile_all(k, 'CORRECTED' if '--corrected' in a else '')
    for n, t in link.STAND_INS.items():
        link.write(os.path.join(k.build, n), t.format(k.date[0], k.date[1] * 256 + k.date[2]) if n == 'SETDATE.ASM' else t)
    if 'NOCODE' in k.order:
        from build import build
        cfg = k.program.config(); cfg.build = k.obj; objects['NOCODE'] = cfg.obj('NOCODE')
        build(cfg, [os.path.join(k.build, 'NOCODE.C')])
    link.write(os.path.join(k.build, 'C0.ASM'), link.startup(k)); link.library(k)
    order = []
    for n, f in enumerate(k.order):
        if f not in KEEP and f != 'NEARHEAP':
            s = []
            for name, cls in segments_of(objects[f]):
                if cls in ('CODE', 'OVRCODE'):
                    s.append((name, cls, b'\x90' * rnd.randint(1, 40)))
                elif name == '_DATA':
                    s.append((name, cls, b'\xA5' * rnd.randint(1, most)))
                elif name == '_BSS':
                    s.append((name, cls, rnd.randint(1, most)))
            if s:
                p = 'P%03d' % n; objects[p] = os.path.join(k.build, p + '.OBJ'); open(objects[p], 'wb').write(pad_object(p, s)); order.append(p)
        order.append(f)
    k.order = order
    exe = link.link(k, objects); broken = link.layout(k)
    print('%s: %d bytes, the original %d; seed %d; %d bytes left in DGROUP' % (exe, os.path.getsize(exe), os.path.getsize(k.program.exe), seed, link.room(k)))
    return int(broken != 0)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
