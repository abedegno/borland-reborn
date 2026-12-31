"""What a source says of itself: its segments and its functions, for either program. And targets/SEGMENT.tsv, exhume's
table of a segment's functions with the names a source gives them, which only TD.EXE's check needs.

    ../../.venv/bin/python tools/targets.py src/.../FILE.C ...

The segment is the one in the source's `target:` line. The functions of the source and of the segment must be in the
same order and of the same number. A function is recognised by a line that starts in the first column and ends in ')'
with '{' on the next one, or after the declarations of old-style parameters. A pascal function is NAME in the object file, any other _name.
`/* also at: 0064 0155 */` gives the offsets of functions that the tools do not find, because only a pointer leads to them.
`/* part: 0322-0A40 */` says that the source has only the part of the segment from one offset to before the other. Its
`target:` is then the segment and the first offset, as in seg041_0322.

A source for TDW.EXE has `/* tdw: seg016_12A4 */`: segments there with the offset where its code begins.
A source for TPROF.EXE has `/* tprof: ovr133 */`, with all its segments there in the order of its code segments, and when it is
only a part of one, `/* tprof part: 0322-0A40 */`. Functions under the other program's #ifdef are left out."""
import glob, itertools, os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image

DEF = re.compile(r'^([A-Za-z_][^\n;=#]*?)\b(\w+)\(([^\n;]*(?:\n[ \t]+[^\n;{}]*)*)\)[ \t]*(?:\r?\n[a-z][^\n(){}]*;)*(?:\r?\n)+\{', re.M)


TD = image.PROGRAMS['td']
MACROS = {m for p in image.PROGRAMS.values() for m in (p.define or '').split()} | {'INSTALLER',        # ../tdinst and ../tfinst
                                                                        'BC30'}             # the versions of Borland C++ 3.0
FLAG = re.compile(r'\s*#\s*define\s+(\w+)\s*(?:/\*.*)?$')        # a macro without a value, which a source defines for itself
IF = re.compile(r'\s*#\s*(ifdef|ifndef|if|elif|else|endif)\b\s*(.*?)\s*$')


def decide(kind, what, define, macros=MACROS):
    """is the condition of an #if about a program's macro true? None when it is about something else"""
    if kind != 'if':
        return None if what not in macros else (what in (define or '').split()) == (kind == 'ifdef')
    names = {m for m in re.findall(r'defined\s*\(?\s*(\w+)', what)}
    # the condition in Python's words, tried with each value of the macros that are not known; anything but defined() is left alone
    terms = re.sub(r'defined\s*(?:\(\s*(\w+)\s*\)|(\w+))', lambda m: ' has(%r) ' % (m[1] or m[2]), what)
    if re.sub(r" has\('\w+'\) |[\s!()]|&&|\|\|", '', terms) or not names:
        return None
    terms = terms.replace('&&', ' and ').replace('||', ' or ').replace('!', ' not ').strip()
    known, unknown = set((define or '').split()), sorted(names - set(macros))
    results = {eval(terms, {'has': (known | set(extra)).__contains__})
               for n in range(len(unknown) + 1) for extra in itertools.combinations(unknown, n)}
    return results.pop() if len(results) == 1 else None


def active(text, define):
    """TEXT, with the lines that the compiler skips for want of a program's macro (or because of it) made empty, and the
    conditions about these macros too. Conditions about anything else are left alone, but a macro without a value that TEXT defines counts
    as the program's"""
    out, stack = [], []                 # for each open #if: True, False, or None when it is not ours
    macros = MACROS | {m[1] for m in map(FLAG.match, text.split('\n')) if m}
    for line in text.split('\n'):
        m = IF.match(line); ours = False
        if m:
            kind, what = m.groups()
            if kind[:2] == 'if':
                stack.append(decide(kind, what, define, macros)); ours = stack[-1] is not None
            elif kind == 'endif' and stack:
                ours = stack.pop() is not None
            elif kind == 'else' and stack and stack[-1] is not None:
                stack[-1] = not stack[-1]; ours = True
        elif FLAG.match(line) and False not in stack:
            name = FLAG.match(line)[1]
            if None in stack:
                macros = macros - {name}                # it depends on something that is not known here
            elif name in macros:
                define = (define or '') + ' ' + name
        out.append(re.sub(r'[^\r]', '', line) if ours or False in stack else line)
    return '\n'.join(out)


def segments(path, program=TD):
    """the segments that a source goes into, in the order of the object's; none when it has no line for the program"""
    t = open(path, encoding='latin1').read()
    if program is not TD:
        m = re.search(r'/\* %s: ([\w ]+?) \*/' % program.keyword, t)
        return m.group(1).split() if m else []
    m, a = re.search(r'target:\s*(\w+)', t), re.search(r'/\* also target: ([\w ]+) \*/', t)
    return ([m.group(1)] if m else []) + (a.group(1).split() if a else [])


def sources(program=TD, *kinds):
    """the files of src/ that are for the program: for TD.EXE all, for TPROF.EXE those with a line `tprof:`, in either src/"""
    found = [f for d in program.places() for f in image.sources_in(d, *kinds)]
    # the sources that are only data have a line `data:' instead; datacheck.py looks after them
    return sorted(f for f in set(found) if segments(f, program) or program is TD and not open(f, encoding='latin1').read(9) == '/* data: ')


def linked(program=TD):
    """the names that a header turns into others for the linker: `#define goodName nameThatFits`"""
    found = {}
    for h in glob.glob(os.path.join(image.R, 'src', 'include', '*.H')):
        text = re.sub(r'/\*.*?\*/', lambda c: re.sub(r'[^\n]', ' ', c.group()), open(h, encoding='latin1').read(), flags=re.S)
        found.update(re.findall(r'^#define[ \t]+([a-z]\w*)[ \t]+([A-Za-z_]\w*)[ \t]*\r?$', active(text, program.define), re.M))
    return found


def names(path, program=TD):
    """(its first segment, the names of its functions as the object spells them)"""
    fits = linked(program)
    text = open(path, encoding='latin1').read()
    plain = lambda t: active(re.sub(r'/\*.*?\*/', lambda c: re.sub(r'[^\n]', ' ', c.group()), t, flags=re.S), program.define)
    readhere = open(os.path.join(image.R, 'src', 'include', 'READHERE.H'), encoding='latin1').read()       # a header with a function
    out = []
    for m in DEF.finditer(plain(text).replace('#include "READHERE.H"', plain(readhere))):
        n = fits.get(m.group(2), m.group(2))[:32]
        out.append(n.upper() if re.search(r'\bpascal\b', m.group(1)) else '_' + n)
    if program is not TD:
        return segments(path, program)[0], out
    return re.search(r'target:\s*(\w+)', text).group(1), out


def part(im, path):
    """the segment of a source, or its part of the segment, and the functions there"""
    program = im.program
    seg = names(path, program)[0]; s = im.segs[im.index(seg)]; f = im.functions(s)
    m = re.search(r'/\* %spart: (\w+)-(\w+) \*/' % ('' if program is TD else program.keyword + ' '), open(path, encoding='latin1').read())
    if not m:
        return s, f
    a, b = int(m.group(1), 16), int(m.group(2), 16)
    if not s.start <= a < b <= s.end or seg != '%s_%04X' % (im.name(s.index), a):
        sys.exit('%s: the lines target: and part: do not agree with the segment' % path)
    return s._replace(start=a, end=b, base=s.base + a - s.start, code=s.code[a - s.start:b - s.start]), [x for x in f if a <= x[0] < b]


def place(im, name, size):
    """SIZE bytes of a segment of TDW.EXE, from the offset in the name (seg016_12A4), or fewer when the segment ends before"""
    m = re.fullmatch(r'seg(\d+)_([0-9A-F]{4})', name)
    if not m:
        sys.exit('%s: not a segment and an offset, as in seg016_12A4' % name)
    s, a = im.segs[int(m.group(1))], int(m.group(2), 16)
    return s._replace(start=a, end=min(a + size, s.end), base=s.base + a, code=s.code[a:a + size])


def write(im, path):
    seg, src = names(path)
    s, f = part(im, path)
    also = re.search(r'/\* also at: ([0-9A-F ]+) \*/', open(path, encoding='latin1').read())
    if also:                           # places that nothing in the code points to
        at = sorted({x[0] for x in f} | {int(x, 16) for x in also.group(1).split()})
        f = [(a, b - a, 0) for a, b in zip(at, at[1:] + [s.end])]
    if len(f) != len(src):
        print('%s: %d functions, %s has %d:' % (path, len(src), seg, len(f)))
        for k in range(max(len(f), len(src))):
            print('   %-32s %s' % (src[k] if k < len(src) else '', '%04X %d' % f[k][:2] if k < len(f) else ''))
        return 1
    with open(os.path.join(image.R, 'targets', seg + '.tsv'), 'w') as o:
        o.write('# segment %s base 0x%X size 0x%X org 0x%X\n' % (seg, s.base, len(s.code), s.start))
        for n, (off, size, _) in zip(src, f):
            o.write('%s\t%s_%04X\t0x%X\t0x%X\n' % (n, seg, off, off - s.start, size))
    return 0


if __name__ == '__main__':
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    im = image.Image()
    sys.exit(max(write(im, p) for p in sys.argv[1:]))
