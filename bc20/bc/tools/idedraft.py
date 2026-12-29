"""Write a first source for an overlay that has nothing but data: dialogs, menus, texts. It compiles to the same bytes; names and comments are still to come.

    ../../.venv/bin/python tools/idedraft.py [--home MIRROR] OVR [RECORD@OFFSET*COUNT ...] [> FILE.C]

Dialogs are found by the shape of their windows, menus by their colours; the pointers in them lead to the other records (LAYOUT, as in DIALOG.H,
MENUS.H, STATLINE.H and TRANSFER.H). What nothing points to is written as texts or bytes; RECORD@OFFSET*COUNT says what it is, for example
statusItem@0097*7. Names come from ide-symbols.tsv and symbols.tsv; others are made of the kind and the offset. tools/idedata.py checks the result."""
import os, sys
sys.path.insert(0, os.environ.get('IDETOOLS') or os.path.dirname(os.path.abspath(__file__)))
from ideimage import *

# the fields of the records: b byte, i word, p far pointer, ( ) a record in the record
HEAD, WINDOW = '(iiiipi)', '(ppiibbbbbbibbbp)'
PANE = WINDOW + 'ipppiiiiiii'
LAYOUT = dict(caption='iiip', choice=HEAD + 'pi', radioGroup='piippii', checkBox=HEAD + 'ppiiiiiii', checkGroup='iippii', button=HEAD + 'pp',
              inputField=HEAD + 'piipipiiiii', listPane=PANE, listBox='(%s)p' % PANE, drawnControl='pp', ownControl='ppppp', control='ip',
              dialog=WINDOW + 'pipp' + 'i' * 10, menuItem='pbpbbpip', menu='pbipibbbbbbpp', shownText='ip', statusItem='pii', macroName='pi')
CONTROL = {0: 'inputField', 1: 'radioGroup', 2: 'checkBox', 3: 'checkGroup', 4: 'button', 5: 'listBox', 7: 'listBox', 8: 'caption', 9: 'caption',
           12: 'drawnControl', 13: 'ownControl'}
# the pointers that lead to other records: field offset, kind, and where the count is
POINTS = dict(radioGroup=[(8, 'choice', 6), (12, 'caption', None)], checkGroup=[(4, 'checkBox', 2), (8, 'caption', None)], inputField=[(28, 'caption', None)],
              listPane=[(0x25, 'caption', None)], listBox=[(0x25, 'caption', None)], dialog=[(0x1B, 'button', None), (0x21, 'control', 0x1F)])
COLOURS, MENU_COLOURS, DIALOG, LISTS = 0x14AC, (0x13F2, 0x13F9, 0x1400), 0x502, (0x140, 0x180)
HEADERS = dict(menuItem='MENUS.H', menu='MENUS.H', shownText='MENUS.H', statusItem='STATLINE.H', macroName='TRANSFER.H')
SIZE = {k: sum({'b': 1, 'i': 2, 'p': 4}.get(x, 0) for x in v) for k, v in LAYOUT.items()}


class Overlay:
    def __init__(self, im, name, asked):
        self.im, self.seg = im, im.segs[im.index(name)]; self.code = bytes(self.seg.code); self.found = {}; self.used = {}
        self.to = {}
        for r in self.seg.relocs:
            if 2 <= r <= len(self.code) - 2:
                off, para = struct.unpack_from('<2H', self.code, r - 2); self.to[r - 2] = im.resolve(para, off, True)
        p = im.program; t = {a: n for n, a in p.compiler_names().items()}; t.update({v[0]: n for n, v in p.names().items()}); self.names = t
        for a in asked:
            kind, at = a.split('@'); at, n = (at.split('*') + ['1'])[:2]; self.add(int(at, 16), kind, int(n))
        for q in sorted(self.to):
            colours = self.to[q]
            if not colours or colours[0] != im.dgroup.index:
                continue
            if colours[1] == COLOURS and self.word(q + 0x12) == DIALOG and q + 0x21 in self.to:
                self.add(q, 'dialog')
            if colours[1] in MENU_COLOURS and q >= 7 and q + 12 in self.to:
                self.add(q - 7, 'menu'); items = self.inside(q + 12); self.add(items, 'menuItem', (q - 7 - items) // SIZE['menuItem'])
        for q in sorted(self.to):           # lists that belong to no dialog
            if self.to[q] == (im.dgroup.index, COLOURS) and self.word(q + 0x12) in LISTS and not self.covered(q):
                self.add(q, 'listPane' if q + 0x37 in self.found else 'listBox')
        self.fill()

    def word(self, at):
        return struct.unpack_from('<h', self.code, at)[0] if at + 2 <= len(self.code) else None

    def inside(self, at):
        t = self.to.get(at); return t[1] if t and t[0] == self.seg.index else None

    def covered(self, at):
        return any(a <= at < a + n * SIZE[k] for a, (k, n) in self.found.items() if k in SIZE)

    def add(self, at, kind, n=1):
        if at is None or at in self.found:
            return
        self.found[at] = kind, n
        for a in range(at, at + n * SIZE[kind], SIZE[kind]):
            if kind == 'control':
                self.add(self.inside(a + 2), CONTROL[self.word(a)])
            for off, other, count in POINTS.get(kind, ()):
                self.add(self.inside(a + off), other, self.word(a + count) if count else 1)

    def fill(self):
        """texts and bytes in the places that no record has"""
        ends = {a + n * SIZE[k]: a for a, (k, n) in self.found.items()}; at = 0; goals = {t[1] for t in self.to.values() if t and t[0] == self.seg.index}
        while at < len(self.code):
            if at in self.found:
                k, n = self.found[at]; at += n * SIZE[k]; continue
            stop = min([a for a in self.found if a > at] + [a for a in self.to if a >= at] + [len(self.code)]); end = self.code.find(b'\0', at, stop)
            if at in self.to:
                self.found[at] = 'far', 1; SIZE['far'] = 4; at += 4
            elif end >= at and all(c >= 32 or c in (3, 4, 10, 0x10, 0x11, 0x18, 0x19, 0x1A, 0x1B, 0x1E, 0x1F) for c in self.code[at:end]) and (end > at or at in goals):
                self.found[at] = 'text', end + 1 - at; at = end + 1
            else:
                n = min([a for a in goals if a > at] + [stop, at + 16]) - at; self.found[at] = 'bytes', n; at += n

    def name(self, at):
        a = '%04X:%04X' % (self.seg.para, at); return self.names.get(a) or '%s_%04X' % (self.found[at][0], at)

    def pointer(self, at):
        if at not in self.to:
            return '0' if self.code[at:at + 4] == bytes(4) else '(void far *)0x%08lXL' % struct.unpack_from('<L', self.code, at)
        t = self.to[at]
        if t is None:
            raise SystemExit('%04X: the pointer leads to no segment' % at)
        if t[0] == self.seg.index:
            if t[1] in self.found:
                k, n = self.found[t[1]]; return ('' if self.array(t[1]) else '&') + self.name(t[1])
            k = max(a for a in self.found if a < t[1]); return '%s + %d' % (self.name(k), t[1] - k)
        data = t[0] == self.im.dgroup.index; a = 'DS:%04X' % t[1] if data else '%04X:%04X' % (self.im.segs[t[0]].para, t[1])
        n = self.names.get(a) or 'at_' + a.replace(':', '_'); self.used[n] = a, data or bool(DATA_ONLY.get(self.im.name(t[0]))); return n

    def array(self, at):
        k, n = self.found[at]; return k in ('text', 'bytes', 'choice', 'control', 'checkBox', 'menuItem', 'statusItem', 'macroName') or n > 1

    def record(self, kind, at):
        out, stack = [], []
        for x in LAYOUT[kind]:
            if x == '(':
                stack.append(out); out = []
            elif x == ')':
                s = braces(out); out = stack.pop(); out.append(s)
            elif x == 'b':
                out.append(str(self.code[at])); at += 1
            elif x == 'i':
                out.append(str(self.word(at))); at += 2
            else:
                out.append(self.pointer(at)); at += 4
        return braces(out)

    def source(self, name):
        body, declared = [], []
        for at in sorted(self.found):
            k, n = self.found[at]; kind = {'text': 'char', 'bytes': 'unsigned char', 'far': 'void far *'}.get(k, k); sub = '[]' if self.array(at) else ''
            declared.append('extern %s %s%s;' % (kind, self.name(at), sub)); head = '%s %s%s = ' % (kind, self.name(at), sub)
            if k == 'text':
                body.append(head + quoted(self.code[at:at + n - 1]) + ';')
            elif k == 'bytes':
                body.append(head + '{ ' + ', '.join('0x%02X' % c for c in self.code[at:at + n]) + ' };')
            elif k == 'far':
                body.append(head + self.pointer(at) + ';')
            elif sub:
                body.append(head + '{\n' + ',\n'.join('\t' + self.record(k, at + i * SIZE[k]) for i in range(n)) + '\n};')
            else:
                body.append(head + self.record(k, at) + ';')
        have = {k for k, n in self.found.values()}; heads = sorted({HEADERS.get(k, 'DIALOG.H') for k in have if k in LAYOUT})
        # what the headers declare is not declared again
        known = ''.join(open(os.path.join(d, h), encoding='latin1').read() for h in heads for d in includes(self.im.program) if os.path.exists(os.path.join(d, h)))
        others = ['extern %s;\t/* %s */' % ('char %s[]' % n if data else 'int %s(void)' % n, a) for n, (a, data) in sorted(self.used.items(), key=lambda x: x[1])
                  if not re.search(r'\b%s\b' % n, known, re.I)]
        code = '\n'.join(body)
        for n in self.used:                 # the tables have capitals, the headers the spelling
            m = re.search(r'\b%s\b' % n, known, re.I); code = re.sub(r'\b%s\b' % n, m[0], code) if m else code
        declared = [l for l in declared if not re.search(r'\b%s\b' % re.search(r'(\w+)(\[\])?;', l)[1], known, re.I)]
        return ('/* target: ovr%d */\n/* opts: -mm -p -Y -O -d -zR%s_TEXT -zA@OVYDATA -zT@OVYDATA -zS */\n' % (self.seg.index, name)
                + ''.join('#include "%s"\n' % h for h in heads) + '\n' + '\n'.join(others + [''] + declared + ['', code]) + '\n')


DATA_ONLY = {}


def includes(p):
    return [p.path('src', 'include'), os.path.join(os.path.dirname(TOOLS), 'src', 'include')]


def braces(fields):
    while len(fields) > 1 and fields[-1] == '0':
        fields.pop()
    return '{ ' + ', '.join(fields) + ' }'


def quoted(b):
    s, digit = '', False
    for c in b:
        x = chr(c)
        if x == '\n':
            s += '\\n'; digit = False
        elif x in '"\\':
            s += '\\' + x; digit = False
        elif 32 <= c < 127:
            s += ('""' if digit and x in '0123456789abcdefABCDEF' else '') + x; digit = False
        else:
            s += '\\x%02X' % c; digit = True
    return '"%s"' % s


def main(a):
    home = take_home(a)
    if not a or a[0][0] == '-':
        sys.exit(__doc__)
    im = load(home=home)
    for l in open(os.path.join(os.path.dirname(TOOLS), 'ide-segments.tsv'), encoding='latin1'):
        f = l.split('\t')
        if len(f) > 4 and f[4] == 'data':
            DATA_ONLY[f[0]] = 1
    sys.stdout.write(Overlay(im, a[0], a[1:]).source(a[0].upper()))


if __name__ == '__main__':
    main(sys.argv[1:])
