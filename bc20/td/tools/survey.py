"""Write the map of TD.EXE: map/segments.tsv, map/library.tsv, map/data.tsv.

    ../../.venv/bin/python tools/survey.py

segments.tsv  one row for each code segment. The class, the role and the package come from map/roles.tsv, which is
              written by hand; the rest is measured (map/README.md has the columns)
library.tsv   the modules of the run-time library found in seg001, with the libraries that have the same bytes
data.tsv      the segments that are not code

The comparison with TPROF.EXE takes about a minute."""
import bisect, collections, glob, os, re, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import image, libmods, similar, targets
from iced_x86 import Decoder, Mnemonic, OpKind, Register

R = image.R
DATA_END = 0x7DD8               # the last byte of DGROUP that is not 0 lies below; from here on it is _BSS
# found by hand: parts of seg001 that are like a released module and not equal to it (README.md, "The library")
OLDER = [(0x3FC, 0x84, 'OVERLAY?', 'the overlay manager\'s run-time error messages'),
         (0x72D, 0x115, 'SETARGV', 'src/lib/SETARGV.ASM; the size of the released one, whose first 79 bytes are equal'),
         (0x842, 0x82, 'XCVT', 'src/lib/XCVT.C; no released one is like it'),
         (0x8C4, 0x1AE, 'REALCVT', 'src/lib/REALCVT.C; released: 429 bytes, the first 94 are equal'),
         (0x2C7B, 0x34F, 'EXEC', 'src/lib/EXEC.ASM; released: 887 bytes; the first 358 are equal')]


def users(im):
    """{offset in DGROUP: {code segments that name it}}: memory operands, and numbers that are the start of a text"""
    refs = collections.defaultdict(set)
    size = len(im.dgroup.code)
    for s in im.codesegs():
        if s.index == 1:
            continue
        for a, n, _ in im.functions(s):
            for i in Decoder(16, s.code[a - s.start:a - s.start + n], ip=a):
                for k in range(i.op_count):
                    kd = i.op_kind(k)
                    if kd == OpKind.MEMORY and i.memory_base != Register.BP and i.memory_displ_size == 2 and \
                            i.segment_prefix not in (Register.CS, Register.ES) and 0xB0 < i.memory_displacement < size:
                        refs[i.memory_displacement].add(s.index)
                    elif kd == OpKind.IMMEDIATE16 and i.mnemonic == Mnemonic.MOV and 0x200 < i.immediate(k) < DATA_END:
                        v = i.immediate(k)
                        if im.ds(v - 1, 1) == b'\0' and im.ds(v, 1) > b'\x1f':
                            refs[v].add(s.index)
    return refs


def span(offsets, near=0x600):
    """FIRST-LAST of the offsets near their median, and how many of them"""
    if not offsets:
        return '-'
    o = sorted(offsets); m = o[len(o) // 2]
    o = [x for x in o if abs(x - m) <= near]
    return '%04X-%04X(%d)' % (o[0], o[-1], len(o))


def main():
    im = image.Image(); tp = image.Image(image.TPROF)
    out = lambda n: open(os.path.join(R, 'map', n), 'w')
    roles = {}
    for l in open(os.path.join(R, 'map', 'roles.tsv')):
        if l[0] != '#':
            n, *rest = l.rstrip('\n').split('\t'); roles[im.index(n)] = rest
    src = {im.index(targets.names(f)[0]): os.path.relpath(f, R) for f in targets.sources() if targets.segments(f)}
    code = im.codesegs()
    odd = {s.index for s in code} ^ set(roles)
    if odd:
        sys.exit('map/roles.tsv: missing or not code: ' + ' '.join(im.name(i) for i in sorted(odd)))
    refs = users(im); own = collections.defaultdict(list)
    for o, ss in refs.items():
        if len(ss) == 1:
            own[min(ss)].append(o)
    callers, calls = collections.defaultdict(set), collections.defaultdict(set)
    word = lambda p: struct.unpack_from('<H', im.d, p)[0]
    for s in code:
        for r in s.relocs:
            p = s.base + r - s.start
            if im.d[p - 3] == 0x9A:
                t = im.resolve(word(p), word(p - 2), s.flags & 2)
                if t and t[0] != s.index:
                    calls[s.index].add(t[0]); callers[t[0]].add(s.index)
    like = similar.pairs(im, tp)
    with out('segments.tsv') as f:
        f.write('# made by tools/survey.py; the columns are in README.md\n'
                '# segment\tpara\tfile\tsize\tfunctions\tnear\tstubs\tframes\tclass\tpackage\tsource\ttprof\tsimilar\tcallers\tcalls\tdata\tbss\trole\n')
        for s in code:
            fs = im.functions(s); cls, pack, role = roles[s.index]
            std = sum(s.code[a - s.start:a - s.start + 4].lstrip(b'\x45')[:3] == b'\x55\x8b\xec' for a, _, _ in fs)
            j, pct = like.get(s.index, (None, 0))
            if (pack == 'done') != (s.index in src):
                print('note: %s is %s in roles.tsv, source %s' % (im.name(s.index), pack, src.get(s.index)))
            f.write('\t'.join(map(str, [im.name(s.index), '%04X' % s.para, '%X' % s.base, len(s.code), len(fs), sum(bool(n) for _, _, n in fs), len(s.stubs), std,
                                        cls, pack, src.get(s.index, '-'), tp.name(j) if j else '-', '%.0f' % pct if pct < 99.95 else '100', len(callers[s.index]), len(calls[s.index]),
                                        span([o for o in own[s.index] if o < DATA_END]), span([o for o in own[s.index] if o >= DATA_END]), role])) + '\n')
    with out('library.tsv') as f:
        f.write('# made by tools/survey.py: the modules in seg001. "old" is the library that ../tdremote/tools/build.py makes\n# offset\tsize\tmodule\tequal in\n')
        rows = [(o, n, m, ' '.join(t)) for (i, o, n, m), t in libmods.scan(im).items() if i == 1]
        for o, n, m, t in sorted(rows + [(o, n, m, 'none: ' + t) for o, n, m, t in OLDER]):
            f.write('%04X\t%d\t%s\t%s\n' % (o, n, m, t))
    with out('data.tsv') as f:
        f.write('# made by tools/survey.py: the segments without code\n# segment\tpara\tfile\tsize\tkind\tused by\tcontents\n')
        use = collections.defaultdict(set)
        for s in im.segs:
            if not s.code or s.index == 59:
                continue
            base = s.base - (s.start if s.flags & 1 else 0)
            rel = s.relocs if s.flags & 1 else [x - s.base for x in im.rel[bisect.bisect_left(im.rel, s.base):bisect.bisect_left(im.rel, s.base + len(s.code))]]
            for r in rel:
                v = word(base + r)
                if s.flags & 2:
                    if v % 8 == 0 and v // 8 < len(im.segs):
                        use[v // 8].add(s.index)
                else:
                    for t in im.bypara.get(v, []):
                        use[t.index].add(s.index)
        for s in im.segs:
            if s.flags & 1 or s.end <= s.start:
                continue
            text = re.sub(rb'[^ -~]+', b' ', s.code).strip().decode()
            kind = 'uninitialised' if s.flags & 4 else 'DGROUP' if s.index == im.dgroup.index else 'stack' if s.index == 359 else \
                'overlay manager' if s.index == 59 else 'table' if s.index in (303, 304, 348, 349) else 'text' if 190 < s.index < 350 else 'data'
            if s.index == im.dgroup.index:
                text = 'see segments.tsv, data and bss'
            f.write('%s\t%04X\t%X\t%s\t%s\t%s\t%s\n' % (im.name(s.index), s.para, s.base, '-' if s.flags & 4 else s.end - s.start, kind,
                                                      ' '.join(im.name(x) for x in sorted(use[s.index])) or '-', text[:80]))
    by = collections.Counter(); n = collections.Counter()
    for s in code:
        by[roles[s.index][1]] += len(s.code); n[roles[s.index][1]] += 1
    for k in sorted(by):
        print('%-5s %3d segments %7d bytes' % (k, n[k], by[k]))
    print('%d segments, %d bytes, %d functions' % (len(code), sum(by.values()), sum(len(im.functions(s)) for s in code)))


if __name__ == '__main__':
    if sys.argv[1:]:
        sys.exit(__doc__)
    main()
