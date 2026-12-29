"""Check the sources that have nothing but data in the segment of an overlay: dialogs, menus, texts (called by idecheck.py for these files).

    ../../.venv/bin/python tools/idedata.py [--home MIRROR] [-u] [--control] FILE.C ...

The switches `-zRXXX_TEXT -zA@OVYDATA -zT@OVYDATA -zS` put a source's initialised data into the segment of its (empty) code. Such a file is equal when
every byte of the segment is the original's; when its pointers stand at the same offsets as the original's relocations, and each leads to the same
address; when the names that it uses or gives have one address, also in ide-symbols.tsv and symbols.tsv; and when it has nothing in other segments.
A name that the tables do not know is `new`; it is only accepted once -u or idenames.py has put it there: until then the line says so.
--control  shows that the check can fail: it changes each byte and each relocation of the original in turn, in memory, and requires a difference"""
import os, sys
sys.path.insert(0, os.environ.get('IDETOOLS') or os.path.dirname(os.path.abspath(__file__)))
from ideimage import *
from fixups import fixups


def words(b, at):
    return struct.unpack_from('<H', b, at)[0]


def compare(o, im, seg, code, relocs, table):
    """(the problems, {name: address} of all names in the object); CODE and RELOCS are the original's"""
    out, names = [], {}
    full = [i for i, b in o['data'].items() if len(b)]
    if len(full) != 1:
        return ['data in %s; there must be one segment' % ', '.join(o['segs'][i][0] if i < len(o['segs']) else 'a virtual one' for i in full)], {}
    n = full[0]; data = bytes(o['data'][n]); name, cls, _ = o['segs'][n]
    if cls != '@OVYDATA' or not name.endswith('_TEXT'):
        out.append('the data is in %s, class %s' % (name, cls))
    if any(n in g[1] for g in o['groups'][1:] if g):
        out.append('the segment is in a group')
    if len(data) != len(code):
        out.append('%d bytes, want %d' % (len(data), len(code)))
    here = lambda off: '%04X:%04X' % (seg.para, off)
    show = lambda i, off: 'DS:%04X' % off if i == im.dgroup.index else '%04X:%04X' % (im.segs[i].para, off)
    def known(sym, address):
        old = names.setdefault(sym, address)
        if old != address:
            out.append('%s is %s and %s' % (sym, old, address))
    for sym, (i, off) in o['pubs'].items():
        if i != n:
            out.append('%s is not in the segment' % sym)
        else:
            known(sym, here(off))
    covered, far = set(), set()
    for f in o['fixups']:
        at, (kind, i), wide = f['off'], f['target'], f['loc'] == 3
        covered.update(range(at, at + (4 if wide else 2)))
        if f['loc'] not in (1, 3, 5) or not f['rel'] or at + (4 if wide else 2) > len(code):
            out.append('%04X: a fixup of kind %d' % (at, f['loc'])); continue
        value = words(code, at); add = (words(data, at) + f['disp']) & 0xFFFF
        if wide:
            far.add(at)
            if at + 2 not in relocs:
                out.append('%04X: a far pointer; the original has none' % at); continue
            r = im.resolve(words(code, at + 2), value, True)
            if not r:
                out.append('%04X: the original points to no segment' % at); continue
        else:
            r = (seg.index, value) if kind == 0 else (im.dgroup.index, value)
        if kind == 0 and i == n:
            if r != (seg.index, add):
                out.append('%04X: points to %s, want %s' % (at, here(add), show(*r)))
        elif kind == 2:
            known(o['ext'][i], show(r[0], (r[1] - add) & 0xFFFF))
        else:
            out.append('%04X: points into %s' % (at, o['segs'][i][0] if kind == 0 else 'a group'))
    for at in sorted(relocs):
        if at - 2 not in far:
            out.append('%04X: no far pointer here' % (at - 2))
    bad = [k for k in range(min(len(data), len(code))) if k not in covered and data[k] != code[k]]
    if bad:
        k = bad[0]; near = max([(off, s) for s, (i, off) in o['pubs'].items() if i == n and off <= k], default=(0, 'the start'))
        out.append('%d bytes differ; the first at %04X (%s + %X): %s, want %s' % (len(bad), k, near[1], k - near[0], data[k:k + 12].hex(' '), code[k:k + 12].hex(' ')))
    for sym, address in names.items():
        if sym in table and table[sym] != address:
            out.append('%s is at %s here, and %s in the tables' % (sym, address, table[sym]))
    return out, names


def tables(p):
    t = dict(p.compiler_names()); t.update({n: v[0] for n, v in p.names().items()})
    return t


def control(o, im, seg, table):
    """how many changes of one byte, and of one relocation, were noticed, and how many there were"""
    seen = tried = 0; code, relocs = bytes(seg.code), set(seg.relocs)
    # a name that is used once can have any address: it is only fixed by the tables
    _, names = compare(o, im, seg, code, relocs, table); table = dict(names, **table)
    for k in range(len(code)):
        c = bytearray(code); c[k] ^= 1; tried += 1; seen += bool(compare(o, im, seg, bytes(c), relocs, table)[0])
    for r in relocs:
        tried += 1; seen += bool(compare(o, im, seg, code, relocs - {r}, table)[0])
    tried += 1; seen += bool(compare(o, im, seg, code, relocs | {max(relocs, default=0) + 1}, table)[0])
    return seen, tried


def check(path, im, update=False, test=False, built=None):
    p = im.program; c = p.config(); path = os.path.abspath(path); stem = c.stem(path)
    fine, messages = (built or multiseg.build(c, [path])).get(stem, (True, []))
    if messages:
        print('\n'.join(messages))
    if not fine:
        return False
    o = fixups(open(c.obj(stem), 'rb').read()); seg = im.segs[im.index(segments(path)[0])]; table = tables(p)
    problems, names = compare(o, im, seg, bytes(seg.code), set(seg.relocs), table)
    for l in problems[:12]:
        print('PROBLEM ' + l)
    if len(problems) > 12:
        print('PROBLEM and %d more' % (len(problems) - 12))
    new = {n: a for n, a in names.items() if n not in table}; have = {a: n for n, a in table.items()}
    for n, a in sorted(new.items()):
        print('new: %s %s%s' % (n, a, ', where %s is' % have[a] if a in have else ''))
    print('%d bytes, %d pointers, %d names' % (len(seg.code), len(seg.relocs), len(names)))
    if test and not problems:
        seen, tried = control(o, im, seg, table); print('control: %d of %d changes noticed' % (seen, tried))
        if seen != tried:
            return False
    if update and not problems and new:
        with open(p.path('symbols.tsv'), 'a') as f:
            f.write(''.join('%s\t%s\n' % (n, p.stub(a)) for n, a in sorted(new.items())))
    return not problems


def main(a):
    home = take_home(a); flag = lambda x: x in a and (a.remove(x) or True)
    update, test = flag('-u'), flag('--control'); im = load(home=home); p = im.program; bad = []
    if not a or any(x[0] == '-' for x in a):
        sys.exit(__doc__)
    built = multiseg.build(p.config(), [os.path.abspath(f) for f in a])
    for f in a:
        ok = check(f, im, update, test, built); print('%-14s %s' % (os.path.basename(f), 'equal' if ok else 'DIFFERS'))
        if ok and update:
            p.keep(p.config().stem(f))
        if not ok:
            bad.append(f)
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
