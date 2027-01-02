"""Compare the run-time library inside BC.EXE 3.0 with the recovered sources of the C library (../../bc20/rtl/lib).

    python3 tools/librarycheck.py [-v]

Borland compiled 3.0's C library again for the IDE, with pascal functions (-p): only the functions with `...' and those in
CDECL below stayed cdecl, for which the headers must have said so. This does the same: it makes copies of the sources and of
the headers in toolchains/BC30 with these changes, compiles the modules in the large model with 3.0's own switches, lays
them one behind the other from 1:0863, as the linker did, and compares every byte. References between the modules are filled
in. Those to the rest of the IDE must lead to the address that symbols.tsv has for the name (the IDE has names of its own for
many functions of the library: NAMES). -v lists the public functions with their addresses. Exit status 0 when nothing differs."""
import collections, glob, os, re, shutil, sys
from concurrent.futures import ThreadPoolExecutor
R = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
RTL = os.path.join(R, '..', '..', 'bc20', 'rtl')
sys.path[:0] = [os.path.join(R, '..', 'cpp', 'tools'), os.path.join(RTL, 'tools')]
import match as M
import libmatch as L

SEGMENT, FIRST = 1, 0x0863
MODULES = '''ATOL BDOS BSEARCH DOSGDRIV DOSFIND FNMERGE FNSPLIT F_LXMUL F_SCOPY GETDATE GETVECT IOERROR H_LDIV H_LLSH H_LRSH H_LURSH
    H_PSBP H_SPUSH LONGTOA LTOA1 MAKEPATH MEMCPY MEMSET MOVMEM N_PCMP QSORT RENAME SEARCHP SPLITPTH SRCHPATH _STPCPY STRCAT STRCHR
    STRCMP STRCPY STRICMP STRLEN STRNCAT STRNCMP STRNCPY STRPBRK STRRCHR STRUPR TOLOWER TOUPPER UNLINK HARD HARDERR'''.split()
CDECL = 'setmem movmem memcpy _stpcpy _makepath _splitpath _searchenv _dos_findfirst _dos_findnext _dos_getdrive _dos_setdrive _harderr __harderr _hardresume _hardretn'.split()
NAMES = {'getenv': 'RTL_GETENV', '_ctype': '__ctype', '__CTYPE': '__ctype', '_CTYPE': '__ctype', '_psp': 'LIBRARY_PSP'}     # where the IDE's name is not the library's
OUT = os.path.join(R, 'build', 'library')
SIZE = {0: 1, 1: 2, 2: 2, 3: 4, 5: 2}


def copies():
    """the changed headers and sources"""
    shutil.rmtree(OUT, ignore_errors=True)
    tc = os.path.join(OUT, 'BC30'); os.makedirs(os.path.join(tc, 'INCLUDE', 'SYS'))
    for d in os.listdir(L.TC):
        if d != 'INCLUDE': os.symlink(os.path.realpath(os.path.join(L.TC, d)), os.path.join(tc, d))
    some = r'(?=(?:%s)\s*\()' % '|'.join(CDECL)
    for f in glob.glob(os.path.join(L.TC, 'INCLUDE', '**', '*.[Hh]'), recursive=True):
        t = open(f, encoding='latin1', newline='').read()
        t = re.sub(r'[^;{}]*\.\.\.\s*\)\s*;', lambda m: m[0].replace('_Cdecl', '_cdecl'), t)
        t = re.sub(r'_Cdecl( _FARFUNC)?(\s+)' + some, lambda m: '_cdecl' + (m[1] or '') + m[2], t)
        t = re.sub(r'_Cdecl(?=\s*\((far )?\s*\*__(fptr|handler)\b)', '_cdecl', t)            # the handlers of critical errors
        to = os.path.join(tc, os.path.relpath(f, L.TC)); os.makedirs(os.path.dirname(to), exist_ok=True)
        open(to, 'w', encoding='latin1', newline='').write(t)
    for f in glob.glob(os.path.join(RTL, 'lib', '**', '*.*'), recursive=True):
        if not f.upper().endswith(('.C', '.ASM', '.INC', '.H', '.ASI')): continue
        t = open(f, encoding='latin1', newline='').read()
        if f.upper().endswith('.C'): t = re.sub(r'(?m)^([a-z][\w ]*[ *])' + some, r'\1_cdecl ', t)
        to = os.path.join(OUT, 'lib', os.path.relpath(f, os.path.join(RTL, 'lib'))); os.makedirs(os.path.dirname(to), exist_ok=True)
        open(to, 'w', encoding='latin1', newline='').write(t)
    L.TC = tc


def source(m):
    for d in ('clib/bc30', 'helpers/bc30', 'clib', 'helpers'):
        for e in ('.C', '.ASM'):
            p = os.path.join(OUT, 'lib', d, m + e)
            if os.path.exists(p):
                s = L.Source(p); s.models, s.comments = 'l', None
                if e == '.C': s.opts += ' -p -Dcdecl=pascal -DIDE'
                return s
    sys.exit('no source for ' + m)


def compile_all():
    groups = collections.defaultdict(list)
    for m in MODULES: s = source(m); groups[s.cc, s.tasm].append(s)
    jobs = [(k, g[i:i + 8]) for k, (_, g) in enumerate(sorted(groups.items())) for i in range(0, len(g), 8)]
    with ThreadPoolExecutor(8) as ex: done = list(ex.map(lambda a: L.session(os.path.join(OUT, 'dos%d' % a[0]), a[1][1], 'l'), enumerate(jobs)))
    out = {}
    for r, log in done:
        for (s, _), b in r.items():
            if not b: sys.exit(s.stem + ' does not compile:\n' + log)
            out[s.stem] = M.fixups(b)
    return out


def main():
    verbose = '-v' in sys.argv
    L.new_version(); copies(); objs = compile_all()
    M.the_ide(); P = M.Program(); img = P.code[SEGMENT]
    known = {n.upper(): (int(w.split(':')[0]), int(w.split(':')[1], 16)) for n, w in M.symbols().items()}
    code, place, public, at = {}, {}, {}, FIRST
    for m in MODULES:
        q = objs[m]; i = code[m] = next(i for i, s in enumerate(q['segs']) if s and s[1].endswith('CODE') and s[2])
        d = q['data'][i]
        place[m, i] = (SEGMENT, at)
        for n, (s, o) in q['pubs'].items():
            if s == i: public[n] = (SEGMENT, at + o)
        at += len(d)
    covered_to, total, outside = FIRST, 0, collections.Counter()
    for m in MODULES:
        q, i = objs[m], code[m]; at = place[m, i][1]; d = bytearray(q['data'][i]); theirs = bytearray(img[at:at + len(d)]); bad, skip = [], set()
        covered_to = at + len(d)
        for f in q['fixups']:
            if f['seg'] != i: continue
            o, loc, (k, t) = f['off'], f['loc'], (f['target'][0] & 3, f['target'][1]); skip |= set(range(o, o + SIZE[loc]))
            add = int.from_bytes(d[o:o + 2], 'little') if loc not in (0, 2) else 0
            there = img[at + o:at + o + SIZE[loc]]; point = P.points[SEGMENT].get(at + o)
            if loc == 3 and d[o - 1] == 0x9a and img[at + o - 1] == 0x90:       # TLINK makes a far call in one segment a near one: nop, push cs, call
                if there[:2] != b'\x0e\xe8': bad.append('%04X: not a call' % (at + o))
                real = (SEGMENT, (int.from_bytes(there[2:], 'little') + at + o + 4) & 0xffff); skip.add(o - 1)
            elif not f['rel']: real = (SEGMENT, (int.from_bytes(there, 'little') + at + o + 2 - add) & 0xffff)
            elif point: real = (point[1][0], None if loc == 2 else ((point[1][1] or 0) - add) & 0xffff)
            else: real = (None, (int.from_bytes(there, 'little') - add) & 0xffff)
            if k == 2:
                n = q['ext'][t]; to = public.get(n); short = n.upper().lstrip('_')
                if to is None: to = known.get(NAMES.get(n, NAMES.get(n.lstrip('_'), n)).upper()) or known.get('RTL_' + short) or known.get(short); outside[n, to] += 1
                if to is None: bad.append('%04X: %s is not in symbols.tsv, here %s:%s' % (at + o, n, real[0], real[1] is not None and '%04X' % real[1])); continue
            elif k == 0:
                if (m, t) not in place and real[1] is not None: place[m, t] = (M.DGROUP, real[1])        # a data segment: the first reference tells where
                to = place.get((m, t), (M.DGROUP, real[1])); n = q['segs'][t][0]
            else: to, n = (M.DGROUP, 0), q['groups'][t][0]
            want = (to[0], None if real[1] is None else (to[1] + (f['disp'] or 0)) & 0xffff)
            if want[1] != real[1] or real[0] not in (None, to[0]): bad.append('%04X: %s, here %s, ours %s' % (at + o, n, real, want))
        bad += ['%04X: ours %02X, here %02X' % (at + x, d[x], theirs[x]) for x in range(len(d)) if x not in skip and d[x] != theirs[x]]
        for (w, t), (s, o) in place.items():                         # its data
            if w == m and s == M.DGROUP and q['data'][t] and q['segs'][t][1] == 'DATA':
                mine = q['data'][t]; holes = {f['off'] + x for f in q['fixups'] if f['seg'] == t for x in range(SIZE[f['loc']])}
                bad += ['data %04X' % (o + x) for x in range(len(mine)) if x not in holes and mine[x] != P.code[s][o + x]]
        total += len(bad); print('%-9s %04X %5d bytes  %s' % (m, at, len(d), 'EQUAL' if not bad else '%d differences' % len(bad)))
        for b in bad[:12] if verbose else bad[:3]: print('     ' + b)
    if verbose:
        for n, (s, o) in sorted(public.items(), key=lambda x: x[1]): print('   %04X %-20s %s' % (o, n, ' '.join(k for k, w in known.items() if w == (s, o))))
    print('%d modules, 1:%04X to 1:%04X; %s' % (len(MODULES), FIRST, covered_to, 'equal' if not total else '%d differences' % total))
    return bool(total)


if __name__ == '__main__': sys.exit(main())
