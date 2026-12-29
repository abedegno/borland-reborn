"""Build TDW.EXE with padding everywhere, so that everything has another address, and look for addresses that are written as numbers.

    ../../.venv/bin/python tools/pad.py [SEED]

The padding is that of ../td/tools/pad.py, which says more: an object of a few bytes in front of each object of the link, and in the sources functions,
initialised and uninitialised variables, in amounts that SEED chooses. The start-up module, the near heap,
XCVT and REALCVT have no such object in front of them.
The result is in build/padded/out. TDW.EXE needs Windows 3.0, so nothing is run; tools/numbers.py looks at the numbers in the code."""
import importlib.util, os, random, re, shutil, struct, sys

R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, 'tools')]
import link
import image, neimage, library, padlib
spec = importlib.util.spec_from_file_location('padding', os.path.join(link.TD, 'tools', 'pad.py'))


# what the sources take for granted about the places of variables, as LAYOUT in ../td/tools/link.py, which has the reasons:
# (a public name, another one, how far behind the first it has to be). The padding leaves these together; a change of the sources may not
LAYOUT = [('_settingsMark', '_desktopCharacter', 10), ('_settingsMark', '_macroKeys', 0x321), ('_desktopCharacter', '_displayMode', 18),
          ('_displayMode', '_chosenLanguage', 14), ('_chosenLanguage', '_recordAll', 9), ('_recordAll', '_unusedHistory', 2),
          ('_names486', '_floatNames', 12)]


def layout():
    """the rules of LAYOUT that the map breaks"""
    text = open(os.path.join(link.OUT, 'TDW.MAP'), encoding='latin1').read()
    at = {m[2]: int(m[1], 16) for m in re.finditer(r'^ [0-9A-F]{4}:([0-9A-F]{4})\s+(?:(?:idle|Abs|Res)\s+)?(\S+)\s*$', text, re.M)}
    return ['%s has to be %d bytes behind %s' % (b, n, a) for a, b, n in LAYOUT if at[b] != at[a] + n]


def room(im):
    """what is left of the 64 KB of DGROUP with the stack and the heap of the .DEF file"""
    h = struct.unpack_from('<I', im.d, 0x3C)[0]; group, heap, stack = struct.unpack_from('<3H', im.d, h + 14)
    return 0x10000 - struct.unpack_from('<4H', im.d, h + struct.unpack_from('<H', im.d, h + 34)[0] + 8 * (group - 1))[3] - heap - stack


def td_pad():
    """../td/tools/pad.py. It asks for a module `link', and means its own neighbour, but not in the functions that are used here"""
    sys.path.append(os.path.join(link.TD, 'profile'))
    m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
    return m


def padded(pad, path, to, rnd):
    text = open(path, encoding='latin1', newline='').read(); stem = os.path.basename(path).rsplit('.', 1)[0]
    if not (path.upper().endswith('.ASM') or re.search(r'-z[DRST]', text[:600])):
        # one source includes others here: the names must not be the same in both
        text = re.sub(r'\bpad(Code|Data)(?=\d)', lambda m: 'pad%s%s_' % (m[1], stem), pad.pad_source(text, rnd, 0.4))
    out = os.path.join(to, os.path.basename(path)); open(out, 'w', encoding='latin1', newline='').write(text)
    return out


def with_copy(run):
    """RC leaves the length of TLINK's file in the old header. The file is shorter afterwards, when TLINK filled it up more than RC does; then dosrun
    takes it for a damaged .EXE. So it comes back under another name"""
    def go(files, lines, outputs):
        if not lines[0].startswith('RC '):
            return run(files, lines, outputs)
        _, log = padlib.dosrun(link.OUT + '.new', files, lines + ['COPY TDW.EXE TDW.NEW'], ['TDW.NEW'], timeout=300)
        new = os.path.join(link.OUT + '.new', 'TDW.NEW')
        if not os.path.exists(new):
            sys.exit(log)
        log = open(os.path.join(link.OUT + '.new', 'RUN.LOG'), encoding='latin1').read()
        shutil.move(new, os.path.join(link.OUT, 'TDW.EXE')); shutil.rmtree(link.OUT + '.new')
        return log
    return go


def main(a):
    seed = next((int(x) for x in a if x.isdigit()), 1); rnd = random.Random(seed); pad = td_pad()
    if not os.path.exists(os.path.join(library.OUT, 'NEARHEAP.OBJ')):
        library.make()
    link.B = os.path.join(R, 'build', 'padded'); link.OBJ, link.OUT = os.path.join(link.B, 'obj'), os.path.join(link.B, 'out')
    shutil.rmtree(link.B, ignore_errors=True); os.makedirs(os.path.join(link.B, 'src')); os.makedirs(os.path.join(link.B, 'inc'))
    src = {n: (at, padded(pad, p, os.path.join(link.B, 'src'), rnd)) for n, (at, p) in sorted(link.sources().items())}
    program = image.PROGRAMS['tdw']; config = type(program).config

    def staged(self):
        c = config(self); c.stage = [padded(pad, f, os.path.join(link.B, 'inc'), rnd) if f.upper().endswith('.C') else f for f in c.stage]
        return c
    type(program).config = staged
    link.compile_all(src)
    objects = {n: (at, os.path.join(link.OBJ, n, n + '.OBJ')) for n, (at, _) in src.items()}
    for i, (n, (at, path)) in enumerate(sorted(objects.items())):
        parts = []
        for name, cls in pad.segments_of(path):
            if cls == 'CODE':
                parts.append((name, cls, b'\x90' * rnd.randint(1, 40)))
            elif name == '_DATA':
                parts.append((name, cls, b'\xA5' * rnd.randint(1, 5)))
            elif name == '_BSS':
                parts.append((name, cls, rnd.randint(1, 5)))
        if parts and n not in link.LAST:                       # sorted by place and then in the order of the dictionary: directly in front of its source
            p = 'P%03d' % i; f = os.path.join(link.B, p + '.OBJ'); open(f, 'wb').write(pad.pad_object(p, parts))
            rest = objects.pop(n); objects[p] = (at, f); objects[n] = rest
    for name in ('EXHUME_DOS', 'EXHUME_EMU2'):              # emu2 has no COPY
        os.environ.pop(name, None)
    link.run = with_copy(link.run)
    errors = link.link(objects) + layout()
    print('\n'.join(errors) or 'no errors')
    got = neimage.NeImage(os.path.join(link.OUT, 'TDW.EXE'))
    print('%s: %d bytes, the original %d; seed %d; %d segments; %d bytes left in DGROUP' % (os.path.join(link.OUT, 'TDW.EXE'), len(got.d), len(neimage.NeImage().d), seed, len(got.segs) - 1, room(got)))
    return 1 if errors else 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
