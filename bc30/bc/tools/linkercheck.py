"""Compare the linker inside BC.EXE 3.0 with ../tlink/src/core, TLINK's own sources assembled with /dIDE.

    python3 tools/linkercheck.py [-v]

The 13 modules of the code are laid one behind the other, as the linker did in segment 186, and every byte is
compared: the references between them are filled in, and the references to the rest of the IDE must all lead
to the address that symbols.tsv gives for the name (-v lists the names that symbols.tsv lacks, with the
address). The texts of the messages (segment 105) and the built-in names (segment 188) are compared the same way.
Exit status 0 when nothing differs."""
import collections, glob, os, sys
from concurrent.futures import ThreadPoolExecutor
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
TL = os.path.join(R, '..', 'tlink')
sys.path[:0] = [os.path.join(R, '..', 'cpp', 'tools')]
import match as M
import importlib.util
spec = importlib.util.spec_from_file_location('tlink_build', os.path.join(TL, 'tools', 'build.py'))
TB = importlib.util.module_from_spec(spec); spec.loader.exec_module(TB)

CODE = 'TLSTART PASS1 PASS2 DEBUGINF POOLS LINK SUPPORT TEXTOUT NEWEXE DEFFILE IDEHOST LASTERR REPORT'.split()
PLACES = [(186, CODE), (105, ['MSGTEXT']), (188, ['BUILTIN'])]
SEGMENTS = {'_DATA': 76, 'DGROUP': 76, 'BUILTIN_TEXT': 188, 'MESSAGES': 105}   # of the references to a whole segment
SRC = os.path.join(TL, 'src', 'core')
OUT = os.path.join(R, 'build', 'linker')


def assemble(m):
    out = os.path.join(OUT, m); os.makedirs(out, exist_ok=True)
    obj = os.path.join(out, m + '.OBJ'); src = os.path.join(SRC, m + '.ASM')
    inc = sorted(glob.glob(os.path.join(SRC, '*.INC')))
    if not os.path.exists(obj) or os.path.getmtime(obj) < max(os.path.getmtime(f) for f in inc + [src, __file__]):
        if os.path.exists(obj): os.remove(obj)
        # /kh: the names do not fit in TASM's usual table
        files = [os.path.join(TB.TC, 'BC30', 'BIN', 'TASM.EXE')] + [TB.text(f, out + '/s') for f in [src] + inc]
        log = TB.dos(out, files, 'TASM /ml /m5 /dIDE /kh20000 %s.ASM' % m, [m + '.OBJ'])
        if not os.path.exists(obj) or '**' in log: sys.exit(m + ' does not assemble:\n' + log)
    return M.fixups(open(obj, 'rb').read())


def main():
    verbose = '-v' in sys.argv
    with ThreadPoolExecutor(10) as ex: objs = dict(zip([m for _, l in PLACES for m in l], ex.map(assemble, [m for _, l in PLACES for m in l])))
    M.the_ide(); P = M.Program()
    known = {n: (int(w.split(':')[0]), int(w.split(':')[1], 16)) for n, w in M.symbols().items()}
    place, public = {}, {}                  # (module, segment) -> where it lies; name -> its address
    for seg, mods in PLACES:
        at = 0
        for m in mods:
            q = objs[m]; own = {105: 'MESSAGES', 188: 'BUILTIN_TEXT'}.get(seg, 'CODE0')
            i = next(i for i, s in enumerate(q['segs']) if s and s[0] == own)
            place[m, i] = (seg, at); at += len(q['data'][i])
        print('segment %d: %d bytes of ours, %d in BC.EXE' % (seg, at, len(P.code[seg])))
    for m, q in objs.items():
        for n, (s, o) in q['pubs'].items():
            if (m, s) in place: public[n] = (place[m, s][0], place[m, s][1] + o)
    seen = collections.defaultdict(collections.Counter); total = 0
    for (m, i), (seg, at) in place.items():
        q = objs[m]; d = bytearray(q['data'][i]); img = P.code[seg]; bad = []; covered = set()
        for f in q['fixups']:
            if f['seg'] != i: continue
            k, t = f['target'][0] & 3, f['target'][1]; o = f['off']; loc = f['loc']
            size = {0: 1, 1: 2, 2: 2, 3: 4, 5: 2}[loc]; name = None
            add = int.from_bytes(d[o:o+2], 'little') if loc != 2 and loc != 0 else 0
            if k == 2:
                name = q['ext'][t]; to = public.get(name)
            elif k == 0: to = place.get((m, t)); name = q['segs'][t][0]
            else: to = None; name = q['groups'][t][0]
            covered |= set(range(o, o + size)); there = img[at+o:at+o+size]; point = P.points[seg].get(at + o)
            if not f['rel']:                       # a near call or jump
                w = (int.from_bytes(there, 'little') + at + o + 2 - add) & 0xffff; real = (seg, w)
            elif loc == 1 or loc == 5: real = (None, (int.from_bytes(there, 'little') - add) & 0xffff)
            else: real = (point[1][0], (point[1][1] or 0) - add) if point else ('no relocation', there.hex())
            if to is None and loc == 2 and name in SEGMENTS: to = (SEGMENTS[name], 0)
            if to is None: seen[name][loc, real] += 1
            elif (real[0] not in (None, to[0]) or (loc != 2 and real[1] != (to[1] + (f['disp'] or 0)) & 0xffff)):
                bad.append((at + o, '%s: %s, ours %d:%04X' % (name, real, *to)))
        theirs = img[at:at+len(d)]
        diff = [k for k in range(len(d)) if k not in covered and (k >= len(theirs) or d[k] != theirs[k])]
        total += len(diff) + len(bad)
        print('%-9s %04X  %5d bytes  %s' % (m, at, len(d), 'EQUAL' if not diff and not bad else '%d bytes, %d references differ' % (len(diff), len(bad))))
        for k in diff[:12] if verbose else []: print('     %d:%04X ours %s, BC.EXE %s' % (seg, at + k, d[k:k+4].hex(), theirs[k:k+4].hex()))
        for k, t in bad[:12] if verbose else []: print('     %d:%04X %s' % (seg, k, t))
    missing = 0
    for n, c in sorted(seen.items()):
        w = known.get(n) or known.get(n.lstrip('_')) or next((v for x, v in known.items() if x.upper() == n.upper().lstrip('_')), None)
        ok = w is not None and all(r[0] in (None, w[0]) and (loc == 2 or r[1] == w[1]) for loc, r in c)
        if w is None or not ok:
            missing += w is None; total += w is not None
            if verbose or w: print('%-24s %s %s' % (n, 'not in symbols.tsv:' if w is None else 'symbols.tsv has %d:%04X:' % w, dict(c)))
    print('references to the rest of the IDE: %d names, %d not in symbols.tsv' % (len(seen), missing))
    print('equal' if not total else '%d differences' % total)
    return bool(total)


if __name__ == '__main__': sys.exit(main())
