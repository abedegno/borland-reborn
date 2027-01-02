"""Compare the sources of BC.EXE 3.0 that have nothing but data in a segment of their own: dialogs, menus, texts.

    ../../.venv/bin/python tools/datacheck.py [-j N] [-v] [FILE.C ...]           all of them without a name

A file is equal when its segment has every byte of Borland's, when its pointers stand where Borland's relocations are and lead to the same place, and when each
name has one address, here and in ../symbols.tsv. A name that the table does not have is `new`; -u adds the new names of equal files."""
import argparse, fcntl, os, re, struct, sys
from concurrent.futures import ThreadPoolExecutor
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
sys.path[:0] = [os.path.join(R, '..', 'cpp', 'tools')]
import match as M
ROOT = os.path.abspath(os.path.join(R, '..', '..'))
DGROUP = 76
FOLDERS = [os.path.join(ROOT, 'bc20', 'bc', 'src'), os.path.join(R, 'src')]


def is_data(text):
    m = re.search(M.SEGMENT, text, re.M); return m and (int(m[1]) == DGROUP or '@OVYDATA' in text[:600] or '; only data' in text[:600])


def sources(folders):
    """the files with only data: {name: path}. One in bc30/bc/src stands before one of the same name for 2.0"""
    found = {}
    for folder in folders:
        for d, _, fs in os.walk(folder):
            for f in sorted(fs):
                path = os.path.join(d, f)
                if f.upper().endswith(('.C', '.ASM')) and is_data(open(path, encoding='latin1').read()): found[f.rsplit('.', 1)[0].upper()] = path
    return found


def check(path, P):
    text = open(path, encoding='latin1').read(); m = re.search(M.SEGMENT, text, re.M); seg = int(m[1]); base = int(m[2], 16); far = re.search(r'/\* opts in 3\.0: (.*?) *\*/', text) or not M.OWN and re.search(r'/\* opts: (.*?) *\*/', text)
    if path.upper().endswith('.ASM'): given = re.search(r'/\* opts: (.*?) *\*/', text); options = given[1] if given else '/ml'
    else: options = (M.OLDER['BC20'][1] if M.OWN else M.OPTIONS) + (' ' + far[1] if far else '')
    obj, log = M.compile(path, options); places = {}; out = []; size = [0]
    if not obj: return seg, [l for l in log.split('\n') if 'rror' in l][:12], {}, 0
    o = M.fixups(obj); full = [i for i, b in (o['data'].items() if isinstance(o['data'], dict) else enumerate(o['data'])) if b and o['segs'][i][1] != 'BSS'] or [i for i, x in enumerate(o['segs']) if x and x[2] and x[1] == 'BSS']
    where = [(seg, base)] + [(int(a), int(b, 16)) for a, b in re.findall(r'^(?:; )?/\* and in 3\.0: (\d+) at ([0-9A-Fa-f]+)', text, re.M)]      # far variables have segments of their own
    if len(full) != len(where): return seg, ['data in %d segments, and places for %d' % (len(full), len(where))], {}, 0
    at_of = dict(zip(full, where))

    def learn(name, s, x):
        w = M.place(s, x & 0xffff)
        if places.setdefault(name, w) != w: out.append('%s is at %s and at %s' % (name, places[name], w))

    for n, (s, x) in o['pubs'].items():
        if s in at_of: learn(n, at_of[s][0], at_of[s][1] + x)
    for me, (sg, start) in at_of.items():
        ours = bytearray(o['data'][me] or bytes(o['segs'][me][2])); end = start + len(ours) if sg == DGROUP else len(P.code[sg]); theirs = bytearray(P.code[sg][start:end]); to = {k - start: t for k, t in P.points[sg].items() if start <= k < end}; at = set(); size[0] += len(theirs)
        for f in o['fixups']:
            if f['seg'] != me: continue
            k, (kind, i) = f['off'], f['target']; add = struct.unpack_from('<H', ours, k)[0] + f['disp']; n = o['ext'][i] if kind == 2 else None; width = 4 if f['loc'] == 3 else 2
            if f['loc'] in (1, 5): s, x = sg if kind == 0 and i == me else DGROUP, struct.unpack_from('<H', theirs, k)[0]        # a near address in DGROUP has no relocation
            elif f['loc'] != 3: out.append('+%X: not an address' % k); continue
            else:
                at.add(k)
                if k not in to: out.append('+%X: a pointer where Borland has none' % k); continue
                s, x = to[k][1]
            if n: learn(n, s, x - add)
            elif (s, x) != ((sg, start + add & 0xffff) if kind != 0 or i not in at_of else (at_of[i][0], at_of[i][1] + add & 0xffff)): out.append('+%X: leads to %04X, Borland\'s to %s' % (k, add & 0xffff, M.place(s, x)))
            ours[k:k + width] = theirs[k:k + width] = bytes(width)
        out += ['+%X: Borland has a pointer to %s' % (k, M.place(*to[k][1])) for k in sorted(set(to) - at)][:6]
        if ours != theirs: k = next((k for k in range(min(len(ours), len(theirs))) if ours[k] != theirs[k]), min(len(ours), len(theirs))); out.append('differs from +%X on; %Xh bytes, Borland\'s has %Xh' % (k, len(ours), len(theirs)))
    if not size[0]: out.append('no data in the object')
    return seg, out, places, size[0]


def main():
    p = argparse.ArgumentParser(); p.add_argument('files', nargs='*'); p.add_argument('-j', type=int, default=4); p.add_argument('-v', action='store_true'); p.add_argument('-u', action='store_true'); a = p.parse_args()
    M.the_ide(); P = M.Program(); known = M.symbols(); by = {w: n for n, w in known.items()}; add = {}; bad = size = count = 0; want = {f.upper() for f in a.files if '/' not in f}
    for own in (False, True):                       # the compiler's files, and then the IDE's
        if own: M.the_ide_itself()
        have = sources(FOLDERS if own else [os.path.join(ROOT, 'bc30', x, 'src') for x in ('cpp', 'bcc')]); files = [have[f] for f in sorted(have) if not a.files or f in want] + [f for f in a.files if '/' in f and own]; count += len(files)
        for f, (seg, out, places, length) in zip(files, ThreadPoolExecutor(a.j).map(lambda f: check(f, P), files)):
            out += ['%s is at %s here, in symbols.tsv at %s' % (n, w, known[n]) for n, w in places.items() if known.get(n, w) != w] + ['%s is %s in symbols.tsv' % (n, by[w]) for n, w in places.items() if n not in known and w in by]
            new = {n: w for n, w in places.items() if n not in known}; bad += bool(out); size += 0 if out else length; add.update({} if out else new)
            print('%-9s %s segment %d, %d bytes%s' % (os.path.basename(f).rsplit('.', 1)[0], 'differs' if out else 'EQUAL  ', seg, length, ', %d new names' % len(new) if new else ''))
            for l in out[:None if a.v else 8]: print('    ' + l)
            if a.v and new: print('    new: ' + ' '.join('%s=%s' % x for x in sorted(new.items(), key=lambda x: x[1])))
    print('%d of %d files equal, %d bytes' % (count - bad, count, size))
    if a.u and add:
        with open(M.SYMBOLS, 'r+') as f:
            fcntl.flock(f, fcntl.LOCK_EX); text = f.read(); head = text.split('\n')[0]; known = dict(l.split('\t')[:2] for l in text.splitlines() if l and l[0] != '#'); known.update(add); f.seek(0); f.truncate()
            f.write(head + '\n' + ''.join('%s\t%s\n' % x for x in sorted(known.items(), key=lambda x: (int(x[1].split(':')[0]), x[1], x[0]))))
    return bool(bad)


if __name__ == '__main__': sys.exit(main())
