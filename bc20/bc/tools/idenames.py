"""The names of the IDE's own code.

    tools/idenames.py [--home MIRROR]           conflicts in ide-symbols.tsv, and with the compiler part's symbols.tsv
    tools/idenames.py --key NAME ...            the linker's order key of names: the stubs of an overlay are in ascending order of it
    tools/idenames.py --fit OVERLAY NAME ...    names for the stubs of an overlay, in the order of the functions; `-` for one without a name:
                                                shows the order in the program and where a name does not fit
    tools/idenames.py --merge FILE [--home M]   a list NAME<tab>ADDRESS (as in ide-symbols.tsv) into the table, when it has no conflict

One address has one name, in both tables. Column 4 of ide-symbols.tsv is the name that the compiler part still uses for the address.
The editor engine has functions with two public names: column 4 of the second one is = and the first name."""
from ideimage import *
import importlib.util


def _order():
    s = importlib.util.spec_from_file_location('bssorder', os.path.join(ROOT, 'exhume', 'profiles', 'borland-tc101', 'bssorder.py'))
    m = importlib.util.module_from_spec(s); s.loader.exec_module(m)
    return lambda n: m.order_key(n, 960)


def conflicts(p, more={}):
    mine = p.names(); mine.update({n: (a, '', '') for n, a in more.items() if n not in mine}); theirs = p.compiler_names(); at = {}; out = []
    out += ['%s is %s and %s in the new list' % (n, mine[n][0], a) for n, a in more.items() if mine[n][0] != a]
    for n, (a, _, old) in mine.items():
        if not re.fullmatch(r'(DS|[0-9A-F]{4}):[0-9A-F]{4}', a):
            out.append('%s: the address %s' % (n, a)); continue
        if old[:1] == '=':
            if mine.get(old[1:], ('',))[0] != a:
                out.append('%s should be the second name of %s' % (n, old[1:]))
        elif at.setdefault(a, n) != n:
            out.append('%s has two names: %s, %s' % (a, at[a], n))
        if n in theirs and theirs[n] != a:
            out.append('%s is %s here and %s in symbols.tsv' % (n, a, theirs[n]))
        s = next((s for s in p.image.bypara.get(int(a[:4], 16), []) if s.flags & 2), None) if a[:2] != 'DS' else None
        if s and not int(a[5:], 16) < len(s.code):
            out.append('%s: %s is outside the overlay' % (n, a))
    for n, a in theirs.items():
        if a in at and at[a] != n and mine[at[a]][2] != n and n not in mine:
            out.append('%s is %s here and %s in symbols.tsv' % (a, at[a], n))
    for l in out:
        print('NAME ' + l)
    return out


def main(a):
    if a[:1] == ['--key']:
        key = _order()
        for n in sorted(a[1:], key=key):
            print('%4d  %s' % (key(n), n))
        return 0
    if a[:1] == ['--fit']:
        im = load(); s = im.segs[im.index(a[1])]; key = _order(); f = sorted(s.stubs.values()); w = dict(zip(f, a[2:])); last = -1
        for e, b in sorted(s.stubs.items()):
            n = w.get(b, '-'); k = key(n) if n != '-' else None
            print('%04X  %4s  %s%s' % (b, '' if k is None else k, n, '   does not fit' if k is not None and k < last else '')); last = max(last, k or -1)
        return 0
    p = load(home=take_home(a)).program
    if a[:1] == ['--merge']:
        new = {r[0]: r[1] for r in rows(a[1])}
        if conflicts(p, new):
            return 1
        with open(p.path('symbols.tsv'), 'w') as f:
            f.write(''.join('%s\t%s\n' % z for z in new.items()))
        p._before = set(p.names()); print(len(p.keep(os.path.basename(a[1]))), 'new names'); return 0
    n = len(p.names()); bad = conflicts(p); print('%d names, %d conflicts' % (n, len(bad)))
    return bool(bad)


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
